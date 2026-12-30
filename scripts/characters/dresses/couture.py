"""Corsetry, hardware and sculptural pleating for the four statement pieces."""

import numpy as np

from .bindings import shifted


def eyelet(front, x, y, radius=0.0065):
    """Press a rounded closed metal ring onto the stay. Every point follows the slope of the cloth."""
    angle = np.linspace(0, 2 * np.pi, 10, endpoint=False)
    circle = np.column_stack((np.cos(angle), np.sin(angle))) * [-front.outward, 1]
    profile = ((1, 0.0015), (0.74, 0.0034), (0.42, 0.0015))
    rows = [front.shell.add(front.pin([x, y] + radius * size * circle, lift)) for size, lift in profile]
    for outer, inner in zip(rows, rows[1:] + rows[:1]):
        front.shell.band(inner, outer, 4)


def lacing(front, top, end, width, count):
    """Alternate the depth at each crossover and set the eyelets on two shaped stays."""
    def stay(sign, points):
        heights = np.linspace(top, end, points)
        span = width * (1 - 0.30 * np.sin(np.linspace(0, 0.8 * np.pi, points)))
        return np.column_stack((sign * span, heights))

    for sign in (-1, 1):
        front.tape(stay(sign, 3 * count - 2), 0.016, 1, 0.002)
        holes = stay(sign, count)
        for x, y in holes:
            eyelet(front, x, y)
        for i, (start, stop) in enumerate(zip(holes, holes[1:])):
            path = np.linspace(start, stop * [-1, 1], 6)
            front.tape(path, 0.005, 1, 0.0036 + sign * (-1)**i * 0.0008)


def gothic(front, shoulder, waist):
    """Extend the pointed waist panels into a pair of tall, arched princess seams."""
    lacing(front, waist + 0.156, waist - 0.038, 0.046, 6)
    for sign in (-1, 1):
        start = [sign * 0.105, shoulder + 0.013]
        waistline = [sign * 0.061, waist - 0.006]
        path = np.linspace(start, waistline, 20)
        path[:, 0] += sign * 0.014 * np.sin(np.linspace(0, np.pi, len(path)))
        front.tape(path, 0.006)
        front.tape(np.linspace(waistline, [0, waist - 0.079], 7), 0.009, 1)
        arc = np.linspace([sign * 0.048, shoulder + 0.009], [sign * 0.002, shoulder - 0.057], 7)
        front.tape(arc, 0.008, 1, 0.006)
    front.button(0, shoulder - 0.055, 0.012, 0.010)


def punk(front, shoulder, waist):
    """Cross an off-centre zip with a studded belt and a draped hip chain."""
    zipline = np.linspace([0.095, shoulder + 0.010], [-0.074, waist - 0.029], 24)
    front.tape(zipline, 0.030, 1)
    front.tape(zipline, 0.009, 2, 0.007)
    front.button(*zipline[4], 0.011, 0.011)
    for x in np.linspace(-0.109, 0.109, 9):
        front.button(x, waist - 0.039, 0.008)
    t = np.linspace(0, 1, 17)
    for length in (0.088, 0.120):
        path = np.column_stack((0.002 + 0.123 * t, waist - 0.042 - 4 * length * t * (1 - t)))
        front.tape(path, 0.0045, 4, 0.006)
    front.button(0.125, waist - 0.042, 0.010)
    for x in np.linspace(-0.132, -0.084, 4):
        front.button(x, shoulder - 0.039, 0.006)


def dirndl(front, shoulder, waist):
    """Frame the pleated bib with the outer edges of a lace-up bodice."""
    x = np.linspace(-0.104, 0.104, 17)
    top = shoulder - 0.049 + 0.049 * (x / 0.104)**4
    y = shoulder - 0.121 + 0.064 * (x / 0.104)**2
    top -= 0.004 * np.cos(x * 120)
    front.patch(np.column_stack((x, top)), np.column_stack((x, y)), 1, 0.006, 5)
    front.tape(np.column_stack((x, y)), 0.011, 2, 0.010)
    for sign in (-1, 1):
        seam = np.linspace([sign * 0.105, shoulder + 0.026], [sign * 0.068, waist - 0.012], 18)
        front.tape(seam, 0.011, 2, 0.007)
    lacing(front, shoulder - 0.137, waist + 0.009, 0.042, 4)


def fan(front, shoulder, waist):
    """Carry the rays down to the opposite hip and return the rigid shoulder fan with its brooch."""
    point = [0.106, shoulder - 0.033]
    for i, x in enumerate(np.linspace(-0.108, 0.091, 4)):
        front.tape(np.linspace(point, [x, waist - 0.062 + i * 0.026], 24), 0.012 - 0.002 * i, 1)
    angles = np.linspace(0.015, 1.53, 17)
    fold = np.arange(len(angles)) % 2
    arm = 0.141 + 0.074 * np.sin(angles * 1.6) - 0.023 * fold
    delta = np.column_stack((arm * np.cos(angles), arm * np.sin(angles), 0.014 + 0.046 * fold))
    pivot = np.repeat(front.pin([point], 0.018), len(angles), axis=0)
    rows = [shifted(pivot, delta * t) for t in (0.055, 0.80, 0.86, 1)]
    inner = shifted(pivot, delta * 0.6 + [0, 0, 0.012])
    start = len(front.shell.faces)
    front.shell.facing(rows, [0, 1, 0], inner, closed=False)
    front.button(*point, 0.021, 0.020)
    return front.shell.detach(start)
