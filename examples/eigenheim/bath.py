"""Hand-glazed tile screen, a fluted basin and an elliptical free-standing bath."""

from functools import cache
from math import cos, sin, tau

import greenware as gw
from PIL import Image, ImageDraw

from finishes import BRASS, CHALK, FOG, GOLD, GREEN, HONEY, INK, LINEN, OAK, SKY, TIDE, WALNUT, ZINC


@cache
def tiles():
    image = Image.new("RGB", (192, 256), LINEN)
    draw = ImageDraw.Draw(image)
    for i in range(8):
        for j in range(4):
            x, y = 24*i, 64*j
            paint = ("#4C918C", "#358481", "#438882", "#418F89")[(i*i + j*3 + i*j) % 4]
            draw.rectangle((x+1, y+1, x+23, y+63), paint)
            draw.line((x+3, y+4, x+3, y+58), "#6BB5A6")
            draw.line((x+21, y+6, x+21, y+61), "#2B6664")
    return image


def shower(m):
    """The tray is walkable. Only the tiled wall and the right splash guard stop movement."""
    m.box(CHALK, (0, -.0325, .009), (1.214, 1.13, .018), .006)
    m.framed(GREEN, (0, .565, 1.22), (1.212, .065, 2.44), tiles, (1.18, 2.39), .009, tiles=(1.5, 2.5))
    m.box(TIDE, (.568, .084, .528), (.074, .875, 1.02), .012)
    m.box(CHALK, (.568, .084, 1.058), (.10, .903, .04), .012)
    m.solid("panel", (0, .565, 1.22), (1.212, .065, 2.44))
    m.solid("guard", (.568, .084, .548), (.074, .875, 1.06))
    if m.near:
        m.rail(BRASS, [(0, .49, .92), (0, .49, 2.295), (0, .014, 2.295), (0, .014, 2.195)], .019, .042)
        m.disc(INK, (0, .014, 2.184), .17, .044, sides=36)
        m.disc(BRASS, (0, .498, 1.13), .044, .392, "+x", 12)
        m.disc(INK, (0, .308, .021), .065, .006, sides=24)
        if m.fine:
            m.disc(CHALK, (0, .014, 2.155), .147, .014, sides=36)
            for n, r in ((6, .042), (12, .083), (18, .127)):
                for i in range(n):
                    a = tau*i/n
                    m.disc(ZINC, (r*cos(a), .014+r*sin(a), 2.147), .0045, .003, sides=5)
            for x in (-.148, .148):
                m.disc(BRASS, (x, .469, 1.13), .035, .126, "+y", 12)
            for i, colour in enumerate((INK, HONEY)):
                x = -.363-.109*i
                m.disc(colour, (x, .409, .135), .046, .234, sides=12)
                m.disc(BRASS, (x, .409, .263), .032, .022, sides=16)


def vanity(m):
    m.solid("vanity", (0, 0, .45), (1.276, .594, .9))
    m.box(INK, (0, .056, .122), (1.108, .426, .244))
    m.box(WALNUT, (0, .021, .436), (1.236, .51, .454), .023)
    m.box(FOG, (0, 0, .698), (1.291, .606, .07), .016)
    m.lathe(CHALK, (0, -.047, .733), [(.113, 0), (.161, .018), (.206, .076),
                                      (.23, .169), (.211, .171), (.17, .077), (.113, .026), (0, .026)], 48)
    m.disc(INK, (0, .242, 1.566), .507, .073, "+y", 64)
    m.disc(SKY, (0, .191, 1.566), .461, .034, "+y", 64)
    if m.near:
        m.rail(BRASS, [(0, .222, .73), (0, .222, .998), (0, .042, .998), (0, .042, .958)], .017, .024)
        for side in (-1, 1):
            m.box(OAK, (side*.307, -.251, .437), (.58, .034, .394), .012)
            m.box(GOLD, (side*.307, -.29, .541), (.137, .044, .028), .01)
        if m.fine:
            for i in range(2):
                m.box(FOG, (-.196+.066*i, .17, 1.676), (.029, .008, .238+i*.083), turn=(0, 34, 0))
            m.disc(TIDE, (.421, .034, .818), .056, .17, sides=16)
            m.disc(BRASS, (.421, .034, .932), .019, .058, sides=16)
            m.box(BRASS, (.396, .034, .971), (.082, .026, .02))


def tub(m):
    """Continuous rim and concave lining. The flat drain sits in the bottom of the bowl."""
    n = (72, 32, 16)[m.lod]
    profile = [(.715, .31, .038), (.773, .356, .113), (.979, .46, .623), (.976, .455, .65), (.967, .446, .659),
               (.924, .407, .659), (.916, .398, .65), (.884, .375, .592), (.695, .292, .182), (.593, .24, .132)]
    if not m.fine:
        profile = [profile[i] for i in (0, 4, 5, 9)]
    points = [(a*cos(tau*i/n), b*sin(tau*i/n), h) for a, b, h in profile for i in range(n)]
    faces = []
    for j in range(len(profile)-1):
        for i in range(n):
            a, b = j*n+i, j*n+(i+1) % n
            faces.extend(((a, b, b+n), (a, b+n, a+n)))
    last = len(points)-n
    faces.extend((last, last+i, last+i+1) for i in range(1, n-1))
    m.put(CHALK, gw.mesh(points, faces, crease_deg=40))
    m.box(INK, (0, 0, .031), (1.216, .532, .062), .018)
    m.solid("tub", (0, 0, .33), (1.895, .87, .66))
    if m.near:
        m.disc(ZINC, (.429, 0, .136), .043, .008)
        m.rail(BRASS, [(.481, .493, .014), (.481, .493, .922), (.481, .151, .922),
                       (.481, .151, .829)], .029, .057)
        if m.fine:
            m.disc(BRASS, (.481, .493, .031), .092, .062, sides=12)
            m.disc(GOLD, (.481, .493, .811), .024, .317, "+x", 14)
            m.box(FOG, (-.454, 0, .679), (.205, .986, .04), .018)
            m.disc(TIDE, (-.454, .116, .76), .066, .122, sides=12)
