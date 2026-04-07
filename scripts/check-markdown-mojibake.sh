#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

if command -v python3 >/dev/null 2>&1; then
    python3 "$SCRIPT_DIR/check-markdown-mojibake.py" --root "$ROOT_DIR" "$@"
else
    python "$SCRIPT_DIR/check-markdown-mojibake.py" --root "$ROOT_DIR" "$@"
fi
