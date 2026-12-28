"""A braced fish box with coiled hawser, a loose working end and two net floats."""

from functools import cache
from math import cos, sin, tau

from PIL import ImageDraw

from examples.tontechnik.finishes import front
from .finishes import BRASS, CEDAR, CREAM, HONEY, IRON, NAVY, OAK, POPPY, SEA, TEAL, ZINC, lettering, wood
from .rigging import buoy, hemp, netting, tag


@cache
def stencil():
    image = wood("#BD8757", 2).resize((612, 68))
    d = ImageDraw.Draw(image)
    lettering(d, (340, 34), "L I N D E N H O L M", 36, NAVY, 411)
    d.polygon(((60, 16), (87, 30), (114, 18), (138, 20), (155, 34),
               (138, 47), (114, 50), (87, 38), (60, 52)), NAVY)
    d.ellipse((132, 26, 139, 33), CREAM)
    return image


def crate(m):
    if not m.near:
        m.box(OAK, (0, 0, .215), (.855, .573, .43))
        m.box(TEAL, (0, 0, .441), (.878, .59, .028))
        return
    m.box(wood(CEDAR), (0, 0, .053), (.832, .549, .038), .004)
    for s in (-1, 1):
        m.box(wood(CEDAR), (s*.308, 0, .019), (.065, .545, .038), .005)
        for t in (-1, 1):
            m.box(wood(HONEY, 1, True), (s*.383, t*.238, .245), (.062, .055, .408), .006)
        for j in range(4):
            z = .097+.097*j
            paint = wood((OAK, "#BD8757", "#936138", "#BC7F48")[j], j%2)
            board = m.box(paint, (0, s*.28, z), (.867, .027, .091), .004)
            if j == 2:
                front(m, board, stencil(), rear=s>0)
            m.box(paint, (s*.421, 0, z), (.026, .535, .089), .004)
            if m.fine:
                for t in (-1, 1):
                    m.disc(ZINC, (t*.383, s*.294, z), .006, .006, "+y", 8)
                    m.disc(ZINC, (s*.434, t*.238, z), .006, .006, "+x", 8)
        m.box(wood(TEAL), (0, s*.271, .446), (.876, .052, .029), .005)
        m.box(wood(TEAL), (s*.413, 0, .445), (.044, .491, .03), .005)
        if m.fine:
            for t in (-1, 1):
                m.disc(IRON, (s*.434, t*.128, .388), .023, .009, "+x", 16)
                m.box(IRON, (s*.339, t*.294, .237), (.027, .011, .371), .004)
                for z in (.096, .387):
                    m.disc(BRASS, (s*.339, t*.299, z), .007, .01, "+y", 8)
            m.rail(hemp(), [(s*.43, -.128, .388), (s*.447, -.098, .321),
                            (s*.448, 0, .301), (s*.447, .098, .321),
                            (s*.43, .128, .388)], .011, .032, 7)
    m.box(netting(), (0, 0, .212), (.806, .522, .281), .013)
    if m.fine:
        for i in range(3):
            m.oval(netting(), (.231, .135*(i-1), .349), (.178, .096, .039), sides=12)
    tag(m, (.181, -.298, .107), "LH 07")


def coil(m):
    n = 24
    path = []
    for i in range(6*n+1):
        a = i*tau/n
        path.append((-.139+.206*cos(a), .206*sin(a), .321+.0405*i/n))
    for i in range(1, 4*n+1):
        a, r = i*tau/n, .206-.041*i/n
        path.append((-.139+r*cos(a), r*sin(a), .564-.011*i/n))
    m.rail(hemp(144), path, .021, sides=7)
    m.disc("#694736", (-.139, 0, .414), .19, .211, sides=22)


def hawser(m):
    if not m.near:
        m.disc(HONEY, (-.139, 0, .477), .219, .173, sides=32)
        for x, paint in ((.131, POPPY), (.31, SEA)):
            m.disc(paint, (x, 0, .473), .079, .241, sides=20)
        return
    if m.fine:
        coil(m)
    else:
        m.lathe(hemp(), (-.139, 0, 0), [(.213, .338), (.226, .478), (.211, .566),
                                       (.077, .543), (.053, .511)], sides=30)
    end = [(-.095, 0, .52), (-.093, .055, .582), (-.167, .036, .613),
           (-.251, -.155, .61), (-.245, -.25, .559), (-.225, -.321, .468),
           (-.189, -.32, .343), (-.238, -.319, .172)]
    m.rail(hemp(), end, .021, .051, 8)
    if m.fine:
        m.rail(TEAL, [(-.208, -.32, .276), (-.228, -.319, .207)], .023, sides=8)
    buoy(m, (.193, .019, .371), POPPY, -36, 20)
    buoy(m, (.261, -.111, .379), SEA, 22, 38)
    m.rail(hemp(), [(.141, .156, .571), (.182, .049, .48), (.293, -.126, .495),
                    (.314, -.173, .604)], .009, .032, 6)


def rope_box(m):
    m.solid("box", (0, 0, .28), (.868, .591, .56))
    crate(m)
    hawser(m)
