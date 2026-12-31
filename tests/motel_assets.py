"""Check the shipped Strandläufer props, including material values at the actual mesh UVs."""

from io import BytesIO
from pathlib import Path
import sys

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import surface
from objects.glb import Source


TOPS = {"empfang": 1.08, "beistelltisch": .557, "nachttisch": .57}
RELIEF = {"empfang", "glocke", "fachschluessel", "brillenetui"}
WALL = {"schluessel", "schluesselbrett"}
PAPER = {"inselkarte", "vogelfuehrer"}
MILLIMETRES = {"empfang": 2.1, "beistelltisch": 3, "schluesselbrett": 2.8,
               "brillenetui": 1.1, "fachschluessel": .8}


def image(src, texture):
    assert texture.get("texCoord", 0) == 0
    source = src.doc["textures"][texture["index"]]["source"]
    return Image.open(BytesIO(src.view(src.doc["images"][source]["bufferView"])))


def sample(src, texture, uv):
    """Sample triangle centres, avoiding unreferenced swatches and padded atlas margins."""
    with image(src, texture) as atlas:
        x, y = (uv.mean(axis=1)*atlas.size).astype(int).T
        return np.asarray(atlas)[y, x]


def mapping(src, name, lod, material, xyz, uv):
    """Measure both principal texel lengths on printed triangles, excluding solid colour swatches."""
    with image(src, material["pbrMetallicRoughness"]["baseColorTexture"]) as atlas:
        edges = (uv[:, 1:]-uv[:, :1])*atlas.size
    printed = np.any(edges != 0, axis=(1, 2))
    points = xyz[printed]
    metric = np.linalg.solve(edges[printed], 1000*(points[:, 1:]-points[:, :1]))
    major, minor = np.linalg.svd(metric, compute_uv=False).T
    assert (major < 2.5*minor).all(), (name, lod, (major/minor).max())
    if lod:
        return
    span = np.ptp(points, axis=1)
    if name == "empfang":
        major = major[points[:, :, 1].min(1) > 1.079]
    elif name == "beistelltisch":
        major = major[span[:, 1] > .001]
    elif name == "schluesselbrett":
        major = major[(span.max(1) > 1) & (span.min(1) < 1e-6) & (points[:, :, 2].max(1) > .09)]
    assert major.size and major.max() <= MILLIMETRES[name], name


def finish(src, name, material, uv):
    pbr = material["pbrMetallicRoughness"]
    assert "baseColorTexture" in pbr
    if name == "inselkarte":
        assert pbr["metallicFactor"] == 0 and len(src.doc["textures"]) == 1
        return
    assert len(src.doc["textures"]) == 2 + (name in RELIEF)
    assert pbr["metallicFactor"] == pbr.get("roughnessFactor", 1) == 1
    _, roughness, metal = sample(src, pbr["metallicRoughnessTexture"], uv).T
    assert np.ptp(roughness) >= 16 and metal.min() == 0, name
    if name not in PAPER:
        assert metal.max() > 175 and roughness.min() < 105, name
    if name in {"fachschluessel", "brillenetui"}:
        assert ((roughness < 40) & (metal < 20)).any(), name
    if name in RELIEF:
        assert material["occlusionTexture"]["index"] == pbr["metallicRoughnessTexture"]["index"]
        normal = sample(src, material["normalTexture"], uv)
        assert np.any(normal[:, :2] != 128), name


def audit(name):
    src = Source((ROOT / "assets/objects" / ("motel_" + name) / "model.glb").read_bytes())
    assert [mesh["name"] for mesh in src.doc["meshes"]] == ["LOD0", "LOD1", "LOD2"]
    counts = []
    for lod, mesh in enumerate(src.doc["meshes"]):
        primitive, = mesh["primitives"]
        positions, indices = surface(src, primitive)
        faces = np.array(indices).reshape(-1, 3)
        counts.append(len(faces))
        xyz = np.array(positions)[faces]
        a, b, c = xyz.transpose(1, 0, 2)
        attrs = primitive["attributes"]
        normals = np.array(src.read(attrs["NORMAL"], "NORMAL"))[faces]
        uv = np.array(src.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))[faces]
        assert 0 <= uv.min() <= uv.max() <= 1, name
        assert (np.sum(np.cross(b-a, c-a)*normals.mean(axis=1), axis=1) > 0).all(), (name, lod)
        y = np.array(positions)[:, 1]
        if name not in WALL:
            assert abs(y.min()) < 1e-6, (name, lod)
        if name in TOPS:
            assert abs(y.max() - TOPS[name]) < 1e-6, (name, lod)
        material = src.doc["materials"][primitive["material"]]
        if name in MILLIMETRES:
            mapping(src, name, lod, material, xyz, uv)
        if lod == 0:
            finish(src, name, material, uv)
    assert counts[0] > counts[1] > counts[2] > 0, name


if __name__ == "__main__":
    models = TOPS.keys() | RELIEF | WALL | PAPER | {"gaestebuch"}
    for model in sorted(models):
        audit(model)
    print(f"PASS {len(models)} motel GLBs, single batches, winding, contact, UV scale, finishes and relief")
