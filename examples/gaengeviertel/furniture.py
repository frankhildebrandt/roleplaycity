"""Fitted domestic and workshop furniture. Each piece can be placed independently."""

from math import cos, pi, sin

from surfaces import (BEAM, BRASS, CREAM, DECK, GLOW, HEMP, IRON, MOSS, OAK, OXIDE, PETROL,
                      SMOKE, SOAP, STEEL, TAR, ZINC, boards)


def door(m):
    """The two recessed pulls clear a 22 cm pocket even when fully retracted."""
    at, size = (0, 0, 1.164), (1.24, .093, 2.328)
    m.solid("panel", at, size)
    m.framed(PETROL, at, size, boards, (1.057, 2.138), .012, both=True, tiles=(.52, 1.28))
    if m.near:
        for side in (-1, 1):
            m.box(IRON, (0, side*.052, .182), (1.104, .016, .148))
            m.box(BEAM, (0, side*.055, 1.502), (1.066, .019, .089))
            m.box(BRASS, (-.44, side*.059, 1.131), (.115, .029, .432), .008)
            m.box(TAR, (-.44, side*.076, 1.131), (.068, .012, .322))
            if m.fine:
                m.rail(BRASS, [(-.442, side*.072, .973), (-.442, side*.094, .974),
                               (-.442, side*.094, 1.287), (-.442, side*.072, 1.288)], .008, .016)


def galley(m):
    """Two-ring hob, undercounter oven, drainboard, inset basin and wall-mounted cupboard."""
    m.solid("base", (0, 0, .471), (2.591, .715, .942))
    m.box(BEAM, (0, 0, .076), (2.464, .617, .152))
    m.box(PETROL, (0, 0, .509), (2.538, .642, .749))
    m.box(DECK, (0, 0, .904), (2.59, .714, .076), .012)
    m.box(SOAP, (0, .324, 1.244), (2.574, .058, .604))
    m.box(CREAM, (.441, .168, 1.829), (1.681, .338, .557))
    m.box(STEEL, (-.832, .09, 1.723), (.783, .51, .167), .029)
    m.box(ZINC, (-.832, .192, 2.112), (.41, .244, .611))
    m.box(TAR, (-.85, -.027, .955), (.734, .498, .026))
    m.box(IRON, (-.849, -.337, .531), (.743, .057, .636))
    m.box(SMOKE, (-.849, -.374, .46), (.633, .022, .362), .009)
    m.box(ZINC, (.734, -.039, .95), (.804, .49, .026), .011)
    m.box(STEEL, (.734, -.039, .968), (.672, .394, .013))
    m.rail(ZINC, [(.735, .201, .966), (.735, .201, 1.285), (.735, -.013, 1.285),
                  (.735, -.013, 1.19)], .024, .061)
    if m.near:
        for x in (-1.023, -.678):
            m.disc(STEEL, (x, -.014, .979), .138, .023, sides=18)
            m.disc(TAR, (x, -.014, .992), .102, .017, sides=18)
            m.disc(ZINC, (x, -.384, .761), .044, .059, "+y", 12)
        for i in range(3):
            x = -.157+.553*i
            m.box(SOAP, (x, -.338, .521), (.531, .055, .662))
            m.box(MOSS, (x, -.009, 1.829), (.531, .032, .508))
            for z, y in ((.739, -.381), (1.682, -.035)):
                m.box(BRASS, (x, y, z), (.204, .041, .032))
        m.box(GLOW, (.489, .097, 1.546), (1.376, .098, .031))
    if m.fine:
        m.disc(IRON, (.732, .041, .979), .042, .014, sides=12)
        for i in range(6):
            m.box(ZINC, (-.268+i*.092, -.034, .956), (.035, .412, .021))
        m.rail(ZINC, [(-1.111, -.363, .661), (-1.111, -.415, .661),
                      (-.59, -.415, .661), (-.59, -.363, .661)], .014, .032)


def reel(m):
    """A working hemp reel with iron hubs and old wooden end plates."""
    m.solid("spool", (0, 0, .447), (1.11, .863, .894))
    m.disc(HEMP, (0, 0, .548), .427, .728, "+y", 24)
    for side in (-1, 1):
        m.disc(OAK, (0, side*.391, .548), .548, .076, "+y", 24)
        m.disc(IRON, (0, side*.441, .548), .186, .047, "+y", 12)
        m.disc(TAR, (0, side*.471, .548), .092, .019, "+y", 12)
        if m.fine:
            for i in range(8):
                x, z = .337*cos(i*pi/4), .548+.337*sin(i*pi/4)
                m.disc(BRASS, (x, side*.435, z), .025, .018, "+y", 8)
    if m.near:
        for i in range(9 if m.fine else 5):
            y = (i-4)*.078 if m.fine else (i-2)*.14
            m.disc(DECK, (0, y, .548), .433, .019, "+y", 24)


def press(m):
    """C-frame fly press with a balanced handle and a small foot pedal."""
    m.solid("base", (0, 0, .488), (1.39, .972, .976))
    m.solid("press", (0, .135, 1.664), (.768, .662, 1.376))
    m.box(IRON, (0, 0, .094), (1.402, .967, .188), .027)
    m.box(PETROL, (0, .013, .502), (1.22, .854, .765), .037)
    m.box(STEEL, (0, 0, .93), (1.37, .912, .128), .018)
    m.box(PETROL, (0, .293, 1.353), (.622, .32, .728), .044)
    m.box(PETROL, (0, .027, 1.777), (.664, .839, .268), .048)
    m.box(TAR, (0, -.151, 1.041), (.604, .486, .111), .01)
    m.disc(ZINC, (0, -.174, 1.722), .105, .962, sides=20)
    m.disc(IRON, (0, -.174, 1.238), .15, .076, sides=16)
    m.disc(OXIDE, (0, -.174, 2.159), .183, .175, sides=16)
    m.disc(STEEL, (0, -.174, 2.181), .036, 1.72, "+x", 10)
    for side in (-1, 1):
        m.oval(OXIDE, (.808*side, -.174, 2.181), (.114, .114, .114))
    if m.near:
        m.box(OXIDE, (0, -.457, .218), (.432, .303, .064), .017, (14, 0, 0))
        m.box(IRON, (0, -.442, .627), (.862, .068, .306))
        m.box(BRASS, (0, -.482, .63), (.374, .02, .108))
        m.disc(STEEL, (.369, .302, 1.4), .037, .317, "+x", 10)
        m.disc(OXIDE, (.541, .302, 1.4), .134, .073, "+x", 18)
    if m.fine:
        for i in range(8):
            m.disc(IRON, (0, -.174, 1.32+i*.041), .113, .015, sides=14)
        for x in (-.591, .591):
            for y in (-.388, .388):
                m.disc(TAR, (x, y, .995), .034, .044, sides=6)
