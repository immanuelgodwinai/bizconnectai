import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ALLOWED_ORIGINS = {
    "http://127.0.0.1:8100",
    "http://127.0.0.1:8101",
}


class StaticHandler(SimpleHTTPRequestHandler):

    def end_headers(self):
        origin = self.headers.get("Origin")

        if origin in ALLOWED_ORIGINS:
            self.send_header("Access-Control-Allow-Origin", origin)
            self.send_header(
                "Access-Control-Allow-Methods",
                "GET, HEAD, OPTIONS"
            )
            self.send_header(
                "Access-Control-Allow-Headers",
                "Content-Type"
            )

        self.send_header("Vary", "Origin")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_OPTIONS(self):
        if self.headers.get("Origin") not in ALLOWED_ORIGINS:
            self.send_response(403)
        else:
            self.send_response(204)

        self.end_headers()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--directory", required=True)
    args = parser.parse_args()

    directory = Path(args.directory).resolve()

    if not directory.is_dir():
        raise SystemExit(f"Directory not found: {directory}")

    handler = partial(
        StaticHandler,
        directory=str(directory)
    )

    server = ThreadingHTTPServer(
        ("127.0.0.1", args.port),
        handler
    )

    print(f"Serving {directory}")
    print(f"URL: http://127.0.0.1:{args.port}")

    server.serve_forever()