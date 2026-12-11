#!/usr/bin/env bash
# Generic, drive-agnostic portable toolkit activator (Linux / macOS / Git Bash)
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOTS=("$(cd "$REPO_ROOT/../../.." 2>/dev/null && pwd)")
for base in /mnt/* /media/*/* /Volumes/*; do
    [ -d "$base" ] && ROOTS+=("$base")
done

ACTIVE_PATHS=()
for root in "${ROOTS[@]}"; do
    for rel in "_TOOLS/media" "_TOOLS/audio" "_TOOLS/dsp/bin" "_TOOLS/dsp" "_TOOLS/dsp/bin/pluginval" "_ENGINES/llama.cpp" "_ENGINES/llama-swap"; do
        cand="$root/$rel"
        if [ -d "$cand" ]; then
            case ":$PATH:" in *":$cand:"*) ;; *) export PATH="$cand:$PATH" ;; esac
            ACTIVE_PATHS+=("$cand")
        fi
    done
    sdk="$root/_LOCAL_AI_SDK"
    if [ -d "$sdk" ]; then
        case ":${PYTHONPATH:-}:" in *":$sdk:"*) ;; *) export PYTHONPATH="$sdk${PYTHONPATH:+:$PYTHONPATH}" ;; esac
        ACTIVE_PATHS+=("PYTHONPATH:$sdk")
    fi
done

export PYTHONUTF8=1
export LOCAL_SDK_BASE_URL="${LOCAL_SDK_BASE_URL:-http://localhost:8080/v1}"

[ -f "$REPO_ROOT/use-webdev-tools.sh" ] && source "$REPO_ROOT/use-webdev-tools.sh"
for root in "${ROOTS[@]}"; do
    if [ -f "$root/_TOOLS/use-orchestra.sh" ]; then
        source "$root/_TOOLS/use-orchestra.sh"
        break
    fi
done

echo "[OK] Portable toolkit active (Repo: $REPO_ROOT)"
[ ${#ACTIVE_PATHS[@]} -gt 0 ] && echo "     Paths: ${ACTIVE_PATHS[*]}"