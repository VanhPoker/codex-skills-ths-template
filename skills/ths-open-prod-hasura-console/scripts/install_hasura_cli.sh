#!/bin/zsh

set -euo pipefail

ARCH="$(uname -m)"
OS="$(uname -s)"

if [[ "$OS" != "Darwin" ]]; then
  echo "This installer currently supports macOS only." >&2
  exit 1
fi

case "$ARCH" in
  arm64)
    DEFAULT_INSTALL_PATH="/opt/homebrew/bin/hasura"
    ASSET_NAME="cli-hasura-darwin-arm64"
    ;;
  x86_64)
    DEFAULT_INSTALL_PATH="/usr/local/bin/hasura"
    ASSET_NAME="cli-hasura-darwin-amd64"
    ;;
  *)
    echo "Unsupported macOS architecture: $ARCH" >&2
    exit 1
    ;;
esac

INSTALL_PATH="${HASURA_INSTALL_PATH:-$DEFAULT_INSTALL_PATH}"
TMP_DIR="${TMPDIR:-/tmp}/ths-open-prod-hasura-console"
TMP_BIN="$TMP_DIR/hasura"

mkdir -p "$TMP_DIR" "$(dirname "$INSTALL_PATH")"

download_hasura() {
  local url
  for url in \
    "https://github.com/hasura/graphql-engine/releases/latest/download/${ASSET_NAME}" \
    "https://github.com/hasura/graphql-engine/releases/download/v2.48.15/${ASSET_NAME}"
  do
    if curl -fL "$url" -o "$TMP_BIN"; then
      return 0
    fi
  done

  return 1
}

if ! download_hasura; then
  echo "Could not download Hasura CLI for ${OS}/${ARCH}." >&2
  exit 1
fi

chmod +x "$TMP_BIN"
install -m 755 "$TMP_BIN" "$INSTALL_PATH"

echo "Installed Hasura CLI to: $INSTALL_PATH"
"$INSTALL_PATH" version
