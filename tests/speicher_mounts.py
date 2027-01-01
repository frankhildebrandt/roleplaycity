"""Measure the shipped panels and ceiling mounts at the Speicher and Aftercut placements."""

from collections import Counter
from pathlib import Path
import subprocess
import sys
import unittest

import numpy as np
from shapely import MultiPoint, intersects, polygons, union_all

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.glb import Source
from tests.building_surfaces import triangles
from tests.speicher_acoustics import FIN, GRID, RIG, aperture, triangles as surfaces

PLACEMENTS = """
package.path = "./?/init.lua;" .. package.path
local Objects = require("engine.world.objects")
local world = Objects.new(48, function() return 0 end)
require("games.linden.placements.speicher")(world, {x=0, z=0})
require("games.linden.placements.seating")(world, {"kneipe_barhocker", "kneipe_polsterbank"})
local club = require("games.linden.klint.clubs.aftercut")
local origin = require("games.linden.klint.clubs.sites")["21 Civic Avenue"].origin
club.furnish(world:group(origin))
club.lights(function(x, y, z, _, colour)
    print("lamp", colour, origin.x+x, y, origin.z+z)
end)
for _, seat in ipairs(world.seats:at(origin.x+24, origin.z-10+24)) do
    if seat.object.shape.id=="kneipe_polsterbank" and seat.x<origin.x-6 then
        print("eye", seat.x, 1.27, seat.z)
    end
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


def transform(c, s, scale):
    """Apply the object's scaled yaw in the same frame as the Lua placement."""
    return np.array([[c, 0, -s], [0, scale, 0], [s, 0, c]])


def blocked(faces, lamp, eye):
    """Intersect the lamp-to-eye segment with both sides of every truss triangle."""
    a, b, c = faces.transpose(1, 0, 2)
    direction = eye-lamp
    p = np.cross(direction, c-a)
    q = np.cross(lamp-a, b-a)
    det = ((b-a)*p).sum(1)
    sign, area = np.sign(det), abs(det)
    u = sign*((lamp-a)*p).sum(1)
    v = sign*(q @ direction)
    depth = sign*(q*(c-a)).sum(1)
    return np.any((area > 1e-10) & (u >= 0) & (v >= 0) & (u+v <= area) & (depth > 0) & (depth < area))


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
    def setUp(self):
        self.rows, self.lamps, self.eyes = [], {}, []
        for line in subprocess.check_output(["luajit", "-e", PLACEMENTS], cwd=ROOT, text=True).splitlines():
            name, *values = line.split()
            if name == "lamp":
                self.lamps[int(values[0])] = np.array(values[1:], dtype=float)
            elif name == "eye":
                self.eyes.append(np.array(values, dtype=float))
            else:
                self.rows.append((name, tuple(map(float, values))))

    def test_lights(self):
        """Match both emitters to their lenses and keep the rear beam clear at all four west seats."""
        self.assertEqual(len(self.lamps), 5)
        self.assertEqual(len(self.eyes), 4)
        rig = Source((ROOT/"assets/objects"/RIG/"model.glb").read_bytes())
        for lod in range(3):
            parts = rig.doc["meshes"][lod]["primitives"]
            body, glass = (surfaces(rig, part, lod) for part in parts)
            axes = aperture(rig, parts, body, glass, lod)
            active = []
            for name, (x, y, z, c, s, scale, *_) in self.rows:
                if name != RIG or z < 11900:
                    continue
                matrix = transform(c, s, scale)
                faces = np.vstack((body, glass)) @ matrix + (x, y, z)
                for eye in self.eyes:
                    self.assertFalse(blocked(faces, self.lamps[0x89dbf5], eye), (lod, eye))
                for colour in axes.keys() & self.lamps.keys():
                    tip, normal = axes[colour]
                    delta = self.lamps[colour] - (tip @ matrix + (x, y, z))
                    axis = normal @ matrix / scale
                    if np.linalg.norm(np.cross(delta, axis)) < .001:
                        self.assertGreater(delta @ axis, 0)
                        active.append(colour)
            self.assertCountEqual(active, [0x89dbf5, 0xff7855])

    def test_positions(self):
        for lod in range(3):
            walls = np.vstack([triangles("speicher_"+name, lod) for name in ("haus", "ausbau")])
            counts = Counter()
            for name, values in self.rows:
                x, y, z, c, s, scale, bx, by, bz, rx, h, rz = values
                club = z > 11900
                counts[club, name] += 1
                with self.subTest(asset=name, lod=lod, x=x, z=z):
                    vertices = triangles(name, lod).reshape(-1, 3)
                    matrix = transform(c, s, scale)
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
