"""Warm focal points and original maritime prints for the two living rooms."""

from functools import cache
from math import cos, sin

import numpy as np
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from finishes import BERRY, BRASS, CHALK, CLAY, GOLD, GREEN, HONEY, INK, LINEN, OAK, ONYX, TIDE, WALNUT, ZINC, stone


@cache
def haven():
    """Sunset over an imagined islet, printed in six broad colour bands."""
    image = Image.new("RGB", (512, 288), "#F5BC8D")
    draw = ImageDraw.Draw(image)
    draw.ellipse((253, 43, 416, 206), "#FFEBB0")
    draw.rectangle((0, 164, 511, 287), "#508889")
    for x, y, w in ((41, 79, 112), (116, 52, 48), (368, 92, 83)):
        draw.ellipse((x, y-3, x+w, y+4), LINEN)
    draw.polygon(((0, 164), (0, 126), (98, 151), (154, 153), (181, 164)), TIDE)
    draw.polygon(((512, 157), (449, 125), (405, 146), (352, 166), (512, 166)), GREEN)
    for i in range(13):
        w = int(63 - i*3 + 9*cos(i))
        x = int(335+9*sin(i*1.6))
        draw.line((x-w, 168+7*i, x+w, 168+7*i), GOLD, 3)
    draw.polygon(((0, 221), (73, 195), (149, 174), (189, 188), (262, 239), (0, 273)), INK)
    draw.polygon(((109, 188), (126, 67), (150, 67), (164, 183)), CHALK)
    for y in (95, 141):
        u = (y-67)//7
        draw.polygon(((125-u, y), (152+u, y), (154+u, y+21), (122-u, y+21)), BERRY)
    draw.rectangle((118, 47, 157, 71), INK)
    draw.rectangle((125, 51, 151, 62), GOLD)
    draw.polygon(((112, 47), (137, 27), (165, 47)), BERRY)
    draw.polygon(((0, 248), (131, 215), (185, 218), (297, 261), (512, 227), (512, 288), (0, 288)), GREEN)
    for x, y in ((180, 51), (228, 84), (264, 70)):
        draw.line(((x, y), (x+8, y+4), (x+16, y-1)), INK, 3)
    return image


@cache
def fire():
    picture = Image.new("RGB", (192, 96), "#281E22")
    draw = ImageDraw.Draw(picture)
    for i in range(11):
        x = 7+17*i
        y = int(33+22*sin(i*2.9))
        draw.polygon(((x-12, 88), (x+6, y+19), (x+1, y), (x+17, y+36), (x+18, 88)), "#CB5129")
        draw.polygon(((x-7, 86), (x+5, y+20), (x+8, 67), (x+14, 86)), GOLD)
    for i in range(4):
        draw.line((14+i*41, 89, 61+i*41, 78-7*(i % 3)), "#573128", 8)
    return picture


def stove(m):
    """The flue centre shares the stack position on the roof."""
    m.solid("stove", (0, 0, .618), (.876, .636, 1.236))
    m.box(ZINC, (0, 0, .026), (1.104, .845, .052), .017)
    m.box(ONYX, (0, 0, .193), (.681, .486, .282), .025)
    m.framed(INK, (0, 0, .747), (.821, .613, .879), fire, (.609, .459), .033)
    m.box(ONYX, (0, 0, 1.228), (.889, .661, .083), .024)
    m.disc(ONYX, (0, 0, 2.09), .116, 1.636, sides=18)
    if m.near:
        m.box(BRASS, (0, -.338, 1.084), (.453, .066, .027))
        for z in (1.351, 2.781):
            m.disc(ZINC, (0, 0, z), .138, .044, sides=18)
        if m.fine:
            for i in range(7):
                m.box(ONYX, ((i-3)*.089, -.316, .427), (.046, .019, .067))
            m.box(HONEY, (.363, -.336, .747), (.041, .061, .197), .014)


def fireplace(m):
    """A slatted walnut wall, low hearth and a framed art display."""
    m.solid("hearth", (0, 0, .431), (2.842, .576, .862))
    m.solid("screen", (0, .211, 1.968), (2.637, .167, 2.212))
    m.box(WALNUT, (0, .235, 1.967), (2.635, .124, 2.21))
    m.box(INK, (0, .024, .106), (2.669, .454, .212))
    m.framed(ONYX, (0, -.024, .503), (2.782, .526, .582), fire, (1.727, .357), .022)
    m.top(m.box(LINEN, (0, -.014, .828), (2.866, .606, .068), .014), stone)
    m.framed(ONYX, (0, .052, 1.956), (1.952, .144, 1.127), haven, (1.866, 1.047), .015)
    if m.near:
        for i in range(29 if m.fine else 15):
            x = (i-(14 if m.fine else 7))*(.089 if m.fine else .178)
            m.box(OAK, (x, .148, 1.952), (.045 if m.fine else .088, .05, 2.18))
        m.box(BRASS, (0, -.326, .816), (2.836, .018, .023))
    if m.fine:
        m.box(ONYX, (0, .014, 1.268), (1.27, .146, .068), .021)
        m.disc(GOLD, (0, -.063, 1.268), .012, .009, "+y", 10)


@cache
def braided():
    y, x = np.indices((384, 384))
    x, y = x-191.5, y-191.5
    r = np.hypot(x, y)
    angle = np.arctan2(y, x)
    shade = 9*np.sin(r*2+np.cos(angle*132)) + 6*np.cos(angle*135)
    colours = np.array([[222, 191, 142], [164, 92, 65], [56, 114, 110], [238, 222, 183]])
    band = np.select((r < 94, r < 103, r < 128, r < 137, r < 149, r < 169, r < 177, r < 185),
                     (0, 2, 0, 1, 3, 0, 2, 3), 1)
    return Image.fromarray((colours[band]+shade[..., None]).clip(0, 255).astype("uint8"))


def rug(m):
    pad = m.disc(CLAY, (0, 0, .004), 1.457, .008, sides=52)
    take_face(pad, 2, -1)
    m.top(pad, braided)
