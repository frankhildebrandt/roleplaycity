"""Probe the two installed studio desks in metres, including the angled monitor cabinets."""

import sys
import unittest
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from examples.tontechnik.build import RECIPES, assemble
from examples.tontechnik.screens import analyser, arrangement
from objects.glb import Source
from objects.import_asset import convert
from tests.building_surfaces import layers, triangles

ASSETS = ROOT / "assets/objects"
DESKS = {"ton_mix": (.99, .44, 1.422625), "ton_regie": (1.19, .515, 1.3871875)}


def image(source, texture):
    index = source.doc["textures"][texture["index"]]["source"]
    data = source.view(source.doc["images"][index]["bufferView"])
    with Image.open(BytesIO(data)) as png:
        return np.array(png)


def cabinet(faces, x, back):
    """Undo the speaker toe-in. The front is at negative depth and the pad starts at zero."""
    angle = np.deg2rad(-12 if x > 0 else 12)
    c, s = np.cos(angle), np.sin(angle)
    local = faces[:, :, (0, 2, 1)]*(1, -1, 1)-(x, back, .946)
    return local @ np.array(((c, -s, 0), (s, c, 0), (0, 0, 1)))


def depths(faces, x, z):
    """Intersect the actual triangles, catching any cabinet face left across an opening."""
    a, b, c = faces.transpose(1, 0, 2)
    n = np.cross(b-a, c-a)
    point = (x, 0, z)
    hit = abs(n[:, 1]) > 1e-10
    for u, v in ((a, b), (b, c), (c, a)):
        hit &= np.sign(n[:, 1])*np.cross(v-u, point-u)[:, 1] >= -1e-10
    return ((a[hit]-point)*n[hit]).sum(axis=1)/n[hit, 1]


class StudioDesks(unittest.TestCase):
    def test_rebuild_and_budget(self):
        for name, limits, batches in (("ton_mix", (4960, 1088, 272), 3), ("ton_regie", (6432, 1516, 328), 4)):
            with self.subTest(asset=name):
                asset = convert(assemble(RECIPES[name]))
                self.assertTrue(asset.model == (ASSETS/name/"model.glb").read_bytes(), "Stale game model")
                self.assertEqual(asset.manifest(), (ASSETS/name/"manifest.lua").read_text())
                self.assertEqual(asset.textures, batches+2)
                w, d, h = DESKS[name]
                bridge = .62 if name == "ton_mix" else .58
                boxes = [(0, .4, 0, 2*w-.06, .8, 2*d-.06, 0),
                         (0, .8+bridge/2, .19-d, 2*w-.14, bridge, .30, 0)]
                for box, expected in zip(asset.colliders, boxes, strict=True):
                    actual = [box[key] for key in ("x", "y", "z", "w", "h", "d", "yaw")]
                    np.testing.assert_allclose(actual, expected, atol=1e-7)
                for lod, (level, limit) in enumerate(zip(asset.levels, limits, strict=True)):
                    self.assertLessEqual(level["triangles"], limit)
                    self.assertEqual(level["batches"], batches)
                    points = triangles(name, lod).reshape(-1, 3)
                    np.testing.assert_allclose(points.min(0), (-w, 0, -d), atol=1e-7)
                    np.testing.assert_allclose(points.max(0), (w, h, d+(.004 if lod < 2 else 0)), atol=1e-7)

    def test_case_finish_and_screens(self):
        for name in DESKS:
            with self.subTest(asset=name):
                src = Source((ASSETS/name/"model.glb").read_bytes())
                mats = src.doc["materials"]
                case, = [m for m in mats if "normalTexture" in m]
                pbr = case["pbrMetallicRoughness"]
                self.assertEqual(pbr["metallicFactor"], 1)
                base = image(src, pbr["baseColorTexture"])
                self.assertLessEqual(max(base.shape), 512)
                orm = pbr["metallicRoughnessTexture"]
                self.assertEqual(orm["index"], case["occlusionTexture"]["index"])
                finish = image(src, orm)
                relief = image(src, case["normalTexture"])/127.5-1
                self.assertEqual(finish.shape, relief.shape)
                self.assertTrue((np.ptp(finish[finish[:, :, 0] > 100], axis=0) > (50, 90, 150)).all())
                np.testing.assert_allclose(np.linalg.norm(relief, axis=2), 1, atol=.015)
                self.assertGreater(abs(relief[:, :, :2]).max(), .1)
                screens = [image(src, m["emissiveTexture"]) for m in mats if "emissiveTexture" in m]
                prints = (arrangement, analyser) if name == "ton_regie" else (arrangement,)
                for screen, art in zip(screens, prints, strict=True):
                    np.testing.assert_array_equal(screen, np.asarray(art()))

    def test_supports_and_drivers(self):
        for name, (w, d, _) in DESKS.items():
            back = d-.16
            for lod in range(3):
                for side in (-1, 1):
                    with self.subTest(asset=name, lod=lod, side=side):
                        x = side*(w-.208)
                        self.assertEqual(layers(name, lod, "-y", (side*(w-.237), 0, .013)), 1)
                        self.assertEqual(layers(name, lod, "+y", (x+.016, .946, -back+.011)), 1)
                        faces = cabinet(triangles(name, lod), x, back)
                        points = faces.reshape(-1, 3)
                        pad = points[(abs(points[:, 0]) < .113) & (abs(points[:, 1]) < .091)]
                        for height in (0, .024):
                            edge = pad[abs(pad[:, 2]-height) < 1e-7]
                            self.assertTrue((np.ptp(edge[:, :2], axis=0) > (.20, .15)).all())
                        inner = depths(faces, .035, .162).min()
                        rim = depths(faces, .075, .162).min()
                        self.assertGreater(inner, -.095)
                        self.assertGreater(inner-rim, .006)
                        if lod == 0:
                            corner = points[(abs(points[:, 0]) < .124) & (points[:, 1] > .07)
                                            & (points[:, 1] < .104) & (points[:, 2] > .024)]
                            self.assertLessEqual((abs(corner[:, 0])+corner[:, 1]).max(), .1235+.1035-.018+1e-7)
                            self.assertAlmostEqual(depths(faces, .004, .287).max(), .065, places=6)
                            self.assertGreater(depths(faces, .04, .287).max(), .107)

    def test_display_leads(self):
        """Each end of the cable has six vertices on a 12 mm diameter sleeve."""
        for name, (_, d, _) in DESKS.items():
            points = np.unique(triangles(name, 0).reshape(-1, 3), axis=0)
            for x in ((-.349, .349) if name == "ton_regie" else (0,)):
                for end in ((x+.048, 1.147, .16-d-.044), (x+.24, .91, .16-d-.10)):
                    distance = np.linalg.norm(points-end, axis=1)
                    self.assertEqual(np.count_nonzero(abs(distance-.006) < 1e-7), 6)


if __name__ == "__main__":
    unittest.main()
