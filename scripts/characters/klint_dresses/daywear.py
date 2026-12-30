"""Individually drawn fronts and backs for the city, the court and the workshop."""

from underwear.panels import BAND, STITCH


def business(cut, front, back, waist):
    if cut == 59:
        front.darts(34, waist + 99, 69)
        front.buckle(0, waist + 23, 38, 21)
        back.zip((0, 95), (0, waist + 30))
    elif cut == 60:
        front.collar_points()
        front.placket(0, 65, waist + 178, 8)
        front.pocket(-71, 126, 67, 74, False)
        back.chevron(72, 120, 11)
    elif cut == 61:
        front.lapels(218, 9)
        front.tabs(42, 221, waist + 68, 4)
        front.welts(waist + 81, 52)
    elif cut == 62:
        front.chevron(62, 82, 18)
        front.studs([(-82, 78), (82, 78)], 7, 4)
        for x in (-76, 76):
            front.pocket(x, waist + 62, 74, 73, False)
    elif cut == 63:
        front.lapels(waist - 25, 4)
        front.studs([(0, waist - 23), (0, waist + 43)], 3, 8)
        back.darts(105, waist + 40, 45, 10)
    elif cut == 64:
        front.bib(76, 193, 81)
        front.placket(0, 91, 178, 3)
        back.knot(0, waist + 30, .85)


def street(cut, front, back, waist):
    if cut == 77:
        front.lace_up(83, 242, 38, 6)
        front.buckle(-58, waist + 39, 43, 41)
        back.tape([(-92, 82), (95, waist)], 21)
    elif cut == 78:
        front.pocket(63, 108, 86, 91, False)
        back.chevron(62, 96, 29)
        back.tape([(-105, 134), (105, 134)], 8, STITCH)
    elif cut == 79:
        front.studs([(-100, waist + 39), (100, waist + 39)], 11, 6)
        front.zip((-54, 91), (55, waist - 22))
        back.welts(waist + 62, 43)
    elif cut == 80:
        front.tape([(-94, 32), (101, waist + 82)], 37)
        front.buckle(0, 205, 40, 43)
        front.pocket(-71, waist + 29, 86, 106)
        back.tape([(-97, 40), (90, waist + 58)], 33)
    elif cut == 81:
        front.zip((0, 42), (0, 191))
        front.pocket(0, waist - 68, 184, 104, False)
        back.chevron(57, 178, 26)
    elif cut == 82:
        front.collar_points()
        front.placket(-23, 87, waist + 76, 6)
        front.pocket(67, 126, 71, 78)
        back.pocket(-70, waist + 85, 88, 85, False)


def everyday(cut, front, back, waist):
    if cut == 83:
        front.wrap(78, 16)
        front.knot(78, waist + 28, .71)
    elif cut == 84:
        front.tabs(34, 73, 176, 3)
        front.darts(185, waist, 75, 12)
        back.chevron(46, 99, 16)
    elif cut == 85:
        front.bib(94, waist - 16, 94)
        front.pocket(0, 142, 113, 103, False)
        front.studs([(-77, 116), (77, 116)], 2, 8)
        back.buckle(0, waist + 26, 50, 26)
    elif cut == 86:
        front.knot(0, 96, .67)
        front.darts(75, waist, 55)
        back.placket(0, 125, waist, 5)
    elif cut == 87:
        front.zip((71, 71), (71, waist + 160))
        front.welts(waist + 25, 63)
        back.darts(71, waist + 110, 67)
    elif cut == 88:
        front.flower(-59, 117, 41, 7)
        front.flower(-23, 170, 25, 5)
        back.knot(54, waist + 20, .84)


def sport(cut, front, back, waist):
    if cut == 89:
        front.chevron(46, 127, 14)
        front.chevron(74, 155, 6, STITCH)
        for x in (-1, 1):
            back.tape([(98 * x, 44), (47 * x, 138), (96 * x, waist)], 18)
    elif cut == 90:
        front.collar_points()
        front.placket(0, 65, 193, 3)
        front.darts(107, waist + 169, 91, 8)
    elif cut == 91:
        front.zip((0, 37), (0, waist + 38))
        for x in (-1, 1):
            front.tape([(84 * x, 33), (59 * x, 158), (101 * x, waist)], 24)
            back.tape([(74 * x, 50), (74 * x, waist)], 13)
    elif cut == 92:
        front.tape([(-101, 89), (96, 212)], 32)
        front.tape([(-101, 124), (96, 247)], 9, STITCH)
        back.chevron(158, 95, 31)
    elif cut == 93:
        front.zip((-33, 75), (-33, 247))
        front.pocket(53, 109, 84, 99)
        back.tape([(-102, 91), (102, 91)], 36)
    elif cut == 94:
        front.darts(36, waist + 180, 51, 18)
        front.pocket(0, waist + 43, 113, 69)
        back.zip((0, 37), (0, 182))


def work(cut, front, back, waist):
    if cut == 95:
        front.bib(118, waist, 100)
        front.pocket(0, waist + 83, 199, 135, False)
        front.tape([(17, waist + 86), (17, waist + 210)], 6, STITCH, 16)
        back.knot(0, waist + 37, .98)
    elif cut == 96:
        front.wrap(-64, 21)
        front.pocket(66, waist + 50, 105, 100, False)
        back.tabs(38, waist - 39, waist + 24, 2)
    elif cut == 97:
        front.buckle(51, waist + 37, 46, 47)
        front.pocket(-69, 118, 76, 103)
        front.pocket(60, waist + 74, 104, 151, False)
        back.darts(112, waist, 58, 13)
    elif cut == 98:
        front.placket(0, 67, waist + 110, 7)
        for x in (-71, 71):
            front.pocket(x, waist + 59, 90, 129)
        back.chevron(113, 67, 13)
    elif cut == 99:
        front.tape([(-63, 42), (-63, waist)], 12, STITCH)
        front.tabs(46, 78, waist - 34, 5)
        front.pocket(55, waist + 62, 110, 101, False)
    elif cut == 100:
        front.collar_points()
        front.zip((0, 88), (0, waist + 42))
        for panel in (front, back):
            panel.tape([(-107, 171), (107, 171)], 28, BAND)
            panel.tape([(-107, 205), (107, 205)], 12, STITCH)
