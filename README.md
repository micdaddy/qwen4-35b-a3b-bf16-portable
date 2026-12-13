# Qwen4-35B-A3B-BF16 Portable Bundle

Portable scripts, configs, and verification tools for running full-precision **Qwen4-35B-A3B (BF16)** with vision (`mmproj`) via `llama.cpp` or `llama-swap`.

## Contents
- `run-qwen4-bf16.bat` / `.sh` â€” Full GPU offload launcher (`-ngl 99`)
- `run-qwen4-bf16-multi-gpu.bat` / `.sh` â€” Layer-split launcher (`--split-mode layer`) for multi-GPU rigs
- `run-qwen4-bf16-hybrid.bat` / `.sh` â€” Hybrid VRAM + system RAM launcher (`--cpu-moe`)
- `verify-weights.ps1` / `.sh` â€” Disk integrity checks for the 4 shards and `mmproj`
- `smoke-bench.ps1` / `.sh` â€” Live server health, `tok/s` benchmark, and `mmproj` vision test
- `llama-swap.yaml` â€” Multi-model proxy template (`qwen4-bf16` and `qwen4-bf16-vision`)
- `presets/` â€” System prompt templates (`agentic-coder.txt`, `json-strict.txt`)

## Quick Start
1. Run `.\verify-weights.ps1` (Windows) or `bash ./verify-weights.sh` (Linux/macOS) to confirm all ~114 GB of weights exist.
2. Launch the script matching your target hardware (`run-qwen4-bf16`, `-multi-gpu`, or `-hybrid`).
3. Run `.\smoke-bench.ps1` to verify server health, prompt/generation speed, and vision input.

## Offline `local_sdk` Restore (From `.\bin\local_sdk.bundle` ? synced to `fb7efcd`)
```bash
git clone ./bin/local_sdk.bundle ./local_sdk
pip install --no-index --find-links ./bin/pip-cache -e ./local_sdk
```


## macOS & WebDev Toolkit
- `run-qwen4-bf16-macos.command` â€” Double-clickable Apple Silicon Metal launcher
- `webdev/preview_server.py` â€” Local live preview server on port `8090`
- `webdev/generate.py` â€” CLI generator that writes HTML/CSS/JS apps into `webdev/workspace/`

## Portable WebDev Runtimes & Offline Cache (`.\bin\`)

Activate portable **Node.js**, **Biome**, **PocketBase**, and offline **npm / Playwright Chromium** caches in any shell:

- **Windows (PowerShell):** `. .\use-webdev-tools.ps1`
- **Linux / macOS:** `source ./use-webdev-tools.sh`

### Offline Install & Visual Verification
- Install cached full-stack packages air-gapped: `npm install --offline next react react-dom tailwindcss @tailwindcss/postcss postcss lucide-react clsx tailwind-merge pocketbase playwright`
- Capture local UI screenshots via Playwright (`.\bin\ms-playwright`) and pass them to `qwen4-bf16-vision` (`mmproj`) for automated visual review.
