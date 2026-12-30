"""Mirror discs, folded sequins, slings and cable closures."""

from hansekontor import club, stage
from hansekontor.collars import leaf, upright
from hansekontor.details import placket, zip_pull
from hansekontor.pattern import Shirt
from needlework import FACING, SEQUIN
from tops.cuts import Cut
from underwear.panels import BAND, BUTTON
from underwear.shifts import WAFFLE

from .tailor import flank, flare, raglan, sash, yoke
from .trim import folds, lattice, links, ring


def flash(front, back):
    folds(front, (-86, 145), (88, 59), 25, 16, 2, SEQUIN)
    ring(front, 89, 61, 17)
    links(back, (-69, 156), (96, 123), 99, 22)


def wave(front, back):
    folds(front, (-88, 83), (88, 83), 47, 21, 3)
    lattice(back, 0, 29, 162, 312, 5)


def moon(front, back):
    for x, y, radius in ((0, 116, 22), (-38, 101, 12), (38, 101, 12)):
        ring(front, x, y, radius)
    links(front, (-61, 84), (61, 84), 80, 16)
    zip_pull(back, [(0, 144), (0, 313)])


def circuit(front, back):
    for side in (-1, 1):
        front.tape([(102 * side, 36), (33 * side, 204), (112 * side, 350)], 26, FACING, 4)
        club.buckle(front, 33 * side, 204)
        back.tape([(side * 99, 44), (-side * 89, 331)], 22, FACING, 4 + side)


def lime(front, back):
    upright(front, 32, FACING)
    lattice(front, -58, 24, 93, 274, 7)
    links(back, (-114, 100), (95, 320), 45, 28)


def ice(front, back):
    folds(front, (-90, 103), (90, 103), 40, 25, 3, SEQUIN)
    for x in (-74, 74):
        front.tape([(x, 223), (x * .66, 316), (x, 377)], 13, SEQUIN, 4)
    links(back, (-73, 125), (73, 125), 74, 18)


def dance(front, back):
    leaf(front, back, 47, 131, 98, role=FACING)
    placket(front, 124, 405, 4, role=BAND)
    for x in (-90, 90):
        front.tape([(x, 155), (x * .62, 302)], 8, SEQUIN, 3)


def sound(front, back):
    for side in (-1, 1):
        for row in range(3):
            y = 330 + row * 22
            front.tape([(side * 124, y - 34), (side * 53, y)], 9, BUTTON, 3)
    zip_pull(back, [(0, 51), (0, 275)])


def blue(front, back):
    upright(front, 43)
    zip_pull(front, [(0, 27), (70, 161), (-61, 383)], 23)
    club.buckle(front, 63, 180)
    front.tape([(-112, 182), (53, 180)], 18, BAND, 4)


def pulse(front, back):
    ring(back, 0, 147, 19)
    for x in (-99, 99):
        back.tape([(x, 325), (0, 168)], 17, BAND, 4)
    front.tape([(-85, 332), (0, 366), (85, 332)], 10, SEQUIN, 4)


SHIRTS = {
    143: Shirt(Cut("bias", 449, 44, 71, 88, 156, 0, 9, 14, 11), 9, 8, flash, sash(324, -.33, 39)),
    144: Shirt(Cut("loop", 435, 23, 125, 82, 122, 0, 9, 12, 12), 9, 12, wave, flare(7, 27, 21, 24)),
    145: Shirt(Cut("halter_high", 439, -27, 113, 59, 91, 0, 8, 11, 18), 6, 6, moon, flank(128, 79, 139, SEQUIN)),
    146: Shirt(Cut("crew", 446, 18, 12, 84, 0, .35, 9, 9, 19), 24, 5, circuit, yoke(81, .21, WAFFLE)),
    147: Shirt(Cut("crew", 430, -12, -20, 72, 0, 1.52, 8, 4, 25), 46, 8, lime, flank(108, 89, 117, WAFFLE)),
    148: Shirt(Cut("scoop", 428, 89, 107, 104, 138, 0, 10, 12, 17), 9, 13, ice, sash(347, .14, 62, SEQUIN)),
    149: Shirt(Cut("lapel", 453, 117, -14, 92, 0, 1.26, 15, 11, 13), 53, 19, dance, stage.sparkle, 14),
    150: Shirt(Cut("jersey", 464, 34, 7, 85, 0, .63, 11, 16, 23), 33, 17, sound, raglan(104, .55, WAFFLE)),
    151: Shirt(Cut("crew", 458, 3, -27, 76, 0, 1.43, 13, 6, 26), 47, 15, blue, club.bias, 6),
    152: Shirt(Cut("halter_crop", 431, -33, 120, 63, 95, 0, 8, 9, 21), 9, 10, pulse, flank(125, 91, 118)),
}
