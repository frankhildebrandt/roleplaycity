"""Draft the briefs, trunks and shorts of the sports series between the hip and the middle of the thigh."""

import numpy as np

from corvane.active_fields import below, both, either, oval, within
from underwear.panels import BAND, STITCH
from underwear.tangas import fit_waist


def shorts(c, rise, front, back=None):
    """Cut the waist from its height at the front, side and back, and the legs from their edge by distance."""
    fit_waist(c.piece, c.block.hip)
    c.shape(rise=c.mix(*(below(c.side, c.y, {0: middle, 60: middle, 145: rise[1], 200: rise[1]})
                         for middle in (rise[0], rise[2]))),
            hem=-c.mix(*(below(c.side, c.y, knots) for knots in (front, back or front))))


def briefs(c, rise, front, back):
    """Cut a brief whose panels are given as half-widths by height."""
    fit_waist(c.piece, c.block.hip)
    x, y = c.side, c.y
    panel = c.mix(within(x, y, {-135: 24, -98: 40} | front), within(x, y, {-125: 14, -103: 34} | back))
    c.shape(rise=c.mix(*(below(x, y, {0: middle, 145: rise[1], 200: rise[1]}) for middle in (rise[0], rise[2]))),
            hem=both(y + 131 - 12 * c.back, panel))


def sprinter(c):
    """Running: tight race shorts with a rounded notch at each side."""
    notch = {22: -146, 60: -128, 110: -116, 146: -62, 172: 6, 200: 12}
    shorts(c, (66, 74, 78), notch)
    c.bind("rise", 27, BAND)
    c.bind("hem", 9, BAND)
    c.line(c.rise - 33, 3, STITCH)
    c.line(c.side - 92 + 0.16 * (c.y + 40), 4, STITCH)


def boxing(c):
    """Boxing: loose trunks on a very broad gathered waistband, slit at the sides."""
    leg = {24: -236, 110: -230, 150: -212, 178: -150, 200: -140}
    shorts(c, (112, 114, 118), leg)
    c.bind("rise", 66, BAND)
    c.bind("hem", 13, BAND)
    c.line(c.depth, 10, BAND, c.side - 60)


def cycling(c):
    """Cycling: a high back, a shaped seat pad and broad grippers above the knee."""
    leg = {24: -292 * c.reach, 200: -276 * c.reach}
    shorts(c, (76, 92, 122), leg)
    c.bind("rise", 14)
    c.bind("hem", 46, BAND)
    c.line(c.hem - 52, 3, STITCH)
    c.pad(oval(c.x, c.y + 24, 80, 62) - 300 * np.maximum(0, 0.5 - c.back), 4, 24)
    c.line(oval(c.x, c.y + 24, 80, 62), 4, STITCH, c.behind)
    c.line(c.side - 118 - 0.10 * (c.y + 100), 5, STITCH)


def rowing(c):
    """Rowing: smooth mid-thigh shorts split by one long slant across both legs."""
    shorts(c, (88, 88, 96), {24: -240, 200: -222})
    c.bind("rise", 10)
    c.bind("hem", 8)
    for start, width, role in ((-74, 30, BAND), (-48, 6, STITCH)):
        c.line(c.y - start - 0.62 * c.x * (1 - 2 * c.back), width, role)


def padded(c):
    """Football: sliding shorts with quilted hip and thigh pads."""
    shorts(c, (70, 74, 82), {24: -206, 200: -188})
    c.bind("rise", 32, BAND)
    c.bind("hem", 11, BAND)
    c.line(c.hem - 17, 3, STITCH)
    c.refine(both(c.side - 80, 62 - abs(c.depth), 40 - c.y, c.y + 164), 13, axes=("y", "depth"))
    for middle in (4, -62, -128):
        c.pad(both(oval(c.y - middle, c.depth, 27, 52), c.side - 80), 6, 11)
        c.line(c.pad_field, 3, STITCH)
    c.panel(BAND, c.front, 30 + 0.20 * (c.y + 60) - c.side)


