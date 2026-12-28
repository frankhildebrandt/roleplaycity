"""28-inch road wheels, enamel mudguards and a fully enclosed chain."""

from functools import cache
from math import cos, pi, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle
from PIL import Image, ImageDraw

from examples.tontechnik.finishes import front
from .finishes import BRASS, CREAM, GOLD, INK, IRON, POPPY, RUBBER, SILVER, ZINC

AXLE = .555
RADIUS = .354


@cache
def tyre():
    """Reflective bead, cream sidewall and alternating tread blocks across the crown."""
    image = Image.new("RGB", (432, 64), RUBBER)
    d = ImageDraw.Draw(image)
    for y in (0, 63):
        s = 1 if y == 0 else -1
        for offset, colour, w in ((5, SILVER, 11), (11, IRON, 2), (17, "#E4C594", 8),
                                  (14, CREAM, 2), (22, "#414444", 2)):
            d.line((0, y+s*offset, 431, y+s*offset), colour, w)
        for x in range(-9, 432, 9):
            d.line((x, y+s*26, x+4, y+s*30), "#383A39", 2)
    return image


def spokes(m, x):
    """Lace each hub flange in opposing directions, keeping the middle of the wheel open."""
    n = 32 if m.fine else 12
    rim = profile_circle(.00165 if m.fine else .0027, sides=3)
    for i in range(n):
        angle = tau*(i+.22)/n
        s = 1 if i%2 else -1
        hub = angle + (.81 if i%4 < 2 else -.81)
        start = (x+.023*cos(hub), s*.031, RADIUS+.023*sin(hub))
        end = (x+.302*cos(angle), 0, RADIUS+.302*sin(angle))
        m.put(ZINC if s == 1 else SILVER, gw.sweep(rim, (start, end), crease_deg=45))
    m.disc(ZINC, (x, 0, RADIUS), .023, .087, "+y", 12)
    if m.fine:
        for s in (-1, 1):
            m.disc(SILVER, (x, s*.031, RADIUS), .029, .008, "+y", 16)
            m.disc(IRON, (x, s*.053, RADIUS), .012, .024, "+y", 6)
        for s in (-1, 1):
            m.oval("#F8A52D", (x+s*.225, 0, RADIUS+.046*s), (.016, .006, .038),
                   turn=(0, 11, 0), sides=6)


def mudguard(m, x, paint):
    start, arc = (-4, 134) if x < 0 else (-24, 164)
    profile = [(.364, -.028), (.374, -.018), (.377, 0), (.374, .018), (.364, .028),
               (.359, .023), (.368, 0), (.359, -.023), (.364, -.028)]
    if not m.fine:
        profile = [(.362, -.028), (.378, 0), (.362, .028), (.362, -.028)]
    m.put(paint, gw.revolve(profile, sides=m.sides(48), angle=arc, axis="+y",
                            at=(x, 0, RADIUS), turn=(0, start, 0), crease_deg=50))
    if m.fine:
        for s in (-1, 1):
            m.rail(ZINC, [(x, s*.042, RADIUS), (x-.362, s*.018, RADIUS+.067)],
                   .0036, sides=5)
        if x < 0:
            m.box(CREAM, (-.92, 0, .292), (.011, .06, .105), .005, (0, -10, 0))
            m.box(INK, (-.922, 0, .399), (.029, .059, .081), .009, (0, 8, 0))
            m.box(POPPY, (-.939, 0, .402), (.019, .046, .044), .006, (0, 8, 0))


def wheel(m, x, paint):
    centre = (x, 0, RADIUS)
    if m.near:
        profile = [(.298, 0), (.298, -.012), (.314, -.014), (.329, -.023),
                   (.345, -.018), (.354, 0), (.345, .018), (.329, .023),
                   (.314, .014), (.298, .012), (.298, 0)]
        if not m.fine:
            profile = [(.298, 0), (.32, -.021), (.354, 0), (.32, .021), (.298, 0)]
        m.put(tyre(), gw.revolve(profile, sides=m.sides(48), axis="+y", at=centre, crease_deg=68))
        spokes(m, x)
        mudguard(m, x, paint)
    else:
        section = [(.293, -.023), (.354, 0), (.293, .023), (.293, -.023)]
        m.put(RUBBER, gw.revolve(section, sides=12, axis="+y", at=centre))


@cache
def chain_art(paint):
    """Double pinstripes and a gull stamped into the lacquered chainguard."""
    image = Image.new("RGB", (320, 112), paint)
    d = ImageDraw.Draw(image)
    d.ellipse((220, 10, 309, 100), outline=CREAM, width=3)
    d.ellipse((225, 15, 304, 95), outline=BRASS, width=3)
    for y in (18, 24):
        d.line((24, y, 208, y-3), CREAM, 3)
        d.line((21, 86-y, 211, 113-y), CREAM, 3)
    d.polygon(((90, 38), (115, 39), (129, 47), (144, 38), (170, 35),
               (145, 44), (129, 55), (113, 44)), CREAM)
    return image


def transmission(m, paint):
    points = []
    for x, z, radius, begin in ((-.103, .296, .106, -.56), (-AXLE, RADIUS, .052, .44)):
        for t in np.linspace(begin*pi, (begin+1)*pi, 12 if m.fine else 6):
            points.append((x+radius*cos(t), z+radius*sin(t)))
    cover = m.put(paint, gw.loft([points], .026, axis="-y", at=(0, -.048, 0)))
    front(m, cover, chain_art(paint))
    if m.fine:
        m.disc(BRASS, (-AXLE, -.079, RADIUS), .013, .018, "+y", 6)
        m.disc(ZINC, (-.103, 0, .296), .032, .17, "+y", 14)
        for s in (-1, 1):
            x, z = -.103 - s*.141, .296 - s*.084
            m.rail(SILVER, [(-.103, s*.085, .296), (x, s*.092, z)], .011)
            m.disc(ZINC, (x, s*.117, z), .008, .076, "+y", 8)
            m.box(RUBBER, (x, s*.135, z), (.086, .091, .022), .004)
            m.box(GOLD, (x+.042, s*.135, z), (.004, .064, .011))
