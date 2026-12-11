#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${1:-http://127.0.0.1:8080}"

echo "[1/3] Checking $BASE_URL/health..."
curl -fsS "$BASE_URL/health" && echo ""

echo "[2/3] Running text speed benchmark..."
curl -fsS "$BASE_URL/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","content":"Write a 5-line haiku sequence about local neural networks."}],"max_tokens":128,"temperature":0.2}' \

  | python3 -c "import sys,json; t=json.load(sys.stdin)['timings']; print(f'  Prompt: {t[\"prompt_per_second\"]:.1f} tok/s | Generation: {t[\"predicted_per_second\"]:.1f} tok/s')"

echo "[3/3] Testing mmproj vision pipeline (1x1 PNG)..."
PNG_B64="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
curl -fsS "$BASE_URL/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -d "{\"messages\":[{\"role\":\"user\",\"content\":[{\"type\":\"text\",\"text\":\"What color is this pixel? Reply in one word.\"},{\"type\":\"image_url\",\"image_url\":{\"url\":\"data:image/png;base64,$PNG_B64\"}}]}],\"max_tokens\":16}" \
  | python3 -c "import sys,json; print('  Vision reply:', json.load(sys.stdin)['choices'][0]['message']['content'].strip())"