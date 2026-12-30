"""Collars, plackets, pockets and ties of the twenty pyjama tops."""

import numpy as np

from hansekontor.collars import leaf, upright
from hansekontor.details import placket, zip_pull
from needlework import applique, piping
from tops import volume
from tops.details import hoodie as pouch
from underwear.panels import BAND, CLOTH, STITCH

from .lounge_trim import bow, frog, moon, pocket, revers, ruffle, smile


def piped(front, back):
    """The hotel classic: notched collar, breast pocket and white piping on every edge."""
    revers(front, back, 112)
    placket(front, 122, 440, 4, width=24)
    piping(front, [(-12, 122), (-12, 440)], 3.4, BAND, 5.4)
    pocket(front, -82, 148, 80, 88)
    moon(front, -82, 196, 14)


def grandad(front, back):
    upright(front, 22)
    placket(front, 12, 186, 4, width=22, role=BAND)
    piping(back, [(-126, 62), (0, 78), (126, 62)], 3, STITCH, 2)


def thermal(front, back):
    placket(front, 42, 172, 3, width=30, role=BAND)
    piping(front, [(-15, 172), (15, 172)], 3, STITCH, 4)
    piping(back, [(-22, 24), (22, 24)], 13, BAND, 2)


def dreamer(front, back):
    moon(front, -8, 176, 47)
    for x, y, r in ((46, 138, 5), (62, 186, 4), (34, 222, 5)):
        front.stud(x, y, r, 2.5)


def lumber(front, back):
    leaf(front, back, 13, 68, 75, rise=17, role=BAND)
    placket(front, 66, 430, 6, width=27)
    for side in (-1, 1):
        pocket(front, side * 80, 132, 78, 84, welt=0, point=9)
        applique(front, *flap(side * 80, 126, 82, 27), CLOTH, 5.2, 4)
        front.stud(side * 80, 151, 5, 8)
    piping(back, [(0, 98), (0, 420)], 5, STITCH, 2)


def flap(x, y, width, height):
    """Outline a pocket flap that comes to a soft point."""
    u = np.linspace(-1, 1, 9)
    top = np.column_stack((x + u * width / 2, np.full_like(u, y)))
    return top, top + np.column_stack((np.zeros_like(u), height + 10 * (1 - abs(u))))


def frogs(front, back):
    """Close the stand collar and the curved overlap with four corded loops."""
    upright(front, 36)
    for x, y, tilt in ((26, 33, 14), (70, 81, 14), (101, 152, 0), (108, 232, 0), (108, 312, 0)):
        frog(front, x, y, 21, tilt=tilt)
    moon(back, 0, 128, 40)


def wrap(front, back):
    """Carry the facing of the kimono front across the breast into the sash."""
    line = [(-34, 96), (4, 134), (48, 184), (92, 246)]
    piping(front, line, 24, BAND, 4)
    piping(front, np.add(line, [-9, 11]), 2.4, STITCH, 6)
    bow(front, 84, 268, 40, tails=2.6)


def camisole(front, back):
    """Trim the sweetheart of the thin-strapped top and pin a bow between the cups."""
    ruffle(front, smile(98, 82, 9), 17, 13)
    bow(front, 0, 100, 17, tails=1.8)
    piping(back, smile(98, 92, 6), 9, BAND, 3)


def box(front, back):
    pocket(front, -76, 118, 66, 66, role=CLOTH, welt=8)


def vest(front, back):
    for i in range(3):
        front.stud(0, 104 + 19 * i, 5.5, 3)
    piping(back, [(-40, 74), (0, 92), (40, 74)], 9, BAND, 3)


def sweater(front, back):
    """Reinforce the neck of the sweatshirt with a tape across the shoulder blades."""
    piping(back, smile(104, 46, 26), 5, STITCH, 2.6)


def hoodie(front, back):
    volume.collar(front.shell, "hood", front.shoulder)
    pouch(front.surface, front.shoulder)
    placket(front, 40, 148, 3, width=22, role=BAND)


def bowling(front, back):
    revers(front, back, 92, notch=38, width=122, role=BAND)
    placket(front, 102, 432, 4, width=20)


def carmen(front, back):
    """Let a deep flounce fall from the gathered band around both shoulders."""
    ruffle(front, smile(150, 74, -10, 25), 60, 11, lift=8, sway=0.18)
    ruffle(back, smile(150, 80, -14, 25), 66, 11, lift=8, sway=0.20)
    bow(front, 0, 74, 22, tails=2.9, lift=22)


def collar(front, back):
    leaf(front, back, 15, 58, 47, rise=17, round_tip=26, role=BAND)
    bow(front, 0, 48, 20, tails=2)
    for y in (84, 118, 152):
        front.stud(0, y, 6, 5)


def breton(front, back):
    for i in range(4):
        front.stud(-122 + 9 * i, 22 + 3 * i, 6, 6)
    piping(front, [(-134, 36), (-82, 48)], 3, STITCH, 2.4)


def drape(front, back):
    """Tie the gathers of the single shoulder with a long ribbon."""
    bow(front, -112, 92, 24, tails=2.5, lift=12)


def racer(front, back):
    piping(back, [(0, 78), (0, 172)], 6, BAND, 3)


def fleece(front, back):
    upright(front, 56)
    zip_pull(front, [(0, 26), (0, 168)], 13)
    pocket(front, -84, 156, 70, 78, role=BAND, welt=10)


def kaftan(front, back):
    """Embroider the slit neckline and close it with a pair of tasselled cords."""
    for x, width in ((13, 9), (27, 4)):
        edge = [(-x, 118 + x), (-x, 208), (0, 218 + x), (x, 208), (x, 118 + x)]
        piping(front, edge, width, BAND, 3)
    for side in (-1, 1):
        path = [(side * 3, 104), (side * 11, 150), (side * 8, 190 + 7 * side)]
        piping(front, path, 4, STITCH, 6)
        piping(front, [path[-1], np.add(path[-1], [side, 24])], 9, BAND, 7)
