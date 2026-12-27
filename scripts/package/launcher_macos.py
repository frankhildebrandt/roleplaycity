"""Build a relocatable Apple Silicon application bundle and verify its local signatures."""

import plistlib
import re
import shutil
import subprocess
from pathlib import Path

from macos import dependencies


def metadata(root: Path, helper: Path) -> dict:
    info = plistlib.loads((root / "native/Info.plist").read_bytes())
    cmake = (root / "CMakeLists.txt").read_text(encoding="utf-8")
    version = re.search(r"project\(RoleplayCity\s+VERSION\s+([\d.]+)\b", cmake)
    if not version:
        raise ValueError("Missing RoleplayCity version in CMakeLists.txt")
    info.update(
        CFBundleExecutable="RoleplayCity", CFBundleIdentifier="io.hildebrandt.roleplaycity",
        CFBundlePackageType="APPL", CFBundleIconFile="RoleplayCity.icns",
        CFBundleShortVersionString=version.group(1), CFBundleVersion=version.group(1),
    )
    commands = subprocess.check_output(["otool", "-l", helper], text=True)
    minimum = re.search(r"\bminos\s+([\d.]+)", commands)
    if minimum:
        info["LSMinimumSystemVersion"] = minimum.group(1)
    return info


def seal(root: Path, package: Path) -> None:
    contents = package / "Contents"
    shutil.copyfile(root / "native/app-icons/RoleplayCity.icns", contents / "Resources/RoleplayCity.icns")
    helper = contents / "MacOS/roleplaycity-ui"
    if dependencies(helper) or dependencies(contents / "MacOS/RoleplayCity"):
        raise ValueError("Launcher must link only to macOS system libraries")
    (contents / "Info.plist").write_bytes(plistlib.dumps(metadata(root, helper)))
    (contents / "MacOS/RoleplayCity").chmod(0o755)
    subprocess.run(["codesign", "--verify", "--strict", helper], check=True)
    subprocess.run(["codesign", "--force", "--sign", "-", "--timestamp=none", package], check=True)
    subprocess.run(["codesign", "--verify", "--deep", "--strict", package], check=True)
