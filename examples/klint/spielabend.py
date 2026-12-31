"""Run the standard two-window game with a disposable pair of local profiles."""

import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[2]
GAME = ROOT / "build/roleplaycity"


def main():
    if len(sys.argv) != 1:
        sys.exit("Die lokale Spielprobe startet nur ohne Argumente.")
    if sys.platform != "darwin":
        sys.exit("Die isolierte Spielprobe ist derzeit für macOS eingerichtet.")
    if not GAME.is_file() or not os.access(GAME, os.X_OK):
        sys.exit("Der lokale Build build/roleplaycity fehlt oder ist nicht ausführbar. Bitte zuerst das Spiel bauen.")
    lua = shutil.which("luajit")
    if not lua:
        sys.exit("Für die Spielprobe muss luajit im Suchpfad liegen.")

    with TemporaryDirectory(prefix="klint-") as directory:
        home = Path(directory).resolve()
        profiles = home / "profiles"
        profiles.mkdir()
        # SDL uses Foundation for the client's Application Support directory.
        env = {
            "HOME": str(home), "CFFIXED_USER_HOME": str(home), "TMPDIR": str(home),
            "RPC_PROFILES": str(profiles), "RPC_PHOTO_DIRECTORY": str(home / "photos"),
            "RPC_CROP_CACHE": str(home / "crop-cache"),
        }
        prepare = [Path(lua).resolve(), "-e", 'require("examples.klint.spielabend").prepare()']
        if subprocess.run(prepare, cwd=ROOT, env=env).returncode:
            sys.exit("Die Testfiguren konnten nicht angelegt werden. Das Spiel bleibt geschlossen.")
        return subprocess.run([GAME], cwd=ROOT, env=env).returncode


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("Spielprobe abgebrochen.", file=sys.stderr)
        sys.exit(130)
