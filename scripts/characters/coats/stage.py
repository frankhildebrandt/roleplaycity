"""A pleated cape, wrap coat, dress tails and starburst appliqués for the stage."""

import numpy as np

from complexion import fade
from dresses.bindings import shifted
from dresses.shell import strip
from underwear.panels import BAND, BUTTON, CLOTH, STITCH

from .collars import neckline


def cape(shell, block):
    """Keep the long pleats over the chest and back and cut the sides above the swinging forearms."""
    edge, angle = neckline(shell, 64)
    x, z = np.sin(angle), -np.cos(angle)
    radial = np.column_stack((x, np.zeros_like(x), z))
    front = fade(0.8, -0.8, z)
    drop = 0.075 + 0.019 * x + (0.131 + 0.113 * fade(-1, 1, z)) * fade(0.495, 0.16, abs(x))
    depth = 0.146 + 0.045 * front - 0.068 * front * fade(0.215, 0.46, abs(x))
    depth += 0.048 * (1 - front) * fade(0.35, 0.62, abs(x))
    cloth = shell.rows[0][np.unique(shell.faces[0])]
    rows = [shifted(edge, 0.008 * radial + [0, 0.020, 0])]
    for t in (0.10, 0.22, 0.35, 0.52, 0.76, 0.90, 0.94, 1):
        fold = 0.019 * np.cos(16 * angle) * t
        height = 0.107 - (drop + 0.107) * t**1.42
        width = block.width + 0.121 + 0.62 * np.maximum(0, -height) + fold
        z_row = (depth + 0.033 * t + fold) * z * (1 + 0.25 * x**2) - 0.031
        p = np.column_stack((width * x, block.shoulder + height, z_row))
        p += (rows[0][:, :3] - p) * fade(0.295, 0, t)
        distance = p[:, None] - cloth[None, :, :3]
        weight = np.exp(-np.sum(distance**2, axis=2) / 0.003)
        weight /= weight.sum(axis=1, keepdims=True)
        row = weight @ cloth
        row[:, :3] = p
        rows.append(row)
    lining = [shifted(row, -0.006 * radial + [0, -0.004, 0]) for row in rows]
    pleats(shell, rows, lining)


def pleats(shell, rows, lining):
    """Keep the collar fixed. Fold both plies over matching diagonals below the shoulders."""
    outer = np.stack([shell.add(row) for row in rows])
    inner = np.stack([shell.add(row) for row in lining])
    for i, trim in enumerate((BAND, CLOTH, CLOTH, CLOTH, CLOTH, CLOTH, STITCH, BAND)):
        shell.band(outer[i], outer[i + 1], trim)
        shell.panel(strip(inner[i], inner[i + 1])[:, ::-1], CLOTH)
    shell.band(inner[0], outer[0], BAND)
    shell.band(outer[-1], inner[-1], BAND)
    shell.bindings.append((outer[:3], inner[:3]))
    shell.flounces.append((outer[3:], inner[3:]))


def star(panel, x, y, radius):
    """Fold eight unequal rays out from a raised pearl centre."""
    for i, a in enumerate(np.arange(8) * (np.pi / 4)):
        direction = radius * np.array([np.sin(a), np.cos(a)])
        t = np.linspace(0.09, 1 if i % 2 == 0 else 0.68, 6)
        middle = [x, y] + t[:, None] * direction
        width = np.interp(t, [0.09, 0.31, t[-1]], [0.031, 0.108, 0.009])
        side = width[:, None] * direction[::-1] * [1, -1]
        panel.patch(middle - side, middle + side, BAND if i % 2 == 0 else STITCH, 13, 3)
    panel.stud(x, y, radius * 0.16, 17)


def frock(panel):
    """Drape four pairs of braid loops across the shirt beneath a pointed bow tie."""
    panel.lapels(157, 30)
    for side in (-1, 1):
        a = np.linspace([side * 7, 51], [side * 47, 34], 4)
        b = np.linspace([side * 7, 68], [side * 47, 81], 4)
        panel.patch(a, b, CLOTH, 20, 3)
        for i in range(4):
            y = 172 + i * 44
            x = np.linspace(33, 117 - i * 8, 8)
            arc = np.column_stack((x * side, y + 13 * np.sin(np.linspace(0, np.pi, len(x)))))
            panel.tape(arc, 8, BUTTON, 11)
            panel.stud(side * x[-1], y, 9, 15)
    panel.stud(0, 59, 12, 24)
    for y in range(111, 335, 40):
        panel.stud(0, y, 6, 12)


def studio(panel):
    """Wrap the sash over the crossed outer edges and add a pocket for three paintbrushes."""
    panel.tape([(-81, 3), (18, 188), (94, 305)], 43, STITCH, 7)
    panel.tape([(81, 3), (13, 127), (-109, 328)], 51, BAND, 12)
    panel.tape([(73, 4), (5, 127), (-117, 328)], 6, CLOTH, 16)
    panel.tape([(-135, 331), (0, 331), (135, 316)], 48, STITCH, 16)
    panel.tape([(-96, 330), (-121, 459)], 27, BAND, 19)
    panel.tape([(-94, 330), (-54, 435)], 25, BUTTON, 20)
    panel.stud(-94, 330, 18, 23)
    panel.pocket(76, 372, 96, 91, False)
    for x, y in ((48, 340), (75, 348), (98, 335)):
        panel.tape([(x + 5, y), (x, 374)], 7, BUTTON, 20)


def stage(panel, block, style):
    if style == "fan":
        for i in range(3):
            path = [(-97 - 10 * i, 9 + 45 * i), (-6, 173 + 45 * i), (89, 254 + 25 * i)]
            panel.tape(path, 16 - i * 3, BAND, 8 + i)
        panel.tape([(115, 3), (88, 178), (82, 317), (9, 500)], 21, STITCH)
        star(panel, 83, 295, 55)
    elif style == "studio":
        studio(panel)
    elif style == "tails":
        frock(panel)
    elif style == "cape":
        cape(panel.shell, block)
        panel.tape([(54, 276), (24, 451)], 18, STITCH, 8)
        for i in range(3):
            panel.stud(42 - 8 * i, 352 + 45 * i, 9)
    elif style == "nova":
        for side in (-1, 1):
            path = [(side * 78, 4), (side * 43, 74), (side * 41, 154), (side * 123, 194)]
            panel.tape(path, 15, STITCH, 10)
            for i in range(3):
                panel.stud(side * (69 + 21 * i), 137 + 13 * i, 6)
        star(panel, 0, 108, 49)
        panel.tape([(0, 155), (0, 343)], 13, CLOTH)
        for level in (202, 244, 286, 328):
            panel.stud(0, level, 8)
