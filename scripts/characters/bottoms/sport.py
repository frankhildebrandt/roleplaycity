"""Sport bindings, cord ends, snap closures and zipped running pockets."""

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH

from .applique import panel


def cord(front, hip, length):
    """Thread the two drawcords through separate eyelets with unequal crimped ends."""
    for side in (-1, 1):
        t = np.linspace(0, 1, 12)
        x = side * (0.014 + 0.027 * t + 0.007 * np.sin(2 * np.pi * t))
        y = hip - (length + side * 0.013) * t
        path = np.column_stack((x, y))
        front.button(*path[0], 0.007, 0.007)
        front.tape(path, 0.006, BAND, 0.011)
        tip = path[-2:] + 0.19 * (path[-1] - path[-2])
        front.tape(tip, 0.008, BUTTON, 0.013)


def openings(front, hip, trim, width=0.011):
    """Curve the two hand openings from the top of the fly out to the hip."""
    for sign in (-1, 1):
        t = np.linspace(0, 1, 10)
        x = sign * (0.085 + 0.061 * t)
        y = hip - 0.013 - 0.082 * (t + 0.5 * t * (1 - t))
        front.tape(np.column_stack((x, y)), width, trim, 0.005)


def decorate(shell, pattern, cut):
    style, hip = cut.style, pattern.hip
    with panel(shell, pattern) as front:
        if style in ("trail", "double", "court", "sweat", "chute"):
            cord(front, hip, 0.130 if style in ("sweat", "chute") else 0.088)
        if style in ("trail", "sweat", "track", "snap", "chute"):
            openings(front, hip, STITCH if style in ("sweat", "snap") else BAND)
    if style == "trail":
        with panel(shell, pattern, 58) as view:
            at = view.leg(1, 203)
            view.pad(at, 0.107, 0.091, 0.009)
            view.tape(np.linspace(at + [-0.049, 0.022], at + [0.049, 0.040], 12), 0.008, BAND, 0.013)
            view.button(*(at + [0.045, 0.039]), 0.006, 0.016)
    if style == "snap":
        for side in (-1, 1):
            with panel(shell, pattern, 90 * side) as view:
                for d in range(172, 854, 75):
                    view.button(*view.leg(side, d), 0.009, 0.006)
    if style in ("runner", "cycle", "capri"):
        with panel(shell, pattern, 180) as back:
            for side in (-1, 1):
                path = np.linspace([side * 0.071, hip - 0.111], [side * 0.144, hip - 0.039], 9)
                path[:, 1] += 0.023 * np.sin(np.linspace(0, np.pi, len(path)))
                back.tape(path, 0.006, BAND if style == "runner" else STITCH)
