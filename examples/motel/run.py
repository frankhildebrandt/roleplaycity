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
    parser.add_argument("--render", action="store_true", help="Render the scene to build/motel/screens")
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
        mode = "render" if args.render else "walk"
        subprocess.run([executable, mode, str(screens)], cwd=stage, check=True)


if __name__ == "__main__":
    main()
