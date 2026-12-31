"""Fit the actual base contours to the installed worktops, including mixed LODs."""

from collections import Counter
from math import cos, sin
from pathlib import Path
import subprocess
import sys
import unittest

import numpy as np
from shapely import MultiPoint, box, intersects, polygons, union_all

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from tests.building_surfaces import triangles


def worktop(name, lod, footprint):
    """Find the highest supporting triangles under the device, ignoring distant cable ports."""
    faces = triangles(name, lod)
    a, b, c = faces.transpose(1, 0, 2)
    faces = faces[np.cross(b-a, c-a)[:, 1] > 1e-10]
    patches = polygons(faces[:, :, [0, 2]])
    heights = faces[:, :, 1]
    top = heights[intersects(patches, footprint)].max()
    return top, union_all(patches[(abs(heights-top) < 1e-7).all(axis=1)])


def contact_area(device, x, z, yaw):
    """One hull encloses every foot in every LOD on these continuous flat tops."""
    contours = []
    for lod in range(3):
        points = triangles(device, lod).reshape(-1, 3)
        assert points[:, 1].min() == 0
        contours.append(points[points[:, 1] == 0][:, [0, 2]])
    local = np.vstack(contours) @ ((cos(yaw), -sin(yaw)), (sin(yaw), cos(yaw)))
    return MultiPoint(local + (x, z)).convex_hull


class StudioContacts(unittest.TestCase):
    def test_supports(self):
        samples = subprocess.check_output(["luajit", "tests/studio_placements.lua"], cwd=ROOT, text=True)
        counts = Counter()
        for line in samples.splitlines():
            device, name, *values = line.split("\t")
            lift, x, z, yaw, *size = map(float, values)
            counts[name] += 1
            with self.subTest(support=name, instance=counts[name]):
                footprint = contact_area(device, x, z, yaw)
                if size:
                    w, d = size
                    self.assertTrue(box(-w/2, -d/2, w/2, d/2).covers(footprint))
                    self.assertAlmostEqual(lift, 0)
                    continue
                for lod in range(3):
                    top, surface = worktop(name, lod, footprint)
                    self.assertTrue(surface.covers(footprint))
                    # The distant desk drops the 1 mm wood overlay.
                    allowance = .001 if name == "polizei_schreibtisch" and lod == 2 else 0
                    self.assertTrue(-1e-7 <= lift-top <= allowance+1e-7, (lod, lift-top))
        self.assertEqual(counts, {"19 Blackwater Boulevard": 2, "45 East Cut Avenue": 2,
                                  "moewenhof_kommode": 8, "polizei_schreibtisch": 3})


if __name__ == "__main__":
    unittest.main()
