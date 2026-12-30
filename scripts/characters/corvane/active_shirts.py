"""Draft the shirts, singlets and undershirts of the sports series, most of them plainly unisex."""

import numpy as np

from corvane.active_fields import both, either, oval, scoop, within
from underwear.panels import BAND, STITCH


def spine(c):
    """Climbing: a high round front with free shoulders and a broad Y down the spine."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 76, -22, 56), -within(x, y, {60: 76, 30: 52, 0: 22, -18: 0, -30: -12})),
            arm=c.mix(within(x, y, {60: 108, 10: 96, -50: 100, -100: 128, -160: 182}),
                      within(x, y, {60: 108, 25: 84, -20: 44, -70: 24, -135: 26, -190: 62, -245: 160})),
            hem=y + 288)
    c.bind("neck", 9, BAND)
    c.bind("arm", 9, BAND)
    c.bind("hem", 14)
    c.line(c.y + 128 - 0.48 * c.x, 5, STITCH, c.front)
    c.panel(BAND, c.front, -c.y - 130 + 0.48 * c.x)


def raglan(c):
    """Cycling: short raglan sleeves in a second cloth, a round neck and a pocket across the back."""
    c.shape(neck=c.throat() - 24, arm=c.cuff() - 2, hem=c.y + 272)
    c.bind("neck", 13, BAND)
    c.bind("arm", 11)
    c.bind("hem", 26)
    c.line(c.side - 66 - 0.60 * (46 - c.y), 4, STITCH)
    c.panel(BAND, c.side - 66 - 0.60 * (46 - c.y), c.y + 190)
    c.line(c.y + 184, 9, BAND, c.behind)
    for start in (-46, 46):
        c.line(c.x - start, 4, STITCH, c.behind, -188 - c.y)


def singlet(c):
    """Rowing: a deep scoop in front and back above a broad slanted chest stripe."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 88, -98, 74), scoop(x, y, 88, -150, 76)),
            arm=within(x, y, {60: 124, 0: 118, -80: 122, -140: 146, -190: 182}), hem=y + 290)
    c.bind("neck", 8)
    c.bind("arm", 8)
    c.bind("hem", 10)
    c.line(c.y + 218 - 0.30 * c.x * (1 - 2 * c.back), 34, BAND)
    c.line(c.y + 248 - 0.30 * c.x * (1 - 2 * c.back), 6, STITCH)


def padded(c):
    """Football: a V-necked shirt with cap sleeves, quilted shoulders and set-in sides."""
    x, y = c.side, c.y
    c.shape(neck=both(c.throat() - 10, c.mix(either(x - 74, 0.78 * (0.9 * x - 50 - y)), 200)),
            arm=c.cuff() - 16, hem=y + 288)
    c.bind("neck", 12, BAND)
    c.bind("arm", 7)
    c.bind("hem", 14, BAND)
    side = {60: 260, -90: 200, -130: 126, -210: 100, -300: 112}
    c.panel(BAND, -within(c.side, c.y, side))
    c.refine(both(c.side - 84, 206 - c.side, c.y + 60), 13, axes=("x", "depth"))
    for middle in (114, 164):
        c.pad(both(oval(c.side - middle, c.depth, 21, 44), c.y + 60), 4.5, 9)
        c.line(c.pad_field, 3, STITCH)


def polo(c):
    """Tennis: a turned-down collar above a short buttoned placket and cut-in shoulders."""
    x, y = c.side, c.y
    c.shape(neck=c.throat() - 13, arm=within(x, y, {60: 132, 0: 116, -60: 118, -100: 134, -143: 182}), hem=y + 246)
    c.line(c.x, 26, BAND, c.front, c.y + 104)
    c.bind("arm", 14, BAND)
    c.bind("hem", 34, BAND)
    c.line(c.hem - 40, 4, STITCH)
    c.loose().flounce(c.neck - 2, 34, keep=(c.side > 7) | (c.back > 0.4), flare=0.30, fold=0, rows=4, taper=0.012,
                      role=BAND, swing=0)
    for height in (-38, -84):
        c.button(0, height, 0.9)


