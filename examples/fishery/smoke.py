"""Kielrauch. A beech-fired smokehouse, a tasting yard and a separate counter."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw

from examples.hearth import firebox
from dock import BONE, BRASS, INK, IRON, OAK, RUST, TAR, TEAL, ZINC
from examples.gaengeviertel.surfaces import boards, grain, tile
from fish import SMOKED, fish
from paint import fish as emblem, lettering, weather

CLAY, SOOT, HONEY = "#87412D", "#302D2A", "#CF7727"


@lru_cache
def brick():
    """Smoke darkens the bricks above the two doors and sticks to the lime joints."""
    rng = np.random.default_rng(763)
    y, x = np.indices((256, 384))
    course = (x + (y//10 % 2)*13) % 384
    face = rng.normal(0, 14, (26, 16))[y//10, course//24]
    shade = grain(rng, x.shape, 4)*5 + grain(rng, x.shape, 32)*6
    wall = np.array([146, 75, 50]) + (face+shade)[..., None]*[1, .77, .68]
    wall[(y % 10 == 0) | (course % 24 == 0)] = [176, 130, 102]
    plume = np.exp(-((x-192)/(64+y*.15))**2) + .09*grain(rng, x.shape, 16)
    return tile(wall * (1-.68*np.clip(plume, 0, 1))[..., None])


@lru_cache
def ash():
    rng = np.random.default_rng(573)
    y, x = np.indices((384, 512))
    fleck = grain(rng, x.shape, 4)
    patch = grain(rng, x.shape, 32)
    tracks = sum(np.exp(-((x-u)/(37+.21*y))**2 - ((y-44)/165)**2) for u in (190, 322))
    shade = np.clip(tracks+.09*patch+.06*fleck, 0, 1)*-62
    shade += grain(rng, x.shape, 8)*5 + rng.normal(0, 4, x.shape)
    shade[(x % 32 < 1) | (y % 24 < 1)] -= 24
    return tile(np.array([115, 103, 91]) + shade[..., None])


@lru_cache
def menu():
    image = Image.new("RGB", (480, 160), TEAL)
    d = ImageDraw.Draw(image)
    d.rectangle((6, 6, 473, 153), outline=BRASS, width=3)
    emblem(d, 88, 81)
    lettering(d, 305, 55, "BÜCKLING", 49)
    lettering(d, 305, 113, "WARM  /  MIT BROT", 25, BRASS)
    return weather(image)


def stacks(m):
    for side in (-1, 1):
        x, h = side*2.196, 11.6+side*1.824
        m.box(CLAY, (x, 12.32, 4.93), (2.35, 2.45, 1.67))
        m.box(SOOT, (x, 12.32, 5.79), (2.47, 2.57, .184))
        m.lathe(RUST, (x, 12.32, 5.86), [(1.02, 0), (.615, h-5.86)], 20)
        m.disc(SOOT, (x, 12.32, h+.16), .674, .382, sides=18)
        m.disc(IRON, (x, 12.32, h+.41), .794, .164, sides=18)
        if m.near:
            for j in range(3):
                y = .2+j*.315
                radius = 1.05-.405*y
                m.disc(IRON, (x, 12.32, 5.86+y*(h-5.86)), radius, .117, sides=18)
            m.disc(TAR, (x, 12.32, h+.5), .582, .04, sides=18)
        if m.fine:
            count = int((h-6.02)/.32)
            for i in range(count):
                y, z = 11.202+.39*i/count, 6.037+i*.32
                m.box(IRON, (x, y, z), (.48, .192, .043))
            for s in (-1, 1):
                m.beam(IRON, (x+.223*s, 11.176, 6), (x+.223*s, 11.572, h-.25), .047)


def yard(m):
    m.box(SOOT, (0, 6.202, -.064), (17.08, 12.7, .163))
    if m.near:
        m.panel(ash, (0, 6.202, .022), 17.08, 12.7, (-90, 0, 0))
    stacks(m)
    m.block("ovens", CLAY, (0, 12.398, 2.296), (12.998, 4.188, 4.592))
    m.box(IRON, (0, 12.364, 4.667), (13.47, 4.916, .164))
    for side in (-1, 1):
        x = side*2.196
        m.box(SOOT, (x, 10.186, 1.71), (2.83, .274, 3.42))
        m.box(IRON, (x, 10.025, 1.879), (2.444, .093, 2.694))
        firebox(m, IRON, (x, 9.935, .369), (1.775, .084, .242), (1.75, .23), inset=.047)
        m.box(OAK, (x, 9.987, 3.433), (3.17, .45, .186))
        if m.near:
            m.panel(brick, (x, 10.289, 2.294), 4.392, 4.572)
            for s in (-1, 1):
                m.box(TAR, (x+.602*s, 9.955, 1.895), (1.159, .068, 2.498), .025)
                m.box(BRASS, (x+.149*s, 9.87, 1.743), (.05, .131, .456))
                for h in (1.122, 2.613):
                    m.box(IRON, (x+.845*s, 9.882, h), (.883, .089, .131))
            for i in range(-5, 6):
                m.box(INK, (x+i*.159, 9.881, .37), (.057, .094, .261))
        if m.fine:
            m.disc(BRASS, (x, 10.196, 4.016), .261, .255, "+y", 16)
            m.disc(INK, (x, 10.048, 4.016), .209, .072, "+y", 16)
            m.beam(BONE, (x, 10, 4.016), (x+.119*side, 10, 4.145), .032)
    m.block("back", OAK, (-5.172, 6.677, 1.86), (6.165, .16, 3.72))
    m.block("side", CLAY, (-8.177, 3.428, 1.808), (.157, 6.412, 3.616))
    m.solid("canopy", (-5.164, 3.398, 3.297), (6.465, 7.221, .32))
    for x in (-8.153, -2.153):
        m.block(f"post{x}", TAR, (x, .14, 1.617), (.213, .216, 3.234))
    m.box(TAR, (-5.153, .117, 3.23), (6.368, .218, .24))
    m.block("lightpost", TAR, (7.752, .14, 1.659), (.163, .163, 3.318))
    m.box(BRASS, (7.752, .14, 3.364), (.218, .218, .092))
    stripes = 13 if m.near else 5
    for i in range(stripes):
        x = -8.537+(i+.5)*6.768/stripes
        colour = BONE if i % 2 else HONEY
        m.beam(colour, (x, -.532, 3.348), (x, 6.985, 4.073), 6.768/stripes, .117)
        m.box(colour, (x, -.534, 3.235), (6.768/stripes, .096, .287))
    if m.near:
        m.panel(boards, (-5.172, 6.583, 1.86), 6.121, 3.71, tiles=(2.2, 2.4))
        for x in (-8.06, -5.17, -2.26):
            m.beam(TAR, (x, .144, 3.244), (x, 6.681, 3.863), .143)
    if m.fine:
        for i in range(8):
            m.box(ZINC, (-5.173, 6.558, .45+i*.41), (5.967, .044, .014))


def rack(m):
    m.solid("rack", (0, 0, 1.078), (2.71, .66, 2.156))
    for side in (-1, 1):
        m.box(IRON, (1.316*side, 0, 1.082), (.087, .132, 2.164))
        m.box(IRON, (1.316*side, 0, .068), (.125, .747, .136))
    for row in (1.167, 2.059):
        m.box(ZINC, (0, 0, row), (2.695, .073, .082))
        for i in range(8 if m.near else 5):
            x = (i-3.5)*.298 if m.near else (i-2)*.465
            if m.near:
                size = .934+.054*(i % 3)
                fish(m, (x, 0, row-.403*size-.071), SMOKED, size)
                m.box(ZINC, (x, 0, row-.116), (.016, .016, .232))
            else:
                m.box(HONEY, (x, 0, row-.407), (.149, .127, .61))


def counter(m):
    m.block("cabinet", TEAL, (0, 0, .488), (3.971, .992, .976), .03)
    top = m.box(OAK, (0, 0, .996), (4.064, 1.072, .112), .022)
    m.panel(menu, (0, -.512, .546), 1.91, .635)
    if m.near:
        m.top(top, boards)
        for side in (-1, 1):
            m.box(BRASS, (side*1.91, -.516, .495), (.056, .073, .909))
        m.box(IRON, (-1.599, .03, 1.165), (.51, .42, .226), .013)
        m.box(INK, (-1.599, .03, 1.294), (.537, .448, .052), .013)
        m.box(BRASS, (-1.599, -.184, 1.15), (.059, .019, .096))
        m.box(BONE, (-.116, -.062, 1.073), (2.062, .824, .042), .011)
        for i in range(3):
            fish(m, (-.716+i*.603, -.183, 1.149), SMOKED, .908, 55)
            fish(m, (-.716+i*.603, .134, 1.149), SMOKED, .893, 56)


def wood(m):
    m.solid("wood", (0, 0, .597), (2.99, .891, 1.195))
    for side in (-1, 1):
        m.box(TAR, (side*1.426, 0, .643), (.142, .941, 1.286))
    m.box(OAK, (0, 0, .064), (2.85, .86, .128))
    if m.near:
        for j in range(4):
            for i in range(10-j % 2):
                x = (i-4.5+.5*(j % 2))*.264
                z = .269+j*.246
                y = -.029*((i+j) % 4)
                m.disc(TAR if i % 3 else RUST, (x, y, z), .133, .828, "+y", 7)
                if m.fine:
                    m.disc(BRASS if i % 4 else BONE, (x, y-.421, z), .11, .018, "+y", 7)
    else:
        m.box(OAK, (0, 0, .637), (2.724, .815, 1.069))
