"""Fit the opening independently of the volume of the sleeve or bodice."""

import numpy as np

from complexion import fade
from dresses.shell import loops, unit
from gltf import normals
from underwear.panels import BAND, STITCH


def gauge(style):
    """Finished double layers in metres, from light woven ties to reinforced cuffs."""
    if style in ("knot", "tie", "lace", "cowl", "carmen", "slash", "ring") or style.startswith("halter_"):
        return 0.001
    if style in ("hood", "track", "gothic", "laceup", "busk", "crochet"):
        return 0.002
    return 0.0014


def fit(piece, cut):
    """Draw bindings down to the underlayer, keeping the bralette bridge and flared sleeves."""
    v = piece.values
    thickness = gauge(cut.style)
    neck = fade(70, 5, v["neck"]) * fade(-265, -212, v["y"])
    arm = fade(58, 8, v["arm"])
    if cut.style in ("bell", "heart", "lace", "cape", "concert", "candy"):
        arm *= fade(218, 180, abs(v["x"]))
    if cut.style in ("blouse", "tie", "knot", "surplice", "tavern", "henley", "track"):
        arm = fade(112, 33, v["arm"])
    arm *= np.maximum(fade(-250, -190, v["y"]), fade(210, 250, abs(v["x"])))
    bind = np.maximum(arm, neck)
    if cut.style == "slash":
        bind = np.maximum(bind, fade(-182, -91, v["y"]))
    if cut.drop < 300:
        hem = fade(68, 4, v["hem"]) * fade(-350, -265, v["y"])
        if cut.style == "knot":
            hem = np.maximum(hem, fade(58, 0, v["hem"]) * fade(0.7, 0.3, v["back"]))
        bind = np.maximum(bind, hem * fade(245, 196, abs(v["x"])))
    bridge = fade(65, 27, abs(v["x"])) * fade(-48, -105, v["y"]) * fade(-198, -152, v["y"])
    bind *= 1 - bridge * (1 - v["back"])
    room = 0.003 * fade(320, 250, abs(v["x"]))
    if cut.style == "slash":
        room -= 0.0019 * fade(-0.35, -14, np.minimum(v["arm"], v["neck"]))
    offset = v["outer"] - piece.points
    excess = np.maximum(0, np.linalg.norm(offset, axis=1) - room - thickness)
    v["outer"] -= (bind * excess)[:, None] * unit(offset)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def turn(shell, piece, cut):
    """Fold loose edges by a single gauge, then close the clearance against the cut skin."""
    v = piece.values
    bands = np.unique(piece.faces[piece.material == BAND])
    flared = cut.style in ("bell", "heart", "lace", "cape", "concert", "candy")
    for rim in loops(shell.faces[0]):
        edge = min(("neck", "arm", "hem"), key=lambda field: np.median(abs(v[field][rim])))
        bound = edge == "neck" or (edge == "hem" and (cut.outside or cut.sleeve))
        role = BAND if bound and np.isin(rim, bands).mean() > 0.5 else STITCH
        rows = shell.rows[0][rim]
        inside = rows.copy()
        inside[:, :3] = piece.points[rim]
        if edge == "hem" or (flared and edge == "arm"):
            rows[:, :3] -= gauge(cut.style) * unit(v["normal"][rim])
            fold = shell.add(rows)
            shell.band(fold, rim, role)
            rim = fold
        shell.band(shell.add(inside), rim, role)
