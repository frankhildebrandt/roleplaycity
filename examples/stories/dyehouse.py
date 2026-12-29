"""Abandoned textile hall with three northlights and a blind corner behind the last rack."""

from math import atan, degrees, hypot
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from examples.inselleben.finishes import lettering
from examples.motel.paint import faces
from examples.stories.paint import GOLD, GRAIN, INK, RUST, STEEL, ZINC, plaque

BRICK, SLATE, TIN = "#8E5944", "#304446", "#738483"
GLASS = "#567578"


def brickwork():
    image = Image.new("RGB", (432, 512), "#B3977B")
    d = ImageDraw.Draw(image)
    random = Random(23)
    for i in range(32):
        for j in range(-1, 13):
            x = j*36+(i % 2)*18
            fade = random.randrange(-19, 20)-int(max(0, i-22)*2.8)
            color = (151+fade, 91+fade, 68+fade)
            d.rectangle((x, i*16, x+34, i*16+14), color)
            d.line((x+1, i*16+14, x+33, i*16+14), (115+fade, 67+fade, 51+fade))
    return image


def floor():
    image = Image.new("RGB", (512, 512), "#686458")
    d = ImageDraw.Draw(image)
    random = Random(41)
    for i in range(0, 512, 64):
        for j in range(0, 512, 64):
            n = random.randint(0, 13)
            d.rectangle((i+1, j+1, i+63, j+63), (139+n, 136+n, 122+n))
    for _ in range(240):
        x, y = random.randrange(512), random.randrange(512)
        d.line((x, y, x+random.randrange(-4, 4), y+random.randrange(5)), "#746F61")
    for x in (194, 320):
        d.line((x, 333, x, 511), "#D7A641", 3)
    return image


def weathered():
    image = Image.new("RGB", (896, 228), "#344A49")
    d = ImageDraw.Draw(image)
    d.rectangle((8, 8, 887, 219), outline="#D2C598", width=5)
    lettering(d, (446, 88), "FÄRBEREI", 133, "#E4DBAF", 810, "bold")
    lettering(d, (447, 180), "W E R K   I I    /    A M   S I E L    /    1 9 2 8", 34, "#DBB979", 778)
    random = Random(49)
    for _ in range(790):
        x, y = random.randrange(896), random.randrange(228)
        d.line((x, y, x+random.randint(1, 11), y+random.randint(-1, 2)), random.choice((BRICK, RUST, INK)))
    for i in range(32):
        x = random.randrange(896)
        d.line((x, 0, x+1, random.randrange(7, 85)), "#6F4936", random.randrange(1, 4))
    return image


def fascia(m):
    faces(m, gw.box(6.7, .125, 1.705, at=(0, 0, 0)), SLATE, weathered)
    for s in (-1, 1):
        m.box(INK, (0, 0, s*.867), (6.797, .143, .075), last=1)
        for t in (-1, 1):
            m.disk(ZINC, (s*3.189, -.074, t*.709), .036, .064, "y", 8, 0)


def roof(m):
    """Three saw teeth run from front to back. Tall strips of old glass cap each bay."""
    pitch = degrees(atan(2.27/7.2))
    for i in range(3):
        x = -7.2+i*7.2
        m.box(SLATE, (x, 10.2, 6.298), (hypot(7.2, 2.27)+.14, 21.1, .185), turn=(0, -pitch, 0))
        m.box(TIN, (x+3.578, 10.2, 6.257), (.087, 20.56, 2.32))
        for end in (-.09, 20.56):
            m.put(BRICK, gw.loft([[(-3.6, 5.121), (3.6, 5.121), (3.6, 7.409)]],
                                 .185, axis="-y", at=(x, end+.093, 0)))
            m.box(INK, (x, end, 6.319), (7.752, .296, .208), turn=(0, -pitch, 0))
        for j in range(12):
            m.box(INK, (x+3.576, .16+j*1.829, 6.236), (.138, .084, 2.327), last=1)
            m.box(STEEL, (x-3.343+j*.602, 10.2, 6.388+(j-5.5)*.19), (.065, 21.05, .079), last=0)
        m.box(INK, (x+3.583, 10.2, 6.276), (.119, 20.71, .079), last=1)
    for y in (0, 5.1, 10.2, 15.3, 20.4):
        m.box(SLATE, (0, y, 5.12), (21.9, .303, .284), last=1)
        for s in (-1, 1):
            m.box(INK, (s*10.555, y, 2.58), (.23, .228, 5.16), last=1)
    m.solid("decke", (0, 10.2, 6.23), (21.8, 20.66, 2.234))


