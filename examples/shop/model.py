"""Centred Greenware parts in metres. X east, Y into the shop, Z up."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle, rounded_path

from examples.glow import unwrap

NAVY = "#16374A"
BLUE = "#20536A"
SEA = "#27858A"
FOAM = "#97D5C9"
CREAM = "#FFF0CB"
WHITE = "#FFFAE9"
GOLD = "#F5BC52"
BRASS = "#C88D47"
RED = "#DE4934"
CORAL = "#FF8050"
RUST = "#913D2E"
OAK = "#DD9E61"
BEECH = "#F4C789"
WOOD = "#AB653D"
NUT = "#643D30"
INK = "#182B35"
METAL = "#98ADAE"


def light(strength):
    """Mark a material for bake.py, which lets the packed texture shine through."""
    return {"glow": "#FFFFFF", "glow_strength": strength} if strength else {}


class Model:
    def __init__(self):
        self.asset = gw.Asset("shop")
        self.colours = {}
        self.groups = set()

    def add(self, colour, shape, at=(0, 0, 0), group="body", turn=None):
        if colour not in self.colours:
            name = f"paint_{len(self.colours)}"
            paint, strength = unwrap(colour)
            self.asset.material(name, base_color=paint, metallic=0, roughness=1, **light(strength))
            self.colours[colour] = name
        self.groups.add(group)
        self.asset.part(shape, at=at, material=self.colours[colour], group=group, turn=turn)

    def paint(self, name, image):
        image, strength = unwrap(image)
        self.asset.material(name, base_color="#FFFFFF", base_map=image, metallic=0, roughness=1, **light(strength))
        self.colours[name] = name

    def box(self, colour, at, size, group="body", edge=0, turn=None):
        shape = gw.box(*size)
        if edge:
            shape = gw.bevel(shape, width=edge, segments=1)
        self.add(colour, shape, at, group, turn)

    def eased(self, colour, at, size, edge):
        """Keep the original footprint and use flat edges outside the close view."""
        self.box(colour, at, size, "fine", edge=edge)
        self.box(colour, at, size, "plain")

    def disc(self, colour, at, radius, length, group="body", axis="z", sides=12):
        start = list(at)
        start["xyz".index(axis)] -= length / 2
        self.add(colour, gw.cylinder(radius, length, axis="+" + axis, sides=sides), start, group)

    def lathe(self, colour, at, profile, group="body", sides=16):
        self.add(colour, gw.revolve(profile, sides=sides, crease_deg=40), at, group)

    def tube(self, colour, path, radius, group="body", bend=0, sides=6):
        if bend:
            path = rounded_path(path, radius=bend, steps=3)
        self.add(colour, gw.sweep(profile_circle(radius, sides=sides), path), group=group)

    def oval(self, colour, at, radii, group="body", turn=None, sides=8):
        self.add(colour, gw.ellipsoid(*radii, rings=4, segments=sides), at, group, turn)

    def print(self, name, at, width, height, group="detail", turn=None, circle=False):
        points = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        if circle:
            points = [(cos(i * tau / 32), sin(i * tau / 32)) for i in range(32)]
        face = gw.mesh([(x * width / 2, 0, z * height / 2) for x, z in points],
                       [(0, i, i + 1) for i in range(1, len(points) - 1)],
                       uv0=[((1 + x) / 2, (1 - z) / 2) for x, z in points])
        self.add(name, face, at, group, turn)

    def facing(self, name, colour, at, width, height, turn=None):
        """Close a box face with either its print or the distant solid finish."""
        self.print(name, at, width, height, "detail", turn)
        self.print(colour, at, width, height, "far", turn)

    def solid(self, name, at, size):
        self.asset.collider(gw.box(*size), name=name, at=at)

    def finish(self):
        rules = {"fine": gw.drop(1), "detail": gw.drop(2), "plain": gw.show_from(1),
                 "mid": gw.show_from(1, until=2), "far": gw.show_from(2)}
        self.asset.levels(count=3, **{k: v for k, v in rules.items() if k in self.groups})
        return self.asset
