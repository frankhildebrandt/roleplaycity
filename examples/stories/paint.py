"""Enamel, painted wood and wayfinding in the five island locations."""

from functools import partial

import greenware as gw
from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering, wood
from examples.motel.paint import faces

INK, STEEL, ZINC = "#203339", "#50636A", "#94A8AA"
BONE, CREAM, SAND = "#E8E2CD", "#FFF1CC", "#D1BD91"
CEDAR, OAK, HONEY = "#77513A", "#A96C3D", "#D89954"
SEA, FERN, LIME = "#14676A", "#51825A", "#90BA65"
GOLD, ORANGE, RUST = "#F5AB33", "#DA5429", "#943F2C"
GRAIN = partial(wood, OAK)
POST = partial(wood, CEDAR, 2, True)


def enamel(title, subline, base, trim, style):
    image = Image.new("RGB", (640, 160), base)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 632, 152), 10, outline=trim, width=4)
    for x in (21, 619):
        for y in (22, 138):
            d.ellipse((x-4, y-4, x+4, y+4), BONE)
    lettering(d, (320, 61 if subline else 80), title, 69 if subline else 88, CREAM, 555, style)
    if subline:
        lettering(d, (320, 119), subline, 31, trim, 540)
    return image


def plaque(m, at, width, title, subline="", base=SEA, trim=GOLD, style="sans", both=False, depth=.088):
    """The middle of the backing board is the pivot. Its lettering faces -Y."""
    image = partial(enamel, title, subline, base, trim, style)
    board = gw.box(width, depth, width/4, at=at)
    faces(m, board, base, image, back=image if both else None)


def notice(m, title, subline, base=SEA, trim=GOLD, style="sans"):
    for side in (-1, 1):
        x = side*1.04
        m.box(POST, (x, .06, 1.15), (.136, .14, 2.3))
        m.box(STEEL, (x, .06, .147), (.148, .151, .294), last=1)
        m.box(trim, (x, .06, 2.2), (.15, .16, .08), last=1)
        for z in (1.43, 1.93):
            m.disk(ZINC, (x, .12, z), .034, .047, "y", 8, 0)
    plaque(m, (0, -.053, 1.71), 2.84, title, subline, base, trim, style, True)
    m.box(GRAIN, (0, -.05, 2.12), (2.99, .27, .117), .017, 1)
    m.box(base, (0, -.04, 2.19), (3.08, .34, .044), last=0)
    m.solid("tafel", (0, 0, 1.066), (2.31, .226, 2.132))
