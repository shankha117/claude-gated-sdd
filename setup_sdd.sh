#!/usr/bin/env bash
# Usage: bash /path/to/setup_sdd.sh [target-dir]
# Defaults to current directory if no argument given.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)}"

echo "Installing SDD pipeline into: $TARGET"

cp -r "$SCRIPT_DIR/.claude" "$TARGET/"
cp -r "$SCRIPT_DIR/docs"    "$TARGET/"
cp    "$SCRIPT_DIR/CLAUDE.md"  "$TARGET/"
cp    "$SCRIPT_DIR/README.md"  "$TARGET/"

echo "Done. Next: /analyze-codebase or /new-project <description>"
