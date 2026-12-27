"""Set dressing for active shoots and concerts. No sound or capture functionality."""

from functools import lru_cache
from math import cos, pi, sin

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BRASS, GOLD, INK, IRON, IVORY, MIST, NUT, PAPER, RED, STEEL, TIDE, WINE
from signs import text


def cove(m):
    """The white paper sweep curls into a horizontal acting area with a walkable leading edge."""
    count = m.sides(20)
    outline = [(-3.29, .017)]
    outline += [(-.59+.59*sin(i*pi/(2*count)), .607-.59*cos(i*pi/(2*count))) for i in range(count+1)]
    outline += [(0, 3.04), (.032, 3.04), (.032, 0), (-3.29, 0)]
    m.put("#E1E9E4", gw.loft([outline[::-1]], 5.55, axis="+x", at=(-2.775, 0, 0)))
    m.solid("curve", (0, -.188, 1.52), (5.55, .44, 3.04))
    for sign in (-1, 1):
        m.box(IRON, (2.838*sign, -.131, 1.784), (.087, .152, 3.568))
        m.solid(f"upright_{sign}", (2.838*sign, -.131, 1.784), (.087, .152, 3.568))
    for z, colour in ((3.104, PAPER), (3.306, TIDE), (3.508, "#45B677")):
        m.disc(colour, (0, -.098, z), .091, 5.58, "+x", 20)
        if m.near:
            m.disc(IRON, (0, -.098, z), .04, 5.842, "+x", 10)
    if m.fine:
        for sign in (-1, 1):
            m.box(RED, (1.08*sign, -1.936, .019), (.19, .038, .004))
            m.box(RED, (1.08*sign, -2.01, .019), (.038, .11, .004))


@lru_cache
def slate_art():
    image = Image.new("RGB", (256, 148), INK)
    d = ImageDraw.Draw(image)
    text(d, 128, 27, "SPEICHER 7   /   FILM", 18, IVORY, 1)
    for y in (47, 122):
        d.line((6, y, 250, y), IVORY, 2)
    for x, name, value in ((43, "ROLLE", "03"), (128, "SZENE", "7B"), (213, "TAKE", "04")):
        text(d, x, 63, name, 12, IVORY)
        text(d, x, 95, value, 34, GOLD)
    for x in (85, 171):
        d.line((x, 47, x, 122), IVORY, 2)
    text(d, 128, 135, "LINDENHOLM     /     WESTHAFEN", 11, IVORY)
    return image


def slate(m):
    m.framed(IRON, (0, 0, .12), (.414, .06, .24), slate_art, (.4, .227))
    for z in (.255, .291):
        m.box(INK, (0, 0, z), (.414, .047, .03))
        if m.near:
            for i in range(6):
                m.box(IVORY, ((i-2.5)*.067, -.025, z), (.03, .003, .024), turn=(0, 30, 0))
    if m.fine:
        m.disc(BRASS, (-.193, -.028, .273), .015, .011, "+y", 12)


def case(m):
    """An equipment trunk on castors with a yellow tape band and butterfly latches."""
    m.solid("trunk", (0, 0, .398), (1.16, .64, .796))
    m.box(INK, (0, 0, .437), (1.16, .64, .682))
    m.box(BRASS, (0, -.325, .346), (.53, .01, .104))
    for z in (.116, .635, .779):
        m.box(STEEL, (0, 0, z), (1.194, .666, .034))
    for x in (-.48, .48):
        for y in (-.25, .25):
            m.disc(IRON, (x, y, .056), .056, .073, "+x", 10)
            if m.near:
                m.box(STEEL, (x*1.178, y*1.239, .441), (.062, .056, .648))
    if m.near:
        for x in (-.364, .364):
            m.box(IRON, (x, -.342, .634), (.123, .02, .175))
            m.box(STEEL, (x, -.362, .634), (.072, .023, .087))
            if m.fine:
                m.box(BRASS, (x, -.38, .63), (.043, .013, .02))
                m.box(IVORY, (x, -.325, .307), (.089, .01, .162))


@lru_cache
def weave():
    image = Image.new("RGB", (320, 224), WINE)
    d = ImageDraw.Draw(image)
    for i, tone in ((0, INK), (4, GOLD), (8, TIDE), (19, GOLD), (22, INK)):
        d.rectangle((i, i, 319-i, 223-i), outline=tone, width=3)
    for i in range(15):
        for j in range(9):
            x, y = 34+18*i, 40+18*j
            d.polygon(((x-7, y), (x, y+7), (x+7, y), (x, y-7)), fill=NUT if (i+j)%2 else BRASS)
    for x in (72, 160, 248):
        for k, c in ((1, GOLD), (.92, INK), (.78, MIST), (.7, TIDE), (.46, GOLD), (.37, WINE), (.18, IVORY)):
            d.polygon(((x-45*k, 112), (x, 112+76*k), (x+45*k, 112), (x, 112-76*k)), fill=c)
    return image


def rug(m):
    part = m.box(WINE, (0, 0, .005), (3.2, 2.24, .01))
    m.top(part, weave)
    if m.near:
        for sign in (-1, 1):
            m.box(PAPER, (1.628*sign, 0, .003), (.056, 2.22, .006))
            if m.fine:
                for i in range(16):
                    m.box(NUT, (1.628*sign, (i-7.5)*.137, .007), (.056, .018, .002))
