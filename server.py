import os
import subprocess
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

IMAGE = os.environ.get("IMAGE", "onerm:1.0")
HOST = os.environ.get("HOST", "127.0.0.1")
PORT = int(os.environ.get("PORT", "8000"))
TIME_LIMIT = 20 

def run_onerm(weight, reps):
    """Run the container once. Returns (status code, message to show)."""
    command = ["docker", "run", "--rm", IMAGE, weight, reps]
    try:
        done = subprocess.run(
            command, capture_output=True, text=True, timeout=TIME_LIMIT
        )
    except subprocess.TimeoutExpired:
        return 504, "The calculation took too long."
    except FileNotFoundError:
        return 500, "Docker was not found on this computer."

    if done.returncode == 0:
        return 200, done.stdout.strip()
    return 400, done.stderr.strip()


class Handler(BaseHTTPRequestHandler):

    def send(self, code, text, kind="text/plain"):
        data = text.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", kind + "; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def send_page(self):
        with open("index.html", encoding="utf-8") as page:
            self.send(200, page.read(), "text/html")

    def send_result(self, query):
        weight = query.get("weight", [""])[0]
        reps = query.get("reps", [""])[0]
        code, message = run_onerm(weight, reps)
        self.send(code, message)

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/":
            self.send_page()
        elif url.path == "/calculate":
            self.send_result(parse_qs(url.query))
        else:
            self.send(404, "Page not found")


print("Server running at http://%s:%d  (press Ctrl+C to stop)" % (HOST, PORT))
HTTPServer((HOST, PORT), Handler).serve_forever()