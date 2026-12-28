"""Princess seams, gathers and lapels placed around the four lower necklines."""

import numpy as np

from layers_mesh import boundary

from .applique import Surface


def heart(front, shoulder, waist):
    """Run the two princess seams towards an inset waist and a low central clasp."""
    for sign in (-1, 1):
        t = np.linspace(0, 1, 26)
        x = sign * (0.080 + 0.011 * np.sin(2 * np.pi * t) - 0.029 * t)
        y = shoulder - 0.077 + t * (waist - shoulder + 0.051)
        front.tape(np.column_stack((x, y)), 0.005, 2)
        path = np.linspace([0.113 * sign, waist + 0.010], [0, waist - 0.056], 14)
        front.tape(path, 0.014, 1, 0.006)
    front.button(0, waist - 0.056, 0.011, 0.010)
    back = Surface(front.shell, back=True)
    for y in np.linspace(shoulder - 0.187, waist - 0.098, 11):
        back.button(0, y, 0.0045)


def cabana(front, waist):
    """Box the waist buckle and close each pocket with a short diagonal flap."""
    for s in (-1, 1):
        edge = np.linspace([s * 0.025, waist - 0.010], [s * 0.025, waist - 0.050], 3)
        front.tape(edge, 0.007, 4, 0.008)
        flap = np.linspace([s * 0.049, waist - 0.127], [s * 0.126, waist - 0.097], 9)
        front.tape(flap, 0.029, 1, 0.006)
        front.button(*flap[4], 0.006, 0.011)
    for y in (waist - 0.010, waist - 0.050):
        front.tape(np.linspace([-0.028, y], [0.028, y], 5), 0.006, 4, 0.008)


def ruche(front, shoulder):
    """Gather a softly curved yoke into a short, buttoned centre band."""
    for s in (-1, 1):
        for i in range(3):
            t = np.linspace(0, 1, 14)
            x = s * (0.005 + 0.114 * t)
            y = shoulder - 0.158 - i * 0.014 + t * (0.056 - i * 0.030) - 0.024 * np.sin(t * np.pi)
            rise = np.interp(t, [0, 0.20, 0.80, 1], [0.001, 0.004, 0.004, 0.001])
            front.tape(np.column_stack((x, y)), 0.009, 1 if i == 1 else 0, rise)
    front.tape(np.linspace([0, shoulder - 0.145], [0, shoulder - 0.202], 6), 0.019, 1, 0.008)
    for y in np.linspace(shoulder - 0.154, shoulder - 0.193, 3):
        front.button(0, y, 0.005, 0.012)


def revers(front, shoulder, waist):
    """Form two distinct notched lapels above the double-breasted button stand."""
    edge = front.values[boundary(front.shell.faces[0])[:, 0], :3]
    x, y, z = edge.T
    front_edge = edge[(x >= -0.001) & (x < 0.108) & (z < -0.075) & (y > shoulder - 0.145)]
    front_edge = front_edge[front_edge[:, 1].argsort()]
    heights = np.linspace(shoulder + 0.012, shoulder - 0.160, 19)
    span = 0.004 + np.interp(heights, front_edge[:, 1], front_edge[:, 0])
    for s in (-1, 1):
        lapel = np.column_stack((s * span, heights))
        neck = lapel[:8]
        fold = np.linspace([s * 0.113, shoulder - 0.002], [s * 0.095, shoulder - 0.064], len(neck))
        front.patch(neck, fold, 1, 0.008, 4)
        inner = lapel[7:]
        edge = np.linspace([s * 0.119, shoulder - 0.084], [s * 0.014, shoulder - 0.168], len(inner))
        front.patch(inner, edge, 1, 0.008, 6)
        front.tape(edge, 0.004, 2, 0.010)
        for y in np.linspace(shoulder - 0.188, waist + 0.016, 3):
            front.button(s * 0.036, y, 0.008)
        for y in np.linspace(waist - 0.092, waist - 0.372, 5):
            front.button(s * 0.036, y, 0.008)
