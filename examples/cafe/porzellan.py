"""Two settings of the same cup, with a single material from foot to lip."""

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from formen import sheet
from spuren import porcelain, response


def glazed(part, uv):
    return gw.mesh(part.positions, part.indices, normals=part.normals, uv0=uv / (512, 256))


def saucer(group, sides):
    """The foot rests on the flat 11 mm well. The teaspoon sits on the wider ledge."""
    profile = [(0.053, 0), (0.085, 0.007), (0.100, 0.017), (0.099, 0.022), (0.096, 0.024),
               (0.066, 0.024), (0.053, 0.011)]
    if group != "fine":
        profile = [(0.053, 0), (0.100, 0.021), (0.053, 0.011)]
    plate = gw.draw(gw.revolve(profile, sides=sides, crease_deg=38))
    uv = plate.positions[:, :2] * (1120, -1120) + (120, 128)
    uv[plate.normals[:, 2] < 0] = (120, 55)
    return glazed(plate, uv)


def bowl(group, sides, empty):
    """Stretch the radial print down the open cup, keeping the outer glaze separate."""
    outline = {
        "fine": [(0.027, 0.011), (0.030, 0.015), (0.030, 0.022), (0.047, 0.036),
                 (0.057, 0.053), (0.062, 0.075), (0.062, 0.101), (0.0615, 0.103), (0.060, 0.105)],
        "middle": [(0.027, 0.011), (0.030, 0.022), (0.055, 0.047), (0.062, 0.075), (0.062, 0.105)],
        "distant": [(0.027, 0.011), (0.055, 0.047), (0.062, 0.105)],
    }[group]
    outline += [(0.056, 0.105), (0.054, 0.101)]
    if empty:
        if group == "fine":
            outline += [(0.053, 0.072), (0.046, 0.051), (0.032, 0.035)]
        outline.append((0.021, 0.031))
    cup = gw.draw(gw.revolve(outline, sides=sides, crease_deg=38))
    xy, z = cup.positions[:, :2], cup.positions[:, 2]
    outside = (xy * cup.normals[:, :2]).sum(axis=1) > 0
    outside |= z < 0.025
    radius = np.linalg.norm(xy, axis=1)
    distance = np.interp(z, (0.031, 0.101, 0.105), (26, 99, 108))
    uv = (xy * (distance / radius)[:, None]) * (1, -1) + (360, 128)
    uv[outside, 0] = 496
    uv[outside, 1] = 224 - 2090 * z[outside]
    return glazed(cup, uv)


def handle(group):
    path = [(0.060, 0, 0.086), (0.075, 0, 0.089), (0.082, 0, 0.089), (0.088, 0, 0.086),
            (0.091, 0, 0.080), (0.092, 0, 0.073), (0.090, 0, 0.064), (0.083, 0, 0.055),
            (0.074, 0, 0.049), (0.064, 0, 0.047), (0.0535, 0, 0.051)]
    sides = {"fine": 8, "middle": 5, "distant": 4}[group]
    if group != "fine":
        path = [path[i] for i in (0, 3, 5, 8, 10)]
    loop = gw.draw(gw.sweep(profile_circle(0.0065, sides=sides), path, crease_deg=75))
    return glazed(loop, np.full_like(loop.uv0, (496, 68)))


def teaspoon(k):
    """Stamp a shallow bowl into the brass. Each station gives x, half-width, lift and curl in mm."""
    ribs = [(-51, 1, 0.6, 0), (-48, 3.8, 0, 0.2), (-40, 4, 0, 0.2), (-14, 2, 0.2, 0.1),
            (17, 2, 2, 0.4), (24, 6, 1.2, 2), (31, 8.5, 0, 3.6), (38, 9, 0, 3.9),
            (44, 7.5, 1, 2.5), (49, 3.5, 2.8, 0.8), (50, 1, 3.4, 0.2)]
    points, uv = [], []
    for side in (-1, 0, 1):
        for x, width, lift, curl in ribs:
            points.append((x / 1000, side * width / 1000, (1.3 + lift + abs(side) * curl) / 1000))
            uv.append((496 / 512, (235 + side * width) / 256))
    k.put("glasur", sheet(points, uv, len(ribs), 0.0013, 58), (0, -0.076, 0.024), "fine")


def setting(k, empty):
    image = porcelain(empty)
    k.texture("glasur", image, finish=response(image, empty))
    at = (-0.012, 0.008, 0) if empty else (0, 0, 0)
    for group, sides in (("fine", 24), ("middle", 14), ("distant", 8)):
        k.put("glasur", saucer(group, sides), (0, 0, 0), group)
        k.put("glasur", gw.join(bowl(group, sides, empty), handle(group)), at, group)
    if not empty:
        teaspoon(k)


def cappuccino(k):
    setting(k, False)


def linde_tasse_leer(k):
    setting(k, True)
