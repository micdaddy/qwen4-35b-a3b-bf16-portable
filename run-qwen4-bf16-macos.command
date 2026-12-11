#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if ! find ./bin/macos-arm64 -name llama-server -type f 2>/dev/null | grep -q .; then
  TAR="$(find ./bin -maxdepth 1 -name '*macos-arm64*.tar.gz' | head -n 1 || true)"
  if [[ -n "$TAR" ]]; then
    DEST="/tmp/llama-cpp-macos"
    mkdir -p "$DEST"
    tar -xzf "$TAR" -C "$DEST"
    xattr -rd com.apple.quarantine "$DEST" 2>/dev/null || true
  fi
fi

SERVER_BIN="$(find ./bin/macos-arm64 /tmp/llama-cpp-macos -name llama-server -type f 2>/dev/null | head -n 1 || echo llama-server)"

exec "$SERVER_BIN" \
  -m "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00001-of-00004.gguf" \
  --mmproj "./mmproj-Qwen4-35B-A3B-BF16.gguf" \
  --host 127.0.0.1 --port 8080 --jinja -ngl 99 -fa on -c 65536