#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
SERVER_BIN="$(find ./bin/linux-x64 /tmp/llama-cpp-portable -name llama-server -type f -perm -u+x 2>/dev/null | head -n 1 || echo llama-server)"
exec "$SERVER_BIN" \
  -m "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00001-of-00004.gguf" \
  --mmproj "./mmproj-Qwen4-35B-A3B-BF16.gguf" \
  --host 127.0.0.1 --port 8080 --jinja -ngl 99 -fa on -c 32768 \
  --cpu-moe -ot "per_layer_token_embd=CPU"