# Qwen4-35B-A3B-BF16 Portable Bundle

Portable launchers and setup scripts for running full-precision **Qwen4-35B-A3B (BF16)** with vision (`mmproj`) via `llama.cpp`.

## Contents
- `run-qwen4-bf16.bat` — Windows relative-path launcher (`llama-server.exe`)
- `run-qwen4-bf16.sh` — Linux/macOS relative-path launcher (`llama-server`)

## Fetching Weights (Not Tracked in Git)
Place the BF16 shards inside `./Qwen4-35B-A3B-bf16/` and the vision projector in the root folder:

```bash
hf download ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF mmproj-Qwen4-35B-A3B-BF16.gguf --local-dir .
```
