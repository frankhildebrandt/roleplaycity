"""Read the committed runtime and fingerprint the native build independently."""

import hashlib
import os
import platform
import subprocess
from email import message_from_string
from pathlib import Path

REPOSITORY = "https://github.com/frankhildebrandt/roleplaycity"
PROJECT_FILES = ("LICENSE", "NOTICE.md")
WORLD = ("engine", "games", "assets", "shaders", *PROJECT_FILES)
NATIVE = ("native", "cmake", "CMakeLists.txt", "vcpkg.json")
LIBRARIES = ("luajit", "opus", "sdl3")


def target() -> str:
    host = (platform.system(), platform.machine().lower())
    targets = {
        ("Darwin", "arm64"): "darwin-arm64",
        ("Windows", "amd64"): "windows-amd64",
        ("Linux", "x86_64"): "linux-amd64",
    }
    if host not in targets:
        raise ValueError(f"Unsupported release host {host}")
    return targets[host]


def git(*args: str) -> bytes:
    return subprocess.check_output(["git", *args])


def source_note(revision: str) -> bytes:
    return (
        "RoleplayCity · GPL-3.0-only\n"
        f"{REPOSITORY}/tree/{revision}\n\n"
        "Quellcode mit Bauanleitung, Skripten und Spielinhalten\n"
        f"{REPOSITORY}/archive/{revision}.zip\n"
    ).encode("utf-8")


def world(revision: str):
    """Use only tracked regular blobs, without line-ending conversions or local additions."""
    git("diff", "--cached", "--quiet", revision, "--", *WORLD)
    entries = git("ls-files", "--stage", "-z", "--", *WORLD).split(b"\0")
    with subprocess.Popen(["git", "cat-file", "--batch"], stdin=subprocess.PIPE, stdout=subprocess.PIPE) as blobs:
        for record in filter(None, entries):
            fields, raw = record.split(b"\t", 1)
            mode, oid, stage = fields.split()
            name = raw.decode("ascii")
            if mode not in (b"100644", b"100755") or stage != b"0":
                raise ValueError(f"Unsupported Git entry {name}")
            blobs.stdin.write(oid + b"\n")
            blobs.stdin.flush()
            actual, kind, size = blobs.stdout.readline().split()
            if actual != oid or kind != b"blob":
                raise ValueError(f"Missing Git blob {name}")
            data = blobs.stdout.read(int(size))
            if len(data) != int(size) or blobs.stdout.read(1) != b"\n":
                raise ValueError(f"Truncated Git blob {name}")
            yield name, data


def vcpkg_versions(status: Path) -> list:
    versions = []
    packages = set()
    for block in status.read_text(encoding="utf-8").split("\n\n"):
        item = message_from_string(block)
        if item["Architecture"] != "x64-windows-static" or item["Status"] != "install ok installed":
            continue
        name, version, feature = item["Package"], item["Version"], item["Feature"]
        if name and feature:
            versions.append(f"{name}[{feature}]")
            continue
        if not name or not version:
            raise ValueError("Incomplete vcpkg status")
        packages.add(name)
        versions.append(" ".join((name, version, item.get("Port-Version", "0"))))
    if not packages.issuperset(LIBRARIES):
        raise ValueError("Missing native library versions in vcpkg status")
    if "sdl3[vulkan]" not in versions:
        raise ValueError("Windows client requires sdl3[vulkan] for x64-windows-static")
    return versions


def native_fingerprint(stage: Path, system: str, revision: str) -> bytes:
    trees = git("rev-parse", *(f"{revision}:{name}" for name in NATIVE)).decode("ascii").splitlines()
    if system == "windows-amd64":
        versions = vcpkg_versions(stage.parent / "vcpkg_installed/vcpkg/status")
    elif system == "linux-amd64":
        # cmake/dependencies.cmake pins SDL3, so its version is part of the Git trees.
        packages = ("libluajit-5.1-dev", "libopus-dev")
        command = ["dpkg-query", "--show", "--showformat=${Package} ${Version}\\n", *packages]
        versions = subprocess.check_output(command, text=True).splitlines()
        if {line.split()[0] for line in versions} != set(packages):
            raise ValueError("Missing native library versions in dpkg")
    else:
        env = dict(os.environ, HOMEBREW_NO_AUTO_UPDATE="1", HOMEBREW_NO_ANALYTICS="1")
        command = ["brew", "list", "--versions", *LIBRARIES]
        versions = subprocess.check_output(command, env=env, text=True).splitlines()
        if {line.split()[0] for line in versions} != set(LIBRARIES):
            raise ValueError("Missing native library versions in Homebrew")
    inputs = "\n".join((system, *trees, *sorted(versions)))
    return hashlib.sha256(inputs.encode("utf-8")).hexdigest().encode("ascii") + b"\n"
