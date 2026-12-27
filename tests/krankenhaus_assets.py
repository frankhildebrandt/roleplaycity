"""Audit the shipped, indexed clinic GLBs. Optionally compare a fresh raw Blender export."""

import argparse
from math import hypot
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import triangles
from objects.glb import Source
from objects.import_asset import convert
from objects.materials import Materials
from objects.output import Output
from objects.transform import cross, dot, instances


def edge(a, b):
    return tuple(b[i] - a[i] for i in range(3))


def audit(folder, sources):
    data = (folder / "model.glb").read_bytes()
    manifest = (folder / "manifest.lua").read_text()
    if sources:
        asset = convert((sources / (folder.name + ".glb")).read_bytes())
        assert asset.model == data and asset.manifest() == manifest, f"Stale import: {folder.name}"
    src = Source(data)
    materials = Materials(src, Output())
    levels = list(instances(src))
    assert [name for name, _, _ in levels] == ["LOD0", "LOD1", "LOD2"], folder
    stats = []
    for name, mesh, transform in levels:
        assert mesh["name"] == name
        batches = mesh["primitives"]
        count = 0
        for primitive in batches:
            _, textured = materials.resolve(primitive)
            assert textured, (folder, name)
            assert src.element("accessors", primitive["indices"])["componentType"] == 5123
            for a, b, c in triangles(src, primitive, transform, True):
                normal = cross(edge(a, b), edge(a, c))
                assert hypot(*normal) > 1e-11, (folder, name, count)
                assert all(dot(normal, p[3:6]) > 0 for p in (a, b, c)), (folder, name, count)
                count += 1
        stats.append((count, len(batches)))
    rows = re.findall(r"triangles = (\d+), batches = (\d+)", manifest)
    assert stats == [(int(n), int(m)) for n, m in rows], folder.name
    counts = [n for n, _ in stats]
    assert counts[0] > counts[1] > counts[2] > 0, folder.name
    assert not materials.approximated and f"textures = {len(materials.textures)}," in manifest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources", type=Path, help="Raw GLBs from examples/krankenhaus/build.py")
    args = parser.parse_args()
    rows = subprocess.check_output(["luajit", "examples/krankenhaus/stage.lua"], cwd=ROOT, text=True)
    ids = {line.split()[0] for line in rows.splitlines() if line.startswith("krankenhaus_")}
    folders = sorted((ROOT / "assets/objects").glob("krankenhaus_*"))
    assert {folder.name for folder in folders} == ids
    sources = (ROOT / "examples/krankenhaus/quellen").glob("*.blend")
    assert {path.stem for path in sources} == ids
    assert len(folders) == 52
    for folder in folders:
        audit(folder, args.sources)
    print(f"PASS {len(folders)} clinic GLBs with three LODs, embedded textures, indices and face normals")


if __name__ == "__main__":
    main()
