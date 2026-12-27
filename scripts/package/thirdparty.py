"""Collect Go redistribution notices solely from the installed toolchain and module cache."""

import json
import os
import subprocess
from pathlib import Path


def go(*args: str) -> str:
    env = dict(os.environ, GOPROXY="off", GOWORK="off", GOTOOLCHAIN="local", GOFLAGS="")
    return subprocess.check_output(["go", *args], env=env, encoding="utf-8").rstrip("\r\n")


def grant(directory: Path, label: str) -> str:
    parts = [label]
    license_found = False
    for name in ("LICENSE", "LICENSE.txt", "LICENSE.md", "COPYING", "NOTICE", "NOTICE.txt", "PATENTS"):
        source = directory / name
        if source.is_file():
            parts.append(name + "\n\n" + source.read_text(encoding="utf-8").strip())
            license_found |= name.startswith(("LICENSE", "COPYING"))
    if not license_found:
        raise FileNotFoundError(f"License missing for {label}")
    return "\n\n".join(parts)


def go_notices() -> bytes:
    """Include every declared module, even when the binary uses only a subset."""
    root = Path(go("env", "GOROOT"))
    toolchain = root if (root / "LICENSE").is_file() else root.parent
    sections = [grant(toolchain, go("env", "GOVERSION"))]
    if toolchain != root and (root / "PATENTS").is_file():
        sections.append("PATENTS\n\n" + (root / "PATENTS").read_text(encoding="utf-8").strip())

    modules = json.loads(go("mod", "edit", "-json"))
    names = sorted(item["Path"] for item in modules["Require"] or [])
    if names:
        template = "{{.Path}}\t{{.Version}}\t{{.Dir}}"
        for row in go("list", "-mod=readonly", "-m", "-f", template, *names).splitlines():
            name, version, directory = row.split("\t")
            if not directory or not version:
                raise RuntimeError(f"Run go mod download before packaging {name}")
            sections.append(grant(Path(directory), f"{name} {version}"))
    return ("\n\n" + ("-" * 72) + "\n\n").join(sections).encode("utf-8") + b"\n"
