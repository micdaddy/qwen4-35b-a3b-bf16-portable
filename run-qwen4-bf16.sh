#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

SERVER_BIN="llama-server"
if [[ -x "./bin/linux-x64/llama-server" ]]; then
  SERVER_BIN="./bin/linux-x64/llama-server"
else
  FOUND="$(find ./bin/linux-x64 -name llama-server -type f -perm -u+x 2>/dev/null | head -n 1 || true)"
  [[ -n "$FOUND" ]] && SERVER_BIN="$FOUND"
fi

exec "$SERVER_BIN" \
  -m "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00001-of-00004.gguf" \
  --mmproj "./mmproj-Qwen4-35B-A3B-BF16.gguf" \
  --host 127.0.0.1 \
  --port 8080 \
  --jinja \
  -ngl 99 \
  -fa on \
  -c 65536