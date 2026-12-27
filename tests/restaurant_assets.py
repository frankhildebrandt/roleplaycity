"""Check the shipped GLBs with the game importer, without a modelling environment."""

import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import triangles
from objects.glb import Source
from objects.materials import Materials
from objects.output import Output
from objects.transform import cross, dot, instances


def front_facing(a, b, c):
    """Reject collapsed triangles and faces whose winding opposes their vertex normals."""
    ab = tuple(v - u for u, v in zip(a[:3], b[:3]))
    ac = tuple(v - u for u, v in zip(a[:3], c[:3]))
    normal = tuple(sum(axis) for axis in zip(a[3:6], b[3:6], c[3:6]))
    return dot(cross(ab, ac), normal) > 0


class RestaurantAssets(unittest.TestCase):
    def level(self, source, materials, mesh, transform):
        count = 0
        for primitive in mesh["primitives"]:
            _, textured = materials.resolve(primitive)
            self.assertTrue(textured)
            self.assertEqual(source.element("accessors", primitive["indices"])["componentType"], 5123)
            for face in triangles(source, primitive, transform, textured):
                self.assertTrue(front_facing(*face))
                count += 1
        return count, len(mesh["primitives"])

    def test_imported_models(self):
        folders = list((ROOT / "assets/objects").glob("restaurant_*"))
        self.assertEqual(len(folders), 52)
        for folder in folders:
            with self.subTest(asset=folder.name):
                source = Source((folder / "model.glb").read_bytes())
                manifest = (folder / "manifest.lua").read_text()
                materials = Materials(source, Output())
                meshes = list(instances(source))
                self.assertEqual([name for name, _, _ in meshes], ["LOD0", "LOD1", "LOD2"])
                stats = [self.level(source, materials, mesh, t) for _, mesh, t in meshes]
                near, middle, far = (count for count, _ in stats)
                self.assertTrue(near > middle > far > 0)
                rows = re.findall(r"triangles = (\d+), batches = (\d+)", manifest)
                self.assertEqual(stats, [(int(n), int(b)) for n, b in rows])
                self.assertIn(f"textures = {len(materials.textures)},", manifest)
                self.assertEqual(materials.approximated, 0)
                for image in source.doc["images"]:
                    self.assertEqual(image["mimeType"], "image/png")
                    self.assertEqual(source.view(image["bufferView"])[25], 2, "Expected opaque RGB")


if __name__ == "__main__":
    unittest.main()
