#!/usr/bin/env bash
# Source this file to activate portable WebDev tools on PATH:
#   source ./use-webdev-tools.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_DIR="$ROOT_DIR/bin/webdev-tools"
NODE_DIR="$(find "$TOOLS_DIR" -maxdepth 1 -type d -name 'node-v*' 2>/dev/null | head -n 1)"
PB_DIR="$TOOLS_DIR/pocketbase"

NEW_PATH="$TOOLS_DIR"
[ -n "$NODE_DIR" ] && NEW_PATH="$NODE_DIR/bin:$NEW_PATH"
[ -d "$PB_DIR" ] && NEW_PATH="$PB_DIR:$NEW_PATH"

export PATH="$NEW_PATH:$PATH"
export npm_config_cache="$ROOT_DIR/bin/npm-cache"
export PLAYWRIGHT_BROWSERS_PATH="$ROOT_DIR/bin/ms-playwright"

echo "[OK] Portable WebDev tools active on PATH (Node, Biome, PocketBase, Playwright)"