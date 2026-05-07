#!/bin/zsh

set -euo pipefail

HASURA_ENDPOINT="${HASURA_ENDPOINT:-}"
HASURA_PORT="${HASURA_PORT:-9695}"
HASURA_API_PORT="${HASURA_API_PORT:-9693}"
HASURA_BIN="${HASURA_BIN:-}"
HASURA_PROJECT_DIR="${HASURA_PROJECT_DIR:-}"
HASURA_SECRET_SOURCE="${HASURA_SECRET_SOURCE:-}"
LOG_DIR="${TMPDIR:-/tmp}/ths-open-prod-hasura-console"
LAUNCHER_PATH="$LOG_DIR/open-hasura-prod-${HASURA_PORT}.command"

mkdir -p "$LOG_DIR"

require_setting() {
  local name="$1"
  local value="$2"
  local hint="$3"

  if [[ -n "$value" ]]; then
    return 0
  fi

  echo "Missing required setting: $name" >&2
  echo "$hint" >&2
  exit 1
}

resolve_hasura_bin() {
  if [[ -n "$HASURA_BIN" && -x "$HASURA_BIN" ]]; then
    echo "$HASURA_BIN"
    return 0
  fi

  if command -v hasura >/dev/null 2>&1; then
    command -v hasura
    return 0
  fi

  local candidates=(
    "/opt/homebrew/bin/hasura"
    "/usr/local/bin/hasura"
    "$HOME/bin/hasura"
  )
  local candidate
  for candidate in "${candidates[@]}"; do
    if [[ -x "$candidate" ]]; then
      echo "$candidate"
      return 0
    fi
  done

  return 1
}

read_secret_from_file() {
  local source_file="$1"
  if [[ ! -f "$source_file" ]]; then
    return 1
  fi

  awk -F '"' '/HASURA_ADMIN_SECRET:/ {print $2; exit}' "$source_file"
}

q() {
  printf '%q' "$1"
}

require_setting \
  "HASURA_ENDPOINT" \
  "$HASURA_ENDPOINT" \
  "Set HASURA_ENDPOINT to the target GraphQL endpoint before running this script."

require_setting \
  "HASURA_PROJECT_DIR" \
  "$HASURA_PROJECT_DIR" \
  "Set HASURA_PROJECT_DIR to the local Hasura project directory that contains config.yaml."

require_setting \
  "HASURA_SECRET_SOURCE" \
  "$HASURA_SECRET_SOURCE" \
  "Set HASURA_SECRET_SOURCE to a file that contains HASURA_ADMIN_SECRET."

if ! HASURA_BIN_RESOLVED="$(resolve_hasura_bin)"; then
  echo "Hasura CLI not found. Run scripts/install_hasura_cli.sh first." >&2
  exit 1
fi

if [[ ! -f "$HASURA_PROJECT_DIR/config.yaml" ]]; then
  echo "Hasura project directory is missing config.yaml: $HASURA_PROJECT_DIR" >&2
  exit 1
fi

if [[ ! -f "$HASURA_SECRET_SOURCE" ]]; then
  echo "Secret source not found: $HASURA_SECRET_SOURCE" >&2
  exit 1
fi

if [[ -z "$(read_secret_from_file "$HASURA_SECRET_SOURCE" || true)" ]]; then
  echo "Could not resolve HASURA_ADMIN_SECRET from: $HASURA_SECRET_SOURCE" >&2
  exit 1
fi

cat > "$LAUNCHER_PATH" <<EOF
#!/bin/zsh
set -euo pipefail

read_secret_from_file() {
  local source_file="\$1"
  if [[ ! -f "\$source_file" ]]; then
    return 1
  fi

  awk -F '"' '/HASURA_ADMIN_SECRET:/ {print \$2; exit}' "\$source_file"
}

HASURA_GRAPHQL_ADMIN_SECRET="\$(read_secret_from_file $(q "$HASURA_SECRET_SOURCE"))"
if [[ -z "\$HASURA_GRAPHQL_ADMIN_SECRET" ]]; then
  echo "Could not resolve HASURA admin secret from $(q "$HASURA_SECRET_SOURCE")" >&2
  exit 1
fi
export HASURA_GRAPHQL_ADMIN_SECRET

cd $(q "$HASURA_PROJECT_DIR")
echo "Opening <ORG_CODE> production Hasura console on http://127.0.0.1:$(q "$HASURA_PORT")"

exec $(q "$HASURA_BIN_RESOLVED") console \\
  --endpoint $(q "$HASURA_ENDPOINT") \\
  --console-port $(q "$HASURA_PORT") \\
  --api-port $(q "$HASURA_API_PORT") \\
  --no-browser
EOF

chmod 700 "$LAUNCHER_PATH"

if lsof -nP -iTCP:"$HASURA_PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Port $HASURA_PORT is already listening."
  echo "Open: http://127.0.0.1:$HASURA_PORT"
  exit 0
fi

open -a Terminal "$LAUNCHER_PATH"

echo "Launched <ORG_CODE> production Hasura console."
echo "Project dir: $HASURA_PROJECT_DIR"
echo "Secret source: $HASURA_SECRET_SOURCE"
echo "Open: http://127.0.0.1:$HASURA_PORT"