def windows(m, x):
    m.box(SLATE, (x, -.181, 2.865), (3.21, .152, 2.93))
    for i in range(4):
        for j in range(3):
            pane = (GLASS, STEEL, TIN, INK)[(7*i+11*j+int(x)) % 4]
            m.box(pane, (x-1.11+.742*i, -.263, 2.016+.84*j), (.679, .043, .782), last=1)
    m.box(ZINC, (x, -.277, 1.37), (3.48, .48, .152))
    for i, angle in enumerate((-16, 11)):
        m.box(GRAIN, (x, -.329-.076*i, 2.71-.339*i), (3.82, .083, .267), turn=(0, angle, 0))
        for s in (-1, 1):
            m.disk(INK, (x+s*1.609, -.39-.076*i, 2.71-.339*i-s*angle*.029), .031, .025, "y", 8, 0)


def partition(m):
    """A dogleg from the weaving hall to the concealed rear room."""
    def wall(label, x, y, w, d, h=5.17):
        m.box("#42545B", (x, y, h/2), (w, d, h))
        m.solid(label, (x, y, h/2), (w, d, h))

    wall("lager", -2.175, 10.2, 17.25, .216)
    wall("ecke", 9.824, 10.2, 1.952, .216)
    wall("blickschutz", 6.518, 7.25, 5.24, .24, 3.65)
    wall("gang", 4.822, 12.134, .198, 3.92)
    wall("nische", 4.822, 18.565, .198, 3.885)
    for i in range(10):
        m.box(STEEL, (-10.13+i*1.78, 10.2, 2.568), (.094, .335, 5.136), last=1)
    for i in range(21):
        m.box(TIN, (4.063+i*.245, 7.25, 1.831), (.099, .286, 3.644), last=1)
    for x in (6.45, 8.86):
        m.box(RUST, (x, 10.2, 1.489), (.152, .367, 2.98))
    m.box(INK, (7.648, 10.2, 4.033), (2.43, .22, 2.214))
    plaque(m, (7.648, 10.019, 3.511), 1.841, "ARCHIV", base=SLATE)
    m.solid("rahmen", (7.648, 10.2, 4.033), (2.43, .22, 2.214))


def hall(m):
    m.box("#767468", (0, 10.2, .013), (21.83, 20.75, .026), top=floor)
    for s in (-1, 1):
        for i in range(4):
            m.box(brickwork, (s*10.78, 2.55+i*5.1, 2.59), (.261, 5.10, 5.18))
        m.solid("seite"+str(s), (s*10.7, 10.2, 2.58), (.456, 20.4, 5.16))
        for i in range(2):
            x = s*(4.35+i*4.3)
            m.box(brickwork, (x, 0, 2.589), (4.3, .263, 5.178))
            windows(m, x)
        m.solid("front"+str(s), (s*6.5, 0, 2.589), (8.599, .456, 5.178))
        m.box(INK, (s*2.206, -.163, 2.593), (.209, .263, 5.186))
        m.box(STEEL, (s*6.493, -.158, .366), (8.571, .161, .732))
        m.solid("sockel"+str(s), (s*6.496, -.214, .366), (8.66, .122, .732))
        m.box(RUST, (s*10.629, -.164, 2.611), (.295, .408, 5.222), .017)
    for i in range(5):
        m.box(brickwork, (-8.64+i*4.32, 20.4, 2.593), (4.32, .264, 5.186))
    m.solid("ende", (0, 20.4, 2.589), (21.64, .268, 5.178))
    m.box(TIN, (0, 0, 4.002), (4.283, .18, 2.172))
    m.solid("rolltor", (0, 0, 4.002), (4.29, .196, 2.172))
    for i in range(13):
        m.box(STEEL, (0, -.12, 3.032+i*.165), (4.296, .085, .057), last=1)
    m.box(GOLD, (0, -.136, 2.951), (4.279, .134, .144))
    for i in range(13):
        m.box(INK, ((i-6)*.326, -.214, 2.951), (.157, .024, .128), turn=(0, -20, 0), last=1)
    plaque(m, (0, -.249, 3.452), 2.64, "STILLGELEGT", base=RUST)
    for y in (4.992, 8.639):
        m.box(RUST, (0, y, 4.521), (21.36, .144, .191), last=1)
    roof(m)
    partition(m)


assets = {"story_faerberei": hall, "story_werkschild": fascia}
