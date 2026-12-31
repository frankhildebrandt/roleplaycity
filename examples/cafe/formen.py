"""Centred construction primitives. Metres, Z up, shopfront facing south (-Y)."""

from math import cos, sin, tau

from greenware import (
    Asset,
    bevel,
    box,
    cylinder,
    drop,
    ellipsoid,
    mesh,
    revolve,
    show_from,
    simplify,
    sweep,
)
from greenware.geom import profile_circle, rounded_path

TINTS = {
    "tanne": "#174A3C",
    "gruen": "#246451",
    "salbei": "#84A584",
    "eibe": "#0F342F",
    "tinte": "#222F30",
    "messing": "#D5A361",
    "gold": "#F3CC86",
    "creme": "#F9E6BF",
    "milch": "#FFF6DC",
    "kohle": "#252025",
    "nuss": "#66392A",
    "kirsche": "#994E33",
    "eiche": "#CA884D",
    "leder": "#AF4D31",
    "ton": "#CF7149",
    "rost": "#963D28",
    "putz": "#EED8B4",
    "minze": "#C3D7BA",
    "laub": "#56833B",
    "linde": "#98B952",
    "wald": "#255635",
    "orange": "#F59625",
    "rot": "#DF4230",
    "rosa": "#FF926F",
    "lachs": "#FFAB91",
    "koralle": "#FA5841",
    "aprikose": "#FFB042",
    "kalk": "#F4DFC0",
    "bordeaux": "#7D2832",
    "blau": "#305860",
}


def sheet(points, uv, width, thickness, crease):
    """Close a bent rectangular grid with a matching underside and a narrow edge."""
    n = len(points)
    faces = []
    for i in range(n - width):
        if (i + 1) % width:
            faces.extend(((i, i + 1, i + width), (i + 1, i + width + 1, i + width)))
    faces += [(c + n, b + n, a + n) for a, b, c in faces]
    edge = [*range(width), *range(2 * width - 1, n, width),
            *range(n - 2, n - width, -1), *range(n - width, 0, -width)]
    for a, b in zip(edge, edge[1:] + edge[:1]):
        faces.extend(((a, a + n, b), (b, a + n, b + n)))
    underside = [(x, y, z - thickness) for x, y, z in points]
    return mesh(points + underside, faces, uv0=uv * 2, crease_deg=crease)


class Werk:
    def __init__(self, name):
        self.model = Asset(name)
        self.materials = set()
        self.groups = set()

    def texture(self, name, image, *, roughness=1, finish=None, normal=None):
        """A packed finish controls occlusion, roughness and metal on the same UVs as the print."""
        self.model.material(name, base_color="#FFFFFF", base_map=image, roughness=roughness,
                            metallic=1 if finish is not None else 0, mr_map=finish,
                            occlusion_map=finish, normal_map=normal)
        self.materials.add(name)

    def put(self, name, shape, at, group="body", turn=None):
        if name not in self.materials:
            self.model.material(name, base_color=TINTS.get(name, name), roughness=1, metallic=0)
            self.materials.add(name)
        self.groups.add(group)
        return self.model.part(shape, material=name, group=group, at=at, turn=turn)

    def block(self, name, at, size, edge=0, group="body", turn=None):
        shape = box(*size)
        if edge:
            shape = bevel(shape, width=edge, segments=1)
        return self.put(name, shape, at, group, turn)

    def disc(self, name, at, r, h, group="body", axis="+z", sides=20):
        foot = list(at)
        foot["xyz".index(axis[1])] -= h / 2
        return self.put(name, cylinder(r, h, axis=axis, sides=sides), foot, group)

    def lathe(self, name, at, line, group="body", sides=24):
        return self.put(name, revolve(line, sides=sides, crease_deg=38), at, group)

    def oval(self, name, at, radii, group="body", turn=None, n=10):
        return self.put(name, ellipsoid(*radii, rings=5, segments=n), at, group, turn)

    def rail(self, name, path, r, group="body", bend=0, sides=8):
        if bend:
            path = rounded_path(path, radius=bend, steps=4)
        section = profile_circle(r, sides=sides)
        return self.put(name, sweep(section, path), (0, 0, 0), group)

    def print(self, name, at, width, height, group="body", turn=None, circle=False, tiles=(1, 1)):
        if circle:
            points = [(cos(i * tau / 48), sin(i * tau / 48)) for i in range(48)]
        else:
            points = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        shape = mesh(
            [(x * width / 2, 0, z * height / 2) for x, z in points],
            [(0, i, i + 1) for i in range(1, len(points) - 1)],
            uv0=[((1 + x) * tiles[0] / 2, (1 - z) * tiles[1] / 2) for x, z in points],
        )
        self.put(name, shape, at, group, turn)

    def solid(self, name, at, size):
        self.model.collider(box(*size), name=name, at=at)

    def build(self):
        rules = {
            "body": simplify(0.34, error=0.07),
            "fine": drop(1),
            "near": drop(2),
            "middle": show_from(1, until=2),
            "distant": show_from(2),
        }
        if "fine" not in self.groups:
            rules.update(near=drop(1), distant=show_from(1))
        self.model.levels(count=3, **{k: v for k, v in rules.items() if k in self.groups})
        return self.model
