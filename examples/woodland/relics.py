"""Traces of former patients and staff, all left behind on the last day of the season."""

from functools import cache

from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering
from examples.woodland.materials import (
    CEDAR, CREAM, IRON, OAK, OXIDE, TEAL, ZINC, placard, planks, printwork, weather,
)
from examples.woodland.spa_tiles import CERAMIC, COPPER

RUST = "#864930"


def cot(m):
    """The mattress is missing. Slats and a bent rail are all that remains of the hospital cot."""
    m.solid("frame", (0, 0, .318), (.966, 2.084, .636))
    m.solid("head", (0, 1, .902), (.966, .088, .634))
    metal = weather("#9B8E77", True)
    for x in (-.446, .446):
        m.box(metal, (x, 0, .527), (.066, 2.02, .112))
        for y, h in ((-.977, .793), (.977, 1.174)):
            m.disc(RUST, (x, y, h/2), .044, h, sides=10)
            if m.near:
                m.oval(CERAMIC, (x, y, h), (.066, .066, .066), sides=9)
                m.disc(IRON, (x, y, .069), .069, .067, "+x", 12)
    for y, h in ((-.977, .765), (.977, 1.142)):
        m.box(metal, (0, y, h), (.914, .067, .069))
        if m.near:
            for i in range(-2, 3):
                m.disc(RUST if i%2 else ZINC, (i*.147, y, (h+.511)/2), .016, h-.489, sides=8)
    wood = planks("#926E4B", count=2)
    if m.near:
        for i in (0, 1, 2, 3, 5, 6, 9, 10, 11):
            m.box(wood, (0, -.902+i*.164, .516), (.884, .119, .052))
        if m.fine:
            m.box(wood, (.227, -.104, .066), (.134, 1.091, .065), turn=(0, 0, 29))
            m.rail(RUST, [(-.446, -.517, .519), (-.446, -.517, .841),
                          (-.37, .321, .66), (-.446, .494, .519)], .026, .085)
            m.box(weather("#C0AF92"), (.134, .423, .597), (.687, .684, .12), .032, turn=(0, -6, -8))
    else:
        m.box(OAK, (0, 0, .498), (.872, 1.95, .081))


@cache
def rota():
    image = Image.new("RGB", (380, 482), "#D7CA9D")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 380, 94), TEAL)
    lettering(d, (190, 33), "Blassquell", 41, CREAM, 352, "italic")
    lettering(d, (190, 72), "BÄDERPLAN   •   SEPTEMBER", 21, CREAM, 353)
    for i, (hour, title) in enumerate((("7.30", "Morgenturnen"), ("8.30", "Trinkkur"), ("9.00", "Solebäder"),
                                      ("11.00", "Inhalation"), ("13.00", "Ruhezeit"), ("15.30", "Kurkonzert"))):
        y = 131+i*46
        d.line((11, y+21, 365, y+21), "#987654", 2)
        lettering(d, (59, y), hour, 27, TEAL, 96)
        lettering(d, (232, y), title, 30, CEDAR, 243)
    d.rectangle((20, 399, 360, 463), outline=OXIDE, width=5)
    lettering(d, (190, 430), "BETRIEB EINGESTELLT", 24, OXIDE, 315)
    return image


def schedule(m):
    placard(m, (0, 0, 0), (1.168, .091, 1.485), rota(), OAK)
    if m.near:
        for side in (-1, 1):
            m.box(CEDAR, (side*.593, 0, 0), (.061, .128, 1.523))


def bath(m):
    """A pair of corroded controls on the wall over each old brine bath."""
    for x, colour in ((-.249, OXIDE), (.249, COPPER)):
        m.disc(RUST, (x, -.077, .821), .046, 1.642, sides=12)
        m.disc(CERAMIC, (x, -.114, 1.514), .184, .084, "+y", 16)
        m.disc(colour, (x, -.166, 1.514), .143, .05, "+y", 16)
        if m.near:
            m.rail(CREAM, [(x, -.195, 1.524), (x+.072, -.195, 1.587)], .016, sides=5)
            m.disc(RUST, (x, -.142, 1.073), .034, .199, "+y", 12)
            m.box(colour, (x, -.248, 1.073), (.278, .042, .027))
            if m.fine:
                m.lathe(RUST, (x, -.245, 1.073), [(.113, 0), (.136, 0), (.136, .026),
                        (.113, .026), (.113, 0)], 18, (90, 0, 0))
    m.box(RUST, (0, -.077, .811), (.568, .086, .11))
    if m.near:
        placard(m, (0, -.044, 1.917), (1.607, .081, .366),
                printwork("SOLEBAD", "", COPPER, CERAMIC, True), RUST)


def files(m):
    """Loose records sit on the tiles or among the papers on the reception desk."""
    m.box(weather("#A47644"), (0, 0, .013), (.341, .446, .023), turn=(0, 0, 12))
    m.box(CERAMIC, (-.095, .039, .028), (.214, .308, .01), turn=(0, 0, 32))
    if m.near:
        m.box(CREAM, (.113, -.076, .036), (.252, .33, .009))
        m.panel(rota(), (.113, -.076, .041), .239, .318, (-90, 0, 0))
        m.box(TEAL, (.035, .12, .028), (.306, .06, .012), turn=(0, 0, 12))
        if m.fine:
            m.box(OXIDE, (-.11, -.167, .036), (.174, .026, .018), turn=(0, 0, 42))
            for i in range(5):
                m.box(OAK, (-.104, .067-i*.028, .035), (.113, .008, .003))


models = {"wald_eisenbett": cot, "wald_baederplan": schedule, "wald_sole": bath, "wald_akten": files}
