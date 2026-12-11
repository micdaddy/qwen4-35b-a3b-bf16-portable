#!/usr/bin/env bash
# Source this file to activate portable WebDev tools on PATH:
#   source ./use-webdev-tools.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_DIR="$ROOT_DIR/bin/webdev-tools"
NODE_DIR="$(find "$TOOLS_DIR" -maxdepth 1 -type d -name 'node-v*' ! -name '*-win-*' 2>/dev/null | head -n 1)"
PB_DIR="$TOOLS_DIR/pocketbase"

NEW_PATH=""
[ -n "$NODE_DIR" ] && [ -d "$NODE_DIR/bin" ] && NEW_PATH="$NODE_DIR/bin"
[ -f "$PB_DIR/pocketbase" ] && NEW_PATH="${NEW_PATH:+$NEW_PATH:}$PB_DIR"
[ -f "$TOOLS_DIR/biome" ] && NEW_PATH="${NEW_PATH:+$NEW_PATH:}$TOOLS_DIR"

if [ -f "$TOOLS_DIR/brave/brave" ]; then
  NEW_PATH="${NEW_PATH:+$NEW_PATH:}$TOOLS_DIR/brave"
  export BRAVE_PATH="$TOOLS_DIR/brave/brave"
elif [ -x "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" ]; then
  export BRAVE_PATH="/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"
elif command -v brave-browser >/dev/null 2>&1; then
  export BRAVE_PATH="$(command -v brave-browser)"
fi

[ -n "$NEW_PATH" ] && export PATH="$NEW_PATH:$PATH"
export npm_config_cache="$ROOT_DIR/bin/npm-cache"
export PLAYWRIGHT_BROWSERS_PATH="$ROOT_DIR/bin/ms-playwright"

echo "[OK] WebDev environment configured (npm_config_cache=$npm_config_cache)"