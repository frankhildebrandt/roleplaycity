"""Turn the open collar and project pockets and hardware onto the outermost fabric."""

import numpy as np

from coats.badges import Badge, MOTIFS
from coats.collars import neckline
from coats.notions import Panel
from coats.stage import star
from complexion import fade
from dresses.bindings import shifted
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def collar(shell, guide, cut):
    """Follow the neck around the back only, so no connecting strip can cross the opening."""
    edge, angle = neckline(guide, 64)
    edge, angle = edge[10:-9], angle[10:-9]
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    rear = fade(-0.45, 0.88, radial[:, 2])[:, None]
    if cut.collar in ("hood", "storm"):
        drop = 0.198 if cut.collar == "storm" else 0.139
        top = shifted(edge, 0.012 * radial + [0, 0.042, 0])
        outer = shifted(edge, 0.025 * radial + rear * [0, -drop, 0.086])
        fold = shifted(outer, 0.016 * radial + [0, 0.018, 0])
        shell.facing([top, fold, outer], [BAND, CLOTH], shifted(edge, [0, -0.024, 0]), closed=False)
        return
    height = {"rib": 0.021, "lapel": 0.022, "stand": 0.055, "shirt": 0.046, "shawl": 0.043}[cut.collar]
    top = shifted(edge, 0.007 * radial + (0.45 + 0.55 * rear) * [0, height, 0])
    fold = shifted(top, 0.008 * radial + [0, -0.004, 0])
    # Let the facing overlap the cut neckline through the shoulder roll of a walking pose.
    overlap = rear * [0, -0.010, 0] if cut.collar == "lapel" else 0
    base = shifted(edge, 0.023 * radial + [0, -0.008, 0] + overlap)
    inside = shifted(edge, -0.005 * radial + overlap)
    shell.facing([top, fold, base], [STITCH, CLOTH], inside, closed=False)


def lapel(panel, side, style):
    """Fold a distinct notch above the long tapered lapel."""
    y = np.array([3, 19, 37, 51, 61, 64, 81, 107, 134, 164, 196, 226, 255])
    outer = np.array([97, 112, 127, 132, 112, 145, 137, 125, 114, 100, 87, 75, 65])
    inner = np.interp(y, [3, 92, 240, 255], [72, 80, 60, 59])
    path = np.column_stack((side * outer, y))
    panel.patch(np.column_stack((side * inner, y)), path, STITCH if style == "moth" else CLOTH, 7, 5)
    panel.tape(path, 3.5, STITCH, 10)
    if side == 1:
        panel.stud(118, 79, 5, 12)


def decorate(shell, guide, shoulder, cut):
    """Use the uncut guide for projection only. Its centre and sleeves are never exported."""
    panel = Panel(guide, shoulder)
    panel.shell = panel.surface.shell = shell
    style = cut.style
    if style in ("bib", "overalls"):
        panel.pocket(0, 182, 152 if style == "bib" else 118, 124, style == "overalls")
        for side in (-1, 1):
            x = side * 79
            panel.tape([(x - 22, 100), (x + 22, 100)], 13, BUTTON, 11)
            panel.stud(x, 129, 8, 13)
        if style == "bib":
            for x in (-28, 28):
                panel.tape([(x, 182), (x, 306)], 6, STITCH, 18)
        return
    collar(shell, guide, cut)
    if style in MOTIFS:
        MOTIFS[style](Badge(panel, 113, 142, 0.22))
    if style == "nova":
        star(Panel(shell, shoulder, back=True), 0, 98, 76)
        star(panel, 114, 99, 45)
        return
    for side in (-1, 1):
        if cut.collar == "lapel":
            lapel(panel, side, style)
        if cut.collar == "shirt":
            panel.patch(np.linspace([side * 71, 2], [side * 107, 82], 6),
                        np.linspace([side * 94, -4], [side * 112, 80], 6), BAND, 8)
        if style in ("utility", "skate", "garage", "fishing"):
            panel.pocket(side * 113, 104, 60, 86)
        if style in ("utility", "signal", "garage", "rain", "fishing"):
            panel.pocket(side * 106, 291, 84, 105, style != "garage")
        else:
            a, b = (75, 134) if cut.collar == "lapel" else (87, 126)
            descent = 10 if cut.collar == "lapel" else 81
            panel.tape([(side * a, 323 + descent), (side * b, 323)], 17, STITCH, 8)
        if style in ("guild", "tails"):
            for y in range(221, 433, 39):
                panel.stud(side * 83, y, 7, 10)
        if style == "fox":
            panel.tape([(side * 94, 106), (side * 135, 57)], 14, BAND)
    if style == "blazer":
        panel.tape([(-148, 149), (-103, 158)], 12, STITCH)
        for y in (268, 353):
            panel.stud(74, y, 8, 10)
    elif style in ("baseball", "varsity", "skate", "utility", "rain"):
        for y in range(118, 435, 76):
            panel.stud(np.interp(y, [118, 305, 435], [93, 73, 82]), y, 6, 12)
