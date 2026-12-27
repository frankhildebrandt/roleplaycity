"""Run a private local game and stop only the processes started by this launcher."""

import argparse
from pathlib import Path
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]


def executable() -> Path:
    name = "roleplaycity.exe" if sys.platform == "win32" else "roleplaycity"
    for folder in (ROOT / "build", ROOT / "build/Release", ROOT / "build/Debug"):
        if (folder / name).is_file():
            return folder / name
    raise SystemExit("Build RoleplayCity first. See README.md.")


def run() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Run the hidden two-client test with synthetic audio")
    parser.add_argument("--lan", metavar="LOCAL_IP", help="Bind this LAN address and leave slot 2 for a second Mac or PC")
    parser.add_argument("--port", type=int, default=27180)
    args = parser.parse_args()
    address = ["--host", args.lan or "127.0.0.1", "--port", str(args.port)]
    binary = executable()
    running = []

    def start(*command: str) -> subprocess.Popen:
        process = subprocess.Popen([str(binary), *command, *address], cwd=ROOT)
        running.append(process)
        return process

    try:
        server = start("server")
        time.sleep(0.25)
        if server.poll() is not None:
            return server.returncode or 1
        mode = "pair" if args.check else "client"
        clients = [start(mode, "--name", "Frank", "--slot", "1" if args.check or not args.lan else "0")]
        if not args.lan:
            time.sleep(0.8)
            clients.append(start(mode, "--name", "Mira", "--slot", "2"))
        while any(client.returncode is None for client in clients):
            if server.poll() is not None:
                return server.returncode or 1
            if any(client.poll() for client in clients):
                return 1
            time.sleep(0.1)
        return int(any(client.returncode for client in clients))
    except KeyboardInterrupt:
        return 130
    finally:
        for process in reversed(running):
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()


if __name__ == "__main__":
    raise SystemExit(run())
