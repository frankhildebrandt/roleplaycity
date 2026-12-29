"""Low-floor wagons with a rolled roof, timber body, shutters and a tow bar."""

from functools import partial
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import lamp
from examples.motel.paint import faces
from examples.stories.paint import BONE, CEDAR, CREAM, GRAIN, INK, POST, RUST, SEA, STEEL, ZINC

RUBBER = "#26252A"


def landscape():
    """Block-printed mountains, setting sun and birds on the inside wall."""
    image = Image.new("RGB", (1024, 376), "#F5C788")
    draw = ImageDraw.Draw(image)
    for i, colour in enumerate(("#EC8B4F", "#F8AF67", "#FFD288")):
        draw.rectangle((0, 0, 1024, 115-i*27), colour)
    draw.ellipse((300, 41, 508, 249), "#FFF2BE")
    for i, colour in enumerate(("#D87350", "#A74F48", "#573D47", "#28494A")):
        line = [(x, 165+i*37+34*sin(x*.016+i*2.7)+17*sin(x*.043+i*2.5)) for x in range(0, 1025, 8)]
        draw.polygon([*line, (1024, 376), (0, 376)], colour)
    for i in range(42):
        x = i*25
        h = 88+61*cos(i*4.15)+39*sin(i*3.1)
        for j in range(4):
            y, r = 315-h+j*h*.23, 11+j*5
            draw.polygon([(x-r, y+62), (x, y), (x+r, y+62)], "#193436")
        draw.rectangle((x-3, 312, x+3, 376), "#193436")
    for x, y in ((563, 54), (596, 72), (648, 43), (531, 86), (676, 56)):
        draw.line([(x-12, y-3), (x, y+4), (x+10, y-4)], INK, 3)
    return image


def wheel(m, x, y, facing, paint):
    m.disk(RUBBER, (x, y, .588), .588, .268, "y", 28)
    m.disk(BONE, (x, y+facing*.131, .588), .399, .046, "y", 24)
    m.disk(paint, (x, y+facing*.156, .588), .328, .035, "y", 24, 1)
    m.disk(STEEL, (x, y+facing*.181, .588), .107, .066, "y", 16, 1)
    for i in range(8):
        a = i*pi/4
        m.disk(INK, (x+.229*cos(a), y+facing*.178, .588+.229*sin(a)), .044, .014, "y", 8, 0)
    m.box(STEEL, (x, y, 1.229), (1.356, .397, .076), .016, 1)
    m.solid(f"rad{x}_{y}", (x, y, .623), (1.328, .37, 1.246))


def roof(m, color):
    """The curved rim is visible from both ends of a wagon."""
    for lod, steps in enumerate((16, 8, 4)):
        curve = [(2.052*sin(a), 2.926+.455*cos(a))
                 for a in (pi*(i/steps-.5) for i in range(steps+1))]
        outline = [(v, h-.117) for v, h in curve] + list(reversed(curve))
        m.put(color, gw.loft([outline], 8.18, axis="-y", at=(-4.09, 1.755, 0),
                             turn=(0, 0, 90)), first=lod, last=lod)
        fan = [(v*.879, (h-2.926)*1.01+2.85) for v, h in reversed(curve)]
        for s in (-1, 1):
            m.put(CEDAR, gw.loft([fan], .146, axis="-y", at=(3.811*s-.073, 1.755, 0),
                                 turn=(0, 0, 90)), first=lod, last=lod)
            if lod == 0:
                m.tube(BONE, [(s*4.09, 1.755+v, h-.028) for v, h in curve], .052, lod)
    for x in (-3.61, -2.41, -1.21, 0, 1.21, 2.41, 3.61):
        line = [(x, 1.755+2.052*sin(i*pi/16), 2.936+.455*cos(i*pi/16)) for i in range(-8, 9)]
        m.tube(ZINC, line, .026, 0, sides=6)
    m.solid("dach", (0, 1.75, 3.075), (7.94, 3.88, .37))


