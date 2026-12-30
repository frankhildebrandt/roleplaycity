"""Package the verified-update launcher next to its native window."""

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
PLATFORMS = {"darwin-arm64": ("darwin", "arm64"), "windows-amd64": ("windows", "amd64"), "linux-amd64": ("linux", "amd64")}
PROGRAMS = ("RoleplayCity", "roleplaycity-ui")
NOTICES = ("LICENSE", "NOTICE.md", "go.txt", "source.txt")


def public_key() -> str:
    """Never select a verification key via an environment variable or an unpacked asset."""
    key = regular(ROOT / "deploy/update.pub").decode("ascii").replace("\r\n", "\n")
    if not re.fullmatch(r"[a-f0-9]{64}\n", key) or key == "0" * 64 + "\n":
        raise ValueError("Invalid Ed25519 public key in deploy/update.pub")
    return key[:-1]


def build_controller(executable: Path, work: Path, system: str) -> None:
    flags = ["-s", "-w", "-X", "main.publicKey=" + public_key()]
    source = ROOT
    goos, goarch = PLATFORMS[system]
    if goos == "windows":
        source = work / "module"
        prepare_module(ROOT, source)
        flags.append("-H=windowsgui")
    env = dict(
        os.environ, GOENV="off", GOFLAGS="", GOWORK="off", GOPROXY="off", GOTOOLCHAIN="local",
        CGO_ENABLED="0", GOOS=goos, GOARCH=goarch,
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


def assemble(stage: Path, work: Path, system: str) -> Path:
    suffix = ".exe" if system == "windows-amd64" else ""
    mac = system == "darwin-arm64"
    package = work / ("RoleplayCity.app" if mac else "RoleplayCity")
    binaries = package / "Contents/MacOS" if mac else package
    files = package / "Contents/Resources" if mac else package
    binaries.mkdir(parents=True)
    resources(stage, files)
    helper = binaries / ("roleplaycity-ui" + suffix)
    helper.write_bytes(regular(stage / "ui" / helper.name))
    helper.chmod(0o755)
    executable = binaries / ("RoleplayCity" + suffix)
    build_controller(executable, work, system)
    if mac:
        seal(ROOT, package)
    return package


def archive(package: Path, destination: Path) -> None:
    """Keep the two executable modes and publish only a completed archive."""
    temporary = package.parent / "release.zip"
    with Archive(temporary) as output:
        for path in sorted(package.rglob("*")):
            if path.is_file():
                executable = path.stem in PROGRAMS and path.suffix in ("", ".exe")
                output.add(path.relative_to(package.parent).as_posix(), regular(path), executable)
    os.replace(temporary, destination)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    result = args.output.resolve()
    result.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=result.parent) as work:
        package = assemble(args.stage.resolve(), Path(work), target())
        archive(package, result)


if __name__ == "__main__":
    main()