def boat(c):
    """Sailing: a wide boat neck, dropped shoulders and a loose hem with open side slits."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 122, 2, 46), scoop(x, y, 122, 14, 40)), arm=c.cuff() - 5, hem=y + 268)
    c.bind("neck", 10, BAND)
    c.bind("arm", 16, BAND)
    c.tail(124, keep=abs(c.depth) > 13)


def zipped(c):
    """Ski touring: a standing collar, a half zip and a warm yoke in chevrons."""
    c.shape(neck=c.throat() - 4, arm=c.cuff() - 2, hem=c.y + 292)
    c.line(c.x, 8, BAND, c.front, c.y + 158)
    c.line(c.side - 10, 3, STITCH, c.front, c.y + 160)
    c.bind("arm", 22, BAND)
    c.bind("hem", 30, BAND)
    for level in (-64, -88, -112):
        c.line(c.y - level - 0.36 * c.side, 7, BAND)
    c.collar(31, keep=(c.side > 3) | (c.back > 0.4), flare=0.75)
    c.button(0, -150, 0.8)


def henley(c):
    """Merino: a ribbed scoop neck, a four-button placket, wide armholes and a curved shirt tail."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 82, -30, 60), scoop(x, y, 82, 14, 42)),
            arm=within(x, y, {60: 152, 0: 148, -70: 146, -110: 156, -155: 184}), hem=y + 276)
    c.bind("neck", 17, BAND)
    c.bind("arm", 12, BAND)
    c.line(c.x, 28, BAND, c.front, c.y + 172)
    c.line(c.side - 20, 3, STITCH, c.front, c.y + 174)
    c.tail(128, curve=0.45)
    for height in (-62, -92, -122, -152):
        c.button(0, height, 0.85)


def taped(c):
    """Compression: a sleeveless shell held by curved tapes that cross over breastbone and spine."""
    x, y = c.side, c.y
    c.shape(neck=c.throat() - 17, arm=within(x, y, {80: 176, 40: 176, 0: 170, -60: 164, -110: 170, -150: 186}),
            hem=y + 290)
    c.bind("neck", 6)
    c.bind("arm", 6)
    c.bind("hem", 8)
    for sign in (-1, 1):
        bow = sign * c.x - 128 + 0.0052 * (c.y - 60)**2
        c.line(bow, 15, BAND)
    c.line(c.side - 118 + 0.0045 * (c.y + 290)**2, 9, BAND)


def stringer(c):
    """Gym of the seventies: string shoulders, armholes down to the ribs and contrasting tape."""
    x, y = c.side, c.y
    c.shape(neck=both(c.mix(scoop(x, y, 72, -88, 56), scoop(x, y, 52, -30, 38)), c.throat() - 8),
            arm=c.mix(within(x, y, {60: 99, 0: 95, -90: 100, -170: 120, -232: 156, -250: 170}),
                      within(x, y, {60: 99, 20: 82, -30: 70, -130: 70, -200: 104, -244: 160})), hem=y + 288)
    c.bind("neck", 9, BAND)
    c.bind("arm", 9, BAND)
    c.bind("hem", 9, BAND)
    c.line(c.y + 240, 5, BAND)
    c.line(c.y + 254, 5, BAND)


def wrapped(c):
    """Martial arts: a jacket wrapped to one side, with a quilted lapel, a tie and a short skirt."""
    x, y = c.side, c.y
    lapel = 0.74 * (1.0 * c.x + 112 + y)
    front = either(x - 78, -both(lapel, 0.74 * (112 + y - c.x)))
    c.shape(neck=c.mix(front, scoop(x, y, 78, 34, 30)), arm=within(x, y, {60: 184, 0: 180, -70: 176, -143: 190}),
            hem=y + 262)
    c.bind("neck", 24, BAND)
    c.bind("arm", 14, BAND)
    c.line(0.74 * (c.y + 112 + c.x) + 12, 24, BAND, c.front, c.x)
    c.bind("hem", 26, BAND)
    c.tail(124, keep=abs(c.depth) > 10)
    c.loose().bow(92, -249, 1.5, ribbons=74)


def fencing(c):
    """Fencing: one sleeve for the sword arm, the other shoulder bare, and a buttoned slanted closure."""
    x, y = c.x, c.y
    covered = c.cuff() - 2
    bare = within(-x, y, {90: 74, 60: 74, 20: 74, -30: 84, -90: 116, -150: 182})
    c.shape(neck=c.throat() - 6, arm=np.where(x > 0, covered, bare), hem=y + 284)
    c.bind("arm", 11, BAND)
    c.bind("hem", 13, BAND)
    c.line(c.x - 74 - 0.19 * (c.y + 40), 18, BAND, c.front)
    c.line(c.x - 58 - 0.19 * (c.y + 40), 3, STITCH, c.front)
    c.collar(27, flare=0.75)
    for height in (-30, -86, -142, -198, -254):
        c.button(74 + 0.19 * (height + 40), height, 0.8)
