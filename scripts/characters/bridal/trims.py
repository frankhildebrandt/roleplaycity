"""Folded silk, gathered sleeves and flower knots that follow their anchor on the garment."""

import numpy as np

from dresses.bindings import shifted
from dresses.shell import unit


def stiffen(surface, x, y, first):
    """Let every vertex added since the first one follow the cloth under its pin as one piece."""
    shell = surface.shell
    cloth = np.unique(shell.faces[0])
    gap = np.linalg.norm(shell.rows[0][cloth, :3] - surface.pin([[x, y]], 0)[:, :3], axis=1)
    shell.bindings.append((np.full(shell.count - first, cloth[gap.argmin()]), np.arange(first, shell.count)))


def flower(surface, x, y, radius):
    """Cup five rippled petals around a domed centre."""
    first = surface.shell.count
    a = np.linspace(0, -surface.outward * 2 * np.pi, 25, endpoint=False)
    pin = np.repeat(surface.pin([[x, y]], 0.007), len(a), axis=0)

    def petals(size, lift, angle):
        r = size * (0.85 + 0.15 * np.cos(5 * a + angle))
        depth = surface.outward * (lift + 0.09 * np.sin(5 * a + angle))
        return shifted(pin, radius * np.column_stack((r * np.cos(a), r * np.sin(a), depth)))

    rows = [petals(0.18, 0.25, 2), petals(0.55, 0.52, 2), petals(0.66, 0.25, 0), petals(1, 0.47, 0)]
    surface.shell.facing(rows, [0, 1, 0], petals(0.50, -0.29, 0))
    surface.button(x, y, radius * 0.246, 0.009 + radius * 0.49)
    stiffen(surface, x, y, first)


def bow(surface, x, y, span, tail):
    """Roll two loops out of the knot and let the loose ribbons follow the body."""
    for side in (-1, 1):
        reach = np.linspace(0.07, 1, 8)
        pin = np.repeat(surface.pin([[x, y]], 0.012), len(reach), axis=0)
        ripple = np.sin(reach * np.pi)
        width = 0.12 + 0.32 * reach
        rows = []
        for t in (-1, -0.55, 0, 0.55, 1):
            depth = 0.18 + 0.23 * ripple + 0.067 * np.cos(6 * t) * (1 - 0.65 * reach)
            direction = (side * reach * (1 - 0.074 * t**2), 0.24 * reach + width * t,
                         surface.outward * depth)
            rows.append(shifted(pin, span * np.column_stack(direction)))
        if side != surface.outward:
            rows.reverse()
        inner = shifted(pin, span * np.column_stack((side * reach, reach * 0.24, -0.052 * reach)))
        surface.shell.facing(rows, [2, 0, 0, 2], inner, closed=False)
        t = np.linspace(0, 1, 14)
        path = np.column_stack((x + side * span * (0.55 * t + 0.14 * np.sin(5 * t)), y - tail * t))
        surface.tape(path, min(0.035, 0.31 * span), 1, 0.009)
    surface.button(x, y, span * 0.16, 0.013 + span * 0.29)


def puffs(model, shell, edges, grand):
    """Gather a fluted oversleeve into the upper-arm seam on either side of the fitted sleeve."""
    shoulder = model.joints["upperarm_r"]
    axis = unit(model.joints["lowerarm_r"] - shoulder)
    crest = unit(np.cross([0, 0, 1], axis))
    depth = np.cross(axis, crest)
    angle = np.linspace(0, 2 * np.pi, 32, endpoint=False)
    radius = np.outer(np.cos(angle), crest) + np.outer(np.sin(angle), depth)
    pleat = (1 + 0.075 * np.cos(8 * angle))[:, None]
    scale = 1.24 if grand else 1
    for side, edge in zip((-1, 1), edges, strict=True):
        pivot = shell.rows[0][edge].mean(axis=0)
        base = np.tile(pivot, (len(angle), 1))

        def gather(distance, width):
            centre = shoulder + axis * distance * scale + crest * 0.021
            values = base.copy()
            values[:, :3] = (centre + scale * width * radius * pleat) * [side, 1, 1]
            return values[::side]

        rows = [gather(-0.066, 0.035), gather(-0.046, 0.081), gather(0.006, 0.100),
                gather(0.058, 0.103), gather(0.095, 0.080), gather(0.117, 0.061)]
        shell.facing(rows, [0, 0, 0, 3, 1], gather(0.03, 0.033))
