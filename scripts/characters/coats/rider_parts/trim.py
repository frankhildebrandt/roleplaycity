"""Raised hardware follows the finished jacket, including its body targets."""

from itertools import pairwise

import numpy as np

from underwear.panels import BAND, BUTTON, STITCH


def ring(panel, x, y, radius, width=6, lift=15):
    """Turn a metal rim around an open centre, with a bevel on both edges."""
    angle = panel.surface.outward * np.linspace(0, 2 * np.pi, 16, endpoint=False)
    radial = np.column_stack((np.cos(angle), np.sin(angle)))

    def rim(r, h):
        return panel.surface.pin(panel.xy([x, y] + r * radial), h * 0.001)

    panel.shell.facing([rim(radius - width / 2, lift), rim(radius, lift + 3),
                        rim(radius + width / 2, lift)], [BUTTON, BUTTON], rim(radius, lift - 5))


def zip_track(panel, path):
    """Space teeth along the open edge of the welt and hang a ring pull off the slider."""
    panel.tape(path, 17, STITCH, 8)
    panel.tape(path, 4, BUTTON, 11)
    for start, end in pairwise(path):
        delta = np.subtract(end, start)
        length = np.linalg.norm(delta)
        across = np.sign(start[0]) * np.array([-delta[1], delta[0]]) / length
        count = max(1, round(length / 9))
        for t in (np.arange(count) + 0.5) / count:
            centre = start + t * delta
            panel.tape([centre - 3 * across, centre + 7 * across], 4, BUTTON, 13)
    x, y = path[0]
    panel.tape([(x, y - 4), (x, y + 15)], 12, BAND, 16)
    ring(panel, x, y + 21, 10, 5, 19)
