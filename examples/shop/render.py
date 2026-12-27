"""Run the shop camera script with the native engine in a disposable resource root."""

import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Run the native two-session test")
    parser.add_argument("binary", nargs="?", type=Path, default=ROOT / "build/roleplaycity")
    parser.add_argument("shots", nargs="*")
    args = parser.parse_args()
    output = ROOT / "build/shop/screens"
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        stage = Path(temp)
        for directory in ("assets", "shaders"):
            (stage / directory).symlink_to(ROOT / directory, target_is_directory=True)
        (stage / "engine").mkdir()
        main_file = ROOT / "tests/shop_game.lua" if args.check else HERE / "render.lua"
        shutil.copyfile(main_file, stage / "engine/main.lua")
        binary = shutil.copy2(args.binary, stage)
        subprocess.run([binary, *args.shots], cwd=stage, check=True)


if __name__ == "__main__":
    main()
