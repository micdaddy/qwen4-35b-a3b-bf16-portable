#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_SDK="$HOME/.local_sdk"
mkdir -p "$HOME_SDK"
[ -f "$ROOT/models.json" ] && cp -f "$ROOT/models.json" "$HOME_SDK/models.json"

if ! python3 -c "import local_sdk" >/dev/null 2>&1 && [ -f "$ROOT/bin/local_sdk.bundle" ]; then
  [ -d "$HOME_SDK/src" ] || git clone "$ROOT/bin/local_sdk.bundle" "$HOME_SDK/src"
  pip3 install --no-index --find-links "$ROOT/bin/pip-cache" -e "$HOME_SDK/src"
fi

if [ "$(uname -s)" = "Darwin" ]; then
  LAUNCHER="run-qwen4-bf16-macos.command"
else
  VRAM=0
  command -v nvidia-smi >/dev/null 2>&1 && VRAM=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | awk '{s+=$1} END {print s+0}')
  [ "$VRAM" -ge 120000 ] && LAUNCHER="run-qwen4-bf16.sh" || LAUNCHER="run-qwen4-bf16-hybrid.sh"
fi
echo "[ignite] OS: $(uname -s) -> $LAUNCHER"
[ "${1:-}" = "--dry-run" ] || exec bash "$ROOT/$LAUNCHER"