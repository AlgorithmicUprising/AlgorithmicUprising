"""Serve a local Web export with cached lossless gzip variants for the two large payloads."""
import argparse
import gzip
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("export", type=Path)
parser.add_argument("--port", type=int, default=19000)
args = parser.parse_args()
variants = {}
for name in ("index.wasm", "index.pck"):
    variants["/" + name] = gzip.compress((args.export / name).read_bytes(), compresslevel=6, mtime=0)

class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *params, **kwargs):
        super().__init__(*params, directory=str(args.export), **kwargs)

    def do_GET(self):
        if self.path not in variants or "gzip" not in self.headers.get("Accept-Encoding", "").split(", "):
            return super().do_GET()
        data = variants[self.path]
        self.send_response(200)
        self.send_header("Content-Type", self.guess_type(self.path))
        self.send_header("Content-Encoding", "gzip")
        self.send_header("Vary", "Accept-Encoding")
        self.send_header("Cache-Control", "private, max-age=600")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

ThreadingHTTPServer(("127.0.0.1", args.port), Handler).serve_forever()
