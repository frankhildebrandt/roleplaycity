"""Tailoring for formalwear, stage, beach and dance floor."""

from dresses.details import lapels, sailor_flap
from underwear.panels import BAND, STITCH


def evening(cut, front, back, waist):
    if cut == 65:
        front.darts(51, waist + 130, 41, 12)
        back.lace_up(69, waist, 49, 8)
    elif cut == 66:
        front.fan((0, waist + 27), (-106, 76), (106, 76), 9, 8)
        back.knot(0, waist + 29, 1.16)
    elif cut == 67:
        front.darts(116, waist, 39)
        front.flower(0, waist, 44, 8)
        back.studs([(0, 196), (0, waist + 94)], 12)
    elif cut == 68:
        front.scallops(88, 3, 43)
        back.fan((0, waist + 26), (-103, 133), (103, 133), 7, 11)
    elif cut == 69:
        front.tape([(-103, 125), (72, waist + 50)], 13)
        for y in (142, 175, 208):
            back.studs([(-82, y), (0, y + 38)], 8, 4)
            back.studs([(11, y + 33), (82, y)], 7, 4)
    elif cut == 70:
        front.wrap(62, 26)
        front.flower(62, waist + 42, 37, 6)
        back.scallops(113, 2, 60)


def club(cut, front, back, waist):
    if cut == 71:
        front.zip((-82, 57), (83, waist + 159))
        back.zip((0, 42), (0, waist))
    elif cut == 72:
        front.scallops(108, 4, 67)
        back.tape([(-102, 140), (55, waist)], 29)
    elif cut == 73:
        front.darts(81, waist + 64, 54, 14)
        front.lace_up(109, waist + 32, 29, 7)
        back.buckle(0, waist + 43, 61, 43)
    elif cut == 74:
        front.scallops(47, 5, 76)
        front.fan((-77, waist), (58, 223), (104, waist + 22), 5, 9)
    elif cut == 75:
        front.studs([(-96, 123), (96, 123)], 13, 6)
        front.chevron(150, waist - 25, 16)
        back.lace_up(203, waist - 16, 41, 4)
    elif cut == 76:
        for i in (-1, 1):
            x = i * 87
            front.tape([(x, 39), (x, 104), (36 * i, 155), (36 * i, 224)], 13)
            front.stud(36 * i, 224, 9)
        front.chevron(196, waist, 13, STITCH)
        back.chevron(88, 199, 31)


def retro(cut, front, back, waist):
    if cut == 101:
        lapels(front.surface, front.shoulder, "sailor")
        sailor_flap(back.surface, back.shoulder)
        front.tabs(55, 193, waist - 29, 3)
    elif cut == 102:
        front.knot(-56, waist + 41, .96)
        front.scallops(133, 2, 25)
        back.studs([(0, 193), (0, waist)], 7)
    elif cut == 103:
        front.bib(98, waist, 78, gap=4)
        front.lace_up(124, waist - 17, 43, 5)
        front.knot(72, waist + 33, .77)
    elif cut == 104:
        front.scallops(77, 3, 24)
        front.placket(0, 158, waist + 30, 5)
        back.flower(0, 137, 51, 9)
    elif cut == 105:
        front.lapels(244, 22)
        front.knot(0, 98, .67)
        front.tabs(34, 240, waist, 2)
        back.darts(79, waist + 141, 37, 11)
    elif cut == 106:
        front.fan((72, waist + 22), (-104, 141), (86, 87), 11, 7)
        back.scallops(128, 4, 39)


def summer(cut, front, back, waist):
    if cut == 107:
        front.knot(0, 132, .62)
        front.studs([(0, 219), (0, waist - 25)], 3, 6)
        back.knot(-57, waist + 27, .73)
    elif cut == 108:
        lapels(front.surface, front.shoulder, "kaftan")
        for x in (-85, 85):
            front.tape([(x, 97), (x, waist + 160)], 11, BAND)
            back.tape([(x, 56), (x, waist + 160)], 6, STITCH)
    elif cut == 109:
        front.darts(73, waist + 28, 31, 8)
        back.studs([(0, 122), (0, waist + 25)], 11, 5)
        back.knot(0, waist + 36, 1.24)
    elif cut == 110:
        front.fan((-61, waist), (-95, 162), (103, 62), 8, 11)
        back.chevron(144, 204, 16)
    elif cut == 111:
        for x in (-59, 59):
            front.flower(x, 109, 38, 6)
        front.buckle(0, waist + 28, 62, 29)
        back.darts(116, waist, 40)
    elif cut == 112:
        front.tape([(-83, waist), (76, 134)], 7)
        for i in range(4):
            front.flower(-65 + i * 42, waist - 26 - i * 42, 24, 5)
        back.lace_up(203, waist + 14, 53, 5)


def runway(cut, front, back, waist):
    if cut == 113:
        front.fan((0, 43), (-106, waist), (106, waist), 7, 17)
        back.fan((0, waist), (-102, 42), (102, 42), 5, 23)
    elif cut == 114:
        for i in range(4):
            front.tape([(-103, 127 + i * 37), (91, 206 + i * 51)], 18 - 3 * i)
            back.tape([(91, 206 + i * 51), (-103, 147 + i * 43)], 18 - 3 * i)
    elif cut == 115:
        front.scallops(49, 6, 79)
        front.buckle(0, waist + 42, 87, 48)
        back.studs([(0, 41), (0, waist + 159)], 19, 7)
    elif cut == 116:
        front.fan((0, 198), (-101, 42), (101, 42), 13, 11)
        front.tabs(34, 233, waist, 3)
        back.fan((0, 211), (-99, 50), (99, 50), 9, 13)
    elif cut == 117:
        for panel in (front, back):
            for i in range(3):
                panel.tape([(-96, 137 + 44 * i), (96, 243 + 44 * i)], 23, BAND, 6 + 2 * i)
                panel.tape([(96, 138 + 44 * i), (-96, 244 + 44 * i)], 17, STITCH, 7 + 2 * i)
    elif cut == 118:
        for panel, start in ((front, 72), (back, 107)):
            for x in (-1, 1):
                panel.fan((x * 15, 221), (x * 103, start), (x * 97, waist), 7, 10)
            panel.studs([(0, start), (0, 184)], 5)
