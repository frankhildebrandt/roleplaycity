"""Collect notices from exactly the dependencies supplied to the native build."""

import re
import shutil
import subprocess
import sys
from pathlib import Path


def system_notice(build: Path, name: str) -> Path:
    if sys.platform == "win32":
        return build / "vcpkg_installed" / "x64-windows-static" / "share" / name / "copyright"
    if sys.platform == "darwin":
        prefix = subprocess.check_output(["brew", "--prefix", name], text=True).strip()
        return Path(prefix) / {"luajit": "COPYRIGHT", "opus": "COPYING", "sdl3": "LICENSE.txt"}[name]
    if name == "sdl3":
        return build / "_deps/sdl3-src/LICENSE.txt"
    package = {"luajit": "libluajit-5.1-2", "opus": "libopus0"}[name]
    return Path("/usr/share/doc") / package / "copyright"


def embedded_notices(header: Path) -> list:
    """Keep the original permissive grants from the pinned raylib headers."""
    text = header.read_text(encoding="utf-8")
    notices = []
    for block in re.findall(r"/\*.*?\*/|^// par_shapes is distributed.+\Z", text, re.S | re.M):
        start = block.find("Copyright")
        if start < 0 or "Permission" not in block:
            continue
        grant = block[start:].split("ALTERNATIVE B -")[0].strip("* /\n-")
        notices.append(re.sub(r"^[ \t]*(?:\*+|//) ?", "", grant, flags=re.M))
    if not notices:
        raise ValueError(f"No license found in {header.name}")
    return notices


def raylib_notices(external: Path) -> str:
    headers = [
        "cgltf", "cgltf_write", "glad", "m3d", "par_shapes", "rltexgpu", "rprand", "sdefl", "sinfl",
        "tinyobj_loader_c", "vox_loader", "../raymath", "../rcamera", "../rlgl",
    ]
    if sys.platform == "win32":
        headers.extend(["dirent", "fix_win32_compatibility"])
    grouped = {}
    paths = [external / (name + ".h") for name in headers] + sorted(external.glob("stb_*.h"))
    for header in paths:
        for notice in embedded_notices(header):
            grouped.setdefault(notice, []).append(header.name)

    # QOI declares MIT via SPDX and omits the standard grant text.
    qoi = (external / "qoi.h").read_text(encoding="utf-8")
    credit = re.search(r"Copyright [^\n]+\nSPDX-License-Identifier: MIT", qoi)
    if not credit:
        raise ValueError("Check QOI licensing")
    grant = embedded_notices(external / "sdefl.h")[0].split("\n", 1)[1]
    grouped[credit.group() + "\n\n" + grant] = ["qoi.h"]
    return "\n\n".join(", ".join(names) + "\n\n" + notice for notice, names in grouped.items()) + "\n"


def copy_notices(build: Path, destination: Path, role: str) -> None:
    destination.mkdir(exist_ok=True)
    deps = build / "_deps"
    if role != "ui":
        shutil.copyfile(deps / "enet-src/LICENSE", destination / "enet.txt")
        shutil.copyfile(deps / "sol2-src/LICENSE.txt", destination / "sol2.txt")
        shutil.copyfile(deps / "reactphysics3d-src/LICENSE", destination / "reactphysics3d.txt")
        for name in ("luajit", "opus"):
            shutil.copyfile(system_notice(build, name), destination / (name + ".txt"))
    if role == "client":
        shutil.copyfile(system_notice(build, "sdl3"), destination / "sdl3.txt")
        shutil.copyfile(deps / "zstd-src/LICENSE", destination / "zstd.txt")
        raylib = deps / "raylib-src"
        external = raylib / "src/external"
        shutil.copyfile(raylib / "LICENSE", destination / "raylib.txt")
        shutil.copyfile(external / "glfw/LICENSE.md", destination / "glfw.txt")
        if sys.platform == "darwin":
            with (destination / "glfw.txt").open("a", encoding="utf-8") as file:
                file.write("\nRoleplayCity modifies GLFW to keep the primary display available during sleep.\n")
        (destination / "raylib-dependencies.txt").write_text(raylib_notices(external), encoding="utf-8")
