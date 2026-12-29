"""Ironhook club chair. At yaw zero the guest faces -Z, with the pelvis at Y = .430."""

from functools import partial

from examples.finish import Finish
from examples.ironhook.upholstery import leather, mesh, pad

WALNUT, BRASS = "#30211b", "#93724a"
BLUE = partial(leather, (24, 55, 96))
CHESTNUT = partial(leather, (71, 46, 39))
FINISHES = {BLUE: Finish(.365, depth=.52), CHESTNUT: Finish(.425, depth=.63),
            WALNUT: Finish(.43), BRASS: Finish(.35, .78)}

PLINTH = ((.121, .023), (.144, 0), (.176, 0), (.259, 0), (.281, .022))
CUSHION = ((.270, .038), (.292, .010), (.320, 0), (.377, 0), (.382, -.004),
           (.388, 0), (.412, .013), (.425, .041), (.430, .086))
ARM = ((.169, .022), (.208, 0), (.475, 0), (.544, .004), (.551, .004), (.559, .001),
       (.589, -.006), (.620, .002), (.644, .019), (.654, .043))
SHELL = ((.197, .030), (.264, 0), (.817, 0), (.988, .009), (.996, .005),
         (1.022, .014), (1.041, .042))
CHANNEL = ((.416, .026), (.454, .004), (.568, 0), (.788, .008), (.923, .004),
           (.953, .014), (.967, .033))


def shoulder(x, y, z):
    return x, y - .24*x*x, z + .13*(y - .463) - .58*x*x


def stitches(m, thread):
    """Short saddle stitches on the three flutes and the outer faces of the arms and seat."""
    points, faces = [], []

    def stitch(at):
        n = len(points)
        for u, v in ((-1, 1), (1, 1), (1, -1), (-1, -1)):
            points.append(at(u, v))
        faces.extend(((n, n+1, n+2), (n, n+2, n+3)))

    for i in range(-9, 10):
        stitch(lambda u, v: (.018*i + .0055*u, .362 + .0013*v, -.362))
    for side in (-1, 1):
        for i in range(-11, 12):
            stitch(lambda u, v: (.442*side, .247 + .0013*v, .019*i + .0055*u*side))
        for cx in (-.201, 0, .201):
            x = cx + side*.046
            for (y0, r0), (y1, r1) in zip(CHANNEL[1:4], CHANNEL[2:5]):
                count = int((y1-y0) / .018)
                for i in range(count):
                    t = (i + .5) / count
                    y, z = y0 + t*(y1-y0), .1465 + r0 + t*(r1-r0)
                    stitch(lambda u, v: shoulder(x + .0013*u, y + .0055*v, z))
    m.put(thread, mesh(points, faces))


def chair(m, textile):
    trim, thread = ("#0b1c34", "#67849c") if textile is BLUE else ("#241815", "#926f54")
    pad(m, WALNUT, PLINTH, .427, .3455, .093, lambda x, y, z: (x, y, z + .0135))
    pad(m, textile, CUSHION, .280, .289, .104, lambda x, y, z: (x, y, z - .072), trim=(3, trim))
    pad(m, textile, SHELL, .435, .071, .069, lambda x, y, z: shoulder(x, y, z + .320),
        spans=12, trim=(3, trim))
    for side in (-1, 1):
        def arm(x, y, z):
            rise = max(0, y - .343) * (x + .273)**2 * 1.28
            return side*.358 - z, y + rise, x - .017

        pad(m, textile, ARM, .300, .083, .072, arm, spans=6, trim=(4, trim))
        for depth in (-.232, .232):
            foot = (side*.329, depth, 0)
            m.lathe(WALNUT, foot, [(.032, .025 if m.near else 0), (.050, .131)], sides=12)
            if m.near:
                m.lathe(BRASS, foot, [(.032, 0), (.036, .004), (.036, .027)], sides=12)
    if m.near:
        for cx in (-.201, 0, .201):
            pad(m, textile, CHANNEL, .101, .0655, .052,
                lambda x, y, z: shoulder(x + cx, y, z + .2135), spans=2)
    if m.fine:
        stitches(m, thread)
    m.solid("chair", (0, -.045, .5215), (.896, .824, 1.043))
