"""Rebuild the three mounted studio props and inspect their imported triangles and materials."""

from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

import numpy as np
from shapely import MultiPoint, intersection, polygons, union_all

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert
from tests.building_surfaces import layers
from tests.studio_props import attached, image
from tests.tontechnik import overlapping_faces

FIN, GRID, RIG = "speicher_absorber", "speicher_diffusor", "speicher_traverse"
LIMITS = {
    FIN: ((-.61, 0, 0), (.61, 2.12, .171)),
    GRID: ((-1.235, 0, 0), (1.235, 1.256, .289)),
    RIG: ((-2.835, -1.178211808, -.22222625), (2.835, 0, .24947166)),
}


def triangles(source, part, lod):
    """Allow tiling along the rails and boards, but reject collapsed UVs except flat swatches."""
    points, indices = surface(source, part)
    indices = np.array(indices).reshape(-1, 3)
    faces = np.array(points)[indices]
    attr = part["attributes"]
    normals = np.array(source.read(attr["NORMAL"], "NORMAL"))[indices]
    uv = np.array(source.read(attr["TEXCOORD_0"], "TEXCOORD_0"))[indices]
    a, b, c = faces.transpose(1, 0, 2)
    winding = np.cross(b-a, c-a)
    assert ((winding[:, None]*normals).sum(axis=2) > 0).all()
    material = source.doc["materials"][part["material"]]["pbrMetallicRoughness"]
    rgb = image(source, material["baseColorTexture"])
    u, v, w = (uv*rgb.shape[1::-1]).transpose(1, 0, 2)
    area = np.abs(np.linalg.det(np.stack([v-u, w-u], axis=1)))
    density = np.sqrt(area/np.linalg.norm(winding, axis=1))
    swatch = (u == v).all(axis=1) & (v == w).all(axis=1)
    minimum = 90 if lod == 2 else 410
    assert (swatch | ((density > minimum) & (density < 1800))).all()
    return faces


def aperture(source, parts, housing, lenses, lod):
    """Check each optical exit for obstructions and return its measured tip and axis."""
    material = source.doc["materials"][parts[1]["material"]]
    glass = material["pbrMetallicRoughness"]["baseColorTexture"]
    assert material["emissiveTexture"] == glass and material["emissiveFactor"] == [.65]*3
    rgb = image(source, glass)
    attr = parts[1]["attributes"]
    points = np.array(source.read(attr["POSITION"], "POSITION"))
    uv = np.array(source.read(attr["TEXCOORD_0"], "TEXCOORD_0"))
    normals = np.array(source.read(attr["NORMAL"], "NORMAL"))
    s, c = np.sin(np.deg2rad(25)), np.cos(np.deg2rad(25))
    basis = np.array([[1, 0, 0], [0, s, c], [0, -c, s]])
    n = (32, 12, 8)[lod]
    axes = {}
    for i, colour in enumerate(((255, 120, 85), (137, 219, 245), (255, 199, 104), (102, 206, 209))):
        x = (i-1.5)*1.427
        origin = np.array([x, -.813, 0])
        centre = origin+.224*basis[2]
        tip = np.linalg.norm(points-centre, axis=1).argmin()
        np.testing.assert_allclose(points[tip], centre, atol=2e-7, rtol=0)
        np.testing.assert_allclose(normals[tip], basis[2], atol=2e-7, rtol=0)
        u, v = (uv[tip]*rgb.shape[1::-1]).astype(int)
        np.testing.assert_array_equal(rgb[v, u], colour)
        axes[int.from_bytes(bytes(colour), "big")] = points[tip], normals[tip]
        local = (lenses[abs(lenses[:, 0, 0]-x) < .16]-origin) @ basis.T
        assert np.isclose(local[:, :, 2].min(), .214) and np.isclose(local[:, :, 2].max(), .224)
        boundary = local[abs(local[:, :, 2]-.214) < 2e-7, :2]
        np.testing.assert_allclose(np.linalg.norm(boundary, axis=1), .156, rtol=0, atol=2e-7)
        rim = MultiPoint(boundary).convex_hull
        assert abs(rim.area-n*.156**2*np.sin(2*np.pi/n)/2) < 1e-7
        assert abs(union_all(polygons(local[:, :, :2])).area-rim.area) < 1e-7
        body = (housing-origin) @ basis.T
        blockers = body[body[:, :, 2].max(axis=1) > .2140002]
        assert all(g.area < 1e-10 for g in intersection(polygons(blockers[:, :, :2]), rim))
    return axes


