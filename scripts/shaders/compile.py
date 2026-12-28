"""Build the signed world's Vulkan and Metal shader assets offline."""

import argparse
import json
import re
import subprocess
import sys
import tempfile
import time
import zlib
from pathlib import Path

from check import STAMP, stamp
from glsl import SAMPLER, translate, varying_locations
from reflection import Layout


INDEX = "bindings.txt"
STAGES = {".vs": "vert", ".fs": "frag"}


def run(command, data=None, cwd=None):
    timeout = 5 if "-E" in command else 30
    try:
        result = subprocess.run(command, input=data, cwd=cwd, capture_output=True, timeout=timeout)
    except subprocess.TimeoutExpired as error:
        hint = ", check for cyclic includes" if "-E" in command else ""
        raise ValueError(f"{' '.join(command)} timed out{hint}") from error
    if result.returncode:
        detail = result.stderr.decode("utf-8", "replace").strip()
        raise ValueError(f"{command[0]} failed ({result.returncode}): {detail}")
    return result.stdout


def preprocess(directory):
    sources = {}
    for path in sorted(directory.iterdir()):
        if path.suffix not in STAGES or not path.is_file():
            continue
        if not re.fullmatch(r"[a-zA-Z0-9_][a-zA-Z0-9_.-]*", path.name):
            raise ValueError(f"non-portable shader name: {path.name}")
        stage = STAGES[path.suffix]
        command = ["glslc", "-E", "-std=450", "-DRPC_GPU=1", f"-fshader-stage={stage}", path.name]
        sources[path.name] = run(command, cwd=directory).decode().replace("\r\n", "\n")
    if not sources:
        raise ValueError(f"no .vs or .fs files in {directory}")
    if len(set(map(str.lower, sources))) != len(sources):
        raise ValueError("shader names must be distinct on case-insensitive filesystems")
    return sources


def compile_shader(name, source, varyings):
    """Keep unused SPIR-V descriptors with -O0 so the SDL slot order stays dense."""
    stage = STAGES[Path(name).suffix]
    glsl = translate(name, source, varyings)
    command = ["glslc", "--target-env=vulkan1.0", f"-fshader-stage={stage}", "-O0", "-Werror", "-o", "-", "-"]
    spirv = run(command, glsl.encode())
    layout = Layout(stage, json.loads(run(["spirv-cross", "-", "--reflect"], spirv)))
    raw = run(["spirv-cross", "-", *layout.metal_options()], spirv)
    metal = b"\n".join(line.rstrip() for line in raw.rstrip().splitlines()) + b"\n"
    layout.check_metal(metal.decode())
    counts = f"{name} {len(layout.textures)} 0 {len(layout.storage)} {len(layout.uniforms)}"
    seed = zlib.crc32(counts.encode())
    record = f"{counts} {zlib.crc32(spirv, seed)} {zlib.crc32(metal, seed)}"
    return spirv, metal, record, "\n".join(layout.report(name, SAMPLER.findall(source)))


def build(directory):
    sources = preprocess(directory)
    varyings = varying_locations(sources)
    assets = {}
    records = ["RPC_GPU 1"]
    reports = []
    for name, source in sources.items():
        try:
            spirv, metal, record, report = compile_shader(name, source, varyings)
        except ValueError as error:
            raise ValueError(f"{name}: {error}") from error
        assets[name + ".spv"] = spirv
        assets[name + ".metal"] = metal
        records.append(record)
        reports.append(report)
    assets[INDEX] = ("\n".join(records) + "\n").encode()
    assets[STAMP] = stamp(directory, assets)
    return assets, ("\n\n".join(reports) + "\n").encode()


def publish(output, assets, check):
    changed = [name for name, data in assets.items()
               if not (output / name).is_file() or (output / name).read_bytes() != data]
    if check:
        stale = sorted(p.name for p in output.glob("*") if p.name not in assets and
                       p.name.endswith((".vs.spv", ".fs.spv", ".vs.metal", ".fs.metal")))
        if changed or stale:
            raise ValueError(f"outdated shader assets in {output}: {', '.join(changed + stale)}")
        return
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output) as temp:
        for name in changed:
            (Path(temp) / name).write_bytes(assets[name])
        for name in changed:
            (Path(temp) / name).replace(output / name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=Path("shaders"), help="GLSL folder (default: shaders)")
    parser.add_argument("--output", type=Path, help="asset folder (default: SOURCE/gpu)")
    parser.add_argument("--report", type=Path, help="write bindings and offsets outside the asset folder")
    parser.add_argument("--check", action="store_true", help="compare assets without changing them")
    args = parser.parse_args()
    output = args.output or args.source / "gpu"
    start = time.perf_counter()
    try:
        if args.report and output.resolve() in args.report.resolve().parents:
            raise ValueError("the report must be outside the asset folder")
        assets, report = build(args.source)
        publish(output, assets, args.check)
        if args.report:
            args.report.parent.mkdir(parents=True, exist_ok=True)
            args.report.write_bytes(report)
    except (OSError, ValueError) as error:
        sys.exit(f"shader build: {error}")
    action = "Verified" if args.check else "Built"
    count = sum(name.endswith(".spv") for name in assets)
    print(f"{action} {count} shaders (SPIR-V + MSL, {sum(map(len, assets.values()))} bytes) "
          f"in {time.perf_counter() - start:.2f}s")


if __name__ == "__main__":
    main()
