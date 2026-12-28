"""Island rain gear by the cottage door, a floating hall console and a brass compass inlay."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from finishes import BERRY, BRASS, CHALK, FOG, GOLD, GREEN, HONEY, INK, LINEN, OAK, ONYX, SKY, TIDE, WALNUT, oak

YELLOW = "#F5BC3F"


def oilskin(m):
    """The wall hooks and the boots underneath belong to the same entry nook."""
    m.solid("pegs", (0, -.125, .953), (1.438, .247, 1.906))
    m.box(GREEN, (0, -.036, 1.845), (1.51, .072, .165), .018)
    m.box(OAK, (0, -.122, 1.952), (1.572, .244, .049), .012)
    for x in (-.441, .141, .492):
        m.disc(BRASS, (x, -.121, 1.851), .031, .098, "+y", 10)
    m.disc(HONEY, (.492, -.178, 1.791), .217, .035, "+y", 22)
    m.disc(OAK, (.492, -.248, 1.791), .147, .105, "+y", 16)
    m.disc(INK, (.492, -.209, 1.791), .156, .04, "+y", 18)
    m.box(TIDE, (.141, -.156, 1.456), (.164, .052, .776), .016)
    if m.near:
        for i in range(6):
            m.box(FOG, (.141, -.185, 1.131+i*.114), (.144, .008, .053))
    profile = [(-.247, 0), (.247, 0), (.21, .928), (.076, 1.038), (-.076, 1.038), (-.21, .928)]
    m.put(YELLOW, gw.loft([profile], .117, at=(-.441, -.089, .752), turn=(90, 0, 0)))
    m.oval("#F1A629", (-.441, -.167, 1.747), (.17, .082, .135))
    m.oval(INK, (-.441, -.244, 1.754), (.118, .018, .087))
    for side in (-1, 1):
        m.box(YELLOW, (-.441+.256*side, -.136, 1.329), (.112, .126, .666), .036, (0, -side*10, 0))
        x = -.441+side*.099
        m.box(ONYX, (x, -.206, .021), (.156, .303, .042), .015)
        m.box(GREEN, (x, -.209, .083), (.149, .296, .099), .036)
        m.disc(GREEN, (x, -.142, .225), .078, .278, sides=14)
        if m.near:
            m.disc(BRASS, (x, -.142, .374), .084, .032, sides=14)
            m.disc(INK, (x, -.142, .391), .067, .009, sides=14)
            m.box("#D78C31", (-.441+side*.139, -.214, 1.063), (.143, .016, .188), .007)
    if m.fine:
        m.box("#E59533", (-.441, -.223, 1.195), (.042, .036, .869))
        for i in range(6):
            m.disc(INK, (-.441, -.247, .846+i*.145), .011, .015, "+y", 8)


def console(m):
    """A brass round mirror and a narrow key drawer against the gallery wall."""
    m.solid("drawer", (0, -.194, .775), (1.674, .374, .264))
    m.disc(BRASS, (0, -.044, 1.723), .578, .088, "+y", 40)
    m.disc(SKY, (0, -.094, 1.723), .546, .012, "+y", 40)
    m.box(WALNUT, (0, -.192, .776), (1.627, .384, .196), .022)
    m.top(m.box(OAK, (0, -.207, .903), (1.69, .414, .058), .014), oak)
    if m.near:
        for side in (-1, 1):
            m.box(INK, (side*.396, -.393, .783), (.777, .026, .149), .01)
            m.box(BRASS, (side*.396, -.423, .793), (.194, .038, .024), .009)
            m.box(FOG, (.174+side*.052, -.104, 1.824), (.037, .008, .297+side*.051), turn=(0, 25, 0))
        m.lathe(INK, (-.403, -.196, .932), [(0, 0), (.119, 0), (.151, .058),
                                            (.142, .062), (.114, .012), (0, .012)], 22)
        if m.fine:
            m.disc(BRASS, (-.457, -.216, .953), .038, .012, sides=16)
            m.box(BRASS, (-.387, -.216, .958), (.076, .023, .009))
            m.box(BERRY, (-.415, -.149, .977), (.094, .046, .022), .01, (0, 0, 21))


@cache
def windrose():
    image = Image.new("RGB", (384, 384), INK)
    pen = ImageDraw.Draw(image)
    for radius, colour in ((182, HONEY), (174, LINEN), (166, TIDE), (149, HONEY), (141, LINEN)):
        pen.ellipse((192-radius, 192-radius, 192+radius, 192+radius), colour)

    def point(a, r):
        return 192+r*sin(a), 192-r*cos(a)

    for i in range(48):
        a = i*tau/48
        pen.line((point(a, 151), point(a, 164 if i%3 == 0 else 158)), CHALK, 3)
    for i in range(8):
        a = i*tau/8
        tip = point(a, 103 if i%2 else 145)
        pen.polygon(((192, 192), tip, point(a-tau/16, 49)), TIDE if i%2 else INK)
        pen.polygon(((192, 192), tip, point(a+tau/16, 49)), HONEY)
    pen.ellipse((177, 177, 207, 207), INK)
    pen.ellipse((184, 184, 200, 200), GOLD)
    return image


def medallion(m):
    disk = m.disc(BRASS, (0, 0, .0025), 1.153, .005, sides=56)
    take_face(disk, 2, -1)
    m.top(disk, windrose)
