"""Commercial front loaders with turned steel rings, a deep drum and a hinged loading door."""

from math import cos, radians, sin, tau

import greenware as gw

from examples.cladding import open_box
from examples.glow import screen
from examples.restaurant.model import take_face
from glazing import dry, empty, ready, warm, wash, wet
from linen import towel
from paint import AQUA, CLAY, CORAL, GOLD, INK, LINEN, MINT, OIL, SLATE, STEEL, TEAL, TIN, WHITE


def controls(m, z, program, dryer=False):
    colour, accent = (CLAY, GOLD) if dryer else (TEAL, AQUA)
    m.box(colour, (0, -.512, z), (1.11, .047, .223), .01)
    if not m.near:
        m.box(INK, (.017, -.541, z), (.48, .013, .146))
        return
    m.box(OIL, (-.362, -.55, z), (.311, .034, .13), .01)
    if dryer:
        for i in (-1, 0, 1):
            m.box(STEEL, (-.361, -.572, z + .032 * i), (.271, .011, .011))
    else:
        m.box(TIN, (-.362, -.573, z + .019), (.269, .037, .054), .009)
    if program:
        m.framed(INK, (.026, -.553, z), (.37, .042, .16), screen(program), (.328, .123), .009)
    else:
        m.box(INK, (.026, -.553, z), (.37, .042, .16), .009)
        m.box(SLATE, (.026, -.578, z), (.157, .012, .008))
    m.disc(TIN, (.323, -.568, z), .071, .078, "+y")
    m.disc(OIL, (.323, -.611, z), .057, .013, "+y")
    m.box(WHITE, (.323, -.622, z + .032), (.009, .011, .036))
    for dy, paint in ((-.043, CORAL), (.043, accent)):
        m.disc(paint, (.474, -.549, z + dy), .03, .038, "+y", 12)
    if m.fine:
        for i in range(-4, 5):
            a = i * .53
            m.disc(WHITE, (.323 + .091 * sin(a), -.54, z + .091 * cos(a)), .006, .012, "+y", 6)


def ring(m, paint, at, profile, angle=0, sides=40):
    m.put(paint, gw.revolve(profile, sides=m.sides(sides), axis="-y", turn=(0, 0, angle), at=at))


def closed_lid(m, z):
    """Match all three silhouettes at a distance and omit the concealed rear caps."""
    for paint, radius, depth, front in ((STEEL, .433, .048, .542), (TIN, .396, .076, .615),
                                        (INK, .318, .009, .62)):
        disc = m.disc(paint, (0, depth/2-front, z), radius, depth, "+y", 64)
        take_face(disc, 1, 1)


def hatch(m, z, window):
    """The outer diameter stays 80 cm at all levels. Rotate the lid about the right hinge."""
    opened = window is empty
    angle = 106 if opened else 0
    c, s = cos(radians(angle)), sin(radians(angle))
    x, y = .4 * (1 - c), -.547 - .4 * s
    m.box(STEEL, (.41, -.545, z), (.111, .126, .237), .013)
    if not m.near and not opened:
        closed_lid(m, z)
        return
    if m.fine and opened:
        at = (x + .054 * s, y - .054 * c, z)
        m.boxes["lid"] = gw.draw(gw.box(.806, .148, .8, at=at, turn=(0, 0, angle)))
    if m.fine and not opened:
        m.disc(TIN, (.416, -.591, z), .024, .244, sides=16)
        for dz in (-.072, .072):
            m.disc(OIL, (.444, -.61, z+dz), .01, .012, "+y", 8)
    if m.near:
        ring(m, INK, (0, -.499, z), [(.44, 0), (.428, .045), (.303, .048), (.294, 0)])
        rim = [(.399, 0), (.398, .048), (.376, .079), (.321, .079), (.299, .041), (.299, 0)]
        if m.fine and not opened:
            rim.insert(2, (.391, .067))
        ring(m, TIN, (x, y, z), rim, angle, 48 if m.fine and not opened else 40)
        ring(m, SLATE, (x, y, z), [(.321, -.007), (.32, .066), (.293, .066), (.29, -.007)], angle)
        if window:
            m.panel(window, (x + .057 * s, y - .057 * c, z), .597, .597, (0, 0, angle), circle=True)
        else:
            m.disc(OIL, (0, -.568, z), .302, .067, "+y", 40)
            m.rail(TIN, [(.255 * cos(a*.18), -.603, z + .255 * sin(a*.18)) for a in range(7, 14)], .01)
        if opened:
            m.panel(window, (x + .045 * s, y - .045 * c, z), .597, .597, (0, 0, 180 + angle), circle=True)
        m.box(INK, (x - .363 * c + .08 * s, y - .363 * s - .08 * c, z),
              (.087, .083, .217), .024, turn=(0, 0, angle))
        if m.fine:
            m.box(STEEL, (x - .365 * c + .12 * s, y - .365 * s - .12 * c, z),
                  (.053, .023, .158), .008, turn=(0, 0, angle))
    else:
        m.disc(INK, (0, -.515, z), .433, .045, "+y", 48)
        ring(m, TIN, (x, y, z), [(.396, 0), (.396, .068), (.318, .068), (.318, 0)], angle)
        m.put(INK, gw.cylinder(.324, .051, axis="-y", sides=12, at=(x, y, z), turn=(0, 0, angle)))


