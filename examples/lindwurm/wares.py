"""Bottles, jars, scales and the two remedies sold at the till."""

from functools import cache

from brand import dragon, smooth, text
from materials import (AMBER, BARK, BRASS, CELADON, CREAM, FOREST, GLASS, GLOSS, HONEY, INK, IRON, LINEN, MOSS, OAK,
                       RUST, STEEL, UMBER, WHITE)


def bottle(m, r, h):
    """Amber glass with a paper label and a cork or a pale cap. The foot is the origin."""
    if not m.near:
        m.box(GLASS, (0, 0, h*.4), (1.8*r, 1.8*r, h*.8))
        return
    profile = [(r*.9, 0), (r, .012), (r, h*.62), (r*.42, h*.8), (r*.38, h*.9)]
    m.lathe(GLASS, (0, 0, 0), profile, 12)
    m.disc(CREAM, (0, 0, h*.95), r*.45, h*.11, sides=10)
    if m.fine:
        m.disc(LINEN, (0, 0, h*.34), r*1.02, h*.3, sides=12)
        m.disc(AMBER, (0, 0, h*.38), r*1.035, h*.035, sides=12)


def jar(m, r, h, paint):
    """A porcelain jar with a domed lid."""
    if not m.near:
        m.box(paint, (0, 0, h/2), (1.8*r, 1.8*r, h))
        return
    m.lathe(paint, (0, 0, 0), [(r*.8, 0), (r, h*.1), (r, h*.66), (r*.84, h*.74), (r*.94, h*.76), (r*.9, h*.84),
                               (r*.3, h*.93), (r*.2, h), (.001, h*1.02)], 12)
    if m.fine:
        m.disc(AMBER, (0, 0, h*.42), r*1.015, h*.2, sides=12)
        m.disc(CREAM, (0, 0, h*.42), r*1.025, h*.1, sides=12)


def parcel(m, w, d, h, paint):
    """A folded carton with a stripe in the second house colour."""
    m.box(paint, (0, 0, h/2), (w, d, h))
    if m.fine:
        m.box(AMBER if paint != MOSS else CREAM, (0, -d/2, h*.3), (w*1.002, .004, h*.16))
        m.box(FOREST if paint != FOREST else CREAM, (0, -d/2, h*.68), (w*.5, .004, h*.1))


@cache
def bandage_art():
    def draw(d):
        d.rectangle((0, 0, 2048, 180), AMBER)
        d.rectangle((0, 180, 2048, 210), BRASS)
        dragon(d, 430, 690, 350)
        text(d, 1330, 560, "Verband", 300, AMBER)
        text(d, 1330, 850, "4 m elastisch", 130, FOREST)
    return smooth(512, 288, draw, CREAM)


@cache
def salve_art():
    def draw(d):
        d.ellipse((6, 6, 1018, 1018), CREAM)
        d.ellipse((50, 50, 974, 974), MOSS)
        d.ellipse((80, 80, 944, 944), CREAM)
        dragon(d, 530, 440, 290)
        text(d, 512, 800, "Salbe", 190, AMBER)
    return smooth(256, 256, draw, CREAM)


def bandages(m):
    """A small pyramid of cartons and one opened roll for the counter."""
    for i, (x, z, yaw) in enumerate(((-.1, 0, 3), (.1, 0, -4), (0, .104, 6))):
        with m.frame((x, 0, z), yaw):
            m.framed(CREAM, (0, 0, .052), (.184, .1, .104), bandage_art(), (.18, .1))
            if m.near:
                m.box(AMBER, (0, 0, .1), (.186, .102, .01))
    with m.frame((.29, -.02, 0), 20):
        m.disc(WHITE, (0, 0, .045), .045, .07, "+x", 16)
        if m.near:
            m.disc(LINEN, (0, 0, .045), .016, .074, "+x", 10)
            m.box(WHITE, (0, -.07, .003), (.07, .14, .005))


def salves(m):
    """Flat tins in two stacks, one of them open."""
    for x, count in ((-.1, 3), (.03, 2)):
        for k in range(count):
            m.disc(BRASS, (x, 0, .016+.034*k), .055, .03, sides=20)
            if m.fine:
                m.disc(CELADON, (x, 0, .016+.034*k), .0555, .012, sides=20)
        m.panel(salve_art(), (x, 0, .034*count-.002), .104, .104, (-90, 0, 0), circle=True)
    m.disc(BRASS, (.16, -.03, .014), .055, .028, sides=20)
    if m.near:
        m.disc(CREAM, (.16, -.03, .0285), .049, .003, sides=20)


