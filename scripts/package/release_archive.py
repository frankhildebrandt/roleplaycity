"""Write reproducible ZIPs in the portable path subset shared with the updater."""

import re
from pathlib import Path
from stat import S_IFREG
from zipfile import ZIP_DEFLATED, ZIP_STORED, ZipFile, ZipInfo

from release_sources import source_note

RESERVED = re.compile(r"(?:CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])", re.I)
LIBRARY = re.compile(r"lib(?:SDL3|luajit|opus)[-0-9.]*\.dylib")
NOTICES = {
    "LICENSE", "NOTICE.md", "source.txt", "go.txt", "enet.txt", "sol2.txt", "reactphysics3d.txt", "luajit.txt",
    "opus.txt", "sdl3.txt", "zstd.txt", "raylib.txt", "glfw.txt", "raylib-dependencies.txt",
}


def regular(path: Path) -> bytes:
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"Expected a regular release file at {path}")
    return path.read_bytes()


class Archive(ZipFile):
    def __init__(self, path: Path):
        super().__init__(path, "w")
        self.paths = {}

    def check_path(self, name: str) -> None:
        if len(name) > 200 or not re.fullmatch(r"[A-Za-z0-9._/-]+", name):
            raise ValueError(f"Invalid release path {name}")
        prefix = ""
        for part in name.split("/"):
            if not part or part.startswith(".") or part.endswith(".") or RESERVED.fullmatch(part.split(".")[0]):
                raise ValueError(f"Invalid release component in {name}")
            key = (prefix + part).lower()
            prefix += part
            if prefix != name:
                prefix += "/"
            if key in self.paths and (self.paths[key] != prefix or prefix == name):
                raise ValueError(f"Ambiguous release path {name}")
            self.paths[key] = prefix

    def add(self, name: str, data: bytes, executable: bool = False) -> None:
        self.check_path(name)
        entry = ZipInfo(name)
        entry.create_system = 3
        entry.external_attr = (S_IFREG | (0o755 if executable else 0o644)) << 16
        compression = ZIP_STORED if name.endswith(".zip") else ZIP_DEFLATED
        self.writestr(entry, data, compress_type=compression)


def native_files(directory: Path, system: str, revision: str):
    """Allow only the named binary, relocated libraries and the generated notices."""
    executable = "roleplaycity-server" if directory.name == "server" else "roleplaycity"
    if system == "windows-amd64":
        executable += ".exe"
    notices = directory / "licenses"
    if directory.is_symlink() or notices.is_symlink():
        raise ValueError("Invalid stage directory")
    if regular(notices / "source.txt") != source_note(revision):
        raise ValueError("Regenerate notices and the launcher for this Git revision")
    yield executable, regular(directory / executable), True
    for path in sorted(directory.iterdir()):
        if path.name in (executable, "licenses"):
            continue
        if system != "darwin-arm64" or not LIBRARY.fullmatch(path.name):
            raise ValueError(f"Unexpected native file {path}")
        yield path.name, regular(path), True
    for path in sorted(notices.iterdir()):
        if path.name not in NOTICES:
            raise ValueError(f"Unexpected notice {path}")
        yield "licenses/" + path.name, regular(path), False
