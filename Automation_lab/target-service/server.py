import json
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class HealthTargetHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/slow":
            time.sleep(3.5)
            self.respond(200, {"status": "ok", "endpoint": "slow"})
        elif self.path == "/fast":
            self.respond(200, {"status": "ok", "endpoint": "fast"})
        elif self.path == "/health":
            self.respond(200, {"status": "ok"})
        else:
            self.respond(404, {"status": "not_found"})

    def respond(self, status, payload):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format_string, *args):
        pass


ThreadingHTTPServer(("0.0.0.0", 8080), HealthTargetHandler).serve_forever()
