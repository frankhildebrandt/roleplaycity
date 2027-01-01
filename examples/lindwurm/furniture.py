"""Shop fittings: the counter, the wall of drawers and the pull-out cabinets in the storeroom."""

from functools import cache

from PIL import Image, ImageDraw

from brand import text
from materials import (AMBER, BARK, BRASS, CELADON, CREAM, FOREST, GLASS, HONEY, LINEN, MOSS, OAK, STEEL,
                       UMBER, WHITE)
from wares import bottle, jar, parcel

NAMES = ("Salbei", "Kamille", "Fenchel", "Minze", "Thymian", "Melisse", "Arnika", "Lindenbl.", "Anis", "Kümmel",
         "Hagebutte", "Malve", "Holunder", "Baldrian", "Ringelbl.", "Süßholz")


def door(m):
    """Recessed pulls stay inside the 22 cm pocket of the divider."""
    m.solid("blatt", (0, 0, 1.214), (1.32, .088, 2.428))
    m.box(AMBER, (0, 0, 1.214), (1.32, .088, 2.428))
    for face in (0, 180):
        with m.frame((0, 0, 0), face):
            m.box(MOSS, (0, -.048, .62), (1.06, .012, .96))
            m.box(CELADON, (0, -.048, 1.76), (1.06, .012, 1.1))
            if not m.near:
                continue
            m.box(UMBER, (0, -.05, 1.155), (1.14, .018, .05))
            x = -.56 if not face else .56
            m.box(BRASS, (x, -.052, 1.15), (.07, .016, .3), .006)
            if m.fine:
                for u in (-.27, .27):
                    m.box(AMBER, (u, -.055, .62), (.02, .012, .9))
                m.box(BARK, (x, -.061, 1.15), (.035, .008, .22))
                m.box(BRASS, (0, -.052, .08), (1.24, .014, .14))


def counter(m):
    """Glazed green tiles face the customers. The staff side is open for bags and boxes."""
    w = 5.6
    m.solid("theke", (0, 0, .5), (w, .88, 1))
    m.box(AMBER, (0, -.14, .46), (w-.1, .56, .92))
    m.box(BARK, (0, -.16, .06), (w-.06, .6, .12))
    m.slab(OAK, (0, 0, .96), (w, .9, .08), .07)
    m.box(BRASS, (0, -.425, .905), (w-.08, .02, .03))
    for s in (-1, 1):
        m.box(AMBER, (s*(w/2-.09), 0, .46), (.1, .8, .92))
    if not m.near:
        m.box(MOSS, (0, -.425, .5), (w-.3, .02, .68))
        return
    for i in range(7):
        x = (i-3)*.765
        m.box(UMBER, (x, -.424, .52), (.72, .02, .72))
        for j in range(4 if m.fine else 1):
            for k in range(4 if m.fine else 1):
                if m.fine:
                    paint = (MOSS, CELADON, FOREST, MOSS, MOSS)[(3*j+5*k+i) % 5]
                    m.box(paint, (x+(j-1.5)*.165, -.438, .52+(k-1.5)*.165), (.155, .016, .155), .004)
                else:
                    m.box(MOSS, (x, -.438, .52), (.66, .016, .66))
    for i in range(4):
        x = (i-1.5)*1.3
        m.box(OAK, (x, .29, .8), (1.16, .05, .16))
        m.box(OAK, (x, .2, .42), (1.2, .32, .03))
        m.box(UMBER, (x+.64, .2, .46), (.04, .36, .9))
        if m.fine:
            m.disc(BRASS, (x, .33, .8), .022, .04, "+y", 10)
            for k in range(3):
                m.box(LINEN, (x-.36+.3*k, .2, .5), (.22, .2, .13), .008)


