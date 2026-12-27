"""Package the verified-update launcher next to its native window on macOS and Windows."""

import argparse
import os
import re
import subprocess
import tempfile
from pathlib import Path

from launcher_macos import seal
from launcher_windows import prepare_module
from release_archive import Archive, regular
from release_sources import target

ROOT = Path(__file__).resolve().parents[2]
ARTWORK = ("assets/roleplaycity.png", "assets/launcher/lindenkai.jpg")
NOTICES = ("LICENSE", "NOTICE.md", "go.txt", "source.txt", "raylib.txt", "raylib-dependencies.txt", "glfw.txt")


def public_key() -> str:
    """Never select a verification key via an environment variable or an unpacked asset."""
    key = regular(ROOT / "deploy/update.pub").decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[a-f0-9]{64}\n", key) or key == "0" * 64 + "\n":
        raise ValueError("Invalid Ed25519 public key in deploy/update.pub")
    return key[:-1]


def build_controller(executable: Path, work: Path, windows: bool) -> None:
    flags = ["-s", "-w", "-X", "main.publicKey=" + public_key()]
    source = ROOT
    if windows:
        source = work / "module"
        prepare_module(ROOT, source)
        flags.append("-H=windowsgui")
    env = dict(
        os.environ, GOENV="off", GOFLAGS="", GOWORK="off", GOPROXY="off", GOTOOLCHAIN="local",
        CGO_ENABLED="0", GOOS="windows" if windows else "darwin", GOARCH="amd64" if windows else "arm64",
    )
    subprocess.run(
        ["go", "build", "-mod=readonly", "-trimpath", "-buildvcs=false", "-ldflags", " ".join(flags),
         "-o", executable, "./cmd/launcher"],
        cwd=source, env=env, check=True,
    )


def resources(stage: Path, destination: Path) -> None:
    notices = stage / "ui/licenses"
    if notices.parent.is_symlink() or notices.is_symlink():
        raise ValueError("Invalid launcher staging directory")
    for name in NOTICES:
        path = notices / name
        if not path.is_file() or path.stat().st_size == 0:
            raise FileNotFoundError(f"Missing launcher notice {name}. Run release.py notices first.")
    for path in notices.rglob("*"):
        if path.is_dir() and not path.is_symlink():
            continue
        output = destination / "licenses" / path.relative_to(notices)
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(regular(path))
    for path in ARTWORK:
        (destination / path).parent.mkdir(parents=True, exist_ok=True)
        (destination / path).write_bytes(regular(ROOT / path))


def assemble(stage: Path, work: Path, windows: bool) -> Path:
    suffix = ".exe" if windows else ""
    package = work / ("RoleplayCity" if windows else "RoleplayCity.app")
    binaries = package if windows else package / "Contents/MacOS"
    files = package if windows else package / "Contents/Resources"
    binaries.mkdir(parents=True)
    resources(stage, files)
    helper = binaries / ("roleplaycity-ui" + suffix)
    helper.write_bytes(regular(stage / "ui" / helper.name))
    helper.chmod(0o755)
    executable = binaries / ("RoleplayCity" + suffix)
    build_controller(executable, work, windows)
    if not windows:
        seal(ROOT, package)
    return package


def archive(package: Path, destination: Path) -> None:
    """Keep the two executable modes and publish only a completed archive."""
    temporary = package.parent / "release.zip"
    with Archive(temporary) as output:
        for path in sorted(package.rglob("*")):
            if path.is_file():
                executable = path.parent.name == "MacOS" or path.suffix == ".exe"
                output.add(path.relative_to(package.parent).as_posix(), regular(path), executable)
    os.replace(temporary, destination)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    host = target()
    if host not in ("darwin-arm64", "windows-amd64"):
        parser.error("Build the launcher on macOS or Windows")
    result = args.output.resolve()
    result.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=result.parent) as work:
        package = assemble(args.stage.resolve(), Path(work), host == "windows-amd64")
        archive(package, result)


if __name__ == "__main__":
    main()
