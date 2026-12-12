"""Serve the exported LIGHTBORN Godot web build through Gunicorn."""

from pathlib import Path
import mimetypes

from flask import Flask, abort, send_from_directory


ROOT = Path(__file__).resolve().parent
WEB_BUILD = ROOT / "web-build"
app = Flask(__name__)

# Keep the WebAssembly response type explicit for browsers that need it.
mimetypes.add_type("application/wasm", ".wasm")


@app.get("/healthz")
def health_check():
    if not (WEB_BUILD / "index.html").is_file():
        abort(503, "Web export has not been built")
    return "ok", 200


@app.get("/")
def index():
    response = send_from_directory(WEB_BUILD, "index.html")
    response.headers["Cache-Control"] = "no-cache"
    return response


@app.get("/<path:filename>")
def exported_file(filename: str):
    response = send_from_directory(WEB_BUILD, filename, conditional=True)
    response.headers["Cache-Control"] = "public, max-age=3600"
    return response
