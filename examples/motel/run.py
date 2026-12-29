"""Run an isolated, local RoleplayCity demo without changing engine/main.lua or the island."""

import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BUILD = ROOT / "build/motel"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--exe", type=Path, default=ROOT / "build/roleplaycity")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--render", dest="mode", action="store_const", const="render",
                       help="Render the scene to build/motel/screens")
    modes.add_argument("--network", dest="mode", action="store_const", const="network",
                       help="Send two local clients to rooms 04 and 14 without opening a window")
    args = parser.parse_args()
    if not args.exe.is_file():
        parser.error("Build roleplaycity first or pass --exe PATH")
    screens = BUILD / "screens"
    screens.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=BUILD) as folder:
        stage = Path(folder)
        (stage / "engine").mkdir()
        shutil.copyfile(HERE / "demo.lua", stage / "engine/main.lua")
        for name in ("assets", "shaders"):
            (stage / name).symlink_to(ROOT / name, target_is_directory=True)
        executable = stage / args.exe.name
        shutil.copy2(args.exe, executable)
        subprocess.run([executable, args.mode or "walk", str(screens)], cwd=stage, check=True)


if __name__ == "__main__":
    main()
