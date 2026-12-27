"""Run the native renderer or loopback test without replacing the game's engine/main.lua."""

import argparse
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = ROOT / "build/autohaus"
PROGRAM = "roleplaycity.exe" if os.name == "nt" else "roleplaycity"


def run(binary, entry, output):
    """Give the executable a disposable resource root. All models stay in the checkout."""
    WORK.mkdir(parents=True, exist_ok=True)
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=WORK) as tmp:
        base = Path(tmp)
        for folder in ("assets", "shaders"):
            (base / folder).symlink_to(ROOT / folder, target_is_directory=True)
        (base / "engine").mkdir()
        shutil.copyfile(entry, base / "engine/main.lua")
        exe = shutil.copy2(binary, base / PROGRAM)
        subprocess.run([exe, ROOT, output.resolve()], cwd=base, check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--binary", type=Path, default=ROOT / "build" / PROGRAM)
    parser.add_argument("--output", type=Path, default=WORK / "bilder")
    parser.add_argument("--test", action="store_true", help="Run the two-player smoke test instead.")
    args = parser.parse_args()
    entry = ROOT / "tests/autohaus_clients.lua" if args.test else HERE / "fotos.lua"
    run(args.binary, entry, args.output)
