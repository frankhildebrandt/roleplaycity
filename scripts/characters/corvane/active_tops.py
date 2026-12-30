"""Draft sports bras 213–237 whose back, neckline or closure is their main feature."""

import numpy as np

from corvane.active_fields import below, both, either, scoop, strip, within
from underwear import ties
from underwear.panels import BAND, SKIN, STITCH


def racerback(c):
    """Running: a round front, a narrow bridge between the shoulder blades and a broad hem."""
    x, y = c.side, c.y
    front = {60: 124, 10: 116, -60: 130, -143: 182}
    back = {60: 124, 20: 84, -30: 46, -75: 50, -118: 96, -160: 182}
    c.shape(neck=c.mix(scoop(x, y, 78, -52, 52), -within(x, y, {60: 78, 25: 48, -8: 14, -24: -14})),
            arm=c.mix(within(x, y, front), within(x, y, back)), hem=y + 222)
    c.bind("hem", 36, BAND)
    c.line(c.hem - 41, 3, STITCH)
    c.bind("neck", 8)
    c.bind("arm", 8)
    c.panel(BAND, c.front, -within(c.side, c.y, {-40: 150, -110: 104, -190: 92, -230: 98}))


def crossover(c):
    """Yoga: a deep soft neckline and two broad bands that cross in the back above a long waist."""
    c.shape(hem=c.y + 262)
    x, y = c.side, c.y
    front = both(either(x - 84, 0.76 * (0.86 * x - 96 - y)), within(x, y, {60: 132, 0: 128, -143: 182}))

    def lay():
        for sign in (-1, 1):
            c.strap(strip(sign * c.x, c.y, (108, 50), (-74, -150)), 38)

    c.harness(front, both(below(x, y, {0: -168, 60: -160, 120: -138, 180: -120}), 180 - x), lay)
    c.bind("hem", 12, BAND)
    c.line(c.hem - 66 + 26 * np.exp(-(c.side / 70)**2) * (1 - c.back), 5, BAND)
    waves = 1 - np.clip(abs(c.y + 138) / 44, 0, 1)
    c.folds((c.y + 138) / 17 + 0.004 * c.side, waves * np.clip(1 - c.side / 46, 0, 1) * (1 - c.back), 3)


def pilates(c):
    """Pilates: a square frame in front and back above a boned, pointed waist."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 104, -56, 7), scoop(x, y, 104, -104, 7)),
            arm=within(x, y, {60: 146, 0: 144, -70: 150, -143: 182}),
            hem=y + 262 + 26 * np.maximum(0, 1 - x / 90))
    c.bind("neck", 13, BAND)
    c.bind("arm", 6)
    c.bind("hem", 9, BAND)
    c.line(c.y + 150 - 0.10 * c.side, 4, STITCH)
    for start in (24, 62, 104):
        c.line(c.side - start + 0.10 * (c.y + 150), 4, BAND, -c.y - 152 + 0.10 * c.side)


def crossed_straps(c):
    """Swimming: a high straight front carried by four thin straps that cross twice."""
    c.shape(hem=c.y + 226)
    x, y = c.side, c.y
    front = both(below(x, y, {0: -40, 90: -36, 112: -34, 190: -126}), within(x, y, {-20: 112, -60: 126, -143: 182}))

    def lay():
        for sign in (-1, 1):
            for end in ((20, -170), (-88, -170)):
                c.strap(strip(sign * c.x, c.y, (103, 55), end), 13)

    c.harness(front, both(below(x, y, {0: -166, 70: -160, 130: -136, 180: -122}), 180 - x), lay,
              hang=lambda: c.strap(c.side - 101, 18))
    c.bind("hem", 17, BAND)
    c.line(c.side - 58 - 0.0016 * (c.y + 200)**2, 16, BAND, c.front, -50 - c.y)


def ladder(c):
    """Cross training: heart-shaped cups and three rungs between two upright straps."""
    c.shape(hem=c.y + 220)
    x, y = c.side, c.y
    top = below(x, y, {0: -112, 30: -96, 74: -74, 112: -84, 150: -90})
    front = both(top, within(x, y, {-70: 122, -143: 182}))

    def lay():
        c.strap(c.side - 98, 28)
        c.piece.cut(98 - c.side, SKIN)
        for level in (-28, -72, -116):
            c.strap(c.y - level, 13)

    c.harness(front, both(below(x, y, {0: -160, 80: -158, 180: -128}), 180 - x), lay,
              hang=lambda: c.strap(c.side - 98, 28))
    c.bind("hem", 26, BAND)
    c.line(74 - np.hypot(c.side - 76, np.minimum(0, c.y + 108)), 4, STITCH, -c.depth - 24)


def zip_front(c):
    """Start training: a full-length zip, padded straps and a closed athletic back."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 82, -84, 58), scoop(x, y, 82, 2, 46)),
            arm=c.mix(within(x, y, {60: 126, 0: 120, -60: 132, -143: 182}),
                      within(x, y, {60: 126, 0: 104, -70: 108, -143: 182})), hem=y + 218)
    c.line(c.x, 8, BAND, c.front)
    c.line(c.side - 10, 3, STITCH, c.front)
    c.bind("neck", 6)
    c.bind("arm", 6)
    c.bind("hem", 22, BAND)
    c.line(c.side - 46 - 0.0019 * (c.y + 150)**2, 4, STITCH, c.front)
    c.pad(both(c.neck - 9, c.arm - 9, c.y + 40), 1.8, 5)
    c.button(0, -96, 1.0)


