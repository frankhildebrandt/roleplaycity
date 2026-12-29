"""Start one local macOS lab and verify the private MCP mailbox."""

import argparse
import fcntl
import re
import subprocess
import sys
import time
from pathlib import Path


def running():
    processes = subprocess.check_output(["ps", "-axww", "-o", "pid=,command="], text=True)
    for line in processes.splitlines():
        match = re.fullmatch(r"\s*(\d+)\s+(?:.*/)?roleplaycity labor ([a-z][a-z0-9_]*)", line)
        if match:
            pid, scene = match.groups()
            files = subprocess.check_output(
                ["/usr/sbin/lsof", "-a", "-p", pid, "-d", "cwd", "-Fn"], text=True
            )
            root = next(Path(row[1:]) for row in files.splitlines() if row.startswith("n/"))
            return root, scene


def project():
    for parent in (Path.cwd(), *Path.cwd().parents):
        if (parent / "games/linden/init.lua").is_file():
            for root in (parent, parent / "build/ironhook-integration", parent / "build/lua-labor"):
                if (root / "Lua-Labor.command").is_file():
                    return root
            break
    sys.exit("Bitte mit --project den RoleplayCity-Checkout mit Lua-Labor.command angeben.")


def start(root, scene):
    if not (root / "packages" / scene / "labor.lua").is_file():
        sys.exit(f"Laborpaket {scene} fehlt in {root}.")
    if not (root / "build/CMakeCache.txt").exists():
        subprocess.run(["cmake", "-B", "build", "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release"],
                       cwd=root, check=True)
    subprocess.run(["cmake", "--build", "build", "--target", "roleplaycity", "-j", "4"],
                   cwd=root, check=True)
    subprocess.run(["go", "build", "-trimpath", "-o", "../../build/lindenmcp", "."],
                   cwd=root / "tools/lindenmcp", check=True)
    log = root / "build/labor/start.log"
    log.parent.mkdir(exist_ok=True)
    print(f"Startprotokoll {log}")
    with log.open("ab") as output:
        return subprocess.Popen([root / "Lua-Labor.command", scene], cwd=root,
                                stdin=subprocess.DEVNULL, stdout=output, stderr=output,
                                start_new_session=True)


def verify(root, scene, child):
    for _ in range(5 if child else 1):
        if child and child.poll() is not None:
            sys.exit("Labor beendet. Bitte das Startprotokoll prüfen.")
        reply = subprocess.run([sys.executable, "tools/lindenmcp/call.py", "linden_status"],
                               cwd=root, text=True, capture_output=True, timeout=16)
        if reply.returncode == 0 and "Lokales Lua-Labor" in reply.stdout:
            print(reply.stdout.strip())
            if f"\n{scene} ·" not in reply.stdout:
                sys.exit(f"Die aktive Probe weicht von {scene} ab. Fenster bleibt offen.")
            return
        if "Keine Antwort" not in reply.stderr:
            sys.exit(reply.stderr or "Unerwartete Antwort auf linden_status.")
        time.sleep(0.25)
    sys.exit("Keine MCP-Antwort. Im Labor Verbindung mit M prüfen.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scene", nargs="?", default="ironhook")
    parser.add_argument("--project", type=Path)
    args = parser.parse_args()
    if not re.fullmatch("[a-z][a-z0-9_]{0,95}", args.scene):
        parser.error("Ungültige Paketkennung")
    active = running()
    root = args.project.resolve() if args.project else active[0] if active else project()
    if not (root / "Lua-Labor.command").is_file():
        sys.exit(f"Kein Lua-Labor in {root}")
    print(f"Projekt {root}")
    (root / "build").mkdir(exist_ok=True)
    with (root / "build/lab-start.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        active = running()
        if active and active[0] != root:
            sys.exit(f"Labor bereits offen in {active[0]} ({active[1]}).")
        child = None if active else start(root, args.scene)
        print(f"Labor gestartet (PID {child.pid})" if child else "Laufendes Labor übernommen")
        verify(root, args.scene, child)


if __name__ == "__main__":
    main()
