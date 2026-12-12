import json, os, pathlib, re, sys, urllib.request

ROOT = pathlib.Path(__file__).resolve().parent
PRESET = ROOT.parent / "presets" / "webdev-architect.txt"
OUT_FILE = ROOT / "workspace" / "index.html"
API_URL = "http://" + ".".join(["127", "0", "0", "1"]) + ":8080/v1/chat/completions"

prompt = " ".join(sys.argv[1:]).strip() or input("Describe the web app to build: ").strip()
sys_msg = PRESET.read_text(encoding="utf-8").strip() if PRESET.exists() else "You are a full-stack web architect."

payload = json.dumps({
    "model": os.environ.get("WEBDEV_MODEL", "Qwen3.5-9B-Uncensored-HauhauCS-Aggressive-Q4_K_M"),
    "messages": [
        {"role": "system", "content": sys_msg},
        {"role": "user", "content": f"Build a complete single-file HTML/CSS/JS web app for: {prompt}\nOutput only the full HTML document inside ```html fences."}
    ],
    "temperature": 0.4,
    "max_tokens": 8192
}).encode("utf-8")

req = urllib.request.Request(API_URL, data=payload, headers={"Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=300) as resp:
    text = json.loads(resp.read().decode("utf-8"))["choices"][0]["message"]["content"]

text = re.sub(r"<think>.*?</think>", "", text, flags=re.DOTALL).strip()
match = re.search(r"```html\s*(.*?)```", text, flags=re.DOTALL | re.IGNORECASE)
html = match.group(1).strip() if match else text

OUT_FILE.parent.mkdir(exist_ok=True)
OUT_FILE.write_text(html, encoding="utf-8")
print(f"[OK] Wrote {len(html)} chars to {OUT_FILE}")
