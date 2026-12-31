"""Bent walnut tray. Turn the whole lip from the flat base, with no overlapping panels."""

from random import Random

import greenware as gw
import numpy as np
from greenware.geom import profile_rounded_rect
from PIL import Image, ImageDraw

import schrift
from oberflaechen import timber
from spuren import tide

SIZE = (440, 300)


def lacquer():
    """Darken the bend, scuff the left setting and wear through the enamel at the grips."""
    image = Image.fromarray(timber()).resize(SIZE, Image.Resampling.BICUBIC)
    finish = Image.new("RGB", SIZE, (255, 110, 0))
    d = ImageDraw.Draw(image, "RGBA")
    orm = ImageDraw.Draw(finish)
    for inset, colour, width, surface in (
        (0, "#102F2A", 18, (255, 78, 0)), (2, "#226050", 9, (255, 75, 0)),
        (4, schrift.GOLD, 2, (255, 75, 190)), (12, schrift.PINE, 5, (238, 92, 0)),
        (18, (44, 21, 14, 85), 4, (209, 113, 0)), (22, (44, 21, 14, 45), 3, (236, 119, 0)),
    ):
        border = (inset, inset, 439 - inset, 299 - inset)
        d.rounded_rectangle(border, radius=46 - inset, outline=colour, width=width)
        orm.rounded_rectangle(border, radius=46 - inset, outline=surface, width=width)
    tide(d, 129, 154, 54, (51, 24, 15, 103), start=-60, stop=246, width=4)
    tide(orm, 129, 154, 54, (247, 179, 0), start=-60, stop=246, width=4)
    tide(d, 129, 154, 50, (242, 180, 122, 85), start=65, stop=263, width=2)
    tide(d, 144, 138, 52, (233, 176, 116, 65), start=-130, stop=99, width=3)
    rng = Random(23)
    for _ in range(58):
        x, y = rng.randrange(61, 190), rng.randrange(89, 205)
        scratch = (x, y, x + rng.randrange(4, 33), y + rng.randrange(-8, 3))
        d.line(scratch, (249, 188, 130, 88))
        orm.line(scratch, (241, 161, 0))
    for cx, cy in ((5, 120), (434, 183), (105, 294)):
        for _ in range(42):
            u, v = rng.randint(-4, 5), rng.gauss(0, 15)
            x, y = (cx + v, cy + u) if cy > 280 else (cx + u, cy + v)
            chip = (x - 1, y - 1, x + 1, y + 1)
            d.ellipse(chip, rng.choice(("#BB7844", "#825131", "#DEA562")))
            orm.ellipse(chip, (232, 179, 0))
    return image, finish


def grain():
    """A low relief across the walnut. Keep the lacquered rim smooth."""
    wood = Image.fromarray(timber()).convert("L").resize((220, 150))
    height = np.asarray(wood, dtype=float) / 255
    dy, dx = np.gradient(height)
    normal = np.dstack((-dx, dy, np.ones_like(dx)))
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    result = Image.fromarray(np.rint(127.5 + 127.5 * normal).astype("uint8"))
    ImageDraw.Draw(result).rounded_rectangle((0, 0, 219, 149), radius=23, outline=(128, 128, 255), width=10)
    return result


def tray(profile, steps):
    """The rim and the recessed 9 mm deck keep the same footprint and height at distance."""
    points, faces = [], []
    for inset, height in profile:
        ring = profile_rounded_rect(440 - 2 * inset, 300 - 2 * inset, 46 - inset, corner_steps=steps)
        points.extend((x, y, height) for x, y in ring)
    n = len(ring)
    end = len(points)
    for i in range(end - n):
        j = i + 1 if (i + 1) % n else i + 1 - n
        faces.extend(((i, j, j + n), (i, j + n, i + n)))
    points.append((0, 0, 9))
    for i in range(n):
        faces.append((end, end - n + i, end - n + (i + 1) % n))
    points.extend(points[:n])
    for i in range(1, n - 1):
        faces.append((end + 1, end + 2 + i, end + 1 + i))
    points = np.array(points)
    uv = points[:, :2] / (440, -300) + 0.5
    uv[-n:] = (0.5, 0.05)
    return gw.mesh(points / 1000, faces, uv0=uv, crease_deg=36)


def linde_tablett(k):
    image, finish = lacquer()
    k.texture("lack", image, finish=finish, normal=grain())
    full = [(18, 0), (5, 14), (0, 26), (1, 30), (7, 32), (11, 28), (17, 14), (25, 9)]
    k.put("lack", tray(full, 5), (0, 0, 0), "fine")
    k.put("lack", tray([(18, 0), (0, 28), (7, 32), (25, 9)], 2), (0, 0, 0), "middle")
    k.put("lack", tray([(18, 0), (0, 32), (25, 9)], 1), (0, 0, 0), "distant")
