"""Make native Mach-O files self-contained for users without Homebrew."""

import re
import shutil
import subprocess
from pathlib import Path


def dependencies(binary: Path) -> list:
    output = subprocess.check_output(["otool", "-L", binary], text=True)
    lines = output.splitlines()[2 if binary.suffix == ".dylib" else 1:]
    paths = [line.strip().split(" (compatibility version")[0] for line in lines]
    return [path for path in paths if not path.startswith(("/usr/lib/", "/System/Library/"))]


def bundle_libraries(executable: Path) -> None:
    pending = [executable]
    sources = {}
    while pending:
        binary = pending.pop()
        changes = []
        if binary.suffix == ".dylib":
            changes += ["-id", "@loader_path/" + binary.name]
        commands = subprocess.check_output(["otool", "-l", binary], text=True)
        for path in re.findall(r"cmd LC_RPATH\s+cmdsize \d+\s+path (.+) \(offset", commands):
            changes += ["-delete_rpath", path]
        for path in dependencies(binary):
            source = Path(path)
            if not source.is_absolute() or not source.is_file():
                raise RuntimeError(f"Unresolved library in {binary.name}: {path}")
            target = binary.parent / source.name
            if target not in sources:
                shutil.copyfile(source, target)
                target.chmod(0o755)
                sources[target] = source
                pending.append(target)
            elif not source.samefile(sources[target]):
                raise RuntimeError(f"Conflicting libraries: {source.name}")
            changes += ["-change", path, "@loader_path/" + target.name]
        if changes:
            subprocess.run(["install_name_tool", *changes, binary], check=True)
        subprocess.run(["codesign", "--force", "--sign", "-", "--timestamp=none", binary], check=True)
        subprocess.run(["codesign", "--verify", "--strict", binary], check=True)
        for path in dependencies(binary):
            name = Path(path).name
            if path != "@loader_path/" + name or not (binary.parent / name).is_file():
                raise RuntimeError(f"External dependency in {binary.name}: {path}")
