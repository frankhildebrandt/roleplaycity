"""Paint mixing service and an open workbench for putting together a nest box."""

from functools import lru_cache

from farben import NAMES, TINTS, tin
from printshop import (BIRCH, DARK, DEEP, GOLD, INK, OAK, PAPER, PETROL, RED, SILVER, STEEL, WHITE,
                       canvas, label, pegboard, ruler, text, wood)
from service import bell, counter
from werkzeug import drill, hammer, saw


@lru_cache
def samples():
    image, d = canvas(576, 384, WHITE)
    d.rectangle((0, 0, 576, 62), DEEP)
    text(d, (288, 31), "Farbtöne aus Lindenholm", 34, WHITE, 510, 8)
    for i, name in enumerate(NAMES):
        x = i * 92 + 58
        text(d, (x, 89), name, 19, INK, 85)
        rgb = tuple(bytes.fromhex(TINTS[i][1:]))
        for j in range(5):
            y = j * 52 + 109
            tint = tuple(round(v + (255 - v) * (.79 - .19 * j)) for v in rgb)
            d.rounded_rectangle((x - 43, y, x + 43, y + 48), 4, tint)
            text(d, (x - 26, y + 34), f"{i + 1}{j + 1}", 14, INK if j < 3 else WHITE)
    return image


def mast(m, title, half_width, y, z):
    """Fix the two-sided header to the workshop furniture, clear of the main aisles."""
    for s in (-1, 1):
        m.box(DARK, (s * (half_width - .098), (y + 2.98) / 2, z), (.09, 2.98 - y, .122))
    sign = label(title, DEEP, WHITE, (768, 128))
    m.box(DEEP, (0, 3.218, z), (2 * half_width, .612, .164), front=sign, back=sign)
    m.box(GOLD, (0, 2.906, z), (2 * half_width + .012, .056, .182))


def color_menu(m):
    m.box(DEEP, (0, 1.206, -.39), (3.569, 2.412, .131))
    m.box(PETROL, (0, .468, -.023), (3.583, .936, .822))
    m.box(BIRCH, (0, .945, 0), (3.617, .08, .945), top=wood())
    m.box(OAK, (-.674, 1.695, -.271), (2.173, 1.395, .095), front=samples())
    with m.frame(yaw=180):
        m.panel(samples(), (0, 1.416, .462), 2.706, 1.804)
    mast(m, "Farbmischservice", 1.809, 2.405, -.391)


def farbmischer(m):
    m.solid("mischer", (0, 1.22, 0), (3.617, 2.44, .945))
    color_menu(m)
    with m.frame((1.109, .985, .039)):
        m.box(STEEL, (0, .514, -.185), (1.116, 1.028, .256))
        m.box(DARK, (0, .069, .067), (1.125, .138, .614))
        m.box(DEEP, (0, .931, .05), (1.126, .347, .736),
              front=label("DOSIERUNG", PETROL, PAPER, (288, 80)))
        m.box(SILVER, (0, .7, .109), (.243, .133, .256))
        m.disc(DARK, (0, .586, .109), .049, .117, 12)
        tin(m, 0, .138, .109, 2, handle=True)
        for i, color in enumerate(TINTS):
            x = (i - 2.5) * .175
            m.disc(color, (x, 1.245, .107), .078, .312, 10)
            if not m.lod:
                m.disc(DARK, (x, 1.409, .107), .081, .023, 10)
    if m.lod < 2:
        for i in range(3):
            m.box(DEEP, ((i - 1) * 1.15, .479, .384), (1.104, .761, .027))
            m.box(SILVER, ((i - 1) * 1.15, .787, .4), (.34, .043, .048))
        for i in range(5):
            m.disc(TINTS[i], (-1.47 + i * .381, 1.085, .23), .135, .2, 10, top=WHITE)


def farbtheke(m):
    counter(m, 3.35)
    m.panel(label("Farbberatung", PETROL, WHITE, (512, 96)), (0, .524, .463), 2.276, .424)
    for i, color in enumerate(TINTS):
        m.box(color, ((i - 2.5) * .521, .286, .469), (.482, .047, .023))
    if m.lod < 2:
        bell(m, 1.19, 1.02, .166)
        tin(m, -1.244, 1.02, .031, 1, handle=True)
        m.box(DARK, (.236, 1.045, .031), (.692, .05, .468), top=samples())
    if not m.lod:
        for i, color in enumerate(TINTS):
            with m.frame((-.597, 1.024 + i * .009, .083), yaw=21 * i - 53):
                m.box(color, (0, 0, -.171), (.073, .008, .384))
                m.box(PAPER, (0, .004, -.007), (.074, .008, .072))
        m.disc(STEEL, (-.597, 1.076, .083), .019, .026, 8)


@lru_cache
def courses():
    image, d = canvas(396, 312, PAPER)
    d.rectangle((0, 0, 395, 65), PETROL)
    text(d, (198, 33), "Heute am Werktisch", 34, WHITE, 365, 8)
    for i, (hour, title) in enumerate((("10 Uhr", "Nistkasten bauen"), ("14 Uhr", "Holz verbinden"),
                                        ("17 Uhr", "Werkzeugpflege"))):
        y = 112 + 73 * i
        d.rounded_rectangle((16, y - 25, 117, y + 25), 6, GOLD)
        text(d, (65, y), hour, 24, INK, 89)
        text(d, (254, y), title, 26, INK, 242)
    return image


def kursregal(m):
    m.solid("regal", (0, 1.19, 0), (3.61, 2.38, .792))
    m.box(DEEP, (0, .443, 0), (3.61, .886, .777))
    m.box(OAK, (0, .922, 0), (3.63, .096, .836), front=ruler(3.63), top=wood())
    m.box(DEEP, (0, 1.694, -.317), (3.609, 1.457, .139), front=pegboard())
    m.box(OAK, (.908, 1.717, -.19), (1.613, 1.273, .128), front=courses())
    with m.frame(yaw=180):
        m.panel(courses(), (0, 1.557, .391), 1.866, 1.472)
    mast(m, "Mitmach-Werkstatt", 1.81, 2.415, -.318)
    if m.lod == 2:
        return
    for i in range(3):
        x = -1.424 + i * .546
        hammer(m, (x, 2.176, -.139), (RED, PETROL, GOLD)[i])
        m.box(DARK, (x, 2.127, -.186), (.139, .029, .146))
        with m.frame((x, 1.701, -.138)):
            saw(m)
        m.box(STEEL, (x - .18, 1.586, -.193), (.034, .04, .13))
        m.box(OAK, ((i - 1) * 1.15, .47, .395), (1.107, .677, .033), front=wood())
        m.box(DARK, ((i - 1) * 1.15, .761, .422), (.329, .041, .038))
    if not m.lod:
        drill(m, (.811, .97, .197), GOLD)
        drill(m, (1.386, .97, .197))
