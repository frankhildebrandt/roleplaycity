"""Sliding doors, enamel signs and small washroom fittings."""

from PIL import Image, ImageDraw

from finishes import grain
from lettering import gull, sailboat, text, waves
from model import BLUE, BRASS, CREAM, FOAM, GOLD, NAVY, OAK, SEA, WHITE
from pictures import print_frame


def door(m, office):
    name, finish, inset, side = ("Büro", SEA, BLUE, -1) if office else ("WC", BLUE, NAVY, 1)
    image = Image.new("RGB", (432, 176), CREAM)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 424, 168), 22, outline=BRASS, width=5)
    text(d, 216, 88, name, 111, NAVY, "sans", 360)
    m.paint("emaille", image)
    m.paint("timber", grain(finish, vertical=True, width=256))
    m.eased(finish, (0, 0, 1.207), (1.398, .068, 2.384), .011)
    m.solid("blatt", (0, 0, 1.204), (1.24, .107, 2.402))
    for sign in (-1, 1):
        turn = (0, 0, 180 if sign > 0 else 0)
        for z, h in ((.456, .584), (1.609, 1.292)):
            m.box(inset, (0, sign * .034, z), (1.138, .013, h), "detail")
            m.box("timber", (0, sign * .04, z), (1.078, .015, h - .059), "detail")
            for x in (-.356, -.178, 0, .178, .356):
                m.box(inset, (x, sign * .048, z), (.009, .006, h - .061), "fine")
        m.box(NAVY, (0, sign * .052, 1.64), (.74, .022, .328), "detail", edge=.01)
        m.print("emaille", (0, sign * .065, 1.64), .701, .286, "detail", turn)
        m.box(BRASS, (side * .604, sign * .043, 1.05), (.121, .027, .353), "detail", edge=.012)
        m.box(NAVY, (side * .604, sign * .058, 1.05), (.074, .008, .238), "detail")
        m.box(GOLD, (0, sign * .039, .083), (1.32, .017, .079), "detail")
        for z in (.91, 1.19):
            m.disc(CREAM, (side * .604, sign * .057, z), .009, .01, "fine", "y", 8)
    for x in (-.476, .476):
        m.box(BRASS, (x, 0, 2.389), (.081, .101, .141), "fine")
        m.disc(NAVY, (x, -.054, 2.379), .036, .02, "fine", "y", 16)
        m.disc(GOLD, (x, -.064, 2.379), .012, .006, "fine", "y")


def wayfinder(m):
    image = Image.new("RGB", (904, 152), NAVY)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 896, 144), 19, outline=GOLD, width=4)
    for x, name in ((221, "Büro"), (452, "Hof"), (683, "WC")):
        text(d, x, 78, name, 76, CREAM)
    for x, direction in ((78, -1), (826, 1)):
        d.line((x - 30, 78, x + 30, 78), GOLD, 12)
        d.line((x - direction * 2, 45, x + direction * 31, 78, x - direction * 2, 111), GOLD, 12, "curve")
    for x in (347, 557):
        d.line((x, 39, x, 115), SEA, 6)
    m.paint("ziele", image)
    m.box(BRASS, (0, -.031, .178), (1.98, .062, .356))
    m.print("ziele", (0, -.065, .178), 1.944, .327, "detail")
    for x in (-.91, .91):
        for z in (.054, .302):
            m.disc(OAK, (x, -.068, z), .011, .015, "fine", "y", 8)


def poster(m):
    image = Image.new("RGB", (384, 480), "#CAEEE4")
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((12, 12, 371, 467), 14, outline=SEA, width=5)
    d.ellipse((63, 43, 320, 300), FOAM)
    for x, y, r in ((87, 136, 27), (128, 107, 13), (266, 76, 19), (302, 129, 9), (50, 203, 12)):
        d.ellipse((x - r, y - r, x + r, y + r), WHITE, SEA, 3)
    gull(d, 173, 86, 20)
    sailboat(d, 207, 224, 67, NAVY, WHITE, GOLD)
    for y, length, colour in ((247, 264, SEA), (269, 210, BLUE), (291, 156, WHITE)):
        waves(d, 192 - length // 2, y, length, colour, 6, 8)
    text(d, 192, 352, "Hände waschen", 49, NAVY, "serif", 332)
    text(d, 192, 411, "Mit Seife und Wasser", 29, BLUE, width=326)
    print_frame(m, image, .681, .824)


def bin_with_pedal(m):
    m.lathe(SEA, (0, 0, 0), [(.14, .011), (.153, .361), (.153, .382)], "fine", sides=24)
    m.disc(SEA, (0, 0, .201), .153, .38, "plain", sides=10)
    m.disc(NAVY, (0, 0, .037), .161, .065, "detail", sides=16)
    m.disc(NAVY, (0, 0, .387), .161, .031, "detail", sides=20)
    m.lathe(CREAM, (0, 0, 0), [(.166, .393), (.166, .413), (.161, .426),
                               (.141, .437), (.09, .442)], "fine", sides=24)
    m.disc(CREAM, (0, 0, .417), .166, .049, "mid", sides=12)
    m.box(NAVY, (0, -.172, .028), (.092, .106, .03), "fine", edge=.012)
    m.box(BRASS, (0, -.18, .044), (.084, .072, .01), "fine", edge=.004)
    for y in (-.208, -.195, -.182):
        m.box(BLUE, (0, y, .049), (.064, .004, .002), "fine")
    m.box(BLUE, (0, .15, .216), (.067, .055, .416), "fine")
    m.box(BRASS, (0, .15, .423), (.093, .052, .044), "fine")
