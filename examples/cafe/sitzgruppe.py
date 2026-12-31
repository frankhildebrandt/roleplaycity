"""Freestanding furniture with real clearances below and behind the seat."""

from math import cos, pi, sin

import greenware as gw
import numpy as np

from oberflaechen import upholstery, walnut
from stein import slab


def table(profile, sides):
    """Unfold the binding around the rim. Continue the planar marble down the bevel."""
    part = gw.draw(gw.revolve(np.array(profile) / 1000, sides=sides, crease_deg=48))
    corners = part.indices.ravel()
    xyz, normals = part.positions[corners], part.normals[corners]
    z = np.rint(1000 * xyz[:, 2])
    levels = z.reshape(-1, 3)
    low, high = levels.min(1).repeat(3), levels.max(1).repeat(3)
    uv = part.uv0[corners] * (1024, -12) + (0, 1142)
    backing = (low >= 693) & (high <= 718)
    uv[backing, 1] = 1112 - 22*np.linalg.norm(xyz[backing, :2], axis=1) - 0.19*(z[backing]-693)
    collar = (low == 117) | (low == 614)
    uv[collar, 1] = 1067 - 1.4 * (z[collar] - low[collar])
    brass = (low >= 718) & (high > 718) & (low < 756)
    uv[brass, 1] = 1080 - (z[brass] - 718) * 1.26
    stone = low >= 756
    xy = xyz[stone, :2]
    scale = 884 * (1 + (779 - z[stone]) / 539)
    uv[stone] = 512 + xy * scale[:, None] * (1, -1)
    normals[z == 779] = (0, 0, 1)
    indices = np.arange(len(corners)).reshape(-1, 3)
    return gw.mesh(xyz, indices, normals=normals, uv0=uv / (1024, 1152))


def bistrotisch(k):
    """Turn the foot, stem, backing, rolled brass and slab as one closed profile."""
    image, orm, normal = slab()
    k.texture("marmor", image, finish=orm, normal=normal)
    fine = [(303, 0), (303, 18), (297, 34), (248, 62), (134, 86), (122, 117), (122, 134),
            (72, 200), (53, 614), (66, 628), (110, 684), (222, 693), (503, 693), (503, 718),
            (539, 718), (550, 725), (552, 736), (551, 749), (544, 756), (539, 756),
            (539, 773), (533, 779)]
    middle = [(303, 0), (298, 40), (110, 100), (70, 200), (53, 620), (222, 693),
              (503, 693), (539, 718), (552, 736), (539, 756), (533, 779)]
    distant = [(303, 0), (72, 147), (53, 620), (222, 693), (552, 718), (539, 756), (533, 779)]
    for group, profile, sides in (("fine", fine, 48), ("middle", middle, 20), ("distant", distant, 16)):
        k.put("marmor", table(profile, sides), (0, 0, 0), group)
    k.solid("platte", (0, 0, 0.3895), (1.01, 1.01, 0.779))


def bugholzstuhl(k):
    k.texture("nuss", walnut())
    k.texture("gruen", upholstery())
    k.lathe("nuss", (0, 0, 0), [(0.244, 0.362), (0.252, 0.37), (0.252, 0.426), (0.248, 0.43)], "fine", sides=36)
    k.disc("messing", (0, 0, 0.426), 0.253, 0.011, "fine", sides=36)
    k.lathe("gruen", (0, 0, 0), [(0.229, 0.43), (0.24, 0.442), (0.242, 0.455),
                                (0.236, 0.467), (0.221, 0.474), (0.18, 0.478)], "fine", sides=36)
    for sign in (-1, 1):
        for end in (-1, 1):
            x, y = 0.199 * sign, 0.166 * end
            k.rail("nuss", [(x, y, 0.019), (0.148 * sign, 0.121 * end, 0.391)], 0.0256, "fine")
            k.disc("messing", (x, y, 0.021), 0.027, 0.042, "fine", sides=10)
        k.rail(
            "kirsche",
            [(0.16 * sign, 0.126, 0.379), (0.218 * sign, 0.147, 0.659), (0.222 * sign, 0.128, 0.781)],
            0.023,
            "fine",
        )
    k.lathe(
        "nuss",
        (0, 0, 0),
        [(0.218, 0.18), (0.237, 0.18), (0.237, 0.205), (0.218, 0.205), (0.218, 0.18)],
        "fine",
        32,
    )

    def back(r, h, steps):
        return [
            (r * cos(i * pi / steps), 0.116 + 0.108 * sin(i * pi / steps), h + r * sin(i * pi / steps))
            for i in range(steps + 1)
        ]

    for group, steps, sides in (("fine", 24, 10), ("middle", 12, 6), ("distant", 6, 4)):
        arch = [(0.224, 0.1, 0.414)] + back(0.224, 0.778, steps) + [(-0.224, 0.1, 0.414)]
        k.rail("nuss", arch, 0.027, group, sides=sides)
    for group, steps, sides in (("fine", 18, 8), ("middle", 8, 5)):
        inner = [(0.136, 0.186, 0.448)] + back(0.136, 0.699, steps) + [(-0.136, 0.186, 0.448)]
        k.rail("kirsche", inner, 0.017, group, sides=sides)
    for x in (-0.075, 0, 0.075):
        k.rail("messing", [(x, 0.204, 0.45), (x, 0.219, 0.787)], 0.008, "fine", sides=6)
    for group, n in (("middle", 20), ("distant", 10)):
        k.disc("nuss", (0, 0, 0.396), 0.252, 0.068, group, sides=n)
        k.disc("gruen", (0, 0, 0.454), 0.237, 0.048, group, sides=n)
        for x in (-1, 1):
            for y in (-1, 1):
                k.rail("nuss", [(0.199 * x, 0.166 * y, 0.006), (0.148 * x, 0.121 * y, 0.391)], 0.026, group, sides=5)
    k.solid("stuhl", (0, 0, 0.51), (0.50, 0.50, 1.02))
