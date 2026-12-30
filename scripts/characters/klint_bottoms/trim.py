"""Fit closures and pockets to the actual draped surface of each new block."""

import numpy as np

from bottoms import fasteners, night_evening, night_shorts, tools
from bottoms.hardware import Mount
from bottoms.night_trim import chain
from dresses.couture import lacing
from sielkante.trim import panel
from underwear.panels import BAND, CLOTH, STITCH


# Side, depth, width and height of each bellows pocket. Dimensions in millimetres.
POCKETS = {
    111: ((1, 295, 144, 158), (-1, 565, 113, 118)),
    113: ((-1, 133, 95, 98),), 116: ((1, 183, 120, 171),),
    117: ((-1, 252, 114, 132),), 118: ((1, 236, 136, 155), (-1, 285, 116, 117)),
    119: ((1, 237, 114, 151), (-1, 218, 112, 138)),
    131: ((-1, 229, 106, 123),), 134: ((1, 187, 98, 102),),
    142: ((-1, 191, 95, 151),), 143: ((1, 212, 125, 139),),
    145: ((-1, 184, 114, 106),), 146: ((1, 255, 116, 135),),
    147: ((1, 147, 103, 113),), 148: ((-1, 238, 127, 163),),
    149: ((1, 187, 97, 134),), 161: ((-1, 177, 108, 108), (1, 211, 96, 95)),
    166: ((-1, 372, 136, 155),), 170: ((1, 350, 118, 137),),
}

CINCHES = {
    97: (-42,), 101: (-31,), 119: (355, 555), 122: (731,), 134: (-42,),
    143: (753,), 148: (542,), 151: (518,), 167: (188,), 171: (113, 203, 298, 586),
}


def wrap(front, height, layers, span):
    """Draw overlapping waist bands into flat slides near the centre, where a loose shirt still clears them."""
    for i in range(layers):
        side = (-1)**i
        start = [-side * span, height - 0.051]
        end = [side * span, height - 0.017]
        path = np.linspace(start, end, 23)
        path[:, 1] -= 0.016 * np.sin(np.linspace(0, np.pi, len(path)))
        front.tape(path, 0.029, CLOTH, 0.004 + 0.003 * i, 4)
        front.tape(path - [0, 0.011], 0.003, STITCH, 0.006 + 0.003 * i)
        Mount(front, path[-9], 0.002 + 0.002 * i).buckle(13, 15)


def fasten(front, cut, index):
    hip = front.pattern.hip
    top = hip + (cut.rise - 9) * front.pattern.scale
    if index in (99, 105, 108, 165, 168):
        wrap(front, top, 2, 0.137 if index in (99, 165) else 0.104)
    elif index in (98, 103, 106, 150, 160, 172):
        wrap(front, top, 1, 0.125)
    elif index in (110, 114):
        lacing(front, top - 0.019, hip - 0.097, 0.038, 5)
    elif index in (127, 157, 162):
        fasteners.bow(front, top - 0.041)
        front.button(0, top - 0.041, 0.008, 0.042)
    elif index in (136, 153, 159):
        fasteners.bib(front, hip + 0.026)
    elif index in (111, 113, 118, 121, 123, 126, 130, 132, 134, 137, 139, 144, 164, 166):
        front.lace(top - hip - 0.022, 0.087 + cut.band * 0.001)
    elif index in (133, 135, 140):
        for side in (-1, 1):
            path = np.linspace([side * 0.134, top - 0.049], [0, hip - 0.014], 13)
            front.tape(path, 0.009, BAND)
        front.button(0, hip - 0.014, 0.005, 0.004)
    else:
        front.fly()
    if index in (97, 100, 101, 102, 107, 125, 129, 138, 151, 154, 163):
        front.slants(curved=index in (101, 125, 138, 154, 163))
    if index in (102, 107, 116, 120, 124, 128, 141, 142, 145, 149, 154, 155, 167, 170):
        front.loops(top - hip - 0.005, 0.050, 0.015, (-0.077, 0.077))
    if index in (104, 109, 141, 155):
        for side in (-1, 1):
            path = front.line(side, (3, 29), (127, -26), 12)
            front.zipper(path)
    if index in (107, 150):
        for x in (-0.11, -0.084, 0.084, 0.11):
            front.button(x, top - 0.023, 0.006)
    if index in (115, 121, 171):
        side = -1 if index == 121 else 1
        chain(front, [side * 0.024, hip], [side * 0.144, hip - 0.022])


def flank(view, side, index, cut):
    for hand, depth, width, height in POCKETS.get(index, ()):
        if side == hand:
            view.pocket(view.leg(side, depth), width / 1000, height / 1000, 0.016)
    if index == 112:
        fasteners.lace(view, side)
    elif index == 141 and side == 1:
        tools.rule(view, side)
    elif index == 146 and side == -1:
        tools.brush(view, side)
    elif index in CINCHES:
        for depth in CINCHES[index]:
            view.cinch(side, depth, 39, 6, 0.018)
    elif index in (113, 117, 118, 131, 135, 137, 138, 147, 149, 161, 166, 168):
        tip = cut.length - (95 if cut.cropped else 67)
        view.zipper(view.line(side, (tip - 102, -15), (tip, 13), 12))
    elif index in (104, 110, 114, 123, 126, 139, 152, 159, 172):
        for depth in (26, 64, 102):
            view.button(*view.leg(side, depth), 0.006)


def finish(shell, pattern, index, cut):
    """Use the uncluttered pattern for every projection, including the rear welts."""
    if index == 158:
        return night_shorts.frayed(shell, pattern, cut)
    if index == 169:
        return night_evening.flounces(shell, pattern, cut)
    with panel(shell, pattern) as front:
        fasten(front, cut, index)
    for side in (-1, 1):
        with panel(shell, pattern, side * 68) as view:
            flank(view, side, index, cut)
    with panel(shell, pattern, 180) as back:
        if index in (115, 116, 117, 120, 122, 124, 128, 141, 146, 154, 155, 156, 163, 167, 170):
            for side in (-1, 1):
                back.seat(side, 0.091, 0.108, 0.112, 0.009 + cut.hem / 3000)
        elif index in (101, 119, 126, 133, 134, 135, 137, 140, 147, 161, 166):
            back.zipper(np.linspace([-0.071, pattern.hip - 0.018], [0.071, pattern.hip - 0.018], 15))
        elif index in (97, 98, 99, 100, 102, 103, 104, 105, 107, 109, 125, 129, 130, 150, 157, 162, 164):
            for side in (-1, 1):
                back.welt(side, 72, slope=cut.hem / 4, stud=index in (97, 99, 102, 125, 150))
