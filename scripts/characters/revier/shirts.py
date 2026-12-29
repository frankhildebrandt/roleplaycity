"""Three independent shoulder and waist patterns, measured in millimetres from the shoulder."""

import numpy as np

from coats.notions import Panel
from complexion import fade
from gltf import normals
from needlework import FACING, piping, pocket
from tops.collars import collar
from tops.cuts import Cut
from tops.sewing import garment, sew
from tops.tailor import draft
from trade.shirts import cuffs
from trade.trim import snap
from trade.uniforms import stand
from underwear.block import Block
from underwear.finish import back_ease, skin
from underwear.panels import BAND, CLOTH, STITCH


def fall(piece, cut, hip):
    """Release canvas into deep folds, gather the radio shirt and tension the surf knit."""
    v = piece.values
    x, down = v["x"], -v["y"]
    angle = np.arctan2(0.001 * x, -piece.points[:, 2] - 0.032)
    body = fade(212, 153, abs(x)) * fade(102, 269, down)
    side = fade(46, 126, abs(x))
    crease = np.cos(0.084 * down - 0.045 * abs(x) + np.sin(3 * angle))
    outer = v["outer"]
    if cut.style == "auction":
        radius = 19 + 5.2 * np.cos(10 * angle + 0.005 * down) + 3.2 * side * crease
        outer[:, 1] += body * (0.014 * side - 0.006 * v["back"] + 0.003 * np.sin(angle * 4))
        fold = np.exp(-((v["arm"] - 66) / 40)**2) * fade(200, 312, abs(x))
        outer += (0.009 * fold)[:, None] * v["clothNormal"]
    elif cut.style == "lapel":
        radius = (14 + 4 * np.cos(11 * angle) + 5 * side * crease) * fade(7, 86, v["hem"])
    else:
        radius = 1.7 * side * crease + 2.4 * np.cos(8 * angle) * fade(138, 12, v["hem"])
    outer[:, 0] += 0.001 * body * radius * np.sin(angle)
    outer[:, 2] -= 0.001 * body * radius * np.cos(angle)
    if cut.style != "auction":
        height = v["untucked"][:, 1] - hip
        waist = fade(0.137, 0.068, height) * fade(238, 190, abs(x))
        inside = v["untucked"].copy()
        inside[:, 2] += back_ease(inside[:, 1], inside[:, 2], hip)
        inside -= (inside + [0, 0, 0.026]) * [0.09, 0, 0.09]
        outer += waist[:, None] * (inside - outer)
    v["clothNormal"] = normals(outer, piece.faces)


def canvas(piece):
    """Cut the throat inset and a second seam along the rear shoulder yoke."""
    v = piece.values
    cuffs(piece, 31, 39, STITCH)
    inset = np.maximum(abs(v["x"]) - 38 - 0.17 * v["y"], -v["y"] - 123)
    piece.cut(np.maximum(inset, 120 * (v["back"] - 0.5)), FACING)
    piece.seam(np.maximum(-v["y"] - 81 + 0.13 * abs(v["x"]), 100 - 160 * v["back"]), 3)
    piece.seam(v["hem"] - 19, 2)


def auction(front, back):
    """Cross two tape ties through the eyelets and stitch a stub sleeve into the ticket pocket."""
    stand(front.shell, front.shoulder, False)
    for side in (-1, 1):
        for k in range(4):
            x, y = side * (28 - k * 5), 14 + k * 29
            snap(front, x, y, 4.8, 2, FACING)
            if k < 3:
                piping(front, [(x, y), (-x + side * 5, y + 29)], 4.6, STITCH, 5 + side * 0.8)
        piping(front, [(side * 28, 14), (side * 44, 37), (side * 38, 63 + 13 * side)], 4, STITCH, 5)
    pocket(front, -87, 136, 81, 96, 7)
    piping(front, [(-73, 138), (-70, 233)], 2.6, BAND, 4.1)
    for x in (-119, -55):
        snap(front, x, 146, 3.4, 4)
    piping(back, [(-11, 80), (-11, 106), (11, 106), (11, 80)], 7, BAND, 2.7)


