"""Fitted shirts, pressed pleats and asymmetric blouse closures."""

from hansekontor import bar, office
from hansekontor.collars import leaf, upright
from hansekontor.details import placket, pocket
from hansekontor.pattern import Shirt
from needlework import FACING
from tops.cuts import Cut
from tops.fashion import bow_tie
from underwear.panels import BAND, STITCH

from .tailor import flank, flare, sash, yoke
from .trim import darts, fasten, folds, ring


def exchange(front, back):
    office.accounts(front, back)
    pocket(front, -83, 129, 68, 74, slope=6)
    darts(back, 74, 49, 59)


def porcelain(front, back):
    leaf(front, back, 5, 37, 96, rise=22)
    placket(front, 59, 410, 0, width=31)
    for x in (-23, 23):
        front.tape([(x, 65), (x, 218)], 3, STITCH, 3)
    fasten(front, 0, 76, 195, 3)


def quay(front, back):
    leaf(front, back, 7, 76, 52)
    placket(front, 61, 425, 6)
    pocket(front, 81, 113, 81, 93, flap=8)
    back.tape([(0, 88), (0, 365)], 22, BAND, 5)


def club(front, back):
    leaf(front, back, -8, 41, 46, rise=21, round_tip=26)
    placket(front, 34, 400, 7, width=16, role=BAND)
    front.tape([(-45, 50), (45, 50)], 4, FACING, 9)


def silk(front, back):
    bow_tie(front.surface, front.shoulder)
    fasten(back, 0, 50, 260, 7, 4)
    darts(front, 105, 78, 96)


def sage(front, back):
    upright(front, 33)
    placket(front, 26, 370, 5, x=52, width=24, role=BAND)
    front.tape([(0, 12), (52, 26)], 9, BAND, 3)
    darts(back, 94, 58, 84)


def rose(front, back):
    folds(front, (-107, 89), (96, 277), 36, 16, 2)
    ring(front, 96, 277, 17)
    front.tape([(96, 290), (74, 394)], 26, BAND, 5)


def revere(front, back):
    leaf(front, back, 44, 99, 108, role=BAND)
    front.tape([(0, 115), (-46, 194), (-46, 398)], 14, FACING, 3)
    for x in (-46, 46):
        fasten(front, x, 203, 356, 4, 7)


def boucle(front, back):
    darts(front, 97, 63, 85, start=83, width=8)
    fasten(back, 0, 80, 318, 8)
    front.tape([(-105, 298), (0, 323), (105, 298)], 14, BAND, 4)


def office_check(front, back):
    leaf(front, back, 4, 66, 75, rise=27)
    placket(front, 66, 424, 5)
    for side in (-1, 1):
        front.tape([(53 * side, 107), (116 * side, 119)], 10, BAND, 4)
    back.tape([(-91, 61), (0, 102), (91, 61)], 4, STITCH, 3)


SHIRTS = {
    123: Shirt(Cut("kent", 463, -13, -32, 74, 0, 1.77, 11, 0, 9), 54, 7, exchange, yoke(67, .12, rise=-15), 8),
    124: Shirt(Cut("shirt", 454, 53, -15, 79, 0, 1.83, 10, 4, 15), 48, 9, porcelain, office.french, 10),
    125: Shirt(Cut("shirt", 469, 55, -12, 81, 0, 1.39, 13, 6, 8), 38, 17, quay, bar.rolled),
    126: Shirt(Cut("crew", 445, 11, -22, 79, 0, .74, 9, 6, 8), 33, 12, club, yoke(82, .29)),
    127: Shirt(Cut("crew", 445, 23, 8, 85, 0, 1.51, 12, 11, 22), 43, 9, silk, gather=9),
    128: Shirt(Cut("mandarin", 466, -5, -12, 77, 0, .61, 11, 4, 11), 24, 15, sage),
    129: Shirt(Cut("surplice", 449, 99, 23, 96, 0, 1.23, 11, 17, 15), 36, 10, rose, sash(287, -.09, 35)),
    130: Shirt(Cut("lapel", 453, 108, 8, 81, 0, 1.63, 13, 7, 12), 28, 8, revere, flank(149, 115, 141)),
    131: Shirt(Cut("bodice", 421, 57, 48, 112, 0, .41, 10, 14, 10), 12, 5, boucle, flare(9, 49, 17)),
    132: Shirt(Cut("shirt", 469, 60, -8, 84, 0, 1.74, 12, 8, 14), 52, 14, office_check, gather=7),
}
