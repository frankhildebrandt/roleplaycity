"""Reconfigurable nursery benches and garden supplies on returnable pallets."""

from PIL import Image, ImageDraw

from examples.baudi.hof.druck import (
    ALU, ASH, CLAY, CREAM, DARK, GOLD, INK, LEAF, LIME, MINT, OAK,
    PETROL, STEEL, brand, text,
)


def pflanztisch(m):
    """Two removable six-pot trays fit side by side on the rim at 0.82 m."""
    m.box(PETROL, (0, 0, .756), (2.444, 1.194, .128), .014)
    m.solid("gestell", (0, 0, .41), (2.439, 1.185, .82))
    for a in (-1, 1):
        x = a*1.074
        for b in (-1, 1):
            y = b*.466
            m.box(STEEL, (x, y, .392), (.083, .083, .638))
            if m.near:
                m.disc(INK, (x, y, .075), .075, .068, "+x", 12)
                m.box(DARK, (x, y, .158), (.11, .131, .068))
            else:
                m.box(DARK, (x, y, .056), (.117, .123, .112))
            if m.fine:
                m.disc(ALU, (x, y, .075), .041, .082, "+x", 12)
                m.box(GOLD, (x, y, .643), (.087, .087, .065))
        if m.near:
            m.box(ALU, (0, a*.596, .802), (2.442, .035, .036))
            m.box(PETROL, (0, a*.468, .26), (2.377, .09, .089))
        if m.fine:
            m.box(GOLD, (a*1.212, 0, .762), (.053, 1.217, .113), .01)
            for dx in (-.69, .69):
                m.box(ASH, (dx, a*.468, .51), (.963, .055, .061), turn=(0, 23*dx/.69, 0))
    if m.fine:
        for i in range(-2, 3):
            m.box(ASH if i % 2 else OAK, (0, i*.16, .298), (2.394, .14, .046))
    elif m.near:
        m.box(ASH, (0, 0, .298), (2.393, .78, .046))


def pallet(m):
    """A 1200 by 800 mm base. Stock rests on a 144 mm deck."""
    if not m.near:
        m.box(OAK, (0, 0, .072), (1.2, .8, .144))
        return
    for i in range(-1, 2):
        y = i*.322
        m.box(OAK, (0, y, .012), (1.2, .145, .024))
        for j in range(-1, 2):
            m.box(ASH, (j*.52, y, .074), (.146, .143, .102))
    for i in range(-2, 3):
        m.box(ASH if i % 2 else OAK, (0, i*.164, .132), (1.2, .134, .024))


def label():
    image = Image.new("RGB", (432, 256), CREAM)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 432, 106), fill=PETROL)
    brand(image, 23, 24, 238)
    d.rounded_rectangle((304, 21, 409, 83), radius=12, fill=GOLD)
    text(d, (357, 52), "40 L", 35, DARK)
    d.polygon([(34, 208), (66, 144), (140, 123), (104, 189)], fill=LIME)
    d.polygon([(34, 208), (140, 123), (104, 189)], fill=LEAF)
    text(d, (265, 161), "Pflanzerde", 49, DARK, 250, compact=True)
    text(d, (265, 213), "TORFFREI", 29, PETROL, 239)
    return image


def seam():
    image = Image.new("RGB", (344, 56), PETROL)
    d = ImageDraw.Draw(image)
    d.rectangle((254, 0, 344, 56), fill=GOLD)
    text(d, (126, 28), "Pflanzerde", 38, CREAM, 228)
    text(d, (298, 28), "40 L", 30, DARK)
    return image


def erde(m):
    pallet(m)
    m.solid("ware", (0, 0, .49), (1.2, .8, .98))
    if not m.near:
        m.box(PETROL, (0, 0, .562), (1.185, .782, .836))
        return
    for i in range(5):
        z = .228+i*.167
        colour = MINT if i % 2 else CREAM
        if m.fine:
            for x in (-.296, .296):
                for y in (-.196, .196):
                    m.box(colour, (x, y, z), (.589, .389, .168), .041)
                    m.panel(seam, (x, y*2, z), .521, .085, (0, 0, 180 if y > 0 else 0))
                    if i == 4:
                        m.panel(label, (x, y, z+.086), .494, .293, (-90, 0, 0))
        else:
            m.box(colour, (0, 0, z), (1.186, .774, .159))
            m.box(PETROL, (0, 0, z), (1.198, .786, .094))


def toepfe(m):
    pallet(m)
    m.solid("ware", (0, 0, .443), (1.2, .8, .886))
    for i in range(-1, 2):
        for j in (-1, 1):
            x, y = i*.393, j*.194
            colour = (CLAY, PETROL, "#E68856")[i+1]
            count = 4+(i+j) % 3
            top = .429+.09*(count-1)
            profile = [(.119, .144)]
            for k in range(count if m.near else 1):
                z = top-.09*((count-1)-k) if m.near else top
                if m.fine:
                    profile.append((.165, z-.059))
                profile.extend([(.188, z-.047), (.188 if m.fine else .165, z)])
            profile.extend([(.155, top), (.109, top-.211)])
            m.lathe(colour, (x, y, 0), profile, sides=14)
            if m.fine:
                m.disc("#753E2C", (x, y, top-.206), .116, .015, sides=16)
