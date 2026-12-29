"""Low-profile metalwork, folded collars and the two offset Dockfalte chevrons."""

import numpy as np

from coats.collars import neckline
from costumes.fabric import ACCENT, BAND, PEARL, PRINT, STITCH
from dresses.bindings import shifted


def stripe(view, a, b, width, role, lift=0.0025):
    """Pin both edges at roughly centimetre intervals through the changing chest curvature."""
    count = 2 + int(np.linalg.norm(np.subtract(a, b)) / 0.012)
    view.tape(np.linspace(a, b, count), width, role, lift, max(2, 1 + round(width / 0.013)))


def stamp(view, centre, span, role=ACCENT, lift=0.0025):
    """Two offset mitres form an open D when the coat is seen from a distance."""
    for x, y in ((-0.18, 0.10), (0.18, -0.10)):
        tip = np.add(centre, [span * (x + 0.32), span * y])
        for sign in (-1, 1):
            start = tip + [-span * 0.52, span * 0.33 * sign]
            stripe(view, start, tip, span * 0.115, role, lift)


def stand(shell, shoulder, height, role=PRINT, split=0.0):
    """Roll the top lip over the outer stand and leave a notch above the placket."""
    edge, angle = neckline(shell, 36)
    if split:
        keep = (angle >= split) & (angle <= 2 * np.pi - split)
        edge, angle = edge[keep], angle[keep]
    radial = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    top = shifted(edge, 0.004 * radial)
    top[:, 1] = shoulder + height - 0.022 * np.maximum(np.cos(angle), 0)**2
    lip = shifted(top, 0.004 * radial + [0, -0.003, 0])
    base = shifted(edge, 0.012 * radial + [0, -0.010, 0])
    inside = shifted(0.5 * (top + edge), -0.003 * radial)
    shell.facing([top, lip, base], [STITCH, role], inside, closed=not split)


def welt(view, at, slope, width=0.086):
    """Sink a short diagonal slot behind a raised lower lip."""
    ends = np.array(at) + np.array([[-0.5, 0.5], [0.5, -0.5]]) * [width, slope]
    stripe(view, *ends, 0.016, BAND)
    stripe(view, *(ends + [0, -0.005]), 0.007, STITCH, 0.004)


def buckle(view, x, y, width, height, lift=0.006):
    """Form a flat slider around the strap with a single dividing pin."""
    for side in (-1, 1):
        a, b = x + side * width / 2, y + side * height / 2
        stripe(view, (a, y - height / 2), (a, y + height / 2), 0.005, PEARL, lift)
        stripe(view, (x - width / 2, b), (x + width / 2, b), 0.005, PEARL, lift)
    stripe(view, (x - width / 2, y), (x + width / 2, y), 0.004, PEARL, lift + 0.001)
