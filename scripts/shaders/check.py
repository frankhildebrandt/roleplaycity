"""Check the tracked shader bundle on build hosts without shaderc or SPIRV-Cross."""

import hashlib
import re
from pathlib import Path


STAMP = "inputs.txt"
INCLUDE = re.compile(r'^\s*#\s*include\s+"([^"]+)"', re.MULTILINE)


def stamp(source, assets):
    """Cover transitive includes, translator changes and the exact code read by SDL."""
    roots = [path for path in source.iterdir() if path.suffix in {".vs", ".fs"}]
    files = {}
    while roots:
        path = roots.pop()
        name = path.relative_to(source).as_posix()
        # glslc already rejects missing active includes. An inactive OpenGL branch may refer to a file
        # absent from a GPU-only source tree. Removing a previously hashed file still changes the stamp.
        if name in files or not path.is_file():
            continue
        data = path.read_text(encoding="utf-8")
        files[name] = data.encode()
        roots.extend(path.parent / include for include in INCLUDE.findall(data))
    for module in ("compile.py", "glsl.py", "reflection.py"):
        files["compiler/" + module] = Path(__file__).with_name(module).read_text(encoding="utf-8").encode()
    files.update({"gpu/" + name: code for name, code in assets.items() if name != STAMP})
    return "".join(f"{hashlib.sha256(files[name]).hexdigest()}  {name}\n"
                   for name in sorted(files)).encode()


def check(source):
    output = source / "gpu"
    assets = {path.name: path.read_bytes() for path in output.iterdir() if path.is_file()
              and path.suffix in {".spv", ".metal", ".txt"}}
    if not assets.get("bindings.txt") or assets.get(STAMP) != stamp(source, assets):
        raise SystemExit("Shader sources or assets changed. Run python3 scripts/shaders/compile.py")


if __name__ == "__main__":
    check(Path(__file__).resolve().parents[2] / "shaders")
