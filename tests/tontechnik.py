"""Rebuild the ten studio props offline and audit the installed meshes in game coordinates."""

import sys
import unittest
from collections import defaultdict
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image
from shapely import STRtree, area, intersection, polygons

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.tontechnik.build import RECIPES, assemble
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert
from tests.building_surfaces import layers

ASSETS = ROOT / "assets/objects"
LIMITS = {
    "ton_regie": (2.40, 1.05), "ton_mix": (2, .90), "ton_mikro": (.58, .58),
    "ton_drums": (2.20, 1.70), "ton_keys": (1.45, .58), "ton_amp": (.75, .35),
    "ton_gitarre": (.50, .45), "ton_rack": (.68, .80), "ton_kamera": (.90, .90),
    "ton_softbox": (.90, .90),
}


def overlapping_faces(triangles):
    """Project like-oriented coplanar faces onto their widest plane. Shared edges have zero area."""
    a, b, c = triangles.transpose(1, 0, 2)
    normals = np.cross(b-a, c-a)
    normals /= np.linalg.norm(normals, axis=1)[:, None]
    planes = np.column_stack((normals, (a*normals).sum(axis=1)))
    groups = defaultdict(list)
    for index, key in enumerate(planes.round(5)):
        groups[tuple(key)].append(index)
    for key, group in groups.items():
        if len(group) < 2:
            continue
        axis = np.argmax(np.abs(key[:3]))
        faces = polygons(np.delete(triangles[group], axis, axis=2))
        left, right = STRtree(faces).query(faces)
        pairs = left < right
        if np.any(area(intersection(faces[left[pairs]], faces[right[pairs]])) > 1e-9):
            return key
    return None


class StudioEquipment(unittest.TestCase):
    def test_inventory(self):
        self.assertEqual(LIMITS.keys(), RECIPES.keys())
        self.assertEqual(LIMITS.keys(), {p.name for p in ASSETS.glob("ton_*")})

    def test_rebuild(self):
        """Check the same import path used by the command line, without writing any files."""
        for name, recipe in RECIPES.items():
            with self.subTest(asset=name):
                asset = convert(assemble(recipe))
                folder = ASSETS / name
                self.assertEqual((folder / "manifest.lua").read_text(), asset.manifest())
                self.assertTrue((folder / "model.glb").read_bytes() == asset.model, "Stale game model")
                self.assertEqual(asset.approximated, 0)
                self.assertGreaterEqual(asset.textures, 2)
                near, middle, far = (level["triangles"] for level in asset.levels)
                self.assertTrue(near > middle > far > 0)
                self.assertTrue(all(1 <= level["batches"] <= 4 for level in asset.levels))
                self.assertTrue(asset.colliders)
                self.assertAlmostEqual(min(b["y"]-b["h"]/2 for b in asset.colliders), 0)
                w, d = LIMITS[name]
                for box in asset.colliders:
                    self.assertLessEqual(abs(box["x"])+box["w"]/2, w/2)
                    self.assertLessEqual(abs(box["z"])+box["d"]/2, d/2)

    def test_surfaces(self):
        for name, (width, depth) in LIMITS.items():
            source = Source((ASSETS / name / "model.glb").read_bytes())
            self.assertEqual([m["name"] for m in source.doc["meshes"]], ["LOD0", "LOD1", "LOD2"])
            for image in source.doc["images"]:
                self.assertNotIn("uri", image)
                with Image.open(BytesIO(source.view(image["bufferView"]))) as png:
                    self.assertEqual((png.format, png.mode), ("PNG", "RGB"))
                    png.verify()
            for mesh in source.doc["meshes"]:
                with self.subTest(asset=name, lod=mesh["name"]):
                    faces = np.concatenate([self.geometry(source, part) for part in mesh["primitives"]])
                    x, y, z = faces.reshape(-1, 3).T
                    self.assertAlmostEqual(y.min(), 0, places=6)
                    self.assertLessEqual(abs(x).max(), width/2)
                    self.assertLessEqual(abs(z).max(), depth/2)
                    if name == "ton_mikro":
                        self.assertLessEqual(np.hypot(x, z).max(), .29)
                    self.assertIsNone(overlapping_faces(faces))

    def geometry(self, source, part):
        positions, indices = surface(source, part)
        attrs = part["attributes"]
        uv = source.read(attrs["TEXCOORD_0"], "TEXCOORD_0")
        self.assertEqual(len(positions), len(uv))
        normals = np.array(source.read(attrs["NORMAL"], "NORMAL"))
        indices = np.array(indices).reshape(-1, 3)
        faces = np.array(positions)[indices]
        a, b, c = faces.transpose(1, 0, 2)
        winding = np.cross(b-a, c-a)
        self.assertTrue(((winding[:, None, :]*normals[indices]).sum(axis=2) > 0).all())
        return faces

    def test_direction(self):
        """Probe the front of the screens, fabric, pop shield, resonant head, lens and diffuser."""
        for name, face, point in (
            ("ton_regie", "+z", (-.298, 1.244, -.332)),
            ("ton_mix", "+z", (.066, 1.17, -.257)),
            ("ton_mikro", "+z", (-.016, 1.626, .164)),
            ("ton_amp", "+z", (.08, .20, .147)),
            ("ton_rack", "+z", (.016, .815, .3355)),
            ("ton_drums", "-z", (.038, .341, -.391)),
            ("ton_kamera", "-z", (.027, 1.58, -.349)),
            ("ton_softbox", "-z", (.102, 1.716, -.269)),
        ):
            for lod in range(3):
                with self.subTest(asset=name, lod=lod):
                    self.assertEqual(layers(name, lod, face, point), 1)


if __name__ == "__main__":
    unittest.main()
