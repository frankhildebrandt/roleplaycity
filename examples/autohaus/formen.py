"""Centred Greenware shapes. Author in metres, Z up, with the entrance facing -Y."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle, profile_rounded_rect, transform_mesh

PAINT = {
    "ink": "#142b3a", "navy": "#163f50", "petrol": "#0b5c66", "lagoon": "#06858a",
    "turquoise": "#3bb9b4", "foam": "#9cddd1", "mist": "#d2ebe1", "ice": "#e6f4f1",
    "white": "#fff9e8", "cream": "#f6e8cd", "stone": "#dbcdb5", "sand": "#c4af92",
    "gold": "#ffb43b", "honey": "#e88925", "lemon": "#ffe499", "clay": "#c55a38",
    "cedar": "#ae6035", "oak": "#d99352", "ash": "#efb572", "walnut": "#693e30",
    "coral": "#f65337", "poppy": "#d8372a", "wine": "#8f2722", "peach": "#ff8860",
    "black": "#101d26", "rubber": "#24303a", "graphite": "#3b4a57", "slate": "#536a75",
    "steel": "#839eaa", "silver": "#b3c9cc", "chrome": "#e5f4ed", "glass": "#386374",
    "leaf": "#548553", "lime": "#a7bd53", "spruce": "#236355", "reed": "#d3d376",
}


def foot(at, length, axis):
    p = list(at)
    p["xyz".index(axis[1])] -= length * (.5 if axis[0] == "+" else -.5)
    return p


class Model:
    def __init__(self, lod):
        self.lod = lod
        self.parts = []
        self.images = {}
        self.maps = {}
        self.finishes = {}
        self.colliders = {}

    def add(self, paint, shape, at=None, turn=None):
        mesh = gw.draw(shape)
        p, i, n, uv = transform_mesh(mesh.positions, mesh.indices, normals=mesh.normals,
                                    uv0=mesh.uv0, at=at, turn=turn)
        self.parts.append((paint, p, i, n, uv))

    def solid(self, name, at, size):
        if not self.lod:
            self.colliders[name] = gw.draw(gw.box(*size, at=at))

    def box(self, paint, at, size, bevel=0, turn=None):
        shape = gw.box(*size)
        if bevel and not self.lod:
            shape = gw.bevel(shape, bevel, segments=1)
        self.add(paint, shape, at, turn)

    def slab(self, paint, at, size, radius, turn=None, *, bevel=0):
        """Extrude a rounded XY footprint, optionally rolling both rims in close-up."""
        w, d, h = size
        steps = (3 if bevel else 5, 2, 1)[self.lod]
        outline = profile_rounded_rect(w, d, radius, corner_steps=steps)
        shape = gw.loft([outline], h, at=(0, 0, -h/2), crease_deg=55)
        if bevel and not self.lod:
            shape = gw.bevel(shape, bevel, segments=2)
        self.add(paint, shape, at, turn)

    def disc(self, paint, at, radius, length, axis="+z", sides=20):
        count = (sides, max(8, sides//2), max(6, sides//4))[self.lod]
        self.add(paint, gw.cylinder(radius, length, axis=axis, sides=count), foot(at, length, axis))

    def lathe(self, paint, at, profile, axis="+z", sides=24):
        count = (sides, max(8, sides//2), max(6, sides//4))[self.lod]
        self.add(paint, gw.revolve(profile, sides=count, axis=axis, crease_deg=44), at)

    def rail(self, paint, path, radius, sides=6):
        self.add(paint, gw.sweep(profile_circle(radius, sides=sides), path))

    def ring(self, paint, at, outer, inner=0, turn=None, sides=32):
        """A flat annulus or disc for flush inlays, locally facing up."""
        n = (sides, max(8, sides//2), max(6, sides//4))[self.lod]
        points = [(cos(tau*i/n), sin(tau*i/n)) for i in range(n)]
        if inner:
            vertices = [(r*x, r*y, 0) for r in (outer, inner) for x, y in points]
            faces = []
            for i in range(n):
                j = (i+1) % n
                faces += [(i, j, j+n), (i, j+n, i+n)]
        else:
            vertices = [(outer*x, outer*y, 0) for x, y in points]
            faces = [(0, i, i+1) for i in range(1, n-1)]
        self.add(paint, gw.mesh(vertices, faces), at, turn)

    def panel(self, paint, at, width, height, turn=None, repeat=(1, 1), row=None):
        """UV0 starts at the top left of an upright, south-facing print."""
        x, z = width/2, height/2
        u, v = repeat
        top = 0
        if row:
            index, count = row
            top, v = index/count, (index+1)/count
        quad = gw.mesh([(-x, 0, -z), (x, 0, -z), (x, 0, z), (-x, 0, z)],
                       [(0, 1, 2), (0, 2, 3)], uv0=[(0, v), (u, v), (u, top), (0, top)])
        self.add(paint, quad, at, turn)
