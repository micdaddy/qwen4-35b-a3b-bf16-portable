# Qwen4-35B-A3B-BF16 Portable Bundle

Portable scripts and configs for running full-precision **Qwen4-35B-A3B (BF16)** with vision (`mmproj`) via `llama.cpp` or `llama-swap`.

## Contents
- `run-qwen4-bf16.bat` / `run-qwen4-bf16.sh` — Relative-path `llama-server` launchers
- `verify-weights.ps1` / `verify-weights.sh` — Disk integrity checks for the 4 shards and `mmproj`
- `llama-swap.yaml` — Multi-model proxy template (`qwen4-bf16` and `qwen4-bf16-vision`)

## Quick Start
1. Run `.\verify-weights.ps1` (Windows) or `bash ./verify-weights.sh` (Linux/macOS) to confirm all ~114 GB of weights exist.
2. Launch `.\run-qwen4-bf16.bat` or `./run-qwen4-bf16.sh`, or import `llama-swap.yaml`.
