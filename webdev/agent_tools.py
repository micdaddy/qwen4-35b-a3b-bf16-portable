"""Reusable WebDev tool bindings (Biome lint + Playwright/Brave screenshot) for local_sdk."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
from pathlib import Path
from typing import Any


def _bundle_root() -> Path:
    return Path(__file__).resolve().parent.parent


def _resolve_bin(name: str, subdirs: tuple[str, ...] = ()) -> str | None:
    root = _bundle_root()
    tools = root / "bin" / "webdev-tools"
    candidates = [tools / f"{name}.exe", tools / name]
    for sub in subdirs:
        candidates.extend([tools / sub / f"{name}.exe", tools / sub / name])
    for cand in candidates:
        if cand.is_file():
            return str(cand)
    return shutil.which(name)


def webdev_lint(target_path: str, apply_fixes: bool = False) -> dict[str, Any]:
    """Run Biome linter/formatter against a file or directory."""
    biome = _resolve_bin("biome")
    if not biome:
        return {"ok": False, "error": "biome binary not found on PATH or bin/webdev-tools"}

    cmd = [biome, "check", target_path]
    if apply_fixes:
        cmd.append("--write")

    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    return {
        "ok": proc.returncode == 0,
        "returncode": proc.returncode,
        "stdout": proc.stdout[-4000:],
        "stderr": proc.stderr[-4000:],
    }


def webdev_screenshot(
    url: str,
    out_prefix: str = "preview",
    use_brave: bool = False,
) -> dict[str, Any]:
    """Capture desktop (1440x900) and mobile (390x844) PNG screenshots via Playwright/Brave."""
    root = _bundle_root()
    node = shutil.which("node")
    if not node:
        for d in (root / "bin" / "webdev-tools").glob("node-v*"):
            exe = d / ("node.exe" if os.name == "nt" else "bin/node")
            if exe.is_file():
                node = str(exe)
                break
    if not node:
        return {"ok": False, "error": "node binary not found; activate use-webdev-tools first"}

    script = root / "webdev" / "screenshot.mjs"
    env = os.environ.copy()
    env.setdefault("PLAYWRIGHT_BROWSERS_PATH", str(root / "bin" / "ms-playwright"))
    env.setdefault("npm_config_cache", str(root / "bin" / "npm-cache"))

    brave_exe = root / "bin" / "webdev-tools" / "brave" / ("brave.exe" if os.name == "nt" else "brave")
    if brave_exe.is_file():
        env.setdefault("BRAVE_PATH", str(brave_exe))

    cmd = [node, str(script), url, out_prefix]
    if use_brave:
        cmd.append("--brave")

    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=60, env=env)
    if proc.returncode != 0:
        return {"ok": False, "returncode": proc.returncode, "stderr": proc.stderr[-4000:]}

    try:
        payload = json.loads(proc.stdout.strip().splitlines()[-1])
        return {"ok": True, **payload}
    except Exception:
        return {"ok": True, "raw": proc.stdout.strip()}


def webdev_visual_critique(url: str, focus: str = "", viewport: str = "both") -> str:
    """Screenshot a URL via Playwright and run Gemma-4 visual critique."""
    import importlib.util

    vc = Path.home() / ".local_sdk" / "visual_critique.py"
    if not vc.is_file():
        return json.dumps({"ok": False, "error": "visual_critique.py not found in ~/.local_sdk"})
    spec = importlib.util.spec_from_file_location("_vc", vc)
    if spec is None or spec.loader is None:
        return json.dumps({"ok": False, "error": "could not load visual_critique.py"})
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.build_visual_critique_tool()(url=url, focus=focus, viewport=viewport)


def register_webdev_tools(registry: Any) -> Any:
    """Register webdev_lint, webdev_screenshot, and webdev_visual_critique."""
    if hasattr(registry, "register"):
        registry.register(webdev_lint)
        registry.register(webdev_screenshot)
        registry.register(webdev_visual_critique)
    return registry