@cache
def labels():
    """Hand-lettered enamel plates for half the drawers. Drawn undistorted, then squeezed to save memory."""
    w, h = 1344, 512
    art = Image.new("RGB", (w, h), UMBER)
    d = ImageDraw.Draw(art)
    step, rise = w/8, h/6
    for i in range(8):
        for j in range(6):
            x, y = i*step, j*rise
            shade = (i*7+j*11) % 5*3
            d.rectangle((x+2, y+2, x+step-3, y+rise-3), (141+shade, 90+shade, 48+shade//2))
            d.rectangle((x+5, y+5, x+step-6, y+rise-6), outline=(102, 62, 32))
            d.rectangle((x+26, y+13, x+step-27, y+41), CREAM)
            text(d, x+step/2, y+27, NAMES[(i*5+j*3) % 16], 20, BARK, True)
            d.ellipse((x+step/2-6, y+51, x+step/2+6, y+63), BRASS)
            d.arc((x+step/2-6, y+53, x+step/2+6, y+67), 20, 160, UMBER, 2)
    return art.resize((1024, 512), Image.LANCZOS)


def drawers(m):
    """Ninety-six drawers carry open shelves with amber bottles and porcelain jars."""
    w = 6
    m.solid("schrank", (0, 0, 1.45), (w, .46, 2.9))
    m.box(AMBER, (0, .02, .66), (w, .42, 1.2))
    m.box(BARK, (0, .03, .05), (w-.06, .38, .1))
    m.panel(labels(), (0, -.195, .68), w-.12, 1.12, tiles=(2, 1))
    m.slab(OAK, (0, 0, 1.29), (w+.04, .47, .06), .02)
    m.box(AMBER, (0, .205, 2.08), (w, .05, 1.56))
    m.box(AMBER, (0, 0, 2.87), (w+.06, .5, .08))
    m.box(CREAM, (0, -.02, 2.79), (w, .44, .08))
    for i in range(6):
        m.box(AMBER, ((i-2.5)*(w-.06)/5, .06, 2.04), (.05, .3, 1.46))
    for z in (1.79, 2.27):
        m.box(OAK, (0, .06, z), (w-.06, .3, .03))
    if not m.near:
        for z in (1.5, 2.0, 2.46):
            m.box(GLASS, (0, .1, z), (w-.3, .1, .26))
        return
    for row, z in enumerate((1.32, 1.805, 2.285)):
        for bay in range(5):
            for i in range(5):
                x = (bay-2)*(w-.06)/5+(i-2)*.215
                kind = (row*3+bay*2+i) % 7
                with m.frame((x, .05, z)):
                    if kind in (2, 5):
                        jar(m, .07, .24, CREAM if kind == 2 else CELADON)
                    elif kind == 6 and m.fine:
                        parcel(m, .15, .12, .2, CREAM)
                    else:
                        bottle(m, .052+.008*(i % 3), .27+.03*((i+bay) % 3))
    m.disc(BRASS, (0, -.2, 2.72), .014, w-.3, "+x", 8)
    if m.fine:
        # The library ladder hooks over the rail and stands clear of the drawers.
        for s in (-1, 1):
            m.rail(OAK, [(1.9+s*.2, -.215, 2.74), (1.9+s*.2, -.222, .02)], .018, sides=6)
        for k in range(8):
            m.box(OAK, (1.9, -.22, .3+.3*k), (.38, .02, .035))


def cabinet(m):
    """Three tall pull-outs. Their open sides show full baskets when seen at an angle."""
    m.solid("schrank", (0, 0, 1.1), (1.5, .74, 2.2))
    m.box(LINEN, (0, .03, 1.1), (1.5, .68, 2.2))
    m.box(BARK, (0, 0, .05), (1.46, .66, .1))
    for i in (-1, 0, 1):
        x = i*.49
        m.box(CELADON if i else MOSS, (x, -.335, 1.14), (.47, .05, 2.04), .006)
        if not m.near:
            continue
        m.box(BRASS, (x+.16, -.385, 1.16), (.022, .022, .5))
        for z in (.94, 1.38):
            m.box(BRASS, (x+.16, -.37, z), (.02, .04, .02))
        m.box(CREAM, (x-.06, -.363, 1.86), (.2, .008, .09))
        if m.fine:
            m.box(AMBER, (x-.06, -.368, 1.86), (.14, .004, .02))
    m.box(AMBER, (0, .01, 2.2), (1.54, .74, .05))


def shelf(m):
    """A wall shelf with remedies for self-service, in the house colours."""
    w = 1.8
    m.solid("regal", (0, 0, 1.05), (w, .4, 2.1))
    m.box(AMBER, (0, .18, 1.05), (w, .04, 2.1))
    for s in (-1, 1):
        m.box(AMBER, (s*(w/2-.025), 0, 1.05), (.05, .4, 2.1))
    m.box(UMBER, (0, 0, .07), (w, .38, .14))
    m.box(AMBER, (0, -.01, 2.12), (w+.06, .44, .06))
    for k in range(5):
        z = .15+.385*k
        m.box(OAK, (0, -.01, z), (w-.1, .36, .03))
        if not m.near:
            m.box((CELADON, CREAM, GLASS, CREAM, MOSS)[k], (0, .03, z+.14), (w-.2, .2, .22))
            continue
        m.box(BRASS, (0, -.195, z), (w-.1, .012, .034))
        for i in range(8):
            x = (i-3.5)*.205
            with m.frame((x, -.04, z+.016)):
                if k in (0, 3):
                    parcel(m, .16, .2, .17+.03*(i % 2), (CREAM, CELADON, MOSS, LINEN)[(i//2+k) % 4])
                elif k == 2:
                    bottle(m, .055, .25)
                elif k == 1:
                    jar(m, .07, .13 if i % 3 else .2, (WHITE, CELADON)[i % 2])
                else:
                    parcel(m, .17, .14, .11, (MOSS, CREAM)[i % 2])
                    if m.fine:
                        with m.frame((0, 0, .112), 8*(i % 3-1)):
                            parcel(m, .16, .13, .1, (CREAM, CELADON)[i % 2])


def bench(m):
    """The marble worktop of the dispensary, with drawers on both sides."""
    m.solid("tisch", (0, 0, .46), (2.4, 1.1, .92))
    m.box(MOSS, (0, 0, .47), (2.2, .9, .74))
    m.box(BARK, (0, 0, .06), (2.12, .8, .12))
    m.slab(WHITE, (0, 0, .89), (2.4, 1.1, .06), .05)
    if not m.near:
        return
    for face in (0, 180):
        with m.frame((0, 0, 0), face):
            for i in range(4):
                for z, h in ((.72, .18), (.36, .46)):
                    x = (i-1.5)*.54
                    m.box(CELADON, (x, -.456, z), (.5, .02, h), .006)
                    m.box(BRASS, (x, -.478, z+h*.2), (.13, .024, .02))
    if m.fine:
        m.box(STEEL, (0, 0, .922), (.5, .36, .004))


def podium(m):
    """A low stand in the shop windows. The medallion looks out onto the pavement."""
    m.solid("podest", (0, 0, .22), (2.6, .62, .44))
    m.box(AMBER, (0, 0, .2), (2.5, .56, .4))
    m.slab(OAK, (0, 0, .42), (2.6, .62, .04), .05)
    if m.near:
        for s in (-1, 1):
            m.box(UMBER, (0, s*.285, .2), (2.3, .012, .28))


def lamp(m):
    """An opal globe on a brass rod. The origin is the ceiling rose."""
    from examples.glow import lamp as shine
    m.disc(BRASS, (0, 0, -.02), .09, .04, sides=16)
    m.disc(BRASS, (0, 0, -.35), .012, .66, sides=8)
    m.disc(BRASS, (0, 0, -.69), .07, .06, sides=16)
    m.oval(shine(CREAM), (0, 0, -.86), (.17, .17, .16), sides=20)


def rug(m):
    """A coir mat at the corner door."""
    m.box(UMBER, (0, 0, .005), (1.9, 1.1, .01))
    if m.near:
        m.box(HONEY, (0, 0, .006), (1.78, .98, .012))
    if m.fine:
        for s in (-1, 1):
            m.box(UMBER, (0, s*.41, .0065), (1.66, .03, .012))
