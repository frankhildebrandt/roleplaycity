"""Rebuild in memory and verify the exported geometry, texture inputs and server data."""

import sys
import unittest
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "examples/polizei"), str(ROOT / "scripts")]

from bake import Bake
from objects.glb import Source
from objects.import_asset import convert
from objects.materials import Materials
from objects.output import Output
from objects.transform import instances
from recipes import MODELS

ASSETS = ROOT / "assets/objects"
FURNITURE = {"stuhl", "drehstuhl", "wartebank", "regal", "schliessfach", "schreibtisch",
             "besprechungstisch", "schalter", "stele", "flagge", "topf",
             "pritsche", "sanitaermodul", "sichtschutz", "zellentuer", "aussentuer", "seitendach", "treppe",
             "umkleidebank", "waschbecken", "wc", "wc_tuer", "kuechenblock", "kuehlschrank", "waffenschrank"}
WALLS = {"stadtwache": 22, "dienstetage": 26, "leitungsetage": 14,
         "landwache": 10, "miniposten": 8, "zellentrakt": 8, "zellenfront": 3}


class Stations(unittest.TestCase):
    def test_inventory(self):
        names = {"polizei_" + recipe.__name__ for recipe in MODELS}
        self.assertEqual(len(names), len(MODELS))
        self.assertEqual(names, {path.name for path in ASSETS.glob("polizei_*")})

    def test_models(self):
        for recipe in MODELS:
            name = recipe.__name__
            with self.subTest(asset=name):
                folder = ASSETS / ("polizei_" + name)
                asset = convert(Bake().assemble(recipe))
                self.assertEqual((folder / "manifest.lua").read_text(), asset.manifest())
                self.assertEqual(len(asset.colliders), WALLS.get(name, int(name in FURNITURE)))
                self.assertEqual(asset.approximated, 0)
                near, mid, far = (level["triangles"] for level in asset.levels)
                self.assertGreater(near, mid)
                self.assertGreater(mid, far)
                self.verify_meshes(Source((folder / "model.glb").read_bytes()), asset)

    def verify_meshes(self, model, asset):
        # Fonts may differ by platform. Compare the geometry separately from the artwork.
        rebuilt = Source(asset.model)
        materials = Materials(model, Output())
        meshes = list(instances(model))
        self.assertEqual([name for name, _, _ in meshes], ["LOD0", "LOD1", "LOD2"])
        self.assertEqual(model.doc["meshes"], rebuilt.doc["meshes"])
        for _, mesh, _ in meshes:
            for part in mesh["primitives"]:
                _, textured = materials.resolve(part)
                self.assertTrue(textured)
                attrs = {**part["attributes"], "indices": part["indices"]}
                for key, index in attrs.items():
                    self.assertEqual(model.read(index, key), rebuilt.read(index, key))
                points = np.array(model.read(attrs["POSITION"], "POSITION"))
                faces = np.array(model.read(part["indices"], "indices")).reshape(-1, 3)
                a, b, c = points[faces].transpose(1, 0, 2)
                self.assertTrue(np.all(np.linalg.norm(np.cross(b - a, c - a), axis=1) > 0))
        self.assertGreater(asset.textures, 0)
        self.assertEqual(len(materials.textures), asset.textures)


if __name__ == "__main__":
    unittest.main()
