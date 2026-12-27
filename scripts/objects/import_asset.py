"""Bake a static Blender GLB into one render asset and a data-only server manifest."""

import argparse
import math
import re
import struct
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

if __name__ == "__main__" and not __package__:
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    __package__ = "objects"

from .geometry import collider, triangles
from .glb import Source, require
from .materials import Materials
from .output import Batch, Output
from .transform import instances


def _row(values):
    require(all(math.isfinite(v) for v in values.values()), "Non-finite manifest entry")
    return "{" + ", ".join(f"{key} = {value:.10g}" for key, value in values.items()) + "}"


@dataclass
class Asset:
    model: bytes
    bounds: dict
    levels: list
    colliders: list
    textures: int
    approximated: int

    def manifest(self):
        lines = ["return {", f"    bounds = {_row(self.bounds)},"]
        for key, rows in (("levels", self.levels), ("colliders", self.colliders)):
            lines.append(f"    {key} = {{")
            lines.extend(f"        {_row(row)}," for row in rows)
            lines.append("    },")
        lines.extend([f"    textures = {self.textures},", "}", ""])
        return "\n".join(lines)


def convert(data):
    source, output = Source(data), Output()
    materials = Materials(source, output)
    levels, colliders = {}, []
    for name, mesh, transform in instances(source):
        try:
            primitives = mesh.get("primitives")
            require(isinstance(primitives, list) and primitives, "No mesh primitives")
            if name.startswith("COL_"):
                colliders.append(collider(source, primitives, transform))
                continue
            prefix = re.match(r"LOD(\d+)_", name)
            require(not prefix or prefix[1] in ("0", "1", "2"), "Use LOD0_, LOD1_ or LOD2_")
            level = int(prefix[1]) if prefix else 0
            groups = levels.setdefault(level, {})
            for primitive in primitives:
                require(isinstance(primitive, dict), "Invalid mesh primitive")
                index, textured = materials.resolve(primitive)
                if index not in groups:
                    groups[index] = Batch(output, index, textured)
                groups[index].extend(triangles(source, primitive, transform, textured))
        except ValueError as exc:
            raise ValueError(f"{name!r}: {exc}") from exc
    require(0 in levels, "Missing visible LOD0 geometry")
    require(2 not in levels or 1 in levels, "LOD2 requires LOD1. Rename objects to use consecutive levels")
    stats = [output.level(i, levels[i]) for i in range(len(levels))]
    return Asset(output.encode(), output.bounds, stats, colliders, len(materials.textures), materials.approximated)


def import_asset(source, name, base):
    """Finish conversion and stage both files before replacing any existing output."""
    require(re.fullmatch(r"[a-z][a-z0-9_]*", name), "Asset ID must match [a-z][a-z0-9_]*")
    require(not re.fullmatch(r"con|prn|aux|nul|com[1-9]|lpt[1-9]", name), "Reserved Windows filename")
    require(source.suffix.lower() == ".glb", "Export one binary .glb from Blender")
    folder = base / name
    require(not folder.is_symlink() and folder.resolve().parent == base.resolve(),
            "The asset directory must be inside the output folder")
    require(source.resolve() != (folder / "model.glb").resolve(), "Keep the Blender export outside model.glb")
    asset = convert(source.read_bytes())
    files = {"model.glb": asset.model, "manifest.lua": asset.manifest().encode("ascii")}
    for filename in files:
        target = folder / filename
        require(not target.is_symlink() and (not target.exists() or target.is_file()),
                f"Expected a regular output file at {target}")
    base.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=base) as temporary:
        stage = Path(temporary)
        for filename, payload in files.items():
            (stage / filename).write_bytes(payload)
        folder.mkdir(exist_ok=True)
        for filename in files:
            (stage / filename).replace(folder / filename)
    return asset


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Blender .glb export")
    parser.add_argument("id", nargs="?", help="lowercase asset ID (default: source filename without suffix)")
    parser.add_argument("--output", type=Path, default=Path("assets/objects"), help="asset root")
    args = parser.parse_args()
    name = args.source.stem if args.id is None else args.id
    try:
        asset = import_asset(args.source, name, args.output)
    except (OSError, ValueError, OverflowError, RecursionError, struct.error) as error:
        parser.error(str(error))
    if asset.approximated:
        print(f"Warning: {asset.approximated} material(s) use scalar metallic/roughness. "
              "The game approximates them using base colour only.", file=sys.stderr)
    print(f"{args.output / name}: {len(asset.model) / 1024:.1f} KiB, "
          f"{asset.textures} textures, {len(asset.colliders)} collision boxes")
    for i, level in enumerate(asset.levels):
        print(f"  LOD{i}: {level['triangles']} triangles, {level['batches']} material batches")


if __name__ == "__main__":
    main()