class Acoustics(unittest.TestCase):
    def test_build(self):
        with tempfile.TemporaryDirectory() as work:
            build = ROOT / "examples/speicher/build.py"
            subprocess.run([sys.executable, "-B", build, *LIMITS, "--work", work, "--output", work], check=True)
            for name in LIMITS:
                with self.subTest(asset=name):
                    for file in ("manifest.lua", "model.glb"):
                        self.assertTrue((ROOT/"assets/objects"/name/file).read_bytes() ==
                                        (Path(work)/name/file).read_bytes(), file)
                    asset = convert((Path(work)/f"{name}.glb").read_bytes())
                    self.assertFalse(asset.colliders)
                    near, middle, far = (level["triangles"] for level in asset.levels)
                    self.assertTrue(near > middle > far > 0)
                    self.assertLessEqual(near, {GRID: 2500, FIN: 360, RIG: 5800}[name])

    def test_surfaces(self):
        for name, bounds in LIMITS.items():
            source = Source((ROOT/"assets/objects"/name/"model.glb").read_bytes())
            body = source.doc["materials"][0]
            orm = body["pbrMetallicRoughness"]["metallicRoughnessTexture"]
            self.assertEqual(orm["index"], body["occlusionTexture"]["index"])
            self.assertTrue((np.ptp(image(source, orm), axis=(0, 1)) > (64, 80, 120)).all())
            relief = image(source, body["normalTexture"])/127.5-1
            self.assertTrue(np.allclose(np.linalg.norm(relief, axis=2), 1, atol=.015))
            self.assertGreater(abs(relief[:, :, :2]).max(), .1)
            for lod, level in enumerate(source.doc["meshes"]):
                with self.subTest(asset=name, lod=lod):
                    self.assertEqual(level["name"], f"LOD{lod}")
                    parts = level["primitives"]
                    self.assertEqual(len(parts), 2 if name == RIG else 1)
                    groups = [triangles(source, part, lod) for part in parts]
                    faces = np.concatenate(groups)
                    extent = (faces.min(axis=(0, 1)), faces.max(axis=(0, 1)))
                    np.testing.assert_allclose(extent, bounds, atol=2e-7, rtol=0)
                    self.assertTrue(attached(faces))
                    if name == RIG:
                        aperture(source, parts, *groups, lod)
                    a, b, c = faces.transpose(1, 0, 2)
                    normal = np.cross(b-a, c-a)
                    flip = normal[np.arange(len(normal)), abs(normal).argmax(axis=1)] < 0
                    faces[flip] = faces[flip, ::-1]
                    self.assertIsNone(overlapping_faces(faces))

    def test_cut_depths(self):
        for lod in (0, 1):
            for i in range(16):
                for j in range(8):
                    x, y = (i-7.5)*.15, .028+(j+.5)*.15
                    z = .115+((i*i+j*j) % 7)*.029
                    self.assertEqual(layers(GRID, lod, "+z", (x+.007, y-.003, z)), 1)
            for i in range(13):
                x = (i-6)*1.13/13
                self.assertEqual(layers(FIN, lod, "+z", (x+.001, .73, .142 if i % 2 else .171)), 1)
                self.assertEqual(layers(FIN, lod, "+z", (x+.032, .73, .114)), 1)


if __name__ == "__main__":
    unittest.main()
