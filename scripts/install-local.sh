#!/bin/zsh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_DIR="${1:-$HOME/.codex/skills}"

if rg -q '<[A-Z0-9_]+>' "$REPO_ROOT/skills"; then
  echo "Unresolved placeholders remain in skills/." >&2
  echo "Run scripts/check-placeholders.sh, replace the placeholders, then retry." >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
rsync -a "$REPO_ROOT/skills/" "$TARGET_DIR/"

echo "Installed skills into: $TARGET_DIR"
