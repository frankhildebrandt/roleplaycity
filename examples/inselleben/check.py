"""Rebuild the collection in memory and audit every imported detail level offline."""

import sys
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.inselleben.build import RECIPES, assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert
from tests.tontechnik import overlapping_faces


def inspect_mesh(source, mesh, name):
    """Check all three vertex normals against the winding, including two-sided folds."""
    label = f"{name} {mesh['name']}"
    part, = mesh["primitives"]
    vertices, indices = surface(source, part)
    attrs = part["attributes"]
    uv = np.array(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
    assert len(uv) == len(vertices) and ((uv > 0) & (uv < 1)).all(), label
    normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
    indices = np.array(indices).reshape(-1, 3)
    triangles = np.array(vertices)[indices]
    assert abs(triangles[:, :, 1].min()) < 1e-6, f"{label} ground contact"
    a, b, c = triangles.transpose(1, 0, 2)
    winding = np.cross(b-a, c-a)
    assert ((winding[:, None, :]*normals[indices]).sum(axis=2) > 0).all(), f"{label} winding"
    assert overlapping_faces(triangles) is None, f"{label} overlapping faces"


def check(name, recipe):
    folder = ROOT / "assets/objects" / name
    asset = convert(assemble(recipe))
    assert asset.approximated == 0 and asset.textures == 1, name
    assert asset.manifest() == (folder / "manifest.lua").read_text(), f"{name} stale manifest"
    assert asset.model == (folder / "model.glb").read_bytes(), f"{name} stale GLB or different system fonts"
    source = Source(asset.model)
    image, = source.doc["images"]
    with Image.open(BytesIO(source.view(image["bufferView"]))) as atlas:
        assert (atlas.format, atlas.mode) == ("PNG", "RGB"), name
        atlas.verify()
    assert [m["name"] for m in source.doc["meshes"]] == ["LOD0", "LOD1", "LOD2"], name
    for mesh in source.doc["meshes"]:
        inspect_mesh(source, mesh, name)
    print(f"OK {name}  {len(asset.model):,} bytes", flush=True)


if __name__ == "__main__":
    for key, build in RECIPES.items():
        check(key, build)