def scales(m):
    """A beam balance on a walnut drawer, in slight disagreement with itself."""
    m.box(UMBER, (0, 0, .04), (.46, .22, .08), .008)
    m.box(OAK, (0, -.112, .04), (.3, .006, .05))
    m.lathe(BRASS, (0, 0, .08), [(.05, 0), (.045, .015), (.014, .04), (.011, .3), (.018, .32), (.006, .36)], 12)
    m.box(BRASS, (0, 0, .385), (.4, .012, .014), turn=(0, 4, 0))
    for s in (-1, 1):
        x, top = s*.195, .385-s*.0135
        low = top-.2
        m.lathe(BRASS, (x, 0, low), [(.001, 0), (.05, .006), (.07, .02), (.073, .022)], 16)
        if m.near:
            for a, b in ((-.06, -.02), (.06, -.02), (0, .065)):
                m.rail(BRASS, [(x, 0, top), (x+a, b, low+.02)], .0018, sides=3)
    if m.fine:
        m.disc(BRASS, (0, -.118, .04), .01, .012, "+y", 10)
        m.oval(CELADON, (-.195, 0, .385+.0135-.2+.02), (.036, .036, .016))
        for i, r in enumerate((.014, .011, .008)):
            m.disc(BRASS, (.1+.035*i, -.07, .08+r), r, 2*r, sides=10)


def mortar(m):
    """A heavy porcelain mortar, the household relative of the one on the sign."""
    m.lathe(WHITE, (0, 0, 0), [(.075, 0), (.08, .012), (.05, .035), (.07, .06), (.105, .12), (.115, .17),
                               (.122, .175), (.118, .185), (.1, .18), (.085, .12), (.04, .08), (.001, .075)], 20)
    m.rail(OAK, [(.02, 0, .09), (.1, .02, .3)], .014, sides=8)
    if m.near:
        m.oval(OAK, (.104, .021, .31), (.022, .022, .026))
        m.disc(CELADON, (0, 0, .1), .066, .012, sides=16)


def globe(m, paint=RUST):
    """A show globe with tinted water, as pharmacies used to hang in their windows."""
    m.lathe(BRASS, (0, 0, 0), [(.13, 0), (.13, .02), (.05, .05), (.035, .12), (.07, .16), (.09, .17)], 16)
    profile = [(.06, .16), (.15, .22), (.19, .33), (.17, .44), (.09, .54), (.045, .6), (.04, .74), (.06, .76)]
    m.lathe(paint, (0, 0, 0), profile, 24)
    m.lathe(BRASS, (0, 0, .76), [(.065, 0), (.06, .02), (.02, .05), (.03, .08), (.02, .11), (.001, .15)], 12)


def window(m):
    """Three show globes among bottles, sized for the podium behind the glass."""
    from examples.glow import screen
    for x, paint in ((-.62, screen("#b4532f")), (.02, screen("#4f9a84")), (.66, screen("#d3952f"))):
        with m.frame((x, .02, 0)):
            globe(m, paint)
    for x, r, h in ((-1.05, .07, .36), (-.32, .06, .27), (.36, .07, .31), (1.04, .075, .39)):
        with m.frame((x, -.04, 0)):
            bottle(m, r, h)
    if m.near:
        with m.frame((-.88, -.14, 0), 12):
            parcel(m, .17, .1, .11, CREAM)
        with m.frame((.9, -.15, 0)):
            jar(m, .07, .17, CELADON)


def set_out(m):
    """Stock bottles, tins and a spoon on the worktop of the dispensary."""
    for i in range(5):
        with m.frame((-.42+.15*i, .1+.03*(i % 2), 0)):
            bottle(m, .05, .22+.03*(i % 3))
    for i in range(3):
        with m.frame((-.3+.19*i, -.08, 0)):
            jar(m, .06, .12, WHITE)
    m.box(LINEN, (.36, -.03, .003), (.24, .32, .006), turn=(0, 0, 9))
    if m.near:
        m.disc(STEEL, (.36, -.02, .012), .005, .2, "+y", 6)
        m.oval(STEEL, (.36, -.13, .014), (.016, .026, .006))
    if m.fine:
        for i in range(7):
            m.box(INK, (.36, .09-.03*i, .0065), (.16-.02*(i % 3), .005, .001), turn=(0, 0, 9))
