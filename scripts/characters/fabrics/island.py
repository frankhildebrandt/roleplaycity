"""An island cycling club, a radio station, a music stage and the local ferry."""

from cmath import rect
from math import tau

from drawing import arc, box, star, wave
from lettering import word
from press import CLEAR, GOLD, INK, PAPER, plate, rounded, sparkle
from tile import curve


def cycling():
    tile = plate()
    hub = 96+78j
    for i in range(18):
        arm = rect(70, tau*i/18)
        tile.fill([hub+arm*z for z in (.87-.12j, 1-.08j, 1+.08j, .87+.12j)], PAPER)
    tile.dot(hub, 66, PAPER)
    tile.dot(hub, 61, INK)
    tile.dot(hub, 51, GOLD)
    for i in range(4):
        tile.stroke([56+6*i+1j*(46+9*i), 137-4*i+1j*(46+9*i)], INK, 2.8)
    dune = curve(41+79j, 64+65j, 95+88j)+curve(95+88j, 131+64j, 151+82j)
    tile.fill(dune + arc(hub, 56, 0, .5), INK)
    path = curve(110+77j, 55+89j, 96+100j)+curve(96+100j, 121+110j, 73+127j)
    path += curve(110+131j, 137+103j, 102+97j)+curve(102+97j, 71+91j, 110+77j)
    tile.fill(path, PAPER)
    for x in (57, 68):
        tile.stroke([x+90j, x-4+59j], PAPER, 3)
        tile.stroke([x-3+66j, x-5+55j], PAPER, 5)
    tile.fill([12+140j, 181+132j, 174+170j, 16+179j], INK)
    word(tile, "WATTSPUR", 96+155j, 148, PAPER, tilt=-.057)
    return tile


def radio():
    tile = plate()
    top = 96+54j
    for side in (-1, 1):
        for radius, ink in ((23, GOLD), (37, PAPER), (51, GOLD), (66, PAPER)):
            tile.stroke(arc(top, radius, .39 if side == -1 else -.11, .22), ink, 6)
    tile.dot(top, 12, INK)
    tile.dot(top, 8, GOLD)
    tile.stroke([80+104j, top+12j, 112+104j, 80+104j], PAPER, 6)
    tile.stroke([88+82j, 108+89j], GOLD, 4)
    rounded(tile, 61, 100, 70, 26, 13, GOLD)
    tile.fill([58+107j, 133+107j, 121+118j, 70+118j], INK)
    for n in range(2):
        tile.stroke(wave(24+1j*(123+n*13), 144, 5, 3), PAPER, 5)
    word(tile, "FUNKBOJE", 96+163j, 166, PAPER)
    return tile


def stage():
    tile = plate()
    tile.fill(star(86+78j, 72, 10, .45, .05), GOLD)
    for p, r in ((163+97j, 12), (28+26j, 9), (33+61j, 6)):
        sparkle(tile, p.real, p.imag, r)
    tile.stroke([16+109j, 24+95j], PAPER, 4)
    tile.stroke([24+129j, 19+118j], PAPER, 4)
    tile.dot(65+106j, 33, INK)
    tile.dot(92+89j, 25, INK)
    tile.stroke([48+95j, 62+106j, 78+115j], GOLD, 6)
    tile.stroke([61+112j, 151+39j], PAPER, 13)
    tile.fill([132+47j, 147+20j, 173+12j, 164+39j, 143+51j], PAPER)
    tile.stroke([64+111j, 152+37j], INK, 3)
    for k in range(7):
        p = 87+93j+k*(8-6.5j)
        tile.stroke([p-4-5j, p+4+5j], INK, 2.3)
    for x, y in ((146, 33), (157, 26), (156, 37)):
        tile.dot(complex(x, y), 3, GOLD)
    tile.dot(62+94j, 6, PAPER)
    tile.dot(62+94j, 3, INK)
    word(tile, "RIFFKLANG", 96+159j, 166, PAPER, tilt=-.092)
    return tile


def ferry():
    tile = plate()
    rounded(tile, 9, 20, 174, 151, 15, PAPER)
    rounded(tile, 14, 25, 164, 141, 11, INK)
    for x in (9, 183):
        for y in range(52, 141, 22):
            tile.dot(complex(x, y), 5, CLEAR)
    word(tile, "LINDENHOLM", 96+44j, 151, PAPER)
    tile.dot(66+95j, 29, GOLD)
    tile.fill(box(68, 87, 67, 25), PAPER)
    tile.fill(box(87, 77, 42, 16), PAPER)
    tile.fill(box(55, 96, 93, 18), PAPER)
    for x in range(63, 143, 13):
        tile.fill(box(x, 101, 8, 8), INK)
    for x in (99, 112):
        tile.fill(box(x, 82, 9, 8), INK)
    tile.stroke([109+78j, 109+58j], PAPER, 3)
    tile.fill([109+59j, 137+65j, 109+71j], GOLD)
    tile.fill([33+114j, 162+114j, 142+133j, 52+133j], GOLD)
    for y, ink in ((135, INK), (141, PAPER), (152, PAPER)):
        tile.stroke(wave(34+1j*y, 124, 3, 5), ink, 4.5)
    return tile


DESIGNS = (cycling, radio, stage, ferry)
