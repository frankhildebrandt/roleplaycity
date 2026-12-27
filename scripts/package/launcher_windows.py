"""Compile a Windows icon in a temporary module without leaving generated objects in the checkout."""

import os
import shutil
import subprocess
from pathlib import Path


def llvm_tool(name: str) -> str:
    tool = shutil.which(name)
    if tool:
        return tool
    candidate = Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "LLVM/bin" / (name + ".exe")
    return str(candidate) if candidate.is_file() else ""


def prepare_module(root: Path, module: Path) -> None:
    """Use a real .syso file because the Go linker does not resolve source overlays for resource objects."""
    module.mkdir()
    for name in ("go.mod", "go.sum"):
        shutil.copyfile(root / name, module / name)
    for name in ("cmd/launcher", "internal"):
        shutil.copytree(root / name, module / name, ignore=shutil.ignore_patterns("*_test.go", "*.syso"))

    shutil.copyfile(root / "native/app-icons/RoleplayCity.ico", module / "app.ico")
    (module / "app.rc").write_text('1 ICON "app.ico"\n', encoding="ascii")
    target = "cmd/launcher/icon_windows_amd64.syso"
    rc, cvtres = llvm_tool("llvm-rc"), llvm_tool("llvm-cvtres")
    if rc and cvtres:
        subprocess.run([rc, "/no-preprocess", "/FO", "app.res", "app.rc"], cwd=module, check=True)
        subprocess.run([cvtres, "/MACHINE:X64", "/TIMESTAMP:0", "/OUT:" + target, "app.res"], cwd=module, check=True)
        return
    windres = shutil.which("windres") or shutil.which("x86_64-w64-mingw32-windres")
    if not windres:
        raise RuntimeError("Install LLVM (llvm-rc and llvm-cvtres) or MinGW windres to build the Windows icon.")
    subprocess.run(
        [windres, "--target=pe-x86-64", "-i", "app.rc", "-O", "coff", "-o", target],
        cwd=module, check=True,
    )
