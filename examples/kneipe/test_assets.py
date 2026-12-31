"""Validate the shipped game files without Blender or the modelling dependencies."""

from pathlib import Path
import re
import unittest

from recipes import RECIPES
from scripts.objects.geometry import triangles
from scripts.objects.glb import Source
from scripts.objects.transform import cross, dot, instances

ASSETS = Path(__file__).resolve().parents[2] / "assets/objects"
GLASSES = {"kneipe_pils", "kneipe_wasserglas", "kneipe_wasserglas_benutzt"}


def edge(a, b):
    return tuple(b[i] - a[i] for i in range(3))


class KuttermondTest(unittest.TestCase):
    def test_catalogue(self):
        self.assertEqual(set(RECIPES), {p.name for p in ASSETS.glob("kneipe_*")})

    def test_bar_props(self):
        """Check the finish on the shipped mesh and keep every LOD on the wood."""
        finishes = {}
        for key in ("flaschenoeffner", "kronkorken", "bon", "wasserglas_benutzt"):
            source = Source((ASSETS / ("kneipe_" + key) / "model.glb").read_bytes())
            material = source.doc["materials"][0]
            finishes[key] = material["pbrMetallicRoughness"]
            for name, mesh, _ in instances(source):
                with self.subTest(asset=key, lod=name):
                    part = mesh["primitives"][0]
                    bounds = source.element("accessors", part["attributes"]["POSITION"])
                    self.assertAlmostEqual(bounds["min"][1], 0, places=6)
        self.assertIn("metallicRoughnessTexture", finishes["flaschenoeffner"])
        self.assertGreater(finishes["flaschenoeffner"]["metallicFactor"], 0)
        self.assertGreater(finishes["kronkorken"]["metallicFactor"], 0)
        self.assertLess(finishes["wasserglas_benutzt"]["roughnessFactor"], finishes["kronkorken"]["roughnessFactor"])
        self.assertGreater(finishes["bon"].get("roughnessFactor", 1), 0.85)

    def test_game_files(self):
        for name in RECIPES:
            with self.subTest(asset=name):
                folder = ASSETS / name
                manifest = (folder / "manifest.lua").read_text()
                source = Source((folder / "model.glb").read_bytes())
                self.assertEqual(len(source.doc["materials"]), 2 if name in GLASSES else 1)
                self.check_texture(source)
                levels = list(instances(source))
                self.assertEqual([key for key, _, _ in levels], ["LOD0", "LOD1", "LOD2"])
                counts = [self.check_mesh(source, mesh, transform) for _, mesh, transform in levels]
                self.assertGreater(counts[0], counts[1])
                self.assertGreater(counts[1], counts[2])
                self.assertEqual(counts, [int(n) for n in re.findall(r"triangles = (\d+)", manifest)])

    def check_texture(self, source):
        material = source.doc["materials"][0]
        pbr = material["pbrMetallicRoughness"]
        self.assertIn("baseColorTexture", pbr)
        for key in ("baseColorTexture", "metallicRoughnessTexture"):
            if key in pbr:
                tex = source.element("textures", pbr[key]["index"])
                image = source.element("images", tex["source"])
                self.assertNotIn("uri", image)
                self.assertEqual(image["mimeType"], "image/png")
                self.assertEqual(source.view(image["bufferView"])[:8], b"\x89PNG\r\n\x1a\n")

    def check_mesh(self, source, mesh, transform):
        parts = mesh["primitives"]
        self.assertEqual([p["material"] for p in parts], list(range(len(source.doc["materials"]))))
        return sum(self.check_part(source, part, transform) for part in parts)

    def check_part(self, source, primitive, transform):
        count = 0
        for a, b, c in triangles(source, primitive, transform, textured=primitive["material"] == 0):
            normal = cross(edge(a, b), edge(a, c))
            for vertex in (a, b, c):
                self.assertGreater(dot(normal, vertex[3:6]), 0, "Degenerate or inverted triangle")
                self.assertTrue(all(0 <= uv <= 1 for uv in vertex[6:]), "Outside the atlas")
            count += 1
        self.assertGreater(count, 0)
        return count
