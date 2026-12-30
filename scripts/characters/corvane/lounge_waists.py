"""Drawstrings, flies, pockets and flounces of the pyjama bottoms. Lengths on the panel are in metres."""

import numpy as np

from bottoms.night_evening import ring, tier
from complexion import fade
from sielkante.trim import panel
from underwear.panels import BAND, STITCH


def level(pattern, cut, down):
    """Height of a line below the upper edge of the waistband."""
    return pattern.hip + (cut.rise - 7) * pattern.scale - 0.001 * down


def tie(front, pattern, cut, length=0.105):
    """Tie the drawstring into a flat bow and knot both ends."""
    y = level(pattern, cut, cut.band / 2 + 4)
    t = np.linspace(0, 1, 12)
    for side in (-1, 1):
        front.button(side * 0.021, y, 0.005, 0.002)
        x = side * (0.004 + 0.021 * np.sin(np.pi * t) + 0.006 * t)
        front.tape(np.column_stack((x, y - (length + side * 0.012) * t)), 0.006, STITCH, 0.005)
        end = np.array([side * 0.010, y - length - side * 0.012])
        front.tape(np.linspace(end + [0, 0.004], end - [0, 0.012], 3), 0.009, BAND, 0.006)
        turn = np.linspace(0, np.pi, 11)
        loop = np.column_stack((side * 0.031 * np.sin(turn), y - 0.004 + 0.010 * np.cos(turn) - 0.010 * np.sin(turn)))
        front.tape(loop, 0.005, STITCH, 0.007)
    front.tape(np.array([[-0.005, y - 0.004], [0, y - 0.004], [0.005, y - 0.004]]), 0.012, STITCH, 0.009)


def buttons(front, pattern, cut, count, *, start=8, gap=30, bib=0.026):
    """Set a buttoned fly on a contrast strip below the waistband."""
    top, end = level(pattern, cut, start), level(pattern, cut, start + gap * count)
    front.tape(np.linspace([0, top], [0, end], 14), bib, BAND, 0.0025, 3)
    for y in np.linspace(top - 0.012, end + 0.012, count):
        front.button(0, y, 0.0055, 0.0045)


def fly(front, pattern, cut):
    top = level(pattern, cut, cut.band + 4)
    t = np.linspace(0, 1, 14)
    front.tape(np.column_stack((0.024 * (1 - t**4), top - 0.112 * t)), 0.003, STITCH)
    front.tape(np.column_stack((np.zeros_like(t), top - 0.112 * t)), 0.004, STITCH)


def bow(view, at, size, tails=2.4):
    """Tie a small ribbon bow on any side of the leg."""
    x, y = at
    t = np.linspace(0.02, 1, 8)
    for side in (-1, 1):
        centre = np.column_stack((x + side * size * t, y + 0.25 * size * t))
        half = np.column_stack((np.zeros_like(t), size * (0.10 + 0.28 * np.sin(2.3 * t))))
        view.patch(centre - half, centre + half, BAND, 0.006)
        end = np.column_stack((x + side * size * (0.05 + 0.45 * t), y - size * (tails + 0.3 * side) * t))
        view.tape(end, 0.24 * size, BAND, 0.0035)
    view.tape(np.linspace([x, y - 0.2 * size], [x, y + 0.2 * size], 3), 0.26 * size, BAND, 0.009)


def piped(shell, pattern, cut):
    with panel(shell, pattern) as front:
        tie(front, pattern, cut)
        fly(front, pattern, cut)
        front.slants()
    with panel(shell, pattern, 180) as back:
        back.welt(-1, 70, stud=True)


def sleeper(shell, pattern, cut):
    with panel(shell, pattern) as front:
        buttons(front, pattern, cut, 4, start=6, gap=34)
    with panel(shell, pattern, 180) as back:
        back.seat(1, 0.086, 0.104, 0.112, 0.002)


