import functools
import http.server
import os
import ssl
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SHARE = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Temp", "opencode", "pdf-share")
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
MODE = sys.argv[2] if len(sys.argv) > 2 else "http"

os.makedirs(SHARE, exist_ok=True)
handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=SHARE)
httpd = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), handler)

if MODE == "https":
    ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    ctx.load_cert_chain(
        os.path.join(HERE, "server-cert.pem"),
        os.path.join(HERE, "server-key.pem"),
    )
    httpd.socket = ctx.wrap_socket(httpd.socket, server_side=True)

httpd.serve_forever()