def dance(c):
    """Dance: low hot pants with a straight leg, a folded waist and gathers over the side."""
    shorts(c, (52, 60, 66), {22: -142, 60: -96, 110: -76, 200: -66}, {22: -140, 60: -118, 110: -96, 200: -72})
    c.bind("rise", 36, BAND)
    c.pad(both(c.rise - 1, 33 - c.rise), 4, 11, BAND)
    c.bind("hem", 7)
    side = np.clip((34 - abs(c.depth)) / 26, 0, 1) * (c.side > 90)
    c.folds(c.y / 15, side * np.clip(both(c.rise - 38, c.hem - 8) / 10, 0, 1), 4)


def skort(c):
    """Tennis: ball shorts below a pleated skirt."""
    shorts(c, (96, 98, 102), {24: -168, 200: -158})
    c.bind("rise", 30, BAND)
    c.bind("hem", 9)
    c.loose().hang(c.rise - 27, 156, pleat=17, pitch=42, rows=9, step=0.006, swing=0.014)


def sailor(c):
    """Sailing: loose high-waisted shorts with a square buttoned front flap."""
    shorts(c, (118, 118, 122), {24: -176, 110: -170, 200: -158})
    c.bind("rise", 20, BAND)
    c.bind("hem", 17, BAND)
    flap = both(66 - c.side + 0.06 * c.y, c.y + 46)
    c.line(flap, 5, BAND, c.front)
    for x in (-54, 54):
        for height in (72, 34, -4):
            c.button(x + np.sign(x) * 0.06 * height, height, 0.95)


def track(c):
    """Gym of the seventies: loose split shorts with a curved, taped side."""
    shorts(c, (74, 78, 86), {24: -166, 90: -156, 130: -126, 166: -52, 182: -22, 200: -18})
    c.bind("rise", 24, BAND)
    c.bind("hem", 10, BAND)
    c.line(c.depth, 14, BAND, c.side - 60)


def corded(c):
    """Martial arts: fighting shorts with a lap seam, corded side panels and a knotted waist cord."""
    shorts(c, (92, 92, 98), {24: -186, 110: -160, 200: -132})
    c.bind("rise", 42, BAND)
    c.line(c.rise - 47, 3, STITCH)
    c.bind("hem", 6)
    for middle in np.arange(-130, 60, 27):
        for sign in (-1, 1):
            c.line(c.y - middle - sign * 0.8 * c.depth, 6, STITCH, 17 - abs(c.depth), c.side - 90)
    c.panel(BAND, 17 - abs(c.depth), c.side - 90)
    c.line(c.x - 62 + 0.0030 * (c.y - 60)**2, 5, BAND, c.front)
    c.loose().bow(0, 70, 1.5, ribbons=62)


def swimming(c):
    """Swimming: a low racing brief with narrow sides and a drawn front panel."""
    briefs(c, (38, 47, 52), {-65: 74, -20: 122, 14: 158, 90: 180}, {-65: 104, -20: 148, 14: 172, 100: 190})
    c.bind("rise", 8)
    c.bind("hem", 5)
    c.line(c.side - 44 - 0.40 * (c.y + 60), 14, BAND, c.front)


def ladder(c):
    """Cross training: high shorts with three rungs over an opening on each hip."""
    c.refine(both(c.side - 84, 74 - abs(c.y - 14)), 14)
    shorts(c, (112, 114, 120), {22: -142, 60: -112, 110: -98, 200: -86})
    gap = both(30 - abs(c.depth), c.side - 80, 62 - abs(c.y - 18))
    rungs = either(*(7 - abs(c.y - level) for level in (-6, 38)))
    c.shape(window=-both(gap, -rungs))
    c.bind("window", 4)
    c.bind("rise", 28, BAND)
    c.bind("hem", 13, BAND)
    c.line(c.y - 24 - 0.42 * c.side, 6, BAND, c.behind)


