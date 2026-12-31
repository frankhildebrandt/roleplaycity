"""Measure the shipped panels and ceiling mounts at the Speicher and Aftercut placements."""

from collections import Counter
from pathlib import Path
import subprocess
import sys
import unittest

import numpy as np
from shapely import MultiPoint, intersects, polygons, union_all

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tests.building_surfaces import triangles
from tests.speicher_acoustics import FIN, GRID, RIG

# Replay only the Aftercut mounting points so the prop tests also run without the club package.
PLACEMENTS = """
package.path = "./?/init.lua;" .. package.path
local Objects = require("engine.world.objects")
local world = Objects.new(48, function() return 0 end)
require("games.linden.placements.speicher")(world, {x=0, z=0})
local club = world:group({x=292, z=11965})
club:place("speicher_diffusor", {x=7, z=-10, lift=1.82, yaw=-90})
club:row("speicher_absorber", {x=-7, z=-9.28, count=4, dz=-1.5, lift=1.22, yaw=90})
for s=-1,1,2 do
    club:place("speicher_traverse", {z=-10+s*2.45, lift=3.75, yaw=s>0 and 180 or 0})
end
for _, item in ipairs(world.all) do
    local name = item.shape.id
    if name=="speicher_traverse" or name=="speicher_absorber" or name=="speicher_diffusor" then
        local b = Objects.volume(item, item.shape.bounds)
        assert(#item.shape.colliders == 0)
        for _, solid in ipairs(world.solids:at(item.x+24,item.z+24) or {}) do
            assert(solid.object ~= item)
        end
        print(name,item.x,item.y,item.z,item.c,item.s,item.scale,b.x,b.y,b.z,b.rx,b.h,b.rz)
    end
end
"""


def support(walls, axis, sign):
    """Keep the back skin within the existing 5–7 mm standoff, or the ceiling exactly flush."""
    a, b, c = walls.transpose(1, 0, 2)
    normal = np.cross(b-a, c-a)
    flat = sign*normal[:, axis] > .99999*np.linalg.norm(normal, axis=1)
    distance = walls[:, :, axis]
    margin = .00701 if axis == 2 else .000001
    flat &= (distance.min(axis=1) >= -margin) & (distance.max(axis=1) <= .000001)
    return union_all(polygons(np.delete(walls[flat], axis, axis=2)))


class Mounts(unittest.TestCase):
    def test_positions(self):
        rows = subprocess.check_output(["luajit", "-e", PLACEMENTS], cwd=ROOT, text=True).splitlines()
        for lod in range(3):
            walls = np.vstack([triangles("speicher_"+name, lod) for name in ("haus", "ausbau")])
            counts = Counter()
            for row in rows:
                name, *values = row.split()
                x, y, z, c, s, scale, bx, by, bz, rx, h, rz = map(float, values)
                club = z > 11900
                counts[club, name] += 1
                with self.subTest(asset=name, lod=lod, x=x, z=z):
                    vertices = triangles(name, lod).reshape(-1, 3)
                    matrix = np.array([[c, 0, -s], [0, scale, 0], [s, 0, c]])
                    placed = vertices @ matrix+(x, y, z)
                    bounds = [(bx-rx, by, bz-rz), (bx+rx, by+h, bz+rz)]
                    np.testing.assert_allclose([placed.min(0), placed.max(0)], bounds, atol=2e-6, rtol=0)
                    ceiling = name == RIG
                    axis = 1 if ceiling else 2
                    back = vertices[vertices[:, axis] == 0]
                    if ceiling:
                        self.assertAlmostEqual(y, 3.75 if club else 4.1)
                        for side in (-1, 1):
                            plate = np.unique(back[back[:, 0]*side > 0], axis=0)
                            np.testing.assert_allclose(plate.mean(0), [2.52*side, 0, 0], atol=2e-7)
                    if club:
                        if not ceiling:
                            self.assertAlmostEqual(abs(x-292), 7)
                            self.assertGreaterEqual(placed[:, 0].min(), 285)
                            self.assertLessEqual(placed[:, 0].max(), 299)
                        self.assertGreaterEqual(placed[:, 1].min(), 1.22)
                        self.assertLessEqual(placed[:, 1].max(), 3.75)
                    else:
                        local = (walls-(x, y, z)) @ matrix.T/scale
                        skin = support(local, axis, -1 if ceiling else 1)
                        mount = MultiPoint(np.delete(back*scale, axis, axis=1)).convex_hull
                        self.assertLess(mount.difference(skin).area, 1e-6)
                        if not ceiling:
                            # The booth sill and its trim have no colliders. Check their visible faces.
                            depth = local[:, :, 2]
                            trim = (np.ptp(depth, axis=1) < 1e-6) & (depth[:, 0] > 0)
                            trim &= depth[:, 0] < vertices[:, 2].max()*scale
                            self.assertFalse(intersects(mount, polygons(local[trim, :, :2])).any(),
                                             "Window trim projects into the acoustic panel")
            self.assertEqual(counts, {(False, FIN): 19, (False, GRID): 2, (False, RIG): 2,
                                      (True, FIN): 4, (True, GRID): 1, (True, RIG): 2})


if __name__ == "__main__":
    unittest.main()
