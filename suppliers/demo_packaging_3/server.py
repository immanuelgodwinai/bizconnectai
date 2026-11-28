
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


HOST = "127.0.0.1"
PORT = 8096

ALLOWED_ORIGINS = {
    "http://127.0.0.1:8091",
}

SUPPLIER_DIRECTORY = Path(__file__).resolve().parent


class SupplierRequestHandler(SimpleHTTPRequestHandler):

    def __init__(self, *args, **kwargs):
        super().__init__(
            *args,
            directory=str(SUPPLIER_DIRECTORY),
            **kwargs
        )

    def end_headers(self):
        origin = self.headers.get("Origin")

        if origin in ALLOWED_ORIGINS:
            self.send_header(
                "Access-Control-Allow-Origin", origin
            )
            self.send_header(
                "Access-Control-Allow-Methods",
                "GET, HEAD, OPTIONS"
            )
            self.send_header(
                "Access-Control-Allow-Headers",
                "Content-Type"
            )

        self.send_header("Vary", "Origin")

        super().end_headers()

    def do_OPTIONS(self):
        origin = self.headers.get("Origin")

        if origin not in ALLOWED_ORIGINS:
            self.send_error(403, "Origin not allowed")
            return

        self.send_response(204)
        self.send_header("Content-Length", "0")
        self.end_headers()


if __name__ == "__main__":
    server = ThreadingHTTPServer(
        (HOST, PORT),
        SupplierRequestHandler
    )

    print(f"Supplier website: http://{HOST}:{PORT}")
    print(f"Allowed CORS origins: {ALLOWED_ORIGINS}")
    print("Press Ctrl+C to stop.")

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nSupplier server stopped.")
    finally:
        server.server_close()
