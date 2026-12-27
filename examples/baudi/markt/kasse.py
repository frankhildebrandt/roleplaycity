"""A four-metre checkout runs from the infeed at -Z to the roller table at +Z."""

from functools import lru_cache

from farben import roller, tin
from printshop import (BIRCH, BLACK, DARK, DEEP, GOLD, MINT, OAK, PAPER, PETROL, RED, SILVER, STEEL,
                       WHITE, brand, canvas, label, text, wood)
from werkzeug import drill


@lru_cache
def number(index):
    image, d = canvas(256, 288, GOLD)
    d.rectangle((0, 0, 255, 66), PETROL)
    text(d, (128, 35), "KASSE", 43, WHITE, 210, 8)
    text(d, (128, 180), str(index), 208, DEEP, 184, 8)
    return image


def lichtwuerfel(m, index):
    m.disc(DARK, (0, .852, 0), .043, 1.704, 12)
    digits = number(index)
    m.box(PETROL, (0, 2.05, 0), (.688, .774, .688), front=digits, back=digits, sides=digits)
    m.box(DEEP, (0, 1.615, 0), (.714, .097, .714))
    if m.lod < 2:
        m.box(MINT, (0, 1.614, 0), (.726, .062, .726))
        m.box(GOLD, (0, 2.46, 0), (.714, .047, .714))
        m.disc(SILVER, (0, .046, 0), .088, .092)
    if m.lod == 0:
        m.box(WHITE, (0, 2.482, 0), (.649, .027, .649))
        m.disc(GOLD, (0, 1.49, 0), .074, .061)
        m.disc(STEEL, (0, 1.553, 0), .099, .089)


def belt(m):
    m.box(BLACK, (0, .897, -1.191), (.938, .042, 1.578))
    m.box(SILVER, (0, .894, .089), (.937, .036, .956))
    m.box(DARK, (0, .911, .089), (.407, .018, .483))
    m.box("#244e5e", (0, .922, .089), (.294, .008, .338))
    if m.lod == 0:
        for shift in (-.033, .018):
            m.box(RED, (shift, .928, .089), (.005, .004, .279))
        for z in (-1.382, -.728):
            m.box(DARK, (0, .919, z), (.935, .003, .011))
        with m.frame((.005, .944, -1.76), yaw=-6):
            m.box(GOLD, (0, 0, 0), (.617, .052, .043), back=label("Baudi", PETROL, WHITE))
        for i in range(11):
            z = .635 + i * .125
            m.bar(SILVER, (-.472, .879, z), (.472, .879, z), .055, 10)
    else:
        m.box(STEEL, (0, .89, 1.276), (.947, .069, 1.4))


def kasse(m):
    m.solid("kasse", (0, .47, 0), (1.108, .94, 4.04))
    m.box(DEEP, (0, .073, 0), (.953, .146, 3.903))
    m.box(PETROL, (0, .493, 0), (1.035, .724, 3.99))
    m.box(STEEL, (0, .86, 0), (1.096, .054, 4.023))
    m.box(GOLD, (0, .785, 0), (1.061, .082, 4.013))
    m.box(OAK, (0, .475, 1.997), (1.028, .528, .042), front=wood())
    m.panel(brand(), (0, .477, 2.021), .797, .232)
    with m.frame(yaw=180):
        m.panel(brand(), (0, .456, 2.004), .872, .256)
    with m.frame(yaw=-90):
        m.panel(brand(), (0, .452, .524), 1.347, .393)
    for s in (-1, 1):
        m.box(SILVER, (.502 * s, .913, 0), (.087, .108, 4.024))
    m.box(DEEP, (0, .924, 1.977), (1.108, .099, .089))
    belt(m)
    if m.lod < 2:
        for z in (-1.181, 1.158):
            m.box(DEEP, (.517, .467, z), (.026, .517, 1.485))
            m.box(BIRCH, (.541, .621, z), (.029, .042, .377))
        for s in (-1, 1):
            m.box(DARK, (.513 * s, .201, 0), (.065, .087, 4.031))
            m.box(PETROL, (.51 * s, .97, 0), (.07, .018, 4.025))
    if m.lod == 0:
        for z in (-1.925, -.394, .573):
            m.bar(STEEL, (-.46, .891, z), (.46, .891, z), .032, 10)
        for z in (-1.843, -.743, .753, 1.843):
            m.box(DARK, (-.522, .473, z), (.026, .541, .029))


def einkauf(m):
    """One small staged purchase leaves the remaining conveyor clear for roleplay."""
    tin(m, -.157, 0, 0, 3, handle=True)
    with m.frame((.169, 0, .046), yaw=23):
        drill(m, (0, 0, 0))
    if m.lod == 0:
        with m.frame((-.27, .067, .383), pitch=-90, yaw=90):
            roller(m, 0, 0, 0, PAPER)
