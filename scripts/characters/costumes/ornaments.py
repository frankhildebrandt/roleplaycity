"""Small sewn motifs and raised plates. Dimensions are measured in bind-pose metres."""

import numpy as np

from dresses.bindings import shifted

from .fabric import ACCENT, PEARL


def rigid(model, bone, xyz):
    """Attach an accessory to just one joint, clear of the body's adjustable silhouette."""
    row = np.zeros((len(xyz), 15 + len(model.joints)))
    row[:, :3] = xyz
    row[:, 15 + list(model.joints).index(bone)] = 1
    return row


def plate(shell, rim, centre, material):
    """Wind a fan towards the viewer even if its outline was mirrored."""
    x, y = rim[:, :2].T
    if np.sum(x * np.roll(y, -1) - y * np.roll(x, -1)) > 0:
        rim = rim[::-1]
    ids = shell.add(rim)
    hub = shell.add(centre)
    shell.panel(np.column_stack((ids, np.roll(ids, -1), np.full_like(ids, hub[0]))), material)


def badge(front, xy, material=ACCENT, lift=0.009, peak=0.004):
    """Project both the rim and the peak onto the fitted cloth to keep larger motifs curved."""
    centre = front.pin([np.mean(xy, axis=0)], lift + peak)
    plate(front.shell, front.pin(xy, lift), centre, material)


def star(front, x, y, radius, count=8, material=ACCENT, lift=0.009, ratio=0.46):
    a = np.arange(2 * count) * np.pi / count
    r = np.where(np.arange(len(a)) % 2, ratio, 1) * radius
    badge(front, np.column_stack((x + r * np.sin(a), y + r * np.cos(a))), material, lift)


def buckle(front, x, y, width, height):
    """Leave the belt visible between the four edges of the clasp."""
    corners = np.array([[-1, -1], [1, -1], [1, 1], [-1, 1]]) * [width / 2, height / 2]
    outside = front.pin(corners + [x, y], 0.020)
    inside = front.pin(corners * [0.78, 0.65] + [x, y], 0.020)
    front.shell.facing([inside, outside], [PEARL], shifted((inside + outside) / 2, [0, 0, 0.013]))
    front.tape(np.linspace([x - width / 2, y], [x + width * 0.13, y], 4), 0.006, PEARL, 0.022)
