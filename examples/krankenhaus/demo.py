"""Run a private, offline clinic scene with the regular RoleplayCity renderer."""

import argparse
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ENGINE = ROOT / ("build/Release/roleplaycity.exe" if sys.platform == "win32" else "build/roleplaycity")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--engine", type=Path, default=ENGINE)
    parser.add_argument("--screens", type=Path, help="Record native PNGs in a hidden window, then quit")
    args = parser.parse_args()
    engine = args.engine.resolve(strict=True)
    if args.screens:
        args.screens.mkdir(parents=True, exist_ok=True)
    work = ROOT / "build/krankenhaus"
    work.mkdir(parents=True, exist_ok=True)
    # The executable discovers engine/main.lua relative to itself. Isolate that entry point.
    with TemporaryDirectory(prefix="demo-", dir=work) as directory:
        stage = Path(directory)
        (stage / "engine").mkdir()
        shutil.copy2(HERE / "demo.lua", stage / "engine/main.lua")
        for folder in ("assets", "shaders"):
            try:
                (stage / folder).symlink_to(ROOT / folder, target_is_directory=True)
            except OSError:
                shutil.copytree(ROOT / folder, stage / folder)
        for dll in engine.parent.glob("*.dll"):
            shutil.copy2(dll, stage)
        binary = shutil.copy2(engine, stage)
        subprocess.run([binary, ROOT, *([args.screens.resolve()] if args.screens else [])], cwd=stage, check=True)


if __name__ == "__main__":
    main()