def windows(m, paint, trim):
    for side in (-1, 1):
        x = side*2.35
        m.box(paint, (x, 0, .666), (3.02, .131, 1.332))
        m.box(trim, (x, -.079, 1.245), (3.02, .043, .118))
        m.solid(f"wand{side}", (x, 0, 1.411), (3.04, .151, 2.822))
        for j in range(5):
            m.box(GRAIN, (x, -.067, .055+j*.224), (2.99, .029, .028), last=0)
        for t in (-1, 1):
            m.box(paint, (x+.988*t, 0, 1.87), (1.042, .13, 1.1))
            m.box(trim, (x+.736*t, -.12, 1.875), (.433, .069, 1.095), .018, 1)
            for i in range(5):
                m.box(CREAM, (x+.736*t, -.16, 1.481+.19*i), (.322, .022, .064), last=0)
            m.box(CREAM, (x+.499*t, -.07, 1.875), (.09, .101, 1.161))
            m.box(CREAM, (x, -.07, 1.877+.535*t), (1.085, .127, .099))
        m.box(BONE, (x, -.07, 1.81), (.045, .052, .96), last=1)
        m.box(BONE, (x, -.07, 1.926), (.93, .052, .051), last=1)
        m.box(POST, (side*.853, -.014, 1.239), (.127, .173, 2.478))
    m.box(paint, (0, 0, 2.627), (7.76, .13, .45))
    m.box(trim, (0, -.076, 2.797), (7.89, .057, .12))
    m.solid("sturz", (0, 0, 2.635), (7.78, .141, .46))
    for i in range(9):
        x = (i-4)*.249
        fabric = trim if i % 2 == 0 else CREAM
        m.box(fabric, (x, -.534, 2.61), (.249, 1.083, .059), turn=(11, 0, 0))
        m.box(fabric, (x, -1.047, 2.413), (.248, .049, .187), .023, 1)
    for s in (-1, 1):
        m.tube(STEEL, [(s*1.024, -.088, 2.128), (s*1.024, -1.034, 2.495)], .025, 1)


def wagon(m, paint, trim):
    """A low centre sill leaves a level route between the wheel housings."""
    m.box(GRAIN, (0, 1.752, .012), (7.81, 3.6, .024))
    faces(m, gw.box(7.772, .124, 2.846, at=(0, 3.511, 1.423)), paint, landscape)
    m.solid("heck", (0, 3.511, 1.423), (7.772, .124, 2.846))
    m.box(STEEL, (0, 3.592, .442), (7.82, .122, .202))
    m.box(trim, (0, 3.592, 1.218), (7.81, .063, .148))
    for s in (-1, 1):
        x = s*3.822
        m.box(paint, (x, 1.754, 1.421), (.152, 3.522, 2.842))
        m.solid(f"bug{s}", (x, 1.754, 1.421), (.152, 3.522, 2.842))
        m.box(trim, (x+s*.093, 1.747, 1.222), (.058, 3.575, .164))
        for i in range(13):
            m.box(trim, (x+s*.082, 1.746, .221*i+.018), (.014, 3.549, .019), last=0)
        m.disk(CREAM, (x+s*.083, 1.747, 2.056), .519, .097, "x", 28)
        m.disk(INK, (x+s*.147, 1.747, 2.056), .44, .072, "x", 28)
        for a in (0, 45, 90, 135):
            m.box(BONE, (x+s*.184, 1.747, 2.056), (.029, .041, .857), turn=(a, 0, 0), last=1)
        for y in (.013, 3.487):
            m.box(CREAM, (x, y, 1.432), (.18, .189, 2.864), .026)
        wheel(m, s*2.44, -.235, -1, trim)
        wheel(m, s*2.44, 3.751, 1, trim)
        m.tube(STEEL, [(3.88, 1.751+s*1.24, .446), (5.417, 1.751, .446)], .093)
    m.solid("deichsel", (4.651, 1.751, .456), (1.661, 1.31, .213))
    m.disk(INK, (5.24, 1.751, .251), .074, .506, last=1)
    m.disk(STEEL, (5.52, 1.751, .446), .123, .258, "x", last=1)
    windows(m, paint, trim)
    roof(m, "#5C7579")
    m.disk(STEEL, (2.865, 2.43, 3.644), .109, .919)
    m.disk(INK, (2.865, 2.43, 4.098), .18, .103, last=1)
    m.disk(lamp("#FFDB91"), (0, 1.748, 3.006), .196, .172, last=1)
    m.disk(INK, (0, 1.748, 3.215), .047, .263, last=1)
    m.box(lamp("#FFDB91"), (-1.145, -.186, 1.826), (.129, .219, .246), .034, 1)
    for h in (1.676, 1.974):
        m.box(INK, (-1.145, -.186, h), (.2, .298, .062), last=1)


assets = {
    "story_wagen_moos": partial(wagon, paint="#58894E", trim=SEA),
    "story_wagen_sand": partial(wagon, paint="#D48F3F", trim=RUST),
}
