"""Shape the outer shell in the bind pose, keeping the body targets on the lining."""

import numpy as np

from complexion import fade
from dresses.shell import unit

from .insets import pleats


def width(cut, v, angle):
    """Combine the leg profile with folds, raised seams and gathered cuffs in millimetres."""
    d, hem = v["d"], v["hem"]
    radius = np.interp(d, [155, 280, 440, 622, 855], cut.ease)
    fold = cut.folds * (0.65 * np.cos(5 * angle + 0.006 * d) + 0.35 * np.cos(8 * angle - d * 0.008))
    if cut.style == "fan":
        fold = 14 * np.cos(7 * angle + 0.001 * d) * fade(117, 570, d)
    elif cut.style in ("palazzo", "culotte"):
        fold = cut.folds * np.cos(8 * angle + 0.001 * d) * fade(64, 405, d)
    elif cut.style in ("pleated", "marlene", "city"):
        fold += 12 * np.exp(-(np.sin(angle) / 0.22)**2) * fade(90, 187, d)
    elif cut.style in ("riding", "barrel"):
        peak, span = (239, 118) if cut.style == "riding" else (500, 247)
        fold += 23 * np.exp(-((d - peak) / span)**2) * np.maximum(0, np.sin(angle))**2
    elif cut.style == "puddle":
        fold += pooling(d, angle, np.sign(v["points"][:, 0]))
    if cut.style in ("baggy", "chute", "sweat", "cargo", "fitter", "harem", "utility", "patchwork"):
        crease = np.exp(-((hem - cut.hem - 61) / 109)**2) + 0.6 * np.exp(-((d - 471) / 86)**2)
        fold += cut.folds * crease * np.sin(0.073 * d + 2.4 * np.sin(angle + 0.01 * d))
    radius += fold
    if "split" in v:
        radius += (4 - radius) * fade(0, -4, v["split"])
    if "shield" in v:
        radius += 4 * fade(5, -6, v["shield"])
    if cut.style in ("sweat", "track", "harem", "chute", "cargo", "drape", "utility"):
        tight = 9 if cut.style in ("track", "drape") else 15
        radius += (tight - radius) * fade(cut.hem + 41, cut.hem, hem)
    if cut.style in ("scarf", "skate", "paint", "mom", "cutoffs", "city", "pleated", "culotte", "deck"):
        radius += 5 * fade(cut.hem + 2, cut.hem - 3, hem)
    return 3 + (radius - 3) * fade(-39, 156, d)


def pooling(depth, angle, side):
    """Stack two opposing folds with slightly different breaks over the left and right shoes."""
    lateral = np.sin(angle)
    upper = depth - 743 - 26 * lateral - 9 * np.cos(2 * angle) + 9 * side
    lower = depth - 825 + 21 * lateral + 14 * np.cos(angle) - 7 * side
    fold = 12 * np.exp(-(upper / 22)**2) - 7 * np.exp(-((upper + 25) / 18)**2)
    fold += 16 * np.exp(-(lower / 21)**2) - 9 * np.exp(-((lower + 23) / 18)**2)
    return fold * fade(885, 854, depth)


def settle(spread, hem, angle):
    """Spend excess width on folds. The binding spreads their weight across the whole cuff."""
    offset = spread[:, [0, 2]]
    slack = np.maximum(0, np.linalg.norm(offset, axis=1) - 0.023)
    free = fade(175, 0, hem)
    loose = slack * fade(0, 0.025, slack) * free
    fold = np.sin(6 * angle + 0.6 * np.cos(3 * angle) + 0.003 * hem)
    tuck = loose * (0.20 - 0.08 * fold)
    spread[:, [0, 2]] -= tuck[:, None] * unit(offset)
    drop = 0.40 * tuck[abs(hem) < 1].mean()
    spread[:, 1] -= drop * free + 0.0008 * fade(0, 0.012, tuck)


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
    if cut.style in ("barrel", "palazzo", "culotte", "puddle", "marlene", "utility", "field",
                     "zipoff", "carpenter", "visibility", "patchwork", "galley"):
        lap = fade(118, 246, d) * fade(613, 443, d) * fade(0.1, -0.47, radial[:, 2])
        spread[:, 2] -= 0.001 * np.maximum(0, radius - 11) * direction[:, 2] * lap
    if cut.style in ("palazzo", "flare", "puddle"):
        inward = fade(0, -1, np.sin(angle)) * fade(513, 847, d)
        spread[:, 0] *= 1 - inward * (0.12 if cut.style == "puddle" else 0.26)
    if cut.style == "puddle":
        instep = np.maximum(0, np.cos(angle))
        spread[:, 1] -= (0.041 - 0.026 * instep + 0.005 * np.sin(4 * angle)) * fade(750, 897, d)
        spread[:, 2] -= 0.016 * instep * fade(792, 888, d)
    else:
        settle(spread, v["hem"], angle)
    if cut.style == "paperbag":
        gather = np.cos(18 * np.arctan2(x, -z))
        ruffle = fade(45, 0, v["rise"])
        spread += (ruffle * (0.013 + 0.008 * gather))[:, None] * v["normal"] * [1, 0, 1]
        spread[:, 1] += ruffle * 0.005 * gather
    seat = fade(-16, 95, d) * fade(365, 117, d) * np.exp(-(x / 0.107)**2)
    spread[:, 1] -= 0.001 * cut.drop * seat
    tuck = 0.050 * fade(89, -35, d) * fade(-109, -43, d)
    spread[:, 0] -= x * tuck
    spread[:, 2] -= (z + 0.026) * tuck
    v["outer"] = piece.points + spread
    if cut.style in ("pleated", "city", "paperbag", "marlene", "culotte"):
        pleats(piece, cut)
