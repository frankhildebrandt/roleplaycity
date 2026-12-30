"""A reading room in warm wool, amber, cane and oiled walnut."""

from functools import cache
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from finishes import (ASH, BLUE, BRASS, CHESTNUT, DARK, GREEN, INK, IRON, MILK, OAK, ROSE, RUST,
                      SAGE, SAND, SUN, TEAL, WHITE, ZINC)


@cache
def wool():
    image = Image.new("RGB", (192, 128), ROSE)
    d = ImageDraw.Draw(image)
    for y in range(0, 128, 4):
        for x in range(y % 8, 192, 8):
            d.line((x, y, x+3, y), "#b45c4a", 2)
            d.line((x+1, y+1, x+3, y+1), "#d98063")
    return image


def cushion(m, colour, at, size, radius, turn=None):
    if m.fine:
        m.put(wool if colour == ROSE else colour, gw.bevel(gw.box(*size), radius, segments=3, at=at, turn=turn))
    else:
        m.box(colour, at, size, turn=turn)


def sofa(m):
    """Leave a 47 cm seat and enough room between the bolsters for two seated actors."""
    m.solid("sofa", (0, 0, .45), (2.31, .908, .90))
    m.box(DARK, (0, 0, .187), (2.212, .822, .084), .018)
    m.box(CHESTNUT, (0, 0, .275), (2.265, .89, .141), .039)
    cushion(m, RUST, (0, .341, .65), (2.236, .228, .646), .073)
    for side in (-1, 1):
        cushion(m, ROSE, (side*.488, -.111, .407), (.961, .685, .133), .051)
        cushion(m, RUST, (side*1.065, -.109, .461), (.184, .692, .391), .056)
        if m.near:
            cushion(m, ROSE, (side*.489, .156, .702), (.954, .192, .505), .066, (-11, 0, 0))
            cushion(m, MILK if side < 0 else SUN, (side*.77, -.073, .674),
                    (.34, .207, .369), .075, (-12, side*13, 0))
            m.disc(CHESTNUT, (side*1.064, -.103, .658), .091, .706, "+y", 28 if m.fine else 16)
            for y in (-.329, .329):
                m.rail(DARK, [(side*1.013, y, .008), (side*.972, y*.91, .158)], .034)
        else:
            m.box(DARK, (side*.977, 0, .0725), (.144, .662, .145))
        if m.fine:
            for x in (.224, .542):
                m.disc(RUST, (side*x, .065, .738), .018, .027, "+y", 16)
            m.disc(BRASS, (side*1.064, -.459, .658), .048, .013, "+y", 24)


@cache
def cane():
    image = Image.new("RGB", (192, 192), CHESTNUT)
    draw = ImageDraw.Draw(image)
    for x in range(-192, 384, 12):
        draw.line((x, 0, x+192, 192), ASH, 4)
        draw.line((x, 0, x-192, 192), OAK, 4)
        draw.line((x, 0, x, 192), SAND, 1)
    return image


@cache
def grain():
    image = Image.new("RGB", (256, 96), OAK)
    draw = ImageDraw.Draw(image)
    rng = Random(87)
    for _ in range(153):
        x, y = rng.randrange(-83, 230), rng.randrange(96)
        draw.line((x, y, x+34, y+1, x+85, y-1), rng.choice(("#ac7347", "#d4975a")))
    return image


def cabinet(m):
    m.solid("kommode", (0, 0, .382), (1.836, .471, .764))
    m.box(CHESTNUT, (0, 0, .447), (1.816, .43, .527), .014)
    m.box(grain if m.fine else OAK, (0, -.024, .737), (1.864, .512, .054), .011)
    for side in (-1, 1):
        m.framed(DARK, (side*.602, -.233, .444), (.551, .036, .465), cane, (.491, .397), .008)
        m.box(DARK, (side*.761, 0, .092), (.076, .339, .184), .008)
        if m.near:
            m.disc(BRASS, (side*.388, -.267, .455), .023, .034, "+y", 16 if m.fine else 10)
            z = .449 + .119*side
            m.box(ASH, (0, -.239, z), (.584, .048, .211), .007)
            if m.fine:
                m.box(BRASS, (0, -.28, z+.032), (.216, .034, .026), .005)


@cache
def vinyl():
    image = Image.new("RGB", (128, 128), INK)
    draw = ImageDraw.Draw(image)
    for i in range(5, 41, 5):
        draw.ellipse((i, i, 127-i, 127-i), outline=IRON, width=2)
    draw.ellipse((44, 44, 83, 83), SUN)
    draw.pieslice((44, 44, 83, 83), 180, 360, RUST)
    return image


def turntable(m):
    """A static record player. Leave the stylus parked next to the record."""
    m.box(DARK, (0, 0, .038), (.492, .381, .076), .01)
    m.box(grain if m.fine else ASH, (0, 0, .084), (.507, .393, .016), .004)
    m.disc(ZINC, (-.044, 0, .11), .168, .036, sides=48 if m.fine else 32)
    record = m.disc(INK, (-.044, 0, .132), .157, .008, sides=48 if m.fine else 36)
    m.top(record, vinyl)
    if m.near:
        m.disc(IRON, (.172, .126, .125), .034, .066, sides=12)
        m.rail(BRASS, [(.172, .168, .163), (.172, -.065, .163), (.155, -.12, .163)], .009)
        m.box(INK, (.155, -.135, .148), (.029, .054, .041))
    if m.fine:
        m.disc(BRASS, (-.044, 0, .144), .006, .021, sides=8)
        m.disc(TEAL, (-.195, -.142, .102), .021, .02, sides=20)
        m.disc(BRASS, (.172, .126, .165), .021, .024, sides=20)
        m.disc(IRON, (.172, .162, .163), .022, .035, "+y", 16)
        m.box(ROSE, (.155, -.153, .125), (.017, .015, .009))


def bookcase(m):
    """Grouped book spines share the palette with the oak carcass."""
    m.solid("regal", (0, 0, 1.048), (1.088, .336, 2.096))
    m.box(DARK, (0, .149, 1.048), (1.006, .039, 2.096))
    for side in (-1, 1):
        m.box(OAK, (side*.525, 0, 1.048), (.043, .338, 2.096))
    rng = Random(23)
    colours = (INK, SAGE, WHITE, GREEN, TEAL, BLUE, RUST, ROSE, ASH, SUN)
    for i in range(6):
        base = .058 + .403*i
        m.box(grain if m.fine else ASH, (0, -.018, base-.021), (1.007, .295, .042), .004)
        if i == 5:
            break
        if not m.fine:
            count = 4 if m.near else 1
            for j in range(count):
                x = .92*((j+.5)/count-.5)
                m.box(colours[(i+j+3)%10], (x, -.012, base+.153), (.92/count-.006, .264, .306))
            continue
        x = -.471
        for j in range((12, 8, 10, 7, 11)[i]):
            w, h = rng.uniform(.048, .088), rng.uniform(.246, .348)
            front = rng.uniform(.122, .16)
            m.box(rng.choice(colours), (x+w/2, .119-front, base+h/2), (w, .238, h))
            m.panel(MILK if j%2 else BRASS, (x+w/2, -front-.002, base+h*.737), w*.73, .024)
            for z in (.08, .93):
                m.panel(BRASS, (x+w/2, -front-.002, base+h*z), w*.91, .004)
            x += w+.007
        if i in (1, 3):
            for j in range(3):
                m.box(colours[i+j], (.299, -.014, base+.026+j*.052), (.311, .255, .052))
