"""Bindings and sashes follow the fitted costume rather than a fixed cylinder."""

import numpy as np

from dresses.bindings import binding, cuff, shifted
from dresses.skirt import sample
from gltf import normals

from .fabric import ACCENT, BAND, LACE, PEARL, STITCH


def ring(shell, height, angles):
    """Sample each edge crossing a horizontal plane once, retaining all skin attributes."""
    values, faces = shell.rows[0], shell.faces[0]
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    selected = (values[a, 1] < height) & (values[b, 1] >= height) & (abs(values[a, 0]) < 0.28)
    low, high = values[a[selected]], values[b[selected]]
    along = (height - low[:, 1]) / (high[:, 1] - low[:, 1])
    return sample(low + along[:, None] * (high - low), angles)


def belt_width(style):
    return 0.069 if style in ("pirate", "fjord", "stars", "dragon") else 0.045


def belt(shell, waist, style):
    """Roll both edges under the main band and keep the waist free to bend."""
    angle = np.linspace(0, 2 * np.pi, 32, endpoint=False)
    normal = np.column_stack((np.sin(angle), np.zeros_like(angle), -np.cos(angle)))
    width = belt_width(style)
    top = ring(shell, waist + width / 2, angle)
    bottom = ring(shell, waist - width / 2, angle)
    ease = 0.014 if style == "stars" else 0.009
    left = shifted(top, ease * normal)
    right = shifted(bottom, (ease + 0.001) * normal)
    inside = shifted((top + bottom) / 2, -0.003 * normal)
    material = ACCENT if style in ("forest", "bloom", "moth", "dragon", "aurora", "raven") else BAND
    shell.facing([left, right], [material], inside)


def finish(shell, edges, cut, waist):
    """Give each cuff a folded edge and a continuous lace coordinate where applicable."""
    neck, *limbs = edges
    values = shell.rows[0]
    smooth = normals(values[:, :3], shell.faces[0])
    style = cut.style
    binding(shell, values[neck], smooth[neck], 0.010, STITCH)
    for i, ids in enumerate(limbs):
        sleeve = i < 2
        width = 0.022 if sleeve else 0.032
        material = ACCENT if sleeve else BAND
        if not cut.sleeve and sleeve:
            width, material = 0.009, PEARL
        elif style in ("pirate", "raven", "owl", "bloom", "stars") and sleeve:
            width, material = 0.036, LACE
        elif style in ("pumpkin", "clock", "dragon") and sleeve:
            material = LACE
        elif style in ("sailor", "reef") and not sleeve:
            material = LACE
        elif style in ("forest", "moth") and not sleeve:
            width, material = 0.042, LACE
        cuff(shell, ids, smooth, width, material, style in ("fjord", "sailor"))
    if style not in ("pumpkin", "reef"):
        belt(shell, waist, style)