def johns(shell, pattern, cut):
    with panel(shell, pattern) as front:
        buttons(front, pattern, cut, 3, start=44, gap=27, bib=0.032)


def cord(shell, pattern, cut):
    with panel(shell, pattern) as front:
        tie(front, pattern, cut, 0.130)


def lumber(shell, pattern, cut):
    with panel(shell, pattern) as front:
        buttons(front, pattern, cut, 2, start=6, gap=22, bib=0.022)
        fly(front, pattern, cut)
        front.slants(curved=True)
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            back.seat(side, 0.092, 0.106, 0.110, 0.022)


def tassels(shell, pattern, cut):
    """Hang two tassels from the cord of the wide trousers."""
    with panel(shell, pattern) as front:
        y = level(pattern, cut, 22)
        for side in (-1, 1):
            t = np.linspace(0, 1, 14)
            x = side * (0.005 + 0.024 * t + 0.010 * np.sin(np.pi * t))
            down = 0.176 + 0.020 * side
            front.tape(np.column_stack((x, y - down * t)), 0.006, STITCH, 0.005)
            for spread in (-0.006, 0, 0.006):
                end = np.array([x[-1], y - down])
                front.tape(np.linspace(end, end + [spread, -0.036], 4), 0.006, BAND, 0.006)
        front.button(0, y, 0.010, 0.008)


def wrapped(shell, pattern, cut):
    with panel(shell, pattern) as front:
        y = level(pattern, cut, cut.band / 2)
        front.tape(np.linspace([-0.135, y], [0.132, y - 0.004], 23), 0.034, BAND, 0.003, 3)
    with panel(shell, pattern, -48) as view:
        bow(view, (view.leg(-1, 0)[0], level(pattern, cut, cut.band / 2)), 0.040, 3.2)


def petals(shell, pattern, cut):
    with panel(shell, pattern) as front:
        bow(front, (0, level(pattern, cut, 15)), 0.021, 1.9)
    for side in (-1, 1):
        with panel(shell, pattern, side * 82) as view:
            bow(view, view.leg(side, 150), 0.018, 1.8)


def contour(shell, pattern, cut):
    with panel(shell, pattern) as front:
        y = level(pattern, cut, cut.band + 2)
        t = np.linspace(-1, 1, 23)
        front.tape(np.column_stack((0.126 * t, y - 0.034 * (1 - abs(t)))), 0.006, STITCH)
    with panel(shell, pattern, 180) as back:
        y = level(pattern, cut, cut.band + 2)
        t = np.linspace(-1, 1, 23)
        back.tape(np.column_stack((0.120 * t, y - 0.046 * (1 - abs(t)))), 0.006, STITCH)


def patched(shell, pattern, cut):
    """Slope two hip pockets into the wide jogging trousers and stitch one flat on the back."""
    with panel(shell, pattern) as front:
        tie(front, pattern, cut, 0.140)
        front.slants(curved=True)
    with panel(shell, pattern, 180) as back:
        back.seat(-1, 0.090, 0.104, 0.110, 0.012)


def dropped(shell, pattern, cut):
    """Twist the soft yoke of the sarouel trousers into a knot at the centre."""
    with panel(shell, pattern) as front:
        y = level(pattern, cut, cut.band + 2)
        t = np.linspace(0, 1, 14)
        for side in (-1, 1):
            for lift in (-0.012, 0.012):
                x = side * (0.004 + 0.112 * t)
                front.tape(np.column_stack((x, y + lift * np.sin(np.pi * t) + 0.012 * t)), 0.014, BAND, 0.004)
        front.tape(np.linspace([0, y - 0.013], [0, y + 0.013], 4), 0.022, BAND, 0.009)


def boxer(shell, pattern, cut):
    with panel(shell, pattern) as front:
        fly(front, pattern, cut)
        y = level(pattern, cut, cut.band + 34)
        front.button(0.004, y, 0.006, 0.003)
        front.button(0.004, y - 0.040, 0.006, 0.003)


