"""Start the packaged Flutter release. No third-party modules needed."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import webbrowser

root = Path(__file__).resolve().parent / "web"
if not (root / "index.html").exists():
    raise SystemExit("Please extract the entire ZIP first.")

class WebHandler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".mjs": "text/javascript", ".js": "text/javascript"}

if __name__ == "__main__":
    handler = partial(WebHandler, directory=str(root))
    with ThreadingHTTPServer(("127.0.0.1", 8784), handler) as server:
        url = "http://127.0.0.1:8784/"
        print("Breeze is running at", url, flush=True)
        print("Press Ctrl+C to stop.")
        webbrowser.open(url)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
