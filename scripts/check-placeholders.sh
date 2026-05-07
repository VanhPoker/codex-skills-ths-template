#!/bin/zsh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

PLACEHOLDERS="$(rg -o --no-filename '<[A-Z0-9_]+>' "$REPO_ROOT/skills" | sort -u || true)"

if [[ -z "$PLACEHOLDERS" ]]; then
  echo "No unresolved placeholders found in skills/."
  exit 0
fi

echo "$PLACEHOLDERS"
