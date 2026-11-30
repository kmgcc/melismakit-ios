#!/usr/bin/env python3
"""Serves capture.html with AMLL's background bundle and stores uploaded frames.

Usage: server.py <amll-background.js> <output-dir> [port]
"""
import base64
import http.server
import pathlib
import sys
import urllib.parse

HERE = pathlib.Path(__file__).resolve().parent
AMLL_JS = pathlib.Path(sys.argv[1]).resolve()
OUT = pathlib.Path(sys.argv[2]).resolve()
PORT = int(sys.argv[3]) if len(sys.argv) > 3 else 8765
OUT.mkdir(parents=True, exist_ok=True)


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def _send(self, status, body=b"", content_type="text/plain"):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = urllib.parse.urlparse(self.path).path
        if path in ("/", "/capture.html"):
            self._send(200, (HERE / "capture.html").read_bytes(), "text/html; charset=utf-8")
        elif path == "/amll-background.js":
            self._send(200, AMLL_JS.read_bytes(), "text/javascript; charset=utf-8")
        else:
            self._send(404)

    def do_POST(self):
        url = urllib.parse.urlparse(self.path)
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length)
        if url.path == "/frame":
            name = urllib.parse.parse_qs(url.query).get("name", [""])[0]
            if not name or "/" in name or ".." in name:
                return self._send(400)
            header, _, payload = body.partition(b",")
            (OUT / name).write_bytes(base64.b64decode(payload))
            return self._send(200)
        if url.path == "/done":
            failed = "error" in urllib.parse.parse_qs(url.query)
            (OUT / ("FAILED" if failed else "DONE")).write_bytes(body)
            return self._send(200)
        self._send(404)


if __name__ == "__main__":
    print(f"http://localhost:{PORT}/capture.html", flush=True)
    http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
