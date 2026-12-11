#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

ok=0
check() {
  local f="$1" min="$2"
  if [[ ! -f "$f" ]]; then echo "[MISSING] $f"; ok=1; return; fi
  local sz=$(wc -c < "$f" | tr -d '[:space:]')
  if (( sz < min )); then echo "[TRUNCATED] $f ($sz bytes)"; ok=1; else echo "[OK] $f ($sz bytes)"; fi
}

check "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00001-of-00004.gguf" 1000000000
check "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00002-of-00004.gguf" 40000000000
check "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00003-of-00004.gguf" 39000000000
check "./Qwen4-35B-A3B-bf16/Qwen4-35B-A3B-bf16-00004-of-00004.gguf" 30000000000
check "./mmproj-Qwen4-35B-A3B-BF16.gguf" 850000000
check "./mmproj-Qwen4-35B-A3B-Q4/mmproj-Qwen4-35B-A3B-Q4.gguf" 850000000

[[ -n "$(find . -name '*.incomplete' -print -quit)" ]] && echo "[WARNING] Incomplete files found" && ok=1
exit $ok