"""Stage Release binaries and their native notices, keeping game content separate."""

import argparse
import shutil
import sys
from pathlib import Path

from notices import copy_notices


def stage(build: Path, output: Path, role: str, name: str) -> None:
    source = build / name
    if sys.platform == "win32":
        source = build / "Release" / (name + ".exe")
        if any(source.parent.glob("*.dll")):
            raise RuntimeError("Package a clean Release build with -DVCPKG_TARGET_TRIPLET=x64-windows-static")
    destination = output / role
    destination.mkdir(parents=True, exist_ok=True)
    binary = destination / source.name
    shutil.copyfile(source, binary)
    binary.chmod(0o755)
    if sys.platform == "darwin":
        from macos import bundle_libraries

        bundle_libraries(binary)
    copy_notices(build, destination / "licenses", role)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("build", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    stage(args.build, args.output, "server", "roleplaycity-server")
    cache = (args.build / "CMakeCache.txt").read_text(encoding="utf-8")
    if sys.platform == "linux" and "RPC_PORTABLE:BOOL=ON" not in cache:
        parser.error("Configure Linux release packages with -DRPC_PORTABLE=ON")
    if "RPC_SERVER_ONLY:BOOL=ON" not in cache:
        stage(args.build, args.output, "client", "roleplaycity")
        stage(args.build, args.output, "ui", "roleplaycity-ui")


if __name__ == "__main__":
    main()
