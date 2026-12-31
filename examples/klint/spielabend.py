"""Start the Klint fixture with an empty home and no inherited game settings."""

from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]


def main():
    if len(sys.argv) != 1:
        sys.exit("Die Offline-Probe startet nur ohne Argumente.")
    lua = shutil.which("luajit")
    if not lua:
        sys.exit("Für die Offline-Probe muss luajit im Suchpfad liegen.")
    with TemporaryDirectory(prefix="klint-") as directory:
        stage = Path(directory)
        for folder in ("assets", "engine", "examples", "games", "tests"):
            (stage / folder).symlink_to(ROOT / folder, target_is_directory=True)
        return subprocess.run(
            [Path(lua).resolve(), "examples/klint/spielabend.lua"], cwd=stage,
            env={"HOME": directory, "TMPDIR": directory},
        ).returncode


if __name__ == "__main__":
    sys.exit(main())
