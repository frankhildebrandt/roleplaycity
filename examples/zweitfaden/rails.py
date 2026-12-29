"""Salvaged brass rails. Face two mended pieces forward, fan different cuts between them."""

from materials import CLOTH, COAL, CORAL, DENIM, FIR, GOLD, HONEY, INK, IVORY, JADE, PLUM, SKY, WINE
from textiles import cloth, swatch

LOOKS = {
    "jeans": (("jeans", DENIM), ("strick", CORAL), ("jeans", SKY), ("kleider", WINE),
              ("jeans", INK), ("strick", JADE), ("jeans", DENIM), ("jeans", SKY)),
    "kleider": (("kleider", WINE), ("jeans", SKY), ("kleider", CORAL), ("strick", GOLD),
                ("kleider", JADE), ("kleider", PLUM), ("jeans", DENIM), ("kleider", FIR)),
    "strick": (("strick", GOLD), ("strick", PLUM), ("kleider", JADE), ("strick", WINE),
               ("jeans", SKY), ("strick", INK), ("strick", JADE), ("strick", CORAL)),
}


def garment(m, cut, colour, i):
    hero = i in (0, 7)
    skirt = cut == "kleider"
    width = .293 if skirt else .214
    hem = (-1.35 if skirt else -.86 if cut == "jeans" else -.78) + .023*(i % 3)
    if not m.near:
        m.box(colour, (0, 0, (hem-.135)/2), (width*1.94, .104, -.135-hem))
        return
    paint = cloth(cut, colour) if hero else swatch(cut, colour)
    m.drape(paint, [(hem, width, .057), (-.54, .147 if skirt else .196, .059),
            (-.273, .207, .063), (-.187, .204, .045), (-.122, .078, .041)],
            20 if hero else 10, pleats=.076 if skirt else .024)
    for s in (-1, 1):
        low = -.413 if skirt else hem+.032
        m.drape(colour, [(low, .044, .044, s*.246), (-.261, .069, .059, s*.227),
                         (-.178, .037, .04, s*.184)], 10 if hero else 7)
        if m.fine:
            trim = (GOLD if skirt else SKY if cut == "jeans" else WINE)
            m.drape(trim, [(low, .047, .047, s*.246), (low+.064, .052, .05, s*.245)], 10 if hero else 6)
            if hero and not skirt:
                m.oval(FIR if cut == "strick" else WINE, (s*.243, -.048, -.523),
                       (.041, .012, .073), sides=9)
    if hero and m.fine:
        m.rail(COAL, [(.085, -.037, -.144), (.139, -.056, -.251)], .003, sides=5)
        m.box(IVORY, (.139, -.067, -.294), (.068, .011, .098), turn=(0, 10, 0))
        m.box(CORAL, (.139, -.074, -.305), (.042, .004, .013))


def rack(m, kind):
    h = 1.826
    m.slab(FIR, (0, 0, .113), (2.43, .746, .111), .08)
    m.solid("rack", (0, 0, .918), (2.43, .746, 1.836))
    for side in (-1, 1):
        x = side*1.16
        m.disc(INK, (x, 0, .953), .03, 1.772, sides=12)
        m.box(HONEY, (x, 0, .062), (.095, .713, .124))
        if m.near:
            for z in (.177, 1.72):
                m.disc(GOLD, (x, 0, z), .055, .074, sides=10)
            m.oval(GOLD, (x, 0, h+.033), (.052, .052, .052), sides=10)
    m.disc(GOLD, (0, 0, h), .022, 2.36, "+x", 12)
    for i, (cut, colour) in enumerate(LOOKS[kind]):
        x = (-.803, -.399, -.241, -.087, .069, .239, .399, .807)[i]
        yaw = (5, 65, 68, 71, 66, 64, 69, -7)[i]
        with m.frame((x, 0, h), yaw):
            if m.near:
                m.rail(HONEY, [(-.205, 0, -.19), (0, 0, -.095), (.205, 0, -.19)], .015, sides=5)
            if m.fine:
                m.rail(GOLD, [(0, 0, -.1), (0, 0, -.049), (0, .031, 0), (0, .017, .033),
                              (0, -.017, .033), (0, -.031, 0)], .006, sides=5)
            elif m.near:
                m.box(GOLD, (0, 0, -.06), (.02, .014, .12))
            garment(m, cut, colour, i)
    if m.near:
        for i in range(3):
            for j in range(2+i % 2):
                with m.frame(((i-1)*.674, -.021, .205+j*.072), i*3-j*5):
                    m.box(CLOTH[(i*3+j) % 10], (0, 0, 0), (.46, .378, .071), .013)
                    if m.fine:
                        m.box(IVORY, (.148, -.19, 0), (.048, .008, .024))
                        m.box(GOLD, (-.139, -.19, 0), (.018, .008, .056))