def zipped(c):
    """Start training: a square trunk that opens with a zip from the waist down one leg."""
    shorts(c, (82, 84, 92), {24: -152, 80: -132, 200: -124})
    c.line(c.x - 74 - 0.10 * c.y, 8, BAND, c.front)
    c.line(abs(c.x - 74 - 0.10 * c.y) - 10, 3, STITCH, c.front)
    c.bind("rise", 19, BAND)
    c.bind("hem", 19, BAND)
    c.line(c.y + 26 - 0.0036 * (c.side - 82)**2, 4, STITCH, c.behind)
    c.button(74, 54, 1.0)


def uneven(c):
    """Beach volleyball: one long leg, one short leg and a slanted waist."""
    fit_waist(c.piece, c.block.hip)
    long, short = {24: -262, 200: -248}, {22: -144, 60: -108, 110: -84, 200: -62}
    share = np.clip(0.5 + c.x / 28, 0, 1)
    leg = share * below(c.side, c.y, long) + (1 - share) * below(c.side, c.y, short)
    c.shape(rise=84 + 0.10 * c.x - c.y, hem=-leg)
    c.bind("rise", 30, BAND)
    c.line(c.rise - 37, 5, STITCH)
    c.bind("hem", 13, BAND)
    c.line(c.y - 10 - 0.9 * c.x, 6, BAND, c.front)


def petals(c):
    """Pilates: a high boned waist above a leg that overlaps like a tulip."""
    shorts(c, (126, 126, 128), {22: -144, 70: -116, 118: -72, 146: -44, 168: -78, 200: -112},
           {22: -144, 70: -128, 150: -122, 200: -112})
    c.bind("rise", 9, BAND)
    c.bind("hem", 7)
    c.line(c.y - 34 - 0.10 * c.side, 4, STITCH)
    for start in (24, 62, 104):
        c.line(c.side - start - 0.1 * (c.y - 34), 4, BAND, c.y - 36 - 0.10 * c.side)
    c.line(c.y + 44 - 0.9 * (c.side - 146), 4, STITCH, c.front)


def gymnast(c):
    """Gymnastics: a high-cut brief with a pointed waist and arrows on the front."""
    briefs(c, (74, 112, 92), {-65: 58, 0: 92, 60: 138, 100: 176}, {-65: 88, 0: 128, 60: 160, 100: 182})
    c.bind("rise", 14, BAND)
    c.bind("hem", 6)
    for start in (30, 4, -22):
        c.line(c.y - start - 0.55 * c.side, 7, BAND, c.front)


def belted(c):
    """Trail running: fitted shorts below a broad running belt with overlapping pockets."""
    shorts(c, (98, 102, 108), {24: -172, 90: -164, 200: -138})
    c.bind("rise", 74, BAND)
    c.pad(both(c.rise - 9, 70 - c.rise), 5, 12, BAND)
    c.bind("hem", 6)
    c.line(c.rise - 80, 4, STITCH)
    c.line(c.side - 30 - 0.0032 * (c.y + 30)**2, 4, BAND)


def gathered(c):
    """Beach gymnastics: a low short drawn up at both sides and tied with cords."""
    shorts(c, (50, 56, 60), {22: -144, 60: -106, 110: -66, 150: -26, 200: -18},
           {22: -140, 60: -122, 110: -92, 150: -34, 200: -18})
    c.bind("rise", 7)
    c.bind("hem", 6)
    drawn = np.clip((52 - abs(c.depth)) / 40, 0, 1) * (c.side > 80)
    c.folds((c.y + 0.12 * abs(c.depth)) / 14, drawn * np.clip(both(c.rise, c.hem) / 12 - 0.5, 0, 1), 5)
    for side in (-1, 1):
        c.loose().bow(side * 128, 24, 1.3, ribbons=66)
