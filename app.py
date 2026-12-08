#!/usr/bin/env python3
# app.py - tiny backend for the automat projects.
# Usage: python3 app.py <port> <name> e.g. python3 app.py 8115 blue15
import sys, os, json, time, http.server

PORT = int(sys.argv[1])
NAME = sys.argv[2] if len(sys.argv) > 2 else "app"
START = time.time()

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        data = {"service": NAME, "pid": os.getpid(), "path": self.path,
                "uptime_s": int(time.time() - START), "load": os.getloadavg()[0]}
        body = (json.dumps(data) + "\n").encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):  # goes to journalctl
        print(f"{NAME}: {fmt % args}", flush=True)

http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
