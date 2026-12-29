"""Photograph the real island with a hidden local client. No server or save file."""

import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
OUT = ROOT / "build/stories"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--exe", type=Path, default=ROOT / "build/roleplaycity")
    parser.add_argument("sites", nargs="*", help="Arrival IDs, default: all five")
    args = parser.parse_args()
    screens = OUT / "screens"
    screens.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=OUT) as folder:
        stage = Path(folder)
        (stage / "engine").mkdir()
        shutil.copyfile(HERE / "views.lua", stage / "engine/main.lua")
        for name in ("assets", "shaders"):
            (stage / name).symlink_to(ROOT / name, target_is_directory=True)
        client = stage / args.exe.name
        shutil.copy2(args.exe, client)
        subprocess.run([client, screens, *args.sites], cwd=stage, check=True)


if __name__ == "__main__":
    main()