def tiered(shell, pattern, cut):
    """Gather three overlapping flounces from the thigh to the calf."""
    angles = np.linspace(-np.pi, np.pi, 56, endpoint=False)
    radial = np.column_stack((np.sin(angles), -np.cos(angles)))
    for side in (-1, 1):
        spread = radial.copy()
        spread[:, 0] *= 0.20 + 0.80 * fade(-0.80, 0.15, side * radial[:, 0])
        for i, (start, end) in enumerate(((286, 402), (384, 498), (478, 596))):
            rows = []
            for t in (0, 0.20, 0.46, 0.73, 0.91, 0.96, 1):
                row = ring(shell, pattern, side, min(start + t * (end - start), cut.length - 6), angles)
                row[:, 1] = pattern.hip - pattern.scale * (start + t * (end - start))
                wave = np.cos(12 * angles + 1.4 * i)
                lift = 0.004 + fade(0.10, 1, t) * (0.012 + 0.006 * wave)
                row[:, [0, 2]] += lift[:, None] * spread
                rows.append(row)
            tier(shell, rows, radial)
    with panel(shell, pattern) as front:
        bow(front, (0, level(pattern, cut, 18)), 0.022, 2.6)


def bloomers(shell, pattern, cut):
    with panel(shell, pattern) as front:
        bow(front, (0, level(pattern, cut, 17)), 0.020, 2.2)
    for side in (-1, 1):
        with panel(shell, pattern, side * 80) as view:
            bow(view, view.leg(side, cut.length - 48), 0.020, 1.5)


def breton(shell, pattern, cut):
    """Button the slim capri trousers on the hip and lace up both calves."""
    with panel(shell, pattern) as front:
        for side in (-1, 1):
            for down in (24, 48, 72):
                front.button(side * 0.074, level(pattern, cut, down + 6), 0.007, 0.003)
    for side in (-1, 1):
        with panel(shell, pattern, side * 78) as view:
            for d in (526, 548):
                view.tape(view.line(side, (d, -17), (d + 14, 17), 6), 0.004, STITCH, 0.003)
                view.tape(view.line(side, (d + 14, -17), (d, 17), 6), 0.004, STITCH, 0.004)
            bow(view, view.leg(side, 520), 0.016, 2.0)


def folded(shell, pattern, cut):
    """Edge the turned-down waistband with a contrast line all round."""
    for angle, span in ((0, 0.137), (180, 0.132)):
        with panel(shell, pattern, angle) as view:
            t = np.linspace(-1, 1, 25)
            dip = 0.034 if angle == 0 else 0.012
            y = level(pattern, cut, 66) - dip * (1 - t**2)
            view.tape(np.column_stack((span * t, y)), 0.012, BAND, 0.003)


def meshed(shell, pattern, cut):
    with panel(shell, pattern) as front:
        y = level(pattern, cut, cut.band)
        t = np.linspace(-1, 1, 23)
        front.tape(np.column_stack((0.128 * t, y - 0.028 * (1 - t**2))), 0.007, BAND)


def bermuda(shell, pattern, cut):
    with panel(shell, pattern) as front:
        buttons(front, pattern, cut, 1, start=8, gap=26, bib=0.020)
        fly(front, pattern, cut)
        front.slants()
    with panel(shell, pattern, 180) as back:
        for side in (-1, 1):
            back.welt(side, 74, stud=True)


def kaftan(shell, pattern, cut):
    """Slit the narrow ankles and close each slit with three buttons."""
    with panel(shell, pattern) as front:
        tie(front, pattern, cut, 0.090)
    for side in (-1, 1):
        with panel(shell, pattern, side * 74) as view:
            view.tape(view.line(side, (cut.length - 118, 0), (cut.length - 14, 0), 10), 0.010, BAND, 0.003)
            for d in (102, 74, 46):
                view.button(*view.leg(side, cut.length - d), 0.006, 0.004)
