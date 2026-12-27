"""Run a private local scene using an existing RoleplayCity executable."""

import argparse
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("executable", type=Path, help="path to roleplaycity")
    parser.add_argument("--render", action="store_true", help="capture the scene in a hidden window")
    args = parser.parse_args()
    output = ROOT / "build/restaurant/screens"
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as tmp:
        stage = Path(tmp)
        binary = stage / args.executable.name
        shutil.copy2(args.executable, binary)
        for directory in ("assets", "games", "shaders"):
            try:
                (stage / directory).symlink_to(ROOT / directory, target_is_directory=True)
            except OSError:
                shutil.copytree(ROOT / directory, stage / directory)
        if os.name == "nt":
            for dll in args.executable.parent.glob("*.dll"):
                shutil.copy2(dll, stage)
        shutil.copytree(ROOT / "engine", stage / "engine", ignore=shutil.ignore_patterns("main.lua"))
        shutil.copy2(HERE / "demo.lua", stage / "engine/main.lua")
        for script in ("quay.lua", "shots.lua"):
            shutil.copy2(HERE / script, stage)
        subprocess.run([binary, *([str(output)] if args.render else [])], cwd=stage, check=True)


if __name__ == "__main__":
    main()
