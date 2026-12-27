"""Returns counter, parcel bays and a freestanding site directory."""

from functools import lru_cache

from printshop import (BIRCH, DARK, DEEP, GOLD, ICE, INK, MINT, OAK, PAPER, PETROL, RED, SILVER, STEEL,
                       WHITE, brand, canvas, font, imprint, label, text, wood)
from rack import carton
from signs import DEPARTMENTS
from terminal import receipt


def counter(m, width, finish=PETROL):
    """The wood worktop is 1.02 m high and one metre deep."""
    m.solid("counter", (0, .51, 0), (width, 1.02, 1))
    m.box(DEEP, (0, .069, 0), (width - .143, .138, .834))
    m.box(finish, (0, .529, 0), (width - .073, .819, .918))
    m.box(OAK, (0, .973, 0), (width, .094, 1), top=wood(), front=wood(OAK))
    if m.lod < 2:
        for i in range(2):
            x = (2 * i - 1) * width * .238
            m.box(DARK, (x, .548, -.458), (.453 * width, .679, .022))
            m.box(SILVER, (x, .798, -.488), (.29, .029, .042))
        m.box(GOLD, (0, .865, 0), (width - .065, .049, .941))
        m.box(GOLD, (0, .177, 0), (width - .065, .047, .941))
    if not m.lod:
        for s in (-1, 1):
            m.box(DEEP, (s * (width / 2 - .09), .519, .474), (.099, .793, .068))


def bell(m, x, y, z):
    m.disc(DARK, (x, y + .021, z), .121, .042, 16)
    m.profile(GOLD, (x, y + .036, z), ((0, .096), (.045, .088), (.083, .047), (.088, .019)), 16)
    m.disc(STEEL, (x, y + .144, z), .013, .043, 8)
    m.disc(GOLD, (x, y + .169, z), .029, .014, 10)


def service(m):
    counter(m, 3.752)
    m.panel(brand(), (0, .512, .465), 1.677, .489)
    for x in (-1.763, 1.763):
        m.box(DEEP, (x, 1.868, -.334), (.111, 1.696, .147))
    heading = label("Service & Retoure", PETROL, WHITE, (768, 128))
    m.box(DEEP, (0, 3.003, -.334), (3.77, .626, .224), front=heading, back=heading)
    m.box(GOLD, (0, 2.67, -.334), (3.81, .058, .233))
    if m.lod == 2:
        return
    m.box(PAPER, (0, 2.641, -.249), (3.188, .028, .129))
    bell(m, .215, 1.02, .309)
    carton(m, (1.147, 1.214, -.063), (.736, .388, .5), BIRCH)
    if not m.lod:
        with m.frame((-.214, 1.02, .239), yaw=-12):
            m.box(INK, (0, .011, 0), (.234, .022, .328), top=receipt())
            m.box(RED, (-.109, .029, .037), (.014, .014, .158))
        m.box(PETROL, (-.038, 1.113, -.318), (.514, .186, .047),
              front=label("Bitte klingeln", GOLD, INK, (224, 72)))


def abholung(m):
    """Seat the shelves against the back and the header on the uprights."""
    m.solid("rack", (0, 1.26, 0), (3.705, 2.52, .793))
    height = 2.377 - .291 / 2
    m.box(DEEP, (0, height / 2, -.358), (3.674, height, .073))
    for x in (-1.801, -.601, .601, 1.801):
        m.box(PETROL, (x, height / 2, .028), (.085, height, .699))
    heading = label("ABHOLUNG", GOLD, INK, (512, 64))
    m.box(GOLD, (0, 2.377, 0), (3.705, .291, .787), front=heading, back=heading)
    for i, y in enumerate((.143, .831, 1.519)):
        m.box(OAK, (0, y - .044, .0365), (3.705, .088, .716), top=wood())
        for j in range(3):
            x = (j - 1) * 1.202
            if (i, j) not in ((0, 1), (2, 0)):
                h = .327 + ((j + i) % 3) * .102
                carton(m, (x, y + h / 2, .039), (.867 - .065 * j, h, .557), BIRCH if i % 2 else OAK)
            if m.lod < 2:
                m.panel(label(f"Fach  {3 * i + j + 1}", DEEP, WHITE, (132, 43)),
                        (x, y - .044, .397), .252, .081)


@lru_cache
def guide():
    image, d = canvas(576, 720, WHITE)
    d.rectangle((0, 0, 575, 90), PETROL)
    imprint(image, 26, 21, 221)
    text(d, (417, 45), "Marktplan", 38, WHITE, 238, 8)
    d.rectangle((25, 112, 550, 389), ICE)
    for i, (_, title, *_) in enumerate(DEPARTMENTS):
        x = 65 + i * 44 + (138 if i > 3 else 0)
        for y in (159, 221):
            d.rounded_rectangle((x - 17, y, x + 17, y + 52), 4, PETROL)
        text(d, (x, 249), f"{i + 1:02d}", 21, WHITE, 31)
        xx, yy = 53 + (i // 4) * 270, 433 + (i % 4) * 56
        d.rounded_rectangle((xx - 23, yy - 19, xx + 23, yy + 19), 4, GOLD)
        text(d, (xx, yy), f"{i + 1:02d}", 24, INK)
        d.text((xx + 39, yy - 21), title, INK, font=font(27, 0))
    for x, y, name in ((141, 356, "Bäckerei"), (426, 356, "Kassen"), (287, 135, "Lager")):
        d.rounded_rectangle((x - 99, y - 18, x + 99, y + 18), 4, GOLD)
        text(d, (x, y), name, 23, INK)
    text(d, (447, 303), "Garten", 24, DEEP)
    d.line((497, 303, 531, 303), DEEP, 5)
    d.polygon(((524, 291), (543, 303), (524, 315)), DEEP)
    text(d, (406, 135), "WC", 20, DEEP)
    for x in (239, 337):
        d.rounded_rectangle((x - 12, 159, x + 12, 211), 4, MINT)
        d.rounded_rectangle((x - 12, 221, x + 12, 273), 4, MINT)
    d.ellipse((239, 310, 255, 326), RED)
    text(d, (175, 316), "Standort", 19, INK)
    d.rectangle((0, 655, 576, 719), DEEP)
    text(d, (288, 686), "Service  ·  Abholung  ·  Retoure", 26, WHITE)
    return image


def marktplan(m):
    m.solid("guide", (0, 1.082, 0), (1.49, 2.164, .412))
    m.box(DEEP, (0, .075, 0), (1.49, .15, .434))
    for x in (-.641, .641):
        m.box(STEEL, (x, .254, 0), (.078, .402, .084))
    m.box(PETROL, (0, 1.273, 0), (1.484, 1.859, .144))
    for yaw in (0, 180):
        with m.frame(yaw=yaw):
            m.panel(guide(), (0, 1.276, .076), 1.403, 1.753)
    if m.lod < 2:
        m.box(GOLD, (0, 2.214, 0), (1.485, .039, .156))
    if not m.lod:
        for x in (-.649, .649):
            m.box(GOLD, (x, .123, 0), (.172, .094, .471))
