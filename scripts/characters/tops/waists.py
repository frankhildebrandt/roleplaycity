"""Fit the exposed waist under short tops to the recessed original trousers."""

from complexion import fade
from underwear.finish import skin
from underwear.panels import CLOTH, Panels, SKIN
from underwear.waist import CUTS


def release_tip(piece, hip):
    """Keep the tip between the recessed fly and the higher waistband of separate sportswear."""
    near_hem = fade(-18, -10, piece.values["hem"])
    tip = fade(0.065, 0.045, piece.points[:, 1] - hip) * near_hem
    piece.points[:] += tip[:, None] * (piece.values["untucked"] + [0, 0, 0.007] - piece.points)


def variants(piece, block, pattern, index):
    """Keep the original seam at the hem and transfer the waistband's shape and joint weights below."""
    bare = piece.material == SKIN
    lining = Panels(piece.faces[bare], piece.uv[bare], piece.values)
    for level in (29, 21, 9):
        lining.cut(1000 * (lining.points[:, 1] - block.hip) - level, CLOTH)
    original = lining.values
    blend = fade(-0.35, -10, original["hem"])[:, None]
    for name in CUTS:
        lining.values = original | {"points": original["untucked"]}
        fitted = pattern.fit(lining, name)
        fitted["points"] += fitted.pop("backEase")
        lining.values = original | {key: original[key] + blend * (goal - original[key])
                                    for key, goal in fitted.items()}
        skin(lining, block.model, f"topTrim{index}_{name}", CLOTH)
