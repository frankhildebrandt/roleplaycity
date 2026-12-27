"""Run an isolated hidden native client without adding a mode to engine/main.lua."""

import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("binary", nargs="?", type=Path, default=ROOT / "build/roleplaycity")
    parser.add_argument("--out", type=Path, default=ROOT / "build/polizei/screens")
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=ROOT / "build") as directory:
        stage = Path(directory)
        exe = shutil.copy2(args.binary, stage)
        for folder in ("games", "shaders", "assets", "tests"):
            (stage / folder).symlink_to(ROOT / folder, target_is_directory=True)
        (stage / "engine").mkdir()
        for source in (ROOT / "engine").iterdir():
            if source.name != "main.lua":
                (stage / "engine" / source.name).symlink_to(source, target_is_directory=source.is_dir())
        shutil.copyfile(ROOT / "tests/polizei_graphics.lua", stage / "engine/main.lua")
        subprocess.run([exe, args.out.resolve()], cwd=stage, timeout=120, check=True)


if __name__ == "__main__":
    main()
