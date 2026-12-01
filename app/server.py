import os
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit

LOCK = threading.Lock()
COUNTS = {200: 0, 404: 0, 503: 0}
START = time.monotonic()

class Handler(BaseHTTPRequestHandler):
    """HTTP request handler that serves health, readiness, error simulation, and Prometheus metrics endpoints."""
    def do_GET(self):
        """Handle GET requests."""
        path = urlsplit(self.path).path
        status, body, content_type = 200, b'{"status":"ok"}\n', 'application/json'
        if path == '/metrics':
            with LOCK:
                metrics = ['# HELP lab_http_requests_total HTTP responses by status.',
                            '# TYPE lab_http_requests_total counter']
                metrics += [f'lab_http_requests_total{{status="{code}"}} {count}'
                            for code, count in COUNTS.items()]
            metrics += ['# TYPE lab_uptime_seconds gauge',
                        f'lab_uptime_seconds {time.monotonic()-START:.3f}']
            body, content_type = ('\n'.join(metrics)+'\n').encode(), 'text/plain; version=0.0.4'
        elif path == '/error':
            status, body = 503, b'{"status":"simulated failure"}\n'
        elif path not in ('/', '/healthz', '/readyz'):
            status, body = 404, b'{"error":"not found"}\n'
        if path not in ('/metrics', '/healthz', '/readyz'):
            with LOCK:
                COUNTS[status] += 1
        self.send_response(status)
        self.send_header('Content-Type', content_type)
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

if __name__ == '__main__':
    with ThreadingHTTPServer(('0.0.0.0', int(os.getenv('PORT', '8080'))), Handler) as server:
        server.serve_forever()
