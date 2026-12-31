"""Kaimetrik travel case, propped open with a folded pair of round sun glasses."""

from functools import partial
from math import cos, radians, sin

import greenware as gw
import numpy as np
from greenware.geom import profile_rounded_rect
from PIL import ImageDraw

import finishes
import paper
import wrapping
from examples.finish import Finish
from palette import BRASS, BRONZE, FOAM, GOLD, INK, NAVY, SHELL, WHITE

BLUE, COPPER = "#183A50", "#E58938"
CANVAS = partial(finishes.weave, BLUE, (320, 96))
LINING = partial(finishes.weave, "#382731", (184, 80))


def lid():
    """Foil piping, a line of saddle stitch and the original sextant mark."""
    image = finishes.weave(BLUE, (384, 128))
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((4, 4, 379, 123), 30, outline=COPPER, width=4)
    for x in range(34, 349, 10):
        for y in (13, 114):
            d.line((x, y, x+5, y), fill=SHELL, width=2)
    for x in (13, 370):
        for y in range(31, 99, 10):
            d.line((x, y, x, y+5), fill=SHELL, width=2)
    for side in (-1, 1):
        for y, w in ((54, 59), (64, 83), (74, 59)):
            d.line((192+side*54, y, 192+side*(54+w), y), fill=COPPER, width=3)
    d.rounded_rectangle((149, 21, 235, 107), 16, fill=COPPER)
    d.rounded_rectangle((153, 25, 231, 103), 12, fill=SHELL)
    image.paste(paper.mark(1, 72), (156, 28))
    return paper.rubbed(image, 23)


def lens():
    y, x = np.indices((96, 96))
    image = finishes.tinted("#3A7F87", 1.24-y*.009)
    d = ImageDraw.Draw(image)
    for w, x, color in ((12, 39, FOAM), (4, 53, WHITE), (4, 89, NAVY)):
        d.line((x, -2, x-45, 98), fill=color, width=w)
    d.ellipse((2, 2, 93, 93), outline=INK, width=3)
    return image


def glasses(m):
    """The folded temples lie on the velvet, supporting the wire rims at 14 mm."""
    rim = [(.026, 0), (.026, .0025), (.025, .0035), (.0235, .0035), (.0235, 0)]
    for s in (-1, 1):
        x = s*.033
        m.lathe(BRASS, (x, 0, .014), rim, sides=20, last=0)
        glass = gw.cylinder(.0235, .0025, at=(x, 0, .014), sides=20)
        m.put(INK, glass, last=0, top=lens)
        arm = [(s*.057, 0, .0125), (s*.065, 0, .0125), (s*.065, s*.014, .0125),
               (-s*.038, s*.014, .0125), (-s*.048, s*.009, .0125)]
        m.tube(BRONZE, arm, .0015, last=0, sides=8)
        m.put(BRASS, gw.cylinder(.026, .006, at=(x, 0, .011), sides=16), first=1, last=1, top=lens)
    m.tube(GOLD, [(-.007, 0, .0154), (-.005, 0, .0154), (-.002, .003, .016),
                  (.002, .003, .016), (.005, 0, .0154), (.007, 0, .0154)], .001, last=0, sides=6)


def case(m):
    """Rotate the cover about the back edge of the binding, keeping the opening at all distances."""
    m.finishes = {CANVAS: Finish(.78, depth=.55), lid: Finish(.65), COPPER: Finish(.34, .71),
                  BRASS: Finish(.28, .81), GOLD: Finish(.24, .86), BRONZE: Finish(.39, .74),
                  lens: Finish(.12, .06), INK: Finish(.19)}
    angle = -31
    hinge = (0, .04*(1-cos(radians(angle))), .023-.04*sin(radians(angle)))
    for level, steps in enumerate((5, 1, 1)):
        def oblong(w, d, radius):
            return profile_rounded_rect(w, d, radius, corner_steps=steps)

        edge = oblong(.184, .08, .022)
        foot = oblong(.158, .058, .015)
        crown = oblong(.154, .052, .014)
        if level == 0:
            lower = [foot, oblong(.178, .075, .021), edge]
            upper = [edge, oblong(.183, .079, .022), oblong(.175, .071, .019), crown]
        else:
            lower, upper = [foot, edge], [edge, crown]
        height = .011 if level < 2 else .023
        base = gw.loft(lower, height, crease_deg=25)
        cover = gw.loft(upper, .016, crease_deg=22)
        wrapping.band(m, base, CANVAS, LINING, CANVAS, level, 2)
        wrapping.band(m, cover, CANVAS, lid, LINING, level, 2, at=hinge, turn=(angle, 0, 0))
        if level < 2:
            outline = oblong(.18, .076, .02)
            bands = ((BLUE, .016, .01), (COPPER, .022, .002)) if level == 0 else ((BLUE, .017, .012),)
            for color, z, h in bands:
                path = [(x, y, z) for x, y in outline]
                seam = gw.sweep((.004, h), path, closed=True, crease_deg=49)
                m.put(color, seam, first=level, last=level)
    glasses(m)
