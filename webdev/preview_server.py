import http.server, socketserver, pathlib, webbrowser

PORT = 8090
ROOT = pathlib.Path(__file__).parent / "workspace"
ROOT.mkdir(exist_ok=True)
if not (ROOT / "index.html").exists():
    (ROOT / "index.html").write_text("<h1>Qwen4 WebDev Live Workspace</h1><p>Edit workspace/index.html or stream output here.</p>", encoding="utf-8")

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw):
        super().__init__(*a, directory=str(ROOT), **kw)

print(f"Serving {ROOT} on http://127.0.0.1:{PORT}")
webbrowser.open(f"http://127.0.0.1:{PORT}")
with socketserver.TCPServer(("127.0.0.1", PORT), Handler) as srv:
    srv.serve_forever()