def one_shoulder(c):
    """Beach volleyball: one broad strap and a slanted opening that frees a second, narrow one."""
    def slope():
        return 0.86 * (-(c.y + 56) + 0.62 * c.x)

    c.shape(neck=both(either(slope() + 10 * c.back, c.x - 66), c.throat() - 9),
            arm=within(c.side, c.y, {60: 134, 0: 128, -60: 136, -143: 182}), hem=c.y + 224)
    c.line(slope() - 26, 18, SKIN, c.front, 78 - c.x, c.x + 160)
    c.bind("neck", 5)
    c.bind("arm", 6)
    c.bind("hem", 30, BAND)
    c.line(c.hem - 37, 5, STITCH)


def keyhole(c):
    """Gymnastics: closed up to the throat, narrow shoulders and a round opening in the back."""
    c.refine(both(c.behind, c.y + 160, 90 - c.side), 14)
    x, y = c.side, c.y
    arm = within(x, y, {80: 98, 40: 98, -20: 100, -80: 120, -143: 182})
    c.shape(neck=c.throat() - 8, arm=arm, hem=y + 230)
    c.shape(hole=np.hypot(c.x, 0.86 * (c.y + 66)) - 50 + 400 * (1 - c.back))
    for name in ("neck", "arm"):
        c.bind(name, 7)
    c.bind("hole", 7, BAND)
    c.bind("hem", 15, BAND)
    for start in (-28, 0, 28):
        c.line(c.y + 150 - start - 0.62 * c.side, 7, BAND, c.front)


def halter(c):
    """Trail running: a high halter front, tied at the nape, on a broad back band that rises to a point."""
    x, y = c.side, c.y
    upper, lower = ties.strap(x, y, 74, 92)
    panel = both(below(x, y, {0: -112, 60: -140, 120: -146, 180: -124}), 180 - x)
    c.shape(neck=c.mix(scoop(x, y, 74, 10, 56), upper),
            arm=c.mix(within(x, y, {60: 92, 30: 90, -20: 98, -90: 134, -143: 182}), either(panel, lower)), hem=y + 228)
    c.bind("neck", 6)
    c.bind("arm", 6)
    c.bind("hem", 40, BAND)
    c.line(c.hem - 46, 3, STITCH)
    c.line(c.side - 30 - 0.0032 * (c.y + 120)**2, 5, BAND, c.front)
    ties.bow(c.loose())


def clasped(c):
    """Riding: firm cups below a wide neckline, padded straps and a clasped front."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 106, -88 + 10 * np.exp(-((x - 72) / 34)**2), 24), scoop(x, y, 106, -128, 60)),
            arm=within(x, y, {60: 147, 0: 142, -70: 146, -143: 182}), hem=y + 236)
    c.line(c.x, 24, BAND, c.front)
    c.bind("neck", 9, BAND)
    c.bind("arm", 7)
    c.bind("hem", 10, BAND)
    c.line(c.y + 192, 4, STITCH)
    c.line(np.hypot(c.side - 78, np.minimum(0, c.y + 118)) - 66, 4, STITCH, -c.depth - 24)
    for height in (-120, -160, -212):
        c.button(0, height, 0.9)


def twisted(c):
    """Beach gymnastics: a strapless band turned once in the middle of the front."""
    c.refine(both(c.front, c.y + 215, 70 - c.side), 18)
    x, y = c.side, c.y
    top = c.mix(-104 + 34 * (1 - np.exp(-(x / 42)**2)), -112)
    low = c.mix(-164 - 44 * (1 - np.exp(-(x / 42)**2)), -204)
    c.shape(neck=both(top - y, 182 - x), hem=y - low)
    c.bind("neck", 6)
    c.bind("hem", 6)
    angle = np.arctan2(c.y + 134, c.side + 14)
    reach = np.clip(np.minimum(c.side / 16, (150 - c.side) / 90), 0, 1)
    c.folds(angle * 5.2, reach * (1 - c.back) * np.clip(both(c.neck, c.hem) / 14 - 0.5, 0, 1), 3)
    c.pad(both(c.front, 17 - abs(c.x + 0.34 * (c.y + 134)), c.neck - 7, c.hem - 7), 6, 13)


def relaxed(c):
    """Dance: a boat neck on the outer shoulders, a deep pointed back and a gathered front."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 124, -26, 46), -within(x, y, {60: 124, 0: 108, -80: 62, -158: 8, -170: -6})),
            arm=within(x, y, {60: 154, 0: 152, -70: 156, -143: 184}), hem=y + 214)
    c.bind("neck", 5)
    c.bind("arm", 5)
    c.bind("hem", 12, BAND)
    height = np.clip(both(-c.y - 44, c.y + 200) / 18, 0, 1)
    c.folds((c.y + 0.0016 * c.side**2) / 21, height * np.clip(1 - c.side / 74, 0, 1) * (1 - c.back), 4.5)
    c.line(c.x, 3, STITCH, c.front)


def boxing(c):
    """Boxing: a broad cropped shell with a corded front panel and a very wide elastic."""
    x, y = c.side, c.y
    c.shape(neck=c.mix(scoop(x, y, 92, -34, 62), scoop(x, y, 92, 6, 50)),
            arm=c.mix(within(x, y, {60: 164, 0: 160, -70: 156, -143: 184}),
                      within(x, y, {60: 164, 0: 150, -70: 132, -143: 184})), hem=y + 238)
    c.bind("neck", 11, BAND)
    c.bind("arm", 11, BAND)
    c.bind("hem", 62, BAND)
    c.lacing(23, -174, -52)
    c.line(c.side - 28, 4, STITCH, c.front)
