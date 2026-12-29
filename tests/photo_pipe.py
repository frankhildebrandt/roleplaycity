"""Check the dedicated game handoff with an isolated AF_UNIX server."""
import os
import pathlib
import socket
import subprocess
import sys
import tempfile


def main():
    with tempfile.TemporaryDirectory(dir="/tmp") as root, socket.socket(socket.AF_UNIX) as listener:
        path = str(pathlib.Path(root) / "probe.sock")
        listener.bind(path)
        listener.listen(1)
        listener.settimeout(8)
        cmd = [sys.argv[1], "test", "photos", "socket"]
        env = dict(os.environ, RPC_PICTURE_SOCKET=path)
        with subprocess.Popen(cmd, env=env) as server:
            with listener.accept()[0] as connection, connection.makefile("rb") as stream:
                connection.settimeout(3)
                assert int.from_bytes(stream.read(4), "big") == 1536 * 1024
                assert stream.read(1536 * 1024) == b"AB\0C" * (384 * 1024)
                connection.sendall(b"se")
                connection.sendall(b"nt")
            assert server.wait(timeout=5) == 0


if __name__ == "__main__":
    main()
