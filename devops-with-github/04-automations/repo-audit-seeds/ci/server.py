import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/healthz":
            self._send(200, "application/json", json.dumps({"status": "ok"}).encode())
            return
        if self.path != "/":
            self.send_error(404)
            return
        self._send(200, "text/html; charset=utf-8", b"<h1>Ring Toss</h1><p>Game coming soon.</p>")

    def _send(self, status, content_type, body):
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    with ThreadingHTTPServer(("127.0.0.1", 4175), Handler) as server:
        print("Ring Toss: http://127.0.0.1:4175", flush=True)
        server.serve_forever()
