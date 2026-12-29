"""Small-scale beekeeping equipment, from removable comb frames to jars on the counter."""

from functools import cache, partial
from math import cos, sin, tau

from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering
from examples.woodland.materials import (
    CEDAR, CREAM, END, GOLD, IRON, OAK, OXIDE, PINE, STEEL, TEAL, ZINC, beam, planks,
)


def hive(m, paint):
    m.solid("box", (0, 0, .618), (.871, .896, 1.236))
    if m.near:
        for x in (-.323, .323):
            m.box(OAK, (x, 0, .136), (.106, .697, .272))
    else:
        m.box(OAK, (0, 0, .136), (.747, .634, .272))
    m.box(TEAL, (0, -.048, .298), (.882, .929, .084))
    for i, colour in enumerate((paint, CREAM, paint)):
        z = .475+i*.267
        m.box(colour, (0, 0, z), (.799, .748, .26), .009)
        if m.near:
            m.box(OAK, (0, -.39, z+.047), (.292, .053, .059), .006)
            if m.fine:
                for x in (-.362, .362):
                    m.disc(STEEL, (x, -.377, z), .012, .012, "+y", 7)
    m.box(IRON, (0, -.381, .376), (.45, .024, .061))
    m.box(PINE, (0, -.517, .337), (.512, .235, .04))
    for s in (-1, 1):
        beam(m, TEAL, (s*.488, 1.139), (0, 1.365), 0, .967, .078)
    if m.near:
        m.box(CEDAR, (0, 0, 1.181), (.643, .751, .088))
        if m.fine:
            for i in range(5):
                x, y = -.189+i*.084, -.472-.128*abs(cos(i))
                m.oval("#402C21", (x, y, .373), (.018, .029, .011), sides=5)
                m.box(GOLD, (x, y, .38), (.032, .011, .013))


def centrifuge(m):
    """Raised steel drum with an open basket, crank, drain cock and enamel collecting pail."""
    m.solid("drum", (0, 0, .741), (1.188, 1.188, 1.482))
    m.solid("pail", (0, -.708, .168), (.413, .486, .336))
    m.lathe("#AFC7C6", (0, 0, .478), [(0, 0), (.558, 0), (.558, .91), (.522, .91),
                                         (.522, .062), (0, .062)], 32)
    for i in range(3):
        with m.frame((0, 0, 0), i*120):
            m.box(TEAL, (0, .561, .521), (.115, .105, 1.042))
            m.box(IRON, (0, .561, .03), (.176, .173, .06))
            if m.near:
                m.box(OAK, (0, .237, 1.002), (.647, .067, .628))
                m.box(GOLD, (0, .277, 1.002), (.601, .018, .563))
    m.disc(IRON, (0, 0, 1.043), .048, .866, sides=12)
    m.box(TEAL, (0, 0, 1.413), (1.177, .116, .079))
    m.box(GOLD, (0, 0, 1.513), (.254, .184, .155), .028)
    m.rail(IRON, [(0, 0, 1.51), (.039, -.29, 1.51), (.039, -.29, 1.739),
                  (.039, -.49, 1.739)], .026, .035)
    m.disc(CEDAR, (.039, -.399, 1.739), .044, .218, "+y", 12)
    m.rail(GOLD, [(0, -.553, .591), (0, -.755, .591), (0, -.755, .478)], .036, .064)
    m.lathe(CREAM, (0, -.738, 0), [(0, 0), (.183, 0), (.215, .312), (.199, .312),
                                 (.175, .03), (0, .03)], 18)
    m.disc("#D47B19", (0, -.738, .196), .197, .014, sides=18)
    if m.near:
        for z in (.501, .775, 1.192, 1.352):
            m.lathe(STEEL, (0, 0, z), [(.555, 0), (.571, 0), (.571, .035), (.555, .035)], 32)
        m.disc(OXIDE, (0, -.657, .661), .067, .027, sides=12)
        if m.fine:
            path = [(.211*cos(tau*i/28), -.738, .274+.227*sin(tau*i/28)) for i in range(15)]
            m.rail(ZINC, path, .011, sides=5)
            for i in range(12):
                m.disc(STEEL, (.514*cos(tau*i/12), .514*sin(tau*i/12), .982), .009, .713, sides=6)


@cache
def cells():
    image = Image.new("RGB", (240, 156), "#AB5D12")
    d = ImageDraw.Draw(image)
    for i in range(19):
        for j in range(11):
            x, y = i*13.85, (j+.5*(i%2))*16
            d.regular_polygon((x, y, 7.6), 6, 30, GOLD if (i-7)**2+(j-6)**2 > 13 else "#DA841C")
    return image


def comb(m):
    """A frame leaning against its own broad bottom rail on the uncapping bench."""
    m.box(PINE, (0, 0, .248), (.749, .076, .466))
    m.panel(cells(), (0, -.039, .246), .66, .384)
    m.box(CEDAR, (0, 0, .025), (.754, .202, .05))
    if m.near:
        m.box(END, (0, 0, .492), (.812, .107, .052))
        if m.fine:
            for x in (-.351, .351):
                m.disc(IRON, (x, -.047, .469), .008, .016, "+y", 6)


def jars(m):
    m.box(planks(OAK, count=3), (0, 0, .029), (.846, .296, .058), .016)
    label = Image.new("RGB", (182, 89), CREAM)
    d = ImageDraw.Draw(label)
    lettering(d, (91, 23), "Wabengold", 32, TEAL, 163, "bold")
    lettering(d, (91, 61), "LINDENHONIG", 23, CEDAR, 155)
    for i in range(4):
        x = -.293+i*.195
        body = "#D8830D" if i%2 else "#F3AC24"
        m.disc(body, (x, 0, .154), .084, .192, sides=12)
        m.disc(TEAL, (x, 0, .253), .078, .032, sides=12)
        if m.near:
            m.disc(CREAM, (x, 0, .151), .085, .087, sides=12)
            if m.fine:
                m.panel(label, (x, -.086, .151), .122, .078)
                m.disc(GOLD, (x, 0, .269), .049, .004, sides=10)


models = {"wald_stock_gelb": partial(hive, paint=GOLD), "wald_stock_blau": partial(hive, paint="#599FA2"),
          "wald_schleuder": centrifuge, "wald_wabe": comb, "wald_honig": jars}