def panels(piece):
    """Shape the two colour panels around an uninterrupted centre for the button fly."""
    v = piece.values
    cuffs(piece, 14, 22, STITCH)
    line = abs(v["x"]) - 84 + 23 * np.exp(-((v["y"] + 305) / 125)**2)
    v["stripe"] = np.maximum(abs(line) - 22, 140 * (v["back"] - 0.57))
    piece.cut(v["stripe"], BAND)
    piece.seam(v["stripe"] - 5, 2.8)
    piece.seam(v["hem"] - 11, 1.8)


def radio(front, back):
    """Fold a camp collar over five buttons and embroider a transmitting mast on the back."""
    collar(front.shell, front.shoulder, "lapel")
    piping(front, [(0, 98), (0, 413)], 17, CLOTH, 1.9)
    piping(front, [(-8, 98), (-8, 413)], 2, STITCH, 3.2)
    for y in range(117, 411, 69):
        snap(front, 0, y, 5.6, 3.2)
    for side in (-1, 1):
        piping(back, [(side * 42, 217), (0, 110)], 9, BAND, 2.3)
        angle = np.linspace(-0.88, 0.88, 12)
        for radius in (36, 59, 82):
            arc = np.column_stack((side * radius * np.cos(angle), 106 + radius * np.sin(angle)))
            piping(back, arc, 7.5, STITCH if radius == 59 else BAND, 2.2)
    piping(back, [(-24, 178), (22, 178), (-36, 209), (39, 209)], 5, BAND, 3.7)
    snap(back, 0, 106, 10, 4.5)


def raglan(piece):
    """Sweep both sleeves into contoured side panels, leaving the full centre print area."""
    v = piece.values
    cuffs(piece, 12, 21, BAND)
    side = np.interp(-v["y"], [-48, 113, 201, 309, 450], [72, 152, 141, 112, 145])
    v["raglan"] = side - abs(v["x"])
    piece.cut(v["raglan"], BAND)
    piece.seam(v["raglan"] - 7, 3)
    piece.cut(abs(v["arm"] - 58) - 4, STITCH, BAND)
    piece.seam(v["hem"] - 15, 2)


def surf(front, back):
    """Repeat the broken swell at the nape and just above the hem."""
    for panel, x, y, scale in ((front, 72, 329, 0.54), (back, 0, 84, 1)):
        for i in range(3):
            run = np.linspace(-51 + 14 * i, 51 - 6 * i, 13)
            line = np.column_stack((run, i * 14 + 7 * np.sin(0.066 * run)))
            piping(panel, line * scale + [x, y], 6 * scale, BAND, 1.8)


def bake(model):
    """Return each turned edge to its own skin seam, including both long sleeves."""
    block = Block(model)
    patterns = (
        (65, Cut("auction", 461, -5, -12, 78, 0, 1.77, 16, 8, 11), canvas, auction),
        (66, Cut("lapel", 428, 96, -8, 80, 0, 0.72, 11, 5, 6), panels, radio),
        (67, Cut("surf", 451, 9, -4, 74, 0, 1.87, 6, 13, 9), raglan, surf),
    )
    for index, cut, pattern, decorate in patterns:
        piece = draft(block, cut, free_hem=True)
        fall(piece, cut, block.hip)
        v = piece.values
        piece.binding(v["neck"], cut.binding, BAND)
        piece.binding(v["hem"], cut.hem, BAND)
        pattern(piece)
        shell = sew(piece, model, cut)
        decorate(Panel(shell, block.shoulder), Panel(shell, block.shoulder, back=True))
        garment(model, f"top{index}", shell, piece, flat_trim=True)
        skin(piece, model, f"topTrim{index}")
