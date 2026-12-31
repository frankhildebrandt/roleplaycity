"""Probe the shipped counter surfaces and tap openings without Blender."""

from pathlib import Path
import unittest

from scripts.objects.geometry import triangles
from scripts.objects.glb import Source
from scripts.objects.transform import instances

ASSETS = Path(__file__).resolve().parents[2] / "assets/objects"


def levels(name):
    """Read the three game meshes in metres with their texture coordinates."""
    data = Source((ASSETS / ("kneipe_" + name) / "model.glb").read_bytes())
    for lod, mesh, transform in instances(data):
        primitive, = mesh["primitives"]
        material = data.element("materials", primitive["material"])
        yield lod, material["pbrMetallicRoughness"], list(triangles(data, primitive, transform, True))


def heights(faces, x, z):
    """Intersect a vertical line with both sides of the actual triangles."""
    for a, b, c in faces:
        u, v = b[0] - a[0], b[2] - a[2]
        w, t = c[0] - a[0], c[2] - a[2]
        det = u*t - w*v
        if abs(det) < 1e-12:
            continue
        s = ((x-a[0])*t - (z-a[2])*w) / det
        r = ((z-a[2])*u - (x-a[0])*v) / det
        if min(s, r, 1-s-r) >= -1e-7:
            yield a[1] + s*(b[1]-a[1]) + r*(c[1]-a[1])


class CounterTest(unittest.TestCase):
    def test_finish(self):
        for key in ("tresen", "tresen_kurz", "tresenecke", "regal", "zapfanlage"):
            for lod, pbr, _ in levels(key):
                with self.subTest(asset=key, lod=lod):
                    self.assertNotEqual(pbr["baseColorTexture"]["index"], pbr["metallicRoughnessTexture"]["index"])
                    self.assertGreater(pbr.get("metallicFactor", 1), 0)
                    self.assertGreater(pbr.get("roughnessFactor", 1), 0)

    def test_joint_heights(self):
        """Either side of a joint can switch detail independently."""
        for key, width in (("tresen", 1.8), ("tresen_kurz", .9), ("tresenecke", .9)):
            for lod, _, mesh in levels(key):
                edge = width / 2 - .00001
                for position, top in ((-.16, 1.056), (.096, 1), (.31, .81)):
                    end = (position, -edge) if key == "tresenecke" else (edge, position)
                    for x, z in ((-edge, position), end):
                        with self.subTest(asset=key, lod=lod, x=x, z=z):
                            self.assertAlmostEqual(max(heights(mesh, x, z)), top)

    def test_shelf_clearance(self):
        for lod, _, mesh in levels("regal"):
            for x in (-.64, 0, .64):
                with self.subTest(lod=lod, x=x):
                    planes = {round(h, 6) for h in heights(mesh, x, 0)}
                    for top in (.98, 1.46, 1.94, 2.42):
                        self.assertIn(top, planes)
                        self.assertGreater(min(h for h in planes if h > top) - top, .252)

    def test_pour(self):
        """Each near spout has a hollow centre above a slat with room for a tall glass."""
        for lod, _, mesh in levels("zapfanlage"):
            self.assertLess(max(v[1] for face in mesh for v in face), .51)
            if lod == "LOD0":
                for x in (-.232, 0, .232):
                    with self.subTest(tap=x):
                        centre = list(heights(mesh, x, .096))
                        grate = max(y for y in centre if y < .1)
                        lip = min(y for y in heights(mesh, x + .009, .096) if y > .1)
                        self.assertAlmostEqual(grate, .034)
                        self.assertGreater(lip - grate, .2)
                        self.assertGreater(min(y for y in centre if y > .1) - lip, .02)
