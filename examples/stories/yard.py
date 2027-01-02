"""Entrance grid, weighbridge and step-free office looking onto the lorry lane."""

from functools import partial
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.glow import lamp
from examples.motel.paint import faces
from examples.stories.paint import BONE, GOLD, INK, ORANGE, RUST, STEEL, ZINC, plaque
from examples.stories.salvage import PAINT, checks, warning

SLAB, BLUE, PALE = "#797773", "#265461", "#C2D0C6"


def aggregate():
    image = Image.new("RGB", (192, 192), SLAB)
    d, random = ImageDraw.Draw(image), Random(42)
    for _ in range(1650):
        x, y = random.randrange(192), random.randrange(192)
        n = random.randrange(-13, 11)
        d.ellipse((x, y, x+random.randrange(5), y+random.randrange(4)), (121+n, 119+n, 115+n))
    d.line([(0, 0), (0, 191), (191, 191)], "#656361", 2)
    return image


def court(m):
    """Use one tiled mesh for the entire hardstand, with no change to vehicle height."""
    for x in range(-39, 42, 6):
        for y in range(-33, 36, 6):
            m.put(aggregate, gw.panel((6, 6), at=(x, y, .009)), 1)
    m.box(SLAB, (0, 0, .0045), (84, 72, .009), first=2)
    for y in (-.88, 4.88):
        for x in (-7.81, -3.1, 1.61, 6.32, 11.03, 34.92, 39.63):
            m.put(GOLD, gw.panel((3.15, .16), at=(x, y, .021)), 1)
    for x in (4.81, 36.88):
        arrow = [(-1.673, 0), (-.087, -1.053), (-.087, -.329), (1.673, -.329),
                 (1.673, .329), (-.087, .329), (-.087, 1.053)]
        m.put(BONE, gw.panel(arrow, at=(x, 2, .019)), 1)
    for i in range(48):
        m.put(BONE, gw.panel((.211, .788), at=((i % 16)*.436+20.92, 5.61+1.158*(i//16), .021)), 0)
    for x in (10.46, 18.11, 25.76, 33.41):
        m.put(GOLD, gw.panel((.163, 8.59), at=(x, -23.2, .022)), 1)


def corrugated():
    """Keep the rib pattern in the texture when its raised edges disappear."""
    image = Image.new("RGB", (504, 192), "#63706E")
    d, random = ImageDraw.Draw(image), Random(29)
    for i in range(21):
        x = i*24+9
        d.rectangle((x, 0, x+8, 191), "#536462")
        d.line((x, 0, x, 191), "#94A19A", 2)
        d.line((x+9, 0, x+9, 191), "#445456", 2)
        d.line((x+13, 0, x+13, random.randrange(8, 77)), "#73564A", 2)
    return image


def wall(m):
    m.box(corrugated, (0, 0, 1.293), (6, .121, 2.481))
    m.box(STEEL, (0, 0, .334), (6, .27, .669))
    for j in range(21):
        m.box("#536462", (-2.82+j*.283, 0, 1.521), (.106, .178, 2.021), last=0)
    for x in (-2.96, 0):
        m.box(RUST, (x, 0, 1.304), (.128, .226, 2.608))
        for h in (.344, 2.276):
            m.disk(ZINC, (x, 0, h), .046, .312, "y", 8, 0)
    m.box(INK, (0, 0, 2.516), (6, .201, .105), last=1)
    m.solid("blech", (0, 0, 1.276), (6, .258, 2.552))


def gate(m):
    for s in (-1, 1):
        m.box(BLUE, (s*5.829, 0, 3.386), (.646, .786, 6.772))
        m.box(INK, (s*5.829, 0, .466), (.948, 1.102, .932), .064)
        m.box(ORANGE, (s*5.829, 0, 1.967), (.692, .806, 2.244))
        for j in range(6):
            m.box(BONE, (s*5.829, 0, 1.119+j*.351), (.702, .832, .164), last=1)
        m.disk(INK, (s*5.829, 0, 6.865), .251, .192)
        m.disk(lamp(GOLD), (s*5.829, 0, 7.054), .189, .208, last=1)
        m.tube(BLUE, [(s*5.829, 0, 3.342), (s*4.363, 0, 5.237)], .151, 1)
        m.solid("tor"+str(s), (s*5.829, 0, 3.386), (.785, .914, 6.772))
    for z in (5.138, 6.644):
        m.box(BLUE, (0, 0, z), (11.8, .378, .26))
    plaque(m, (0, 0, 5.88), 8.53, "SCHROTTKLIPPE", "MÜLLHALDE    /    SÜDHAFEN", INK, GOLD, both=True, depth=.532)
    for i in range(13):
        m.box(ORANGE, ((i-6)*.873, 0, 5.121), (.418, .426, .228), turn=(0, 24, 0), last=1)
        m.disk(ZINC, ((i-6)*.873, 0, 6.64), .043, .424, "y", 8, 0)
    m.solid("schild", (0, 0, 5.889), (11.37, .532, 2.146))


def scale_bed():
    image = Image.new("RGB", (720, 240), ZINC)
    d = ImageDraw.Draw(image)
    for x in range(0, 721, 80):
        d.line((x, 0, x, 239), INK, 3)
    return image


def scale(m):
    m.box(INK, (0, 0, .017), (14.33, 5.412, .034), last=0)
    m.box(INK, (0, 0, .023), (14.33, 5.412, .046), top=scale_bed, first=1)
    for i in range(9):
        x = (i-4)*1.555
        m.box(ZINC, (x, 0, .033), (1.507, 4.88, .024), top=checks, last=0)
        for j in range(5):
            m.box(STEEL, (x+(j-2)*.253, 0, .047), (.062, 4.71, .006), last=0)
    for s in (-1, 1):
        y = s*2.589
        kerb = gw.box(14.227, .304, .46, at=(0, y, .256))
        faces(m, kerb, GOLD, warning, back=warning)
        for x in (-6.77, 0, 6.77):
            m.box(STEEL, (x, y, .496), (.287, .322, .043), .012, last=0)
        for x in (-6.77, -3.4, 0, 3.4, 6.77):
            m.box(STEEL, (x, y, .556), (.111, .133, 1.071))
            m.box(lamp("#FFB73C"), (x, y, 1.069), (.131, .155, .11), last=1)
        m.disk(ORANGE, (0, y, .912), .069, 13.629, "x", 12)
        m.solid("rand"+str(s), (0, y, .542), (14.24, .336, 1.084))


def display(m, title="WAAGE"):
    m.disk(INK, (0, 0, 1.914), .139, 3.428, sides=20)
    m.lathe(STEEL, (0, 0, 0), [(.195, 0), (.195, .064), (.158, .098), (.158, .27)], 16)
    m.box(PAINT, (0, -.258, 3.841), (2.649, .224, .068), .024, last=0)
    m.box(ORANGE, (0, 0, 3.025), (2.766, .494, 1.691), .094)
    plaque(m, (0, -.252, 3.041), 2.574, "0 0 0 0 0   kg", base=INK, trim=GOLD)
    plaque(m, (0, -.265, 3.604), 1.842, title, base=BLUE)
    for i in range(3):
        x = (i-1)*.753
        m.disk(INK, (x, -.277, 2.486), .165, .087, "y", 24, 1)
        m.disk((RUST, GOLD, lamp("#52EB81"))[i], (x, -.317, 2.486), .132, .039, "y", 24, 1)
        m.disk("#FCEACA", (x-.046, -.337, 2.541), .022, .007, "y", 8, 0)
    m.solid("fuss", (0, 0, 1.096), (.28, .294, 2.192))
    m.solid("anzeige", (0, 0, 3.021), (2.777, .51, 1.739))


def office(m):
    def shell(name, at, size, color=PALE):
        m.box(color, at, size)
        m.solid(name, at, size)

    m.box("#A79478", (0, 2.8, .018), (9.67, 5.727, .036))
    for s in (-1, 1):
        shell("wand"+str(s), (s*4.776, 2.8, 1.685), (.154, 5.627, 3.37))
        for j in range(18):
            m.box(BLUE, (s*4.877, .158+j*.309, 1.69), (.082, .197, 3.38), last=1)
        for y in (0, 5.602):
            m.box(INK, (s*4.778, y, 1.704), (.227, .236, 3.408))
    shell("hinten", (0, 5.6, 1.685), (9.63, .154, 3.37))
    shell("etage", (0, 2.32, 3.44), (10.08, 7.205, .194), BLUE)
    shell("links", (-4.365, 0, 1.672), (.862, .176, 3.344), BLUE)
    shell("mitte", (-1.818, 0, 1.674), (.879, .176, 3.348), BLUE)
    shell("rechts", (3.978, 0, 1.674), (1.61, .176, 3.348), BLUE)
    shell("sturz", (-3.095, 0, 2.976), (1.68, .164, .786))
    shell("schalter", (.908, -.079, .56), (4.572, .333, 1.12))
    shell("blende", (.908, .017, 2.925), (4.572, .192, .839))
    m.box(INK, (.908, -.062, 1.129), (4.846, 1.014, .093), .029)
    m.solid("tresen", (.908, -.062, 1.129), (4.846, 1.014, .093))
    m.solid("strebe", (1.384, .006, 1.838), (.083, .16, 1.425))
    for x in (-1.361, 1.384, 3.17):
        m.box(INK, (x, .006, 1.838), (.083, .16, 1.425), last=1)
    m.box(BLUE, (0, -.137, 2.955), (9.659, .122, .704))
    plaque(m, (.832, -.242, 2.949), 2.621, "ANNAHME", base=INK)
    plaque(m, (-3.117, -.232, 2.939), 1.84, "BÜRO", base=INK)
    plaque(m, (.947, -.263, .598), 2.786, "WIEGESCHEINE", base=ORANGE)
    for i in range(12):
        m.box(ORANGE, ((i-5.5)*.81, -1.29, 3.453), (.791, .064, .188), last=1)
        m.disk(ZINC, ((i-5.5)*.81, -1.331, 3.453), .043, .048, "y", 8, 0)
    m.box(lamp(BONE), (.95, -.878, 3.318), (3.04, .172, .043), last=1)


assets = {
    "story_hof": court, "story_blechwand": wall, "story_schrottklippe": gate,
    "story_waage": scale, "story_anzeige": display,
    "story_anzeige_en": partial(display, title="SCALE"), "story_annahme": office,
}
