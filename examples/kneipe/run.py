"""Launch Kuttermond in the stock RoleplayCity client without editing its entry point."""

import argparse
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = ROOT / "build/kneipe"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    default = "Release/roleplaycity.exe" if sys.platform == "win32" else "roleplaycity"
    parser.add_argument("--engine", type=Path, default=ROOT / "build" / default)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--render", action="store_true", help="Write game views to build/kneipe/screens")
    modes.add_argument("--test", action="store_true", help="Test collisions and seats without a window")
    args = parser.parse_args()
    if not args.engine.is_file():
        parser.error(f"Build RoleplayCity first or set --engine. Missing {args.engine}")
    (WORK / "screens").mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=WORK) as tmp:
        stage = Path(tmp)
        binary = stage / args.engine.name
        shutil.copy2(args.engine, binary)
        for lib in args.engine.parent.glob("*.dll"):
            shutil.copy2(lib, stage)
        (stage / "engine").mkdir()
        shutil.copyfile(HERE / "demo.lua", stage / "engine/main.lua")
        for folder in ("assets", "shaders"):
            try:
                (stage / folder).symlink_to(ROOT / folder, target_is_directory=True)
            except OSError:
                shutil.copytree(ROOT / folder, stage / folder)
        mode = "render" if args.render else "test" if args.test else "play"
        subprocess.run([binary, mode], cwd=stage, check=True)


if __name__ == "__main__":
    main()
