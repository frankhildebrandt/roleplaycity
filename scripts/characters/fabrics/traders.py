"""Four fictitious harbour businesses, each with a bespoke sign and lettering."""

from drawing import arc, leaf, wave
from lettering import word
from press import GOLD, INK, PAPER, plate, rounded, sparkle
from tile import curve


def coffee():
    tile = plate()
    p = 96+79j
    tile.dot(p, 69, PAPER)
    tile.dot(p, 64, INK)
    for x in (70, 90, 110):
        a = x+57j
        tile.stroke(curve(a, a+11-4j, a-12j)+curve(a-12j, a-9-18j, a-25j), PAPER, 4)
    for x in (48, 143):
        sparkle(tile, x, 61, 8, GOLD)
    tile.stroke(arc(128+89j, 17), PAPER, 8)
    tile.fill([51+69j, 126+69j]+curve(126+69j, 121+118j, 102+118j)
              +curve(76+118j, 57+118j, 51+69j), GOLD)
    tile.stroke([50+68j, 128+68j], PAPER, 6)
    tile.fill(leaf(76+105j, 103+81j, 1.13), INK)
    tile.stroke(curve(77+104j, 98+98j, 90+92j)+curve(90+92j, 86+89j, 103+81j), PAPER, 2.8)
    tile.fill(curve(47+121j, 93+146j, 141+121j), PAPER)
    word(tile, "KAITASSE", 96+164j, 165, PAPER)
    return tile


def courier():
    """A parcel flying on gull wings, with a folded adhesive strip."""
    tile = plate()
    for side in (-1, 1):
        for i in range(3):
            start = 96+60j+side*(85-i*12)+i*19j
            end = 96+87j+side*24+i*12j
            wing = [start, end-13j, end+7j]+curve(end+7j, start+21j, start)
            tile.fill(wing, PAPER)
            tile.stroke(wing, INK, 3.5)
    tile.fill([96+39j, 138+57j, 137+98j, 96+120j, 55+98j, 54+57j], INK)
    tile.fill([96+45j, 128+58j, 96+73j, 64+58j], PAPER)
    tile.fill([60+63j, 93+79j, 93+112j, 60+95j], GOLD)
    tile.fill([99+79j, 132+63j, 132+95j, 99+112j], PAPER)
    tile.fill([73+54j, 84+50j, 119+66j, 119+83j, 109+87j, 109+71j], GOLD)
    for y, width in ((18, 31), (28, 48), (38, 21)):
        tile.stroke([81+y*1j-width, 81+y*1j], GOLD, 5)
    word(tile, "EILMÖWE", 96+145j, 158, PAPER, -.09)
    tile.stroke([25+177j, 160+165j], GOLD, 5)
    return tile


def boatyard():
    tile = plate()
    hull = [19+53j, 173+53j, 156+143j, 96+181j, 36+143j]
    tile.fill(hull, INK)
    tile.stroke(hull+hull[:1], PAPER, 5)
    tile.dot(123+86j, 21, GOLD)
    tile.fill([94+57j, 94+118j, 43+118j], PAPER)
    tile.fill([101+72j, 101+118j, 146+118j], PAPER)
    tile.fill([90+88j, 90+99j, 64+114j, 57+114j], GOLD)
    tile.fill([42+123j, 149+123j, 132+138j, 61+138j], GOLD)
    tile.stroke(wave(52+141j, 88, 3, 3), PAPER, 4)
    tile.stroke(wave(73+151j, 46, 2, 1.5), PAPER, 3)
    word(tile, "KIELKNICK", 96+23j, 166, PAPER, arch=11)
    return tile


def ice():
    tile = plate()
    for p, r in ((26+84j, 12), (154+58j, 9), (131+146j, 12)):
        sparkle(tile, p.real, p.imag, r, GOLD)
    cone = [63+111j, 129+111j, 96+181j]
    tile.fill(cone, GOLD)
    for side in (-1, 1):
        for y in range(119, 163, 13):
            span = (181-y)*.47
            tile.stroke([96-side*span+1j*y, 96+side*span*.52+1j*(y+span*.85)], INK, 3)
    tile.stroke(cone+[cone[0]], PAPER, 4)
    fin = curve(62+72j, 63+49j, 99+47j)+curve(99+47j, 92+66j, 119+76j)
    tile.fill(fin, INK)
    tile.stroke(fin, PAPER, 4)
    tile.fill([127+95j, 167+74j, 159+96j, 168+120j, 128+110j], PAPER)
    tile.fill(curve(43+110j, 45+22j, 144+100j)+[144+110j], PAPER)
    for x, h in ((57, 14), (83, 24), (94, 15), (127, 13)):
        rounded(tile, x, 100, 10, h, 5, PAPER)
    tile.dot(72+84j, 6, INK)
    tile.stroke(arc(55+92j, 13, 0, .34), INK, 4)
    tile.fill(leaf(101+94j, 123+106j, .86), GOLD)
    word(tile, "EISFLOSSE", 96+26j, 162, PAPER, arch=8)
    return tile


DESIGNS = (coffee, courier, boatyard, ice)
