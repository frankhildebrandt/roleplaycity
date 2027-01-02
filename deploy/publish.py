"""Send the three tested archives without the files the server already has, signed off by a GitHub identity."""
import hashlib
import json
import os
import socket
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from http.client import HTTPException, HTTPSConnection
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile

ORIGIN = "https://roleplaycity.hildebrandt.io"
WORLD = "world/"
TARGETS = ("darwin-arm64", "windows-amd64", "linux-amd64")
# Unpacking, five minutes of notice for the players and the health checks, all after the last byte of the upload.
ANSWER = 720
# Without an answer, the receiver has canceled or finished the release within this time.
DECIDED = 240


class Direct(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


class Connection(HTTPSConnection):
    """Stays in use while the players get their notice. Routers forget a connection that is silent for so long."""

    def connect(self):
        super().connect()
        self.sock.setsockopt(socket.SOL_SOCKET, socket.SO_KEEPALIVE, 1)
        for option, value in (("TCP_KEEPIDLE", 30), ("TCP_KEEPINTVL", 15), ("TCP_KEEPCNT", 4)):
            if hasattr(socket, option):
                self.sock.setsockopt(socket.IPPROTO_TCP, getattr(socket, option), value)


class Secure(urllib.request.HTTPSHandler):
    def https_open(self, request):
        return self.do_open(Connection, request)


def online(http) -> dict:
    """Checksums of the world files on the server. An empty server or an older receiver needs all files."""
    try:
        with http.open(f"{ORIGIN}/deploy", timeout=30) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        if error.code in (404, 405):
            return {}
        raise


def unchanged(folder: Path, live: dict) -> dict:
    """World files of this release that the server already has with the same content."""
    same = {}
    for platform in TARGETS:
        with ZipFile(folder / f"{platform}.zip") as data:
            for name in data.namelist():
                if name.startswith(WORLD) and name in live:
                    with data.open(name) as file:
                        if hashlib.file_digest(file, "sha256").hexdigest() == live[name]:
                            same[name] = live[name]
    return same


def combine(folder: Path, output: Path, reused: dict) -> None:
    """Write the upload. The list of reused files has to come first."""
    seen = set()
    with ZipFile(output, "x") as archive:
        if reused:
            archive.writestr("reused.json", json.dumps(reused), compress_type=ZIP_DEFLATED)
        archive.comment = Path("deploy/update.pub").read_bytes().strip()
        for platform in TARGETS:
            with ZipFile(folder / f"{platform}.zip") as data:
                for entry in data.infolist():
                    name = entry.filename
                    if name in seen or entry.file_size > 512 << 20 or entry.is_dir():
                        raise ValueError(f"Unexpected package entry {name}")
                    seen.add(name)
                    if name in reused:
                        continue
                    method = ZIP_STORED if name.endswith(".zip") else ZIP_DEFLATED
                    archive.writestr(name, data.read(entry), compress_type=method, compresslevel=3)


def identity(http, digest: str) -> str:
    endpoint = os.environ["ACTIONS_ID_TOKEN_REQUEST_URL"]
    parts = urllib.parse.urlsplit(endpoint)
    if parts.scheme != "https" or not parts.hostname or not parts.hostname.endswith(".actions.githubusercontent.com"):
        raise ValueError("Unexpected identity service")
    target = urllib.parse.urlencode({"audience": f"{ORIGIN}/deploy/{digest}"})
    url = endpoint + ("&" if parts.query else "?") + target
    request = urllib.request.Request(url)
    request.add_header("Authorization", "Bearer " + os.environ["ACTIONS_ID_TOKEN_REQUEST_TOKEN"])
    with http.open(request, timeout=20) as response:
        return json.load(response)["value"]


def confirmed(http) -> bool:
    """Whether the public address serves this very build, or does so before the receiver must have decided."""
    # The same commit can go live twice. The receiver derives this number from the same two values, see oidc.go.
    sequence = int(os.environ["GITHUB_RUN_NUMBER"]) * 1_000_000 + int(os.environ["GITHUB_RUN_ATTEMPT"])
    end = time.monotonic() + DECIDED
    while True:
        try:
            with http.open(f"{ORIGIN}/healthz", timeout=15) as response:
                status = json.load(response)
            if status["revision"] == os.environ["GITHUB_SHA"] and status["sequence"] == sequence:
                return True
        except (OSError, HTTPException, ValueError) as error:
            print(f"No release information yet ({error})", flush=True)
        if time.monotonic() >= end:
            return False
        time.sleep(5)


def send(http, request) -> None:
    """Upload the release. Raises an error if the receiver refused. Without a clear answer, confirmed() has to tell."""
    try:
        with http.open(request, timeout=ANSWER) as response:
            if response.read(256).strip() == os.environ["GITHUB_SHA"].encode():
                return
        problem = "incomplete answer"
    except (OSError, HTTPException) as error:
        # These three come from the proxy. Any other status is the decision of the receiver.
        if isinstance(error, urllib.error.HTTPError) and error.code not in (502, 503, 504):
            raise
        problem = error
    print(f"No answer from the receiver ({problem}). Checking which release is online", flush=True)


def publish(folder: Path) -> None:
    output = folder.parent / "release.zip"
    http = urllib.request.build_opener(Direct, Secure)
    reused = unchanged(folder, online(http))
    combine(folder, output, reused)
    print(f"Uploading {output.stat().st_size / 2**20:.1f} MiB, reusing {len(reused)} files on the server", flush=True)
    print("With players online the switch follows five minutes after the upload", flush=True)
    with output.open("rb") as file:
        digest = hashlib.file_digest(file, "sha256").hexdigest()
    with output.open("rb") as file:
        request = urllib.request.Request(f"{ORIGIN}/deploy", file, method="POST")
        request.add_header("X-Release-SHA256", digest)
        request.add_header("Content-Type", "application/zip")
        request.add_header("Content-Length", str(output.stat().st_size))
        request.add_header("Authorization", "Bearer " + identity(http, digest))
        send(http, request)
    if not confirmed(http):
        raise RuntimeError("The live health endpoint did not return this release")
    print("Release online", os.environ["GITHUB_SHA"], ORIGIN)


if __name__ == "__main__":
    try:
        publish(Path(sys.argv[1]))
    except urllib.error.HTTPError as error:
        sys.exit(f"Service returned HTTP {error.code}")
