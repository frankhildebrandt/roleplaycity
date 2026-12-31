"""Section and support checks on the actual beer glass loaded by the game."""

from math import atan2, cos, hypot, tau
from pathlib import Path
import unittest

from scripts.objects.geometry import triangles
from scripts.objects.glb import Source
from scripts.objects.materials import THIN_GLASS
from scripts.objects.transform import instances

ASSETS = Path(__file__).resolve().parents[2] / "assets/objects"


def section(faces):
    """Reduce lathed surfaces to (height, radius) in millimetres."""
    return {(round(1000 * y, 3), round(1000 * hypot(x, z), 3))
            for face in faces for x, y, z, *_ in face}


class DraughtTest(unittest.TestCase):
    def test_guest_ledge(self):
        """Check the support plane used by the Ropewalk placement against each counter mesh."""
        source = Source((ASSETS / "kneipe_tresen/model.glb").read_bytes())
        for lod, mesh, transform in instances(source):
            with self.subTest(lod=lod):
                faces = triangles(source, mesh["primitives"][0], transform, textured=True)
                top = [face for face in faces if all(abs(v[1] - .810) < 1e-6 and v[4] > .99 for v in face)]
                corners = {(round(v[0], 5), round(v[2], 5)) for face in top for v in face}
                self.assertEqual(corners, {(x, z) for x in (-.90, .90) for z in (-.45, .45)})

    def test_fill(self):
        source = Source((ASSETS / "kneipe_pils/model.glb").read_bytes())
        for lod, mesh, transform in instances(source):
            with self.subTest(lod=lod):
                solid, shell = mesh["primitives"]
                glass = source.element("materials", shell["material"])
                self.assertEqual((glass["name"], glass["alphaMode"]), (THIN_GLASS, "BLEND"))
                self.assertFalse(glass["doubleSided"])
                self.assertNotIn("TEXCOORD_0", shell["attributes"])
                wall = list(triangles(source, shell, transform, textured=False))
                fill = list(triangles(source, solid, transform, textured=True))
                self.assertTrue(all(v[0]*v[3] + v[2]*v[5] > 0 for face in wall for v in face))
                self.assertLessEqual(len(fill) + len(wall), {"LOD0": 480, "LOD1": 140, "LOD2": 50}[lod])
                profile, drink = section(wall), section(fill)
                self.assertEqual((min(profile), max(profile)), ((18, 31), (169, 45)))
                self.assertEqual((min(drink), max(drink)), ((0, 32), (179, 37)))
                self.assertEqual(profile & drink, {(18, 31), (169, 45)})
                for y, radius in profile:
                    self.assertIn((y, round(radius - 2.2, 3)), drink)
                if lod == "LOD0":
                    self.check_print(fill, wall)

    def check_print(self, fill, wall):
        """The cutter follows the tapered polygon, including the edges between facets."""
        step = tau / len({v[:3] for face in wall for v in face if abs(v[1] - .018) < 1e-6})
        ink = {v[:3] for face in fill for v in face if .05801 < v[1] < .14499}
        self.assertGreaterEqual(len(ink), 14)
        for x, y, z in ink:
            radius = .034 + (y - .058) * .010 / .087
            offset = atan2(x, z) % step - step / 2
            gap = hypot(x, z) - radius * cos(step / 2) / cos(offset)
            self.assertTrue(0 < gap < .00015, gap)
