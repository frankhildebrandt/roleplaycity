"""Collars, pockets, tied belts and emblems of the robes, in millimetres below the shoulder."""

import numpy as np

from needlework import FACING, applique, piping
from nordsteg.trim import edge, fold, slider, welt
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .lounge_folds import WAIST
from .lounge_trim import bow, moon, pocket, ruffle


def shawl(front, gap, stop, width, role=CLOTH, *, rim=BAND):
    """Roll one unbroken lapel from the nape down to the belt."""
    levels = np.array([-63, -34, 14, 64, 0.62 * stop, 0.84 * stop, stop])
    outer = np.array([107, 128, 134 + width, 130 + width, 104 + width, 84 + 0.4 * width, 0])
    outer = np.maximum(outer, edge(gap, levels) + [20, 20, 20, 20, 20, 14, 6])
    inner = np.maximum(edge(gap, levels) + 3, np.interp(levels, [-65, -44, -30], [88, 81, 0]))
    for side in (-1, 1):
        line = fold(front, side, np.column_stack((levels, inner, outer)), role, 4.4)
        piping(front, line, 3, rim, 6)


def ends(front, gap, level, length, width, *, role=BAND, knot=True):
    """Let the free ends of the belt hang from both edges, with the knot on the wearer's right."""
    t = np.linspace(0, 1, 7)
    for side in (-1, 1):
        x = edge(gap, level) + 0.62 * width + 7
        drop = length * (1 + 0.12 * side)
        line = np.column_stack((side * (x - 3 * t + 5 * np.sin(np.pi * t)), level + drop * t))
        piping(front, line, width, role, 6.2)
        piping(front, [line[-1] - [width / 2, 4], line[-1] + [width / 2, -4]], 3, STITCH, 7.6)
        if knot:
            half = 0.62 * width
            applique(front, [(side * x - half, level - half), (side * x - half, level + half)],
                     [(side * x + half, level - half), (side * x + half, level + half)], role, 8.4, 3)


def loops(front, back, level, height):
    """Hold the belt with a narrow keeper on either side."""
    for panel, x in ((front, 138), (back, 122)):
        for side in (-1, 1):
            piping(panel, [(side * x, level - height / 2), (side * x, level + height / 2)], 7, CLOTH, 5.4)


def terry(front, back, *, gap):
    shawl(front, gap, 268, 12, BAND, rim=CLOTH)
    ends(front, gap, WAIST, 140, 26)
    loops(front, back, WAIST, 60)
    for side in (-1, 1):
        pocket(front, side * 136, 372, 72, 104, welt=16)
    pocket(front, -116, 142, 62, 66, welt=11)


def kimono(front, back, *, gap):
    """Tie the obi into a flat drum bow and embroider moon and branch across the shoulders."""
    applique(back, [(-52, 246), (-58, 288), (-52, 334)], [(52, 246), (58, 288), (52, 334)], BAND, 10, 7)
    piping(back, [(-56, 288), (56, 288)], 12, BUTTON, 13)
    moon(back, 34, 118, 48, BUTTON)
    branch = [(-112, 182), (-70, 158), (-22, 162), (28, 190), (84, 184)]
    piping(back, branch, 5, BAND, 4)
    for (x, y), size in zip([(-92, 160), (-58, 146), (-14, 176), (30, 206), (62, 172), (92, 196)], (9, 11, 8, 9, 11, 8)):
        blossom(back, x, y, size)
    for x, y in ((-122, 420), (-104, 452), (-132, 476)):
        blossom(front, x, y, 10)


def blossom(panel, x, y, size):
    """Set five round petals about a small bead."""
    for turn in np.linspace(0, 2 * np.pi, 5, endpoint=False):
        centre = np.array([x, y]) + 0.6 * size * np.array([np.cos(turn), np.sin(turn)])
        panel.stud(*centre, 0.42 * size, 4)
    panel.stud(x, y, 0.22 * size, 6)


def smoking(front, back, *, gap):
    """Quilt the shawl collar and close the velvet jacket with three braided frogs."""
    shawl(front, gap, 236, 8, FACING, rim=BUTTON)
    for side in (-1, 1):
        for i in range(5):
            y = 40 + 36 * i
            inner = max(edge(gap, y) + 8, edge(gap, y + 22) + 8)
            outer = np.interp(y, [40, 120, 190], [134, 116, 92])
            if outer - inner > 12:
                piping(front, [(side * inner, y + 18), (side * outer, y - 6)], 2, STITCH, 6)
        for y in (252, 298, 344):
            x = edge(gap, y) + 8
            piping(front, [(side * x, y), (side * (x + 46), y)], 5, BUTTON, 3.4)
            turn = np.linspace(0, 2 * np.pi, 11)
            ring = np.column_stack((1 - np.cos(turn), np.sin(turn))) * [side * 6, 6]
            piping(front, ring + [side * (x + 46), y], 3.4, BUTTON, 3.8)
        welt(front, (side * 84, 392), (side * 146, 384), 15)
    welt(front, (-88, 158), (-138, 150), 13)


