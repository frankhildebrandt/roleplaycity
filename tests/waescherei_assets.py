"""Measure the shipped laundry meshes at their real Lua placements, without a graphics context."""

import subprocess
import sys
import unittest
from dataclasses import dataclass
from functools import cache
from itertools import product
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT), str(ROOT / "scripts")]

from objects.geometry import surface
from objects.glb import Source
from tests.building_surfaces import layers

BENCH = "restaurant_arbeitstisch"
BOARD = "waescherei_buegeltisch"
COUNTER = "waescherei_theke"
SUPPORTS = {
    "waescherei_fundsocke": COUNTER, "waescherei_paket": None,
    "waescherei_buegeltuch": BOARD, "waescherei_kleiderbuegel": BOARD,
    "waescherei_waschpulver": BENCH, "waescherei_pulverspur": BENCH,
    "waescherei_fleckbuerste": BENCH, "waescherei_kantenblech": BENCH,
}
EPS = 1e-6


@cache
def meshes(name):
    """Read indexed triangles, including the bevels omitted by collision boxes."""
    model = Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())
    levels = []
    for mesh in model.doc["meshes"]:
        triangles = []
        for batch in mesh["primitives"]:
            points, indices = surface(model, batch)
            faces = np.array(indices).reshape(-1, 3)
            vertices = np.array(points)[faces]
            a, b, c = vertices.transpose(1, 0, 2)
            normal = np.array(model.read(batch["attributes"]["NORMAL"], "NORMAL"))[faces].sum(axis=1)
            assert (np.sum(np.cross(b-a, c-a)*normal, axis=1) > 0).all(), (name, mesh["name"])
            triangles.append(vertices)
        levels.append(np.vstack(triangles))
    assert len(levels) == 3
    return levels


@dataclass
class Item:
    name: str
    origin: np.ndarray
    c: float
    s: float
    low: np.ndarray
    high: np.ndarray

    def triangles(self, lod):
        turn = [(self.c, 0, -self.s), (0, 1, 0), (self.s, 0, self.c)]
        return meshes(self.name)[lod] @ turn + self.origin


def placements():
    """Let the production group apply all rotations, offsets and the 18 mm floor."""
    script = """
        package.path = "./?.lua;./?/init.lua;" .. package.path
        local Objects = require("engine.world.objects")
        local objects = Objects.new(48, function() return 0 end)
        require("games.linden.placements.waescherei")(objects, {x=0, z=0})
        for _, item in ipairs(objects.all) do
            local b = Objects.volume(item, item.shape.bounds)
            print(item.shape.id, item.x, item.y, item.z, item.c, item.s,
                  b.x-b.rx, b.y, b.z-b.rz, b.x+b.rx, b.y+b.h, b.z+b.rz)
        end
    """
    lines = subprocess.check_output(["luajit", "-e", script], cwd=ROOT, text=True)
    for line in lines.splitlines():
        name, *values = line.split()
        v = np.array(values, float)
        yield Item(name, v[:3], v[3], v[4], v[5:8], v[8:])


def panel(triangles, axis, coordinate):
    """Isolate a planar support from the tall splashback, lower shelves and chamfers."""
    faces = triangles[(abs(triangles[:, :, axis] - coordinate) < EPS).all(axis=1)]
    assert len(faces), (axis, coordinate)
    return faces.min(axis=(0, 1)), faces.max(axis=(0, 1))


