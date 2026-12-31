"""Rebuild the two portable studio props and audit their installed GLBs without a renderer."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

import numpy as np
from PIL import Image
from shapely import STRtree, polygons

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert
from tests.tontechnik import overlapping_faces

DECK = "moewenhof_plattenspieler"
LAPTOP = "speicher_laptop"
BOUNDS = {
    DECK: ((-.2535, 0, -.1965), (.2535, .185, .1965)),
    LAPTOP: ((-.2175, 0, -.1465), (.2175, .284, .142)),
}
EPS = 1e-7


def attached(faces):
    """Join triangles across UV seams and embedded hardware, including edge-on contacts."""
    boxes = polygons(faces[:, :, [0, 2]])
    i, j = STRtree(boxes).query(boxes)
    low, high = faces[:, :, 1].min(axis=1), faces[:, :, 1].max(axis=1)
    near = (i < j) & (low[i] <= high[j]+EPS) & (low[j] <= high[i]+EPS)
    i, j = i[near], j[near]
    a, b = faces[i], faces[j]
    # Separating axes for two triangles, including the coplanar case.
    u, v = (np.roll(t, 1, axis=1)-t for t in (a, b))
    p, q = (np.cross(e[:, 0], e[:, 1])[:, None] for e in (u, v))
    axes = [p, q, np.cross(p, u), np.cross(q, v)]
    axes = np.concatenate(axes+[np.cross(u[:, k:k+1], v) for k in range(3)], axis=1)
    left, right = (axes @ t.transpose(0, 2, 1) for t in (a, b))
    gap = np.maximum(left.min(2)-right.max(2), right.min(2)-left.max(2))
    touch = (gap <= EPS*np.linalg.norm(axes, axis=2)+1e-23).all(axis=1)
    i, j = i[touch], j[touch]
    group = np.arange(len(faces))
    while np.any(group[i] != group[j]):
        root = np.minimum(group[i], group[j])
        np.minimum.at(group, i, root)
        np.minimum.at(group, j, root)
        group = group[group]
    return np.all(group == group[0])


def image(source, texture):
    entry = source.doc["textures"][texture["index"]]
    data = source.view(source.doc["images"][entry["source"]]["bufferView"])
    with Image.open(BytesIO(data)) as png:
        assert (png.mode, png.format) == ("RGB", "PNG")
        return np.array(png)


def geometry(source, part):
    positions, indices = surface(source, part)
    indices = np.array(indices).reshape(-1, 3)
    faces = np.array(positions)[indices]
    a, b, c = faces.transpose(1, 0, 2)
    winding = np.cross(b-a, c-a)
    attrs = part["attributes"]
    normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
    assert ((winding[:, None]*normals[indices]).sum(axis=2) > 0).all()
    uv = np.array(source.read(attrs["TEXCOORD_0"], "TEXCOORD_0"))
    assert 0 <= uv.min() and uv.max() <= 1
    material = source.doc["materials"][part["material"]]["pbrMetallicRoughness"]
    h, w, _ = image(source, material["baseColorTexture"]).shape
    a, b, c = (uv[indices]*(w, h)).transpose(1, 0, 2)
    area = abs(np.linalg.det(np.stack([b-a, c-a], axis=1)))
    density = np.sqrt(area/np.linalg.norm(winding, axis=1))
    swatch = (a == b).all(axis=1) & (a == c).all(axis=1)
    assert (swatch | ((density > 500) & (density < 1800))).all()
    return faces


def check_record(faces, lod):
    """Check all four pads, the complete top polygon and hand clearance across the disc."""
    points = faces.reshape(-1, 3)
    feet = points[points[:, 1] == 0][:, [0, 2]]
    for x in (-.193, .193):
        for z in (-.118, .118):
            pad = feet[(feet[:, 0]*x > 0) & (feet[:, 1]*z > 0)]
            radius = .024 if lod == 0 else .026
            assert len(pad) and np.allclose(np.linalg.norm(pad-(x, z), axis=1), radius, atol=EPS)
    assert abs(feet[:, 1]).max() < .15
    board = points[abs(points[:, 1]-.092) < EPS]
    assert np.ptp(board[:, 0]) >= .5-EPS and np.ptp(board[:, 2]) >= .386-EPS
    raised = faces[faces[:, :, 1].max(axis=1) > .136+EPS]
    assert raised[:, :, 0].min() > -.044+.157
    top = faces[(abs(faces[:, :, 1]-.136) < EPS).all(axis=1) & (faces[:, :, 0].max(axis=1) < .114)]
    radii = np.linalg.norm(top[:, :, [0, 2]]-(-.044, 0), axis=2)
    rim = top[abs(radii-.157) < EPS]
    n = len(np.unique(rim, axis=0))
    assert n >= 12 and abs(radii.max()-.157) < EPS
    a, b, c = top.transpose(1, 0, 2)
    area = np.cross(b-a, c-a)[:, 1].sum()/2
    assert abs(area-n*np.sin(2*np.pi/n)*.157**2/2) < EPS


class StudioProps(unittest.TestCase):
    def test_build(self):
        for name, bounds in BOUNDS.items():
            with self.subTest(asset=name), tempfile.TemporaryDirectory() as work:
                build = ROOT / "examples" / name.split("_")[0] / "build.py"
                subprocess.run([sys.executable, "-B", build, name, "--work", work, "--output", work], check=True)
                folder = ROOT / "assets/objects" / name
                for file in ("manifest.lua", "model.glb"):
                    self.assertTrue((folder/file).read_bytes() == (Path(work)/name/file).read_bytes(), file)
                asset = convert((Path(work)/f"{name}.glb").read_bytes())
                self.assertFalse(asset.colliders)
                near, middle, far = (level["triangles"] for level in asset.levels)
                self.assertTrue(near > middle > far > 0)
                source = Source((folder/"model.glb").read_bytes())
                body = source.doc["materials"][0]
                orm = body["pbrMetallicRoughness"]["metallicRoughnessTexture"]
                self.assertEqual(orm["index"], body["occlusionTexture"]["index"])
                self.assertTrue((np.ptp(image(source, orm), axis=(0, 1)) > (32, 90, 150)).all())
                relief = image(source, body["normalTexture"])/127.5-1
                self.assertTrue(np.allclose(np.linalg.norm(relief, axis=2), 1, atol=.015))
                self.assertGreater(abs(relief[:, :, :2]).max(), .1)
                meshes = source.doc["meshes"]
                self.assertEqual([m["name"] for m in meshes], ["LOD0", "LOD1", "LOD2"])
                for lod, mesh in enumerate(meshes):
                    parts = mesh["primitives"]
                    self.assertEqual(len(parts), 1 if name == DECK else 2)
                    faces = np.vstack([geometry(source, part) for part in parts])
                    extent = (faces.min(axis=(0, 1)), faces.max(axis=(0, 1)))
                    np.testing.assert_allclose(extent, bounds, rtol=0, atol=EPS)
                    self.assertTrue(attached(faces), mesh["name"])
                    if name == DECK:
                        check_record(faces, lod)
                    # Orient both sides alike to catch opposing caps at flush joints too.
                    a, b, c = faces.transpose(1, 0, 2)
                    n = np.cross(b-a, c-a)
                    flip = n[np.arange(len(n)), abs(n).argmax(axis=1)] < 0
                    faces[flip] = faces[flip, ::-1]
                    self.assertIsNone(overlapping_faces(faces), mesh["name"])


if __name__ == "__main__":
    unittest.main()