def hooded(front, back, *, gap):
    ends(front, gap, WAIST, 140, 24)
    loops(front, back, WAIST, 50)
    for side in (-1, 1):
        x = side * (edge(gap, 60) + 12)
        piping(front, [(x, 24), (x + side * 5, 84), (x + side * 3, 142)], 6, STITCH, 5)
        piping(front, [(x + side * 3, 138), (x + side * 4, 160)], 10, BAND, 6)
        pocket(front, side * 134, 352, 76, 110, slope=side * 22, welt=13)


def quilted(front, back, *, gap):
    slider(front, gap, 60)
    for side in (-1, 1):
        welt(front, (side * 134, 336), (side * 104, 424), 17)
    for x in (-60, 60):
        piping(back, [(x, 322), (x * 0.2, 322)], 24, BAND, 9)
    back.stud(-12, 322, 9, 13)
    back.stud(12, 322, 9, 13)


def happi(front, back, *, gap):
    """Print the house crest between the shoulders and knot the narrow belt."""
    ends(front, gap, 318, 74, 15)
    turn = np.linspace(0, 2 * np.pi, 33)
    rim = np.column_stack((62 * np.cos(turn), 150 + 62 * np.sin(turn)))
    applique(back, rim[1:16], np.column_stack((rim[1:16, 0], 300 - rim[1:16, 1])), BAND, 2.6, 7)
    moon(back, 10, 150, 42, BUTTON, 5)


def library(front, back, *, gap):
    """Give the long gown corded lapels, a crest pocket and a tasselled cord."""
    for side in (-1, 1):
        rows = [(-61, 90, 108), (-19, 88, 136), (12, edge(gap, 12) + 4, 118), (26, edge(gap, 26) + 3, 146),
                (92, edge(gap, 92) + 3, 116), (170, edge(gap, 170) + 3, 88), (232, edge(gap, 232) + 3, edge(gap, 232) + 8)]
        piping(front, fold(front, side, rows, FACING, 4.2), 4.5, BUTTON, 6)
        pocket(front, side * 120, 380, 86, 108, welt=18)
        x = side * (edge(gap, WAIST) + 12)
        for i, shift in enumerate((0, 11)):
            low = 440 + 26 * i + 8 * side
            piping(front, [(x + side * shift, WAIST), (x + side * (shift + 8), 380), (x + side * (shift + 5), low)],
                   6, BUTTON, 6)
            piping(front, [(x + side * (shift + 5), low), (x + side * (shift + 6), low + 34)], 13, BAND, 7)
        front.stud(x + side * 6, WAIST, 12, 10)
    pocket(front, -112, 146, 64, 72, welt=14, point=9)
    loops(front, back, WAIST, 32)


def liseuse(front, back, *, gap):
    """Edge the bed jacket with a ruffle and tie it below the throat."""
    for side in (-1, 1):
        path = [(side * (edge(gap, y) + 16), y) for y in (22, 80, 140, 200, 240)]
        ruffle(front, path[::-side], 30, 8, lift=5, sway=0.25)
        x = side * (edge(gap, 40) + 6)
        piping(front, [(x, 38), (x + side * 6, 90), (x + side * 2, 152)], 9, BAND, 9)
        turn = np.linspace(0.3, 2 * np.pi - 0.3, 11)
        piping(front, np.column_stack((x + side * 14 * (1 - np.cos(turn)), 38 + 9 * np.sin(turn))), 6, BAND, 10)


def sauna(front, back, *, gap):
    ends(front, gap, WAIST, 150, 20, knot=False)
    loops(front, back, WAIST, 46)
    for side in (-1, 1):
        piping(front, [(side * (edge(gap, WAIST) + 8), WAIST - 10), (side * (edge(gap, WAIST) + 26), WAIST + 10)], 20, BAND, 8)
        pocket(front, side * 136, 362, 76, 116, welt=20)
    piping(back, [(-20, 46), (0, 62), (20, 46)], 6, BAND, 6)


def diva(front, back, *, gap):
    """Let ruffles fall along the shawl collar and tie the sash at the back."""
    shawl(front, gap, 256, 4)
    for side in (-1, 1):
        path = [(side * x, y) for x, y in ((132, 20), (130, 74), (108, 156), (86, 222), (edge(gap, 262) + 14, 262))]
        ruffle(front, path[::-side], 24, 9, lift=7, sway=0.2)
    ends(front, gap, 292, 150, 32)
    bow(back, 0, 292, 66, tails=2.6, lift=9)
