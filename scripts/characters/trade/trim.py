"""Low-profile hardware and original embroidery, measured in millimetres from the shoulder."""

import numpy as np

from coats.badges import Badge
from needlework import FACING, embroidery, piping
from underwear.panels import BAND, BUTTON, STITCH


def snap(panel, x, y, radius=6, lift=2, face=BUTTON, depth=2):
    """Press a rolled rim onto the local slope, with a shallow recessed centre."""
    shell, surface = panel.shell, panel.surface
    t = np.linspace(0, 2 * np.pi, 12, endpoint=False)
    arc = np.column_stack((-surface.outward * np.cos(t), np.sin(t)))
    rim = surface.pin(panel.xy([x, y] + radius * arc), 0.001 * lift)
    centre = rim.mean(axis=0, keepdims=True)
    crown = surface.raise_by(rim, 0.001 * depth)
    lip = shell.add(crown)
    base = shell.add(surface.raise_by(rim, -0.001))
    inset = shell.add(crown * 0.75 + centre * 0.25)
    shell.band(lip, base, FACING)
    shell.band(inset, lip, BAND)
    for edge, height, role in ((inset[::-1], 0.73 * depth, face), (base, -1, FACING)):
        hub = shell.add(surface.raise_by(centre, 0.001 * height))
        shell.panel(np.column_stack((edge, np.roll(edge, -1), np.full_like(edge, hub[0]))), role)


def gull(panel, x, y, scale):
    """Sew swept wings over two rising sparks, reducing the same pattern for a chest label."""
    badge = Badge(panel, x, y, scale)
    for side in (-1, 1):
        wing = [(-34, 86, 93), (-30, 55, 81), (-22, 32, 63), (-8, 10, 42), (10, 1, 18), (18, 1, 5)]
        embroidery(badge, [(h, a * side, b * side) for h, a, b in wing], BAND, 2.2)
        stroke = badge.place([(side * 51, 30), (side * 34, 45), (side * 21, 43)])
        piping(panel, stroke, scale * 8, BUTTON, 2.4)
    piping(panel, badge.place([(-5, 43), (3, 32), (1, 24)]), 7 * scale, BUTTON, 2.4)


def linen(panel, x, y):
    """Stack three folded towels with a visible return and a single border stitch."""
    for i, offset in enumerate((0, -4, 3)):
        at = np.array([x + offset, y + 9 * i])
        piping(panel, at + [(-17, 0), (12, 0), (16, 3), (12, 6), (-17, 6)], 2.8, BAND, 2.3)
    piping(panel, [(x - 10, y - 1), (x - 10, y + 25)], 2.8, STITCH, 3.6)