class WindowSills(unittest.TestCase):
    def test_partition(self):
        """Check the shared cap and both oak lips from the shop and the washroom."""
        for lod in range(3):
            for side, front in ((-1, "-x"), (1, "+x")):
                x = 1.85 + side*.16
                probes = [("+y", (1.85 + side*.105, .92, -1.7))]
                if lod < 2:
                    probes.extend([("+y", (x, .92, -1.7)), ("-y", (x, .838, -1.7)),
                                   (front, (1.85 + side*.195, .87, -1.7)),
                                   ("+z", (x, .87, -.46)), ("-z", (x, .87, -3.07))])
                for face, point in probes:
                    with self.subTest(lod=lod, face=face, point=point):
                        self.assertEqual(layers("waescherei_ausbau", lod, face, point, .001), 1)

    def test_single_surface(self):
        """Probe both reveals and projecting lips along the outward normal of each window."""
        windows = [(-5.29, .98, -11.5, 0, -1), (-1.755, 2.15, -11.5, 0, -1),
                   (5.48, 1.22, -11.5, 0, -1)]
        for side in (-1, 1):
            windows.extend([(side*4.46, .62, 0, 0, 1), (side*7.56, 1.23, -1.9, side, 0),
                            (side*7.56, 1.14, -9.225, side, 0)])
        for x, y, z, nx, nz in windows:
            for lod in range(3):
                offsets = (-.13, .14, -.19, .19) if lod < 2 else (-.13, .14)
                for d in offsets:
                    point = (x + d*nx, y, z + d*nz)
                    with self.subTest(lod=lod, point=point):
                        self.assertEqual(layers("waescherei_haus", lod, "+y", point, .001), 1)


class Workplaces(unittest.TestCase):
    def test_details(self):
        items = list(placements())
        tables = {i.name: i for i in items if i.name in (BOARD, BENCH, COUNTER)}
        props = [i for i in items if i.name in SUPPORTS]
        self.assertCountEqual([i.name for i in props], [*SUPPORTS, "waescherei_paket"])
        for prop in props:
            table = tables[SUPPORTS[prop.name] or (BOARD if prop.origin[0] > 0 else COUNTER)]
            with self.subTest(prop=prop.name, table=table.name):
                for other in items:
                    if other is prop or other is table or other.name in ("waescherei_haus", "waescherei_ausbau"):
                        continue
                    gap = np.maximum(prop.low-other.high, other.low-prop.high)
                    self.assertGreater(gap.max(), 0, other.name)
                for furniture, detail in product(range(3), repeat=2):
                    with self.subTest(furniture=furniture, detail=detail):
                        self.check_contact(table, prop, furniture, detail)

    def check_contact(self, table, prop, furniture, detail):
        """A small prop and its supporting furniture can change LOD independently."""
        triangles = table.triangles(furniture)
        faces = prop.triangles(detail)
        points = faces.reshape(-1, 3)
        if prop.name == "waescherei_kantenblech":
            plane = table.origin[0] - .44
            low, high = panel(triangles, 0, plane)
            self.assertAlmostEqual(points[:, 0].max(), plane, delta=EPS)
            self.assertTrue(((points[:, 1:] >= low[1:]) & (points[:, 1:] <= high[1:])).all())
            return
        y = table.origin[1] + (1.04 if table.name == COUNTER else .92)
        low, high = panel(triangles, 1, y)
        if prop.name == "waescherei_buegeltuch":
            edge = triangles[:, :, 2].max()
            self.assertTrue((points[points[:, 1] < y-EPS, 2] > edge).all())
            self.assertLess(points[:, 1].min(), y-.2)
            end = np.roll(faces, 1, axis=1).reshape(-1, 3)
            crossing = (points[:, 2]-edge)*(end[:, 2]-edge) < 0
            start = points[crossing]
            delta = end[crossing] - start
            height = start[:, 1] + (edge-start[:, 2])*delta[:, 1]/delta[:, 2]
            self.assertGreaterEqual(height.min(), y-EPS)
            points = points[points[:, 2] <= high[2]+EPS]
        self.assertAlmostEqual(points[:, 1].min(), y, delta=EPS)
        self.assertTrue((points[:, (0, 2)] >= low[[0, 2]]-EPS).all())
        self.assertTrue((points[:, (0, 2)] <= high[[0, 2]]+EPS).all())
        if table.name == BENCH:
            self.assertLess(points[:, 0].max(), table.origin[0]+.3725)


if __name__ == "__main__":
    unittest.main()
