"""Shape the outer shell in the bind pose, keeping the body targets on the lining."""

import numpy as np

from complexion import fade
from dresses.shell import unit


def width(cut, v, angle):
    """Gather the ankle above ribbed cuffs and pull a tight underlayer through the outer shorts."""
    d, hem = v["d"], v["hem"]
    radius = np.interp(d, [155, 280, 440, 622, 855], cut.ease)
    fold = cut.folds * (0.65 * np.cos(5 * angle + 0.006 * d) + 0.35 * np.cos(8 * angle - d * 0.008))
    if cut.style == "fan":
        fold = 14 * np.cos(7 * angle + 0.001 * d) * fade(117, 570, d)
    if cut.style in ("baggy", "chute", "sweat", "cargo", "fitter", "harem"):
        crease = np.exp(-((hem - cut.hem - 61) / 109)**2) + 0.6 * np.exp(-((d - 471) / 86)**2)
        fold += cut.folds * crease * np.sin(0.073 * d + 2.4 * np.sin(angle + 0.01 * d))
    radius += fold
    if "split" in v:
        radius += (4 - radius) * fade(0, -4, v["split"])
    if cut.style in ("sweat", "track", "harem", "chute", "cargo", "drape"):
        tight = 9 if cut.style in ("track", "drape") else 15
        radius += (tight - radius) * fade(cut.hem + 41, cut.hem, hem)
    if cut.style in ("scarf", "skate", "paint"):
        radius += 5 * fade(cut.hem + 2, cut.hem - 3, hem)
    return 3 + (radius - 3) * fade(-39, 156, d)


def drape(pattern, piece, cut):
    """Blend the seat into the two leg axes. Ease the inseam without crossing the centre plane."""
    v = piece.values
    x, y, z = piece.points.T
    d = v["d"]
    cx, cz = pattern.axis(d)
    axis = np.column_stack((np.sign(x) * cx, y, cz))
    radial = unit(piece.points - axis)
    amount = fade(84, 192, d)
    direction = v["normal"] + amount[:, None] * (radial - v["normal"])
    angle = np.arctan2(np.sign(x) * radial[:, 0], -radial[:, 2])
    radius = width(cut, v, angle)
    relaxed = fade(7, 30, radius) * fade(98, 210, d)
    outline = np.interp(d, [145, 210, 280, 440, 611, 769, 887], [90, 85, 77, 62, 57, 41, 38])
    outline *= 0.6 + 400 * pattern.scale
    radius += relaxed * (outline - 1000 * np.linalg.norm(piece.points - axis, axis=1))
    spread = 0.001 * radius[:, None] * direction
    spread[:, 0] *= fade(0.005, 0.096, abs(x))
    seat = fade(-16, 95, d) * fade(365, 117, d) * np.exp(-(x / 0.107)**2)
    spread[:, 1] -= 0.001 * cut.drop * seat
    tuck = 0.050 * fade(89, -35, d) * fade(-109, -43, d)
    spread[:, 0] -= x * tuck
    spread[:, 2] -= (z + 0.026) * tuck
    v["outer"] = piece.points + spread
