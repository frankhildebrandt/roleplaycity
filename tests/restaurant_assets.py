"""Check the shipped GLBs with the game importer, without a modelling environment."""

import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import triangles
from objects.glb import Source
from objects.materials import Materials, THIN_GLASS
from objects.output import Output
from objects.transform import cross, dot, instances


def front_facing(a, b, c):
    """Reject collapsed triangles and faces whose winding opposes their vertex normals."""
    ab = tuple(v - u for u, v in zip(a[:3], b[:3]))
    ac = tuple(v - u for u, v in zip(a[:3], c[:3]))
    normal = tuple(sum(axis) for axis in zip(a[3:6], b[3:6], c[3:6]))
    return dot(cross(ab, ac), normal) > 0


def covers(face, direction, point, margin):
    """Test a spot away from triangle edges, looking at the indicated side of a surface."""
    axis = "xyz".index(direction[1])
    if any(abs(v[axis] - point[axis]) > margin for v in face):
        return False
    sign = 1 if direction[0] == "+" else -1
    for a, b in zip(face, face[1:] + face[:1]):
        edge = tuple(b[i] - a[i] for i in range(3))
        offset = tuple(point[i] - a[i] for i in range(3))
        if sign * cross(edge, offset)[axis] <= 0:
            return False
    return True


class BuildingSurfaces(unittest.TestCase):
    def assert_finish(self, asset, direction, point, *, levels=2, margin=0.005):
        """Detect gaps and duplicate layers in the shipped meshes at a known trouble spot."""
        source = Source((ROOT / "assets/objects" / asset / "model.glb").read_bytes())
        meshes = list(instances(source))
        self.assertEqual(len(meshes), 3)
        for level, mesh, transform in meshes[:levels]:
            with self.subTest(asset=asset, level=level, point=point):
                faces = (face for primitive in mesh["primitives"]
                         for face in triangles(source, primitive, transform, textured=True))
                self.assertEqual(sum(covers(face, direction, point, margin) for face in faces), 1)

    def test_restaurant(self):
        self.assert_finish("restaurant_haus", "+x", (-1.2, 1.53, 0.07), levels=3)
        self.assert_finish("restaurant_haus", "-x", (6.45, 1.55, -13.6), levels=3)
        self.assert_finish("restaurant_haus", "-x", (7.356, 1.15, -3.72))
        self.assert_finish("restaurant_haus", "+y", (0.32, 0.01, -3.83), levels=3)
        self.assert_finish("restaurant_tisch", "+y", (0.28, 0.771, -0.07))
        self.assert_finish("restaurant_stuhl", "+z", (0.034, 0.74, -0.193))

    def test_motel(self):
        self.assert_finish("motel_rezeption", "+y", (0.32, 0.01, -3.19))
        self.assert_finish("motel_zimmer", "-x", (2.85, 0.67, -4.15))
        self.assert_finish("motel_zimmer", "+x", (2.99, 3.14, -2.46), levels=3, margin=0.015)
        self.assert_finish("motel_badwand", "-x", (-0.566, 1.31, -5.76))
        self.assert_finish("motel_aussengang", "+y", (1.21, 0.01, 1.34))
        self.assert_finish("motel_teppich", "+y", (0.11, 0.013, -0.31), levels=3)

    def test_kneipe(self):
        self.assert_finish("kneipe_anbau", "+x", (7.84, 1.62, -4.69), levels=3)
        self.assert_finish("kneipe_anbau", "+z", (1.15, 0.63, -4.64))
        self.assert_finish("kneipe_getraenkekarte", "+z", (0.842, 0.532, 0.086))
        self.assert_finish("kneipe_teppich", "+y", (0.18, 0.009, -0.29))
        self.assert_finish("kneipe_polsterbank", "+x", (0.97, 0.24, -0.22), levels=3)

    def test_drinking_glasses(self):
        """Check the ordered walls, open mouth and rolled rim in every shipped glass."""
        for asset, floor, rim in (("kneipe_wasserglas", .015, .108), ("kneipe_wasserglas_benutzt", .015, .108),
                                  ("restaurant_glas", .061, .161)):
            source = Source((ROOT / "assets/objects" / asset / "model.glb").read_bytes())
            for lod, mesh, transform in instances(source):
                with self.subTest(asset=asset, level=lod):
                    solid, wall = mesh["primitives"]
                    material = source.element("materials", wall["material"])
                    self.assertEqual(material["name"], THIN_GLASS)
                    self.assertEqual(material["alphaMode"], "BLEND")
                    self.assertFalse(material["doubleSided"])
                    self.assertNotIn("TEXCOORD_0", wall["attributes"])
                    opaque = list(triangles(source, solid, transform, textured=True))
                    clear = list(triangles(source, wall, transform, textured=False))
                    alpha = material["pbrMetallicRoughness"]["baseColorFactor"][3]
                    target = .78 if asset == "restaurant_glas" else .76
                    self.assertAlmostEqual((1 - round(alpha * 255) / 255) ** 2, target, delta=.003)
                    self.check_walls(opaque, clear, floor, rim)
                    mouth = (.0031, rim, .0017)
                    for direction in ("+y", "-y"):
                        self.assertFalse(any(covers(face, direction, mouth, rim - floor - .0001)
                                             for face in opaque + clear))

    def check_walls(self, opaque, clear, floor, rim):
        halfway = len(clear) // 2
        top = max(v[1] for face in clear for v in face)
        edge = {v[:3] for face in opaque for v in face if v[1] == top}
        for side, sign in ((clear[:halfway], -1), (clear[halfway:], 1)):
            self.assertTrue(all(sign * (v[0]*v[3] + v[2]*v[5]) > 0 for face in side for v in face))
            ring = {v[:3] for face in side for v in face if v[1] == top}
            self.assertTrue(ring and ring <= edge, "Clear wall detached from the lip")

        def hits(faces, direction, height, slope):
            """Shear the sight line onto the Z axis, keeping the draw order and winding."""
            sign = 1 if direction == "+z" else -1
            for face in faces:
                flat = [(x, y - sign * slope * z, z) for x, y, z, *_ in face]
                if covers(flat, direction, (.0041, height, 0), .05):
                    yield "near" if sign * sum(v[2] for v in face) > 0 else "far"

        for direction in ("+z", "-z"):
            for height, slope, layers in ((floor + .049, 0, ["far", "near"]),
                                          (floor + .045, -.4, ["far", "near"]), (rim - .01, 1, ["far"])):
                self.assertEqual(list(hits(clear, direction, height, slope)), layers)
                self.assertFalse(list(hits(opaque, direction, height, slope)))