def drum(m, z):
    """Join the rectangular enamel front to a circular cut-out and continue inwards."""
    count = m.sides(48)
    pts, faces = [], []
    for i in range(count):
        a = i * tau / count
        u, v = cos(a), sin(a)
        r = .556 / max(abs(u), abs(v))
        pts.extend([(u * r, -.5, z + v * r), (u * .325, -.5, z + v * .325)])
        j, k = i * 2, (i + 1) * 2 % (2 * count)
        faces.extend([(j, k, k + 1), (j, k + 1, j + 1)])
    m.put(WHITE, gw.mesh(pts, faces))
    ring(m, STEEL, (0, -.504, z), [(.36, 0), (.36, -.42), (.30, -.42), (.30, 0)])
    m.disc(OIL, (0, -.104, z), .322, .045, "+y", 32)
    for dx, dy, dz, colour in ((-.114, -.353, -.152, MINT), (.087, -.335, -.168, CORAL),
                               (.127, -.337, -.105, WHITE), (-.04, -.235, -.026, AQUA)):
        m.oval(colour, (dx, dy, z + dz), (.152, .136, .094), (8, dx * 126, 0), 14)


def washer(m, opened=False, program=wash):
    m.solid("washer", (0, -.048, .78), (1.112, 1.096, 1.56))
    m.box(INK, (0, 0, .068), (1.053, .957, .136))
    body = (1.112, 1, 1.112)
    if opened and m.near:
        m.put(WHITE, open_box(body, "-y", at=(0, 0, .692)))
        drum(m, .692)
        towel(m, -.055, .271, [(-.309, .708), (-.418, .691), (-.511, .624), (-.57, .457),
                                (-.588, .327), (-.586, .314), (-.585, .301),
                                (-.585, .283), (-.59, .25)], AQUA, WHITE)
    else:
        m.box(WHITE, (0, 0, .692), body, .021)
    m.box(TIN, (0, 0, 1.404), (1.116, 1.016, .312), .015)
    controls(m, 1.407, ready if opened else program)
    hatch(m, .692, empty if opened else wet)
    if m.near:
        m.box(TEAL, (0, -.509, .191), (1.073, .027, .087))
        for i in (-1, 0, 1):
            m.box(INK, (.432, -.517, .297 + i * .025), (.146, .036, .01))
        if m.fine:
            m.disc(TIN, (-.417, -.507, .314), .05, .044, "+y")
            m.box(OIL, (-.417, -.531, .314), (.069, .017, .012))


def dryer(m, program=dry):
    m.solid("dryer", (0, -.055, 1.275), (1.112, 1.11, 2.55))
    m.box(INK, (0, 0, .063), (1.073, .921, .126))
    for i in (0, 1):
        z = i * 1.212
        m.box(LINEN, (0, 0, z + .732), (1.112, 1, 1.212), .018)
        controls(m, z + 1.201, program if i == 0 else None, True)
        hatch(m, z + .622, warm if i == 0 else None)
        if m.near:
            m.box(CLAY, (0, -.513, z + .162), (1.081, .046, .044))
    if m.fine:
        for x in (-.475, .475):
            m.box(STEEL, (x, -.508, 1.274), (.034, .029, .104))
