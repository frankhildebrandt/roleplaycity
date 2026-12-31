"""Add notices, then assemble the standalone server and CI handover ZIPs."""

import argparse
import tempfile
from pathlib import Path

from release_archive import Archive, native_files, regular
from release_sources import PROJECT_FILES, git, native_fingerprint, source_note, target, world
from thirdparty import go_notices


def notices(stage: Path, system: str, revision: str) -> None:
    project = {name: git("show", f"{revision}:{name}") for name in PROJECT_FILES}
    project["source.txt"] = source_note(revision)
    for role in ("ui", "server", "client"):
        directory = stage / role / "licenses"
        if not directory.parent.exists():
            continue
        if directory.parent.is_symlink() or directory.is_symlink():
            raise ValueError(f"Invalid stage path {directory}")
        directory.mkdir(exist_ok=True)
        files = project.copy()
        if role == "ui" or (role == "server" and system == "linux-amd64"):
            files["go.txt"] = go_notices()
        for name, data in files.items():
            dest = directory / name
            if dest.is_symlink():
                raise ValueError(f"Invalid notice path {dest}")
            dest.write_bytes(data)


def instructions(system: str) -> bytes:
    server = r".\roleplaycity-server.exe" if system == "windows-amd64" else "./roleplaycity-server"
    runtime = ""
    if system == "linux-amd64":
        runtime = "Benötigt wird eine Linux-Distribution mit glibc 2.39 oder neuer, etwa Ubuntu 24.04.\n\n"
    return (
        "RoleplayCity · Eigener Server\n\n"
        f"{runtime}Entpacke das vollständige Archiv. Öffne ein Terminal im entpackten Ordner und starte\n\n"
        f"    {server} --host 127.0.0.1 --port 27180\n\n"
        "Das Spiel läuft, bis du den Server mit Strg+C beendest. Für eine lokale Verbindung "
        "starte einen passenden Client mit den Argumenten\n\n"
        "    client --host 127.0.0.1 --port 27180 --name Freya\n\n"
        "Der lokale Server nutzt UDP ohne Anmeldung oder Verschlüsselung. "
        "Gib den UDP-Port nicht im Internet frei. Der öffentliche Spielzugang braucht "
        "das separate HTTPS-Gateway mit Discord-Prüfung.\n\n"
        "Den genauen Quellstand findest du in licenses/source.txt.\n"
    ).encode("utf-8")


def pack(stage: Path, dist: Path, system: str, revision: str) -> None:
    dist.mkdir(parents=True, exist_ok=True)
    linux = system == "linux-amd64"
    standalone, handover = f"server-{system}.zip", f"{system}.zip"
    with tempfile.TemporaryDirectory(dir=dist) as temp:
        output = Path(temp)
        with Archive(output / standalone) as server, Archive(output / handover) as ci:
            for name, data, executable in native_files(stage / "server", system, revision):
                server.add(name, data, executable)
                if linux:
                    ci.add("server/" + name, data, executable)
            server.add("START.txt", instructions(system))
            if linux:
                ci.add("roleplaycity-gate", regular(stage / "roleplaycity-gate"), True)
            prefix = f"client/{system}/"
            for name, data, executable in native_files(stage / "client", system, revision):
                ci.add(prefix + name, data, executable)
            ci.add(prefix + "native.sha256", native_fingerprint(stage, system, revision))
            ci.add(f"downloads/{system}.zip", regular(dist / "launcher.zip"))
            for name, data in world(revision):
                server.add(name, data)
                if linux:
                    ci.add("world/" + name, data)
            # "roleplaycity index" made it on this platform from the same revision. Without one, clients compare the
            # squares themselves.
            for path in sorted(stage.glob("*.index")):
                ci.add("world/games/linden/baked/" + path.name, regular(path))
        for name in (standalone, handover):
            (output / name).replace(dist / name)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    for command in ("notices", "pack"):
        sub = commands.add_parser(command)
        sub.add_argument("stage", type=Path)
        if command == "pack":
            sub.add_argument("dist", type=Path)
    args = parser.parse_args()
    revision = git("rev-parse", "--verify", "HEAD").decode("ascii").strip()
    if args.command == "notices":
        notices(args.stage, target(), revision)
    else:
        pack(args.stage, args.dist, target(), revision)


if __name__ == "__main__":
    main()
