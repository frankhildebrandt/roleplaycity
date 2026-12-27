"""Combine the three tested archives and obtain a GitHub identity for their exact digest."""
import hashlib
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile

ORIGIN = "https://roleplaycity.hildebrandt.io"
TARGETS = ("darwin-arm64", "windows-amd64", "linux-amd64")


class Direct(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def combine(folder: Path, output: Path) -> None:
    seen = set()
    with ZipFile(output, "x") as archive:
        archive.comment = Path("deploy/update.pub").read_bytes().strip()
        for platform in TARGETS:
            with ZipFile(folder / f"{platform}.zip") as data:
                for entry in data.infolist():
                    name = entry.filename
                    if name in seen or entry.file_size > 512 << 20 or entry.is_dir():
                        raise ValueError(f"Unexpected package entry {name}")
                    seen.add(name)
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


def publish(folder: Path) -> None:
    output = folder.parent / "release.zip"
    combine(folder, output)
    with output.open("rb") as file:
        digest = hashlib.file_digest(file, "sha256").hexdigest()
    http = urllib.request.build_opener(Direct)
    with output.open("rb") as file:
        request = urllib.request.Request(f"{ORIGIN}/deploy", file, method="POST")
        request.add_header("X-Release-SHA256", digest)
        request.add_header("Content-Type", "application/zip")
        request.add_header("Content-Length", str(output.stat().st_size))
        request.add_header("Authorization", "Bearer " + identity(http, digest))
        with http.open(request, timeout=330) as response:
            if response.read(256).decode().strip() != os.environ["GITHUB_SHA"]:
                raise RuntimeError("Deployment did not confirm the requested SHA")
    with http.open(f"{ORIGIN}/healthz", timeout=15) as response:
        if json.load(response)["revision"] != os.environ["GITHUB_SHA"]:
            raise RuntimeError("The live health endpoint did not return this release")
    print("Release online", os.environ["GITHUB_SHA"], ORIGIN)


if __name__ == "__main__":
    try:
        publish(Path(sys.argv[1]))
    except urllib.error.HTTPError as error:
        sys.exit(f"Service returned HTTP {error.code}")