class RestaurantAssets(unittest.TestCase):
    def level(self, source, materials, mesh, transform, name):
        count = 0
        for primitive in mesh["primitives"]:
            _, textured = materials.resolve(primitive)
            glass = source.element("materials", primitive["material"]).get("name") == THIN_GLASS
            self.assertEqual(textured, not glass)
            if glass:
                self.assertEqual(name, "restaurant_glas")
            self.assertEqual(source.element("accessors", primitive["indices"])["componentType"], 5123)
            for face in triangles(source, primitive, transform, textured):
                self.assertTrue(front_facing(*face))
                count += 1
        return count, len(mesh["primitives"])

    def test_imported_models(self):
        folders = list((ROOT / "assets/objects").glob("restaurant_*"))
        self.assertEqual(len(folders), 61)
        for folder in folders:
            with self.subTest(asset=folder.name):
                source = Source((folder / "model.glb").read_bytes())
                manifest = (folder / "manifest.lua").read_text()
                materials = Materials(source, Output())
                meshes = list(instances(source))
                self.assertEqual([name for name, _, _ in meshes], ["LOD0", "LOD1", "LOD2"])
                stats = [self.level(source, materials, mesh, t, folder.name) for _, mesh, t in meshes]
                near, middle, far = (count for count, _ in stats)
                self.assertTrue(near > middle > far > 0)
                rows = re.findall(r"triangles = (\d+), batches = (\d+)", manifest)
                self.assertEqual(stats, [(int(n), int(b)) for n, b in rows])
                self.assertIn(f"textures = {len(materials.textures)},", manifest)
                for image in source.doc["images"]:
                    self.assertEqual(image["mimeType"], "image/png")
                    self.assertEqual(source.view(image["bufferView"])[25], 2, "Expected opaque RGB")


if __name__ == "__main__":
    unittest.main()
