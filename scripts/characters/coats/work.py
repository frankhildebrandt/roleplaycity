"""Utility pockets, tool loops, rain flaps, contrast bands and the canvas bib."""

import numpy as np

from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .notions import Panel


def bib(panel):
    """Sew the bib to the straps beneath two rectangular metal buckles."""
    y = np.linspace(104, 418, 15)
    edge = np.column_stack((np.interp(y, [104, 221, 280, 418], [98, 102, 117, 136]), y))
    panel.patch(edge * [-1, 1], edge, CLOTH, 9, 12)
    panel.tape([(-98, 104), (98, 104)], 16, BAND, 14)
    for side in (-1, 1):
        x = side * 72
        panel.tape([(side * 95, 29), (x, 104), (x, 166)], 42, STITCH, 13)
        for offset in (-1, 1):
            panel.tape([(x + offset * 23, 86), (x + offset * 23, 113)], 7, BUTTON, 19)
            level = 100 + 14 * offset
            panel.tape([(x - 26, level), (x + 26, level)], 7, BUTTON, 20)
        panel.stud(x, 146, 10, 18)
    panel = Panel(panel.shell, panel.shoulder)
    panel.pocket(0, 187, 163, 126, False)
    for x in (-30, 37):
        panel.tape([(x, 189), (x, 313)], 7, STITCH, 16)


def work(panel, style):
    if style == "garage":
        panel.placket(0, 12, 482, 6)
        panel.collar_points()
        for side in (-1, 1):
            panel.pocket(84 * side, 91, 94, 103)
            panel.pocket(87 * side, 288, 114, 139, False)
        for x in (74, 91, 109):
            panel.tape([(x, 76), (x, 153)], 7, BUTTON, 15)
    elif style == "signal":
        panel.zip((0, 4), (0, 477))
        for side in (-1, 1):
            panel.pocket(86 * side, 251, 103, 72, False)
        panel.tape([(-124, 81), (-63, 81)], 19, BUTTON, 14)
    elif style == "rain":
        panel.placket(14, 3, 541, 8)
        panel.tape([(-12, 3), (-12, 549)], 14, BAND)
        panel.cords()
        for side in (-1, 1):
            panel.pocket(side * 95, 302, 119, 161)
    elif style == "bib":
        bib(panel)
    elif style == "fishing":
        panel.zip((0, 8), (0, 458))
        for side in (-1, 1):
            panel.pocket(side * 82, 83, 94, 99)
            panel.pocket(side * 90, 301, 114, 125)
        panel.pocket(79, 205, 91, 68, False)
        panel.tape([(-97, 187), (-97, 241)], 30, STITCH)
        panel.stud(-97, 246, 17)
    elif style == "guild":
        panel.lapels(212, 10)
        for side in (-1, 1):
            for y in np.linspace(201, 410, 6):
                panel.stud(side * (78 - 0.083 * y), y, 10, 13)
            panel.tape([(side * 92, 334), (side * 140, 320)], 15, BAND)
            panel.tape([(side * 110, 341), (side * 109, 416)], 5, STITCH)
