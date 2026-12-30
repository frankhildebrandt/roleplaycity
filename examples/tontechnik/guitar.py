"""Six-string electric guitar with an asymmetric double cutaway and a padded stand."""

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from examples.restaurant.model import Model

from .finishes import BLACK, BRASS, GOLD, IVORY, MAPLE, RUBBER, SILVER, SLATE, STEEL, WALNUT, front, mount

BODY = [(0, 0), (89, 11), (152, 62), (172, 136), (152, 197), (111, 252), (117, 301),
        (145, 355), (136, 408), (111, 421), (86, 361), (51, 351), (22, 380),
        (-17, 404), (-45, 416), (-89, 466), (-124, 452), (-144, 389), (-121, 325),
        (-113, 279), (-133, 228), (-170, 175), (-176, 112), (-151, 51), (-92, 12)]
GUARD = [(-42, 211), (63, 180), (108, 197), (92, 266), (99, 313), (65, 332),
         (16, 362), (-47, 343), (-62, 309), (-48, 260)]


def contour(knots, steps):
    """Sample a closed Catmull-Rom outline from control points specified in millimetres."""
    points = np.array(knots, dtype=float) / 1000
    outline = []
    for i, b in enumerate(points):
        a, c, d = points[i-1], points[(i+1) % len(points)], points[(i+2) % len(points)]
        for t in np.arange(steps) / steps:
            outline.append(b+.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*b-a-3*c+d))))
    return np.array(outline)


def burst():
    """Warm amber core, a red lacquer edge and a rippled maple figure."""
    y, x = np.indices((384, 288))
    wave = y + 3*np.sin(.043*x+.051*y)
    grain = 6*np.sin(wave*.51) + 3*np.sin(wave*.18)
    edge = np.hypot((x-144)/151, (y-233)/202)
    blend = np.minimum(1, edge**1.5)
    paint = [253, 171, 53] + blend[..., None]*[-111, -148, -29] + grain[..., None]
    return Image.fromarray(np.clip(paint, 0, 255).astype("uint8"))


def pickup():
    """Six slotted pole pieces sit directly below the strings."""
    image = Image.new("RGB", (138, 44), SILVER)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((1, 1, 136, 42), 8, outline=STEEL, width=3)
    for x in range(19, 120, 20):
        d.ellipse((x-7, 15, x+7, 29), IVORY, STEEL, 2)
        d.line((x-4, 25, x+4, 19), BLACK, 2)
    return image


def neck(m):
    m.box(MAPLE, (0, -.015, .603), (.058, .042, .49), .007)
    m.box("#492B26", (0, -.037, .601), (.055, .012, .478))
    head = [(-.03, .833), (.03, .833), (.048, .91), (.035, .979),
            (-.009, .986), (-.045, .961), (-.048, .896)]
    m.put(MAPLE, gw.loft([head], .036, axis="-y", at=(0, .003, 0)))
    if m.near:
        m.box(IVORY, (0, -.042, .838), (.058, .01, .008))
        for s in (-1, 1):
            for i in range(3):
                z = .876+i*.035
                m.disc(STEEL, (s*.05, -.016, z), .005, .044, "+x", 8)
                m.box(SILVER, (s*.067, -.016, z), (.012, .024, .022), .003)
                if m.fine:
                    m.disc(SILVER, (s*.025, -.036, z), .007, .019, "+y", 10)
    if m.fine:
        previous = .838
        for i in range(1, 23):
            fret = .19 + .648*2**(-i/12)
            m.box(STEEL, (0, -.043, fret), (.054, .003, .0024))
            if i in (3, 5, 7, 9, 12, 15, 17, 19, 21):
                for x in (-.011, .011) if i == 12 else (0,):
                    m.disc(IVORY, (x, -.043, (fret+previous)/2), .0045, .002, "+y", 8)
            previous = fret


def hardware(m):
    if m.near:
        guard = contour(GUARD, 3 if m.fine else 1)
        m.put(IVORY, gw.loft([guard], .004, axis="-y", at=(0, -.029, 0), crease_deg=55))
        for z in (.234, .318):
            m.box(RUBBER, (0, -.037, z), (.081, .012, .037), .004)
            cover = m.box(SILVER, (0, -.043, z), (.069, .004, .022), .0015)
            front(m, cover, pickup)
        for x, z in ((.117, .147), (.078, .122)):
            m.disc(BRASS, (x, -.039, z), .017, .021, "+y", 14)
            m.disc(GOLD, (x, -.05, z), .012, .004, "+y", 12)
    m.box(STEEL, (0, -.039, .19), (.083, .021, .021), .003)
    if m.fine:
        for i in range(6):
            m.box(BRASS, ((i-2.5)*.01, -.05, .19), (.008, .004, .015), .001)
            s = 1 if i > 2 else -1
            x = i-2.5
            m.rail(SILVER, [(x*.010, -.049, .185), (x*.008, -.048, .839),
                            (s*.025, -.043, .876+(i if i < 3 else 5-i)*.035)], .00085, sides=5)


def guitar(m):
    m.solid("guitar", (0, 0, .545), (.38, .32, 1.09))
    instrument = Model(m.lod)
    shape = contour(BODY, (4, 2, 1)[m.lod])
    shell = instrument.put(WALNUT, gw.loft([shape*.97, shape, shape*.984], .06,
                                             axis="-y", at=(0, .03, .002), crease_deg=44))
    front(instrument, shell, burst)
    front(instrument, shell, burst, rear=True)
    neck(instrument)
    hardware(instrument)
    mount(m, instrument, (0, -.071, .111), tilt=-9)
    m.rail(SLATE, [(0, .164, .025), (0, .066, .668), (0, .026, .69)], .014, .03)
    for s in (-1, 1):
        m.rail(BLACK, [(0, .127, .23), (s*.195, -.16, .025)], .014)
        m.disc(RUBBER, (s*.195, -.16, .015), .026, .03, sides=12)
        m.rail(RUBBER, [(0, .031, .69), (s*.043, .031, .69), (s*.043, -.034, .699)], .01, .015)
        m.rail(RUBBER, [(0, .123, .16), (s*.094, -.014, .126),
                        (s*.094, -.109, .126), (s*.094, -.129, .171)], .012, .022)
    m.disc(RUBBER, (0, .164, .015), .028, .03, sides=12)
