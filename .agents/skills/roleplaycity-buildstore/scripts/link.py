"""Keep the build folders of a checkout on the NVMII drive and leave a link in their place."""

import argparse
import re
import subprocess
import sys
from pathlib import Path

VOLUME = Path("/Volumes/NVMII")
STORE = VOLUME / "roleplaycity/builds"


def checkout() -> Path:
    root = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()
    if not (Path(root) / "games/linden/init.lua").is_file():
        sys.exit(f"{root} ist keine Arbeitskopie von RoleplayCity.")
    return Path(root)


def users(folder: Path) -> str:
    """Programs that run from the folder or keep a file in it open. Lsof fails if there are none."""
    return subprocess.run(["/usr/sbin/lsof", "+D", str(folder)], text=True, capture_output=True).stdout


def sync(source: Path, target: Path, *options: str) -> str:
    command = ["rsync", "-aH", "--delete", *options, f"{source}/", f"{target}/"]
    return subprocess.run(command, check=True, text=True, capture_output=True).stdout


def move(folder: Path, target: Path) -> None:
    """Copy first, compare, and remove the original only after the link is in place."""
    if target.exists():
        sys.exit(f"{target} gibt es schon. Bitte zuerst klären, welcher Stand gilt.")
    if users(folder):
        sys.exit(f"{folder} ist in Benutzung. Nach dem Bau oder Testlauf noch einmal starten.")
    target.mkdir(parents=True)
    sync(folder, target)
    if changes := sync(folder, target, "--dry-run", "--itemize-changes").strip():
        sys.exit(f"{folder} hat sich beim Kopieren geändert und bleibt, wo es ist:\n{changes[:600]}")
    old = folder.with_name(folder.name + ".umzug")
    folder.rename(old)
    folder.symlink_to(target)
    subprocess.run(["rm", "-rf", str(old)], check=True)


def link(root: Path, name: str) -> None:
    folder, target = root / name, STORE / root.name / name
    if folder.is_symlink():
        target = folder.readlink()
        target.mkdir(parents=True, exist_ok=True)
        print(f"{name} liegt schon auf {target}")
        return
    if folder.exists():
        move(folder, target)
    else:
        target.mkdir(parents=True, exist_ok=True)
        folder.symlink_to(target)
    print(f"{name} liegt jetzt auf {target}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("names", nargs="*", default=["build"], help="build folders in the root of the checkout")
    names = parser.parse_args().names
    if bad := [name for name in names if not re.fullmatch(r"build[a-z0-9-]*", name)]:
        parser.error(f"Kein Bauordner: {', '.join(bad)}")
    if not VOLUME.is_mount():
        sys.exit("Die Platte NVMII ist nicht angeschlossen. Ohne Link baut CMake wie bisher lokal.")
    root = checkout()
    for name in names:
        link(root, name)


if __name__ == "__main__":
    main()
