"""A see-through garden boundary and timber pergola with open shade sails."""

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import ALU, ASH, CREAM, DARK, GOLD, INK, OAK, PETROL, STEEL, TEAL, brand, text
from examples.baudi.hof.plakate import daisy


def zaun(m):
    """A 3.36 m bay with a kickboard, twin edge posts and an open steel grille."""
    m.solid("feld", (0, 0, 1.091), (3.354, .166, 2.182))
    for s in (-1, 1):
        x = s*1.632
        m.box(DARK, (x, 0, 1.083), (.094, .145, 2.166))
        if m.near:
            m.box(GOLD, (x, 0, 2.153), (.096, .164, .059))
            m.box(INK, (x, 0, .084), (.096, .17, .168))
    m.box(PETROL, (0, 0, .381), (3.175, .073, .64))
    m.box(PETROL, (0, 0, 2.088), (3.173, .089, .095))
    count = (19, 13, 7)[m.lod]
    for i in range(count):
        x = (i-(count-1)/2)*3.175/(count+1)
        m.box(PETROL, (x, 0, 1.364), ((.023, .033, .045)[m.lod], .034, 1.363))
    if m.near:
        for i in range(4):
            m.box(ASH if i % 2 else OAK, (0, 0, .155+i*.142), (3.182, .095, .128))
        m.box(PETROL, (0, 0, .698), (3.191, .123, .077))
        m.box(TEAL, (0, 0, 1.381), (3.181, .055, .029))
    if m.fine:
        for z in (.87, 1.884):
            m.box(STEEL, (0, 0, z), (3.179, .041, .019))
        for x in (-1.542, 1.542):
            for z in (.145, .584):
                m.disc(ALU, (x, 0, z), .017, .108, "+y", 8)


def header():
    image = Image.new("RGB", (1104, 288), DARK)
    d = ImageDraw.Draw(image)
    d.polygon([(0, 0), (363, 0), (291, 288), (0, 288)], fill=PETROL)
    daisy(d, 170, 144, 111, GOLD)
    text(d, (710, 149), "GARTEN", 178, CREAM, 694)
    return image


def gartenschild(m):
    """The origin sits at the bottom centre of the back, flush with the fence."""
    m.box(INK, (0, -.047, .438), (3.184, .094, .876), .027)
    m.panel(header, (0, -.107, .438), 3.09, .806)
    if m.near:
        for z in (.023, .853):
            m.box(GOLD, (0, -.066, z), (3.177, .116, .036))
    if m.fine:
        for x in (-1.57, 1.57):
            m.box(ALU, (x, -.077, .438), (.041, .087, .867))


def post(m, a, b):
    x, y = 2.943*a, 2.874*b
    m.box(ASH, (x, y, 1.52), (.214, .214, 3.04), .016)
    m.solid(f"pfosten{a}{b}", (x, y, 1.537), (.263, .263, 3.074))
    if m.near:
        m.box(PETROL, (x, y, .263), (.251, .251, .526), .017)
        m.box(GOLD, (x, y, .502), (.257, .257, .072))
        m.box(OAK, (x-a*.342, y, 2.708), (.127, .138, .932), turn=(0, -a*45, 0))
        m.box(OAK, (x, y-b*.342, 2.708), (.138, .127, .932), turn=(b*45, 0, 0))
    if m.fine:
        m.box(INK, (x, y, .053), (.326, .326, .106), .01)
        for z in (.212, .391, 2.511):
            m.disc(ALU, (x, y, z), .034, .271, "+y", 8)


def pergola(m):
    """The timber braces start above head height. Only the posts obstruct movement."""
    for a in (-1, 1):
        for b in (-1, 1):
            post(m, a, b)
        m.box(PETROL, (0, a*2.874, 3.121), (6.572, .226, .31), .015)
        m.box(OAK, (a*2.943, 0, 3.121), (.225, 6.433, .281), .014)
        if m.near:
            m.box(GOLD, (0, a*2.878, 3.181), (6.578, .234, .069))
    m.solid("dach", (0, 0, 3.21), (6.565, 6.425, .428))
    n = 6 if m.near else 3
    for i in range(-n, n+1):
        m.box(ASH, (i*3.072/n, 0, 3.332), (.111, 6.56, .163))
    for s in (-1, 1):
        m.box(CREAM, (s*1.536, 0, 3.434), (2.116, 5.943, .047))
        if m.near:
            for side in (-1, 1):
                m.box(TEAL, (s*1.536+side*.947, 0, 3.435), (.091, 5.952, .054))
        if m.fine:
            for y in (-2.937, 2.937):
                m.disc(ALU, (s*1.536, y, 3.444), .054, 2.186, "+x", 12)
            for i in range(-2, 3):
                m.box(OAK, (i*.985, s*2.986, 3.112), (.098, .08, .224), .012)


def assortment(words):
    image = Image.new("RGB", (864, 144), PETROL)
    brand(image, 27, 46, 236)
    d = ImageDraw.Draw(image)
    d.line((293, 24, 293, 120), fill=GOLD, width=5)
    text(d, (574, 72), words, 88, CREAM, 498, compact=True)
    return image


def fruit():
    return assortment("OBSTBÄUME")


def soil():
    return assortment("ERDE & TÖPFE")


def fascia(m, graphic):
    m.box(DARK, (0, 0, .364), (4.063, .142, .728), .018)
    m.panel(graphic, (0, -.082, .364), 3.98, .663)
    if m.near:
        m.box(GOLD, (0, 0, .025), (4.074, .164, .05))
    if m.fine:
        for x in (-2.01, 2.01):
            m.box(INK, (x, 0, .368), (.05, .161, .718))


def obstschild(m):
    fascia(m, fruit)


def erdschild(m):
    fascia(m, soil)
