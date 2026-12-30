"""Fit the opening independently of the volume of the sleeve or bodice."""

import numpy as np

import layers_drape
from complexion import fade
from dresses.shell import loops, unit
from gltf import normals
from underwear.panels import BAND, CLOTH, LEGS, SKIN, STITCH

from .tailor import FLARES, loose_sleeve
from .volume import pleat_hips


def hem_tilt(piece, rim):
    """Allow five degrees for folds where an 8 mm return would consume the 2 mm lining clearance."""
    v = piece.values
    axis = layers_drape.inward_axis(v["outer"][rim])
    slope = (v["clothNormal"][rim] @ axis).max()
    if slope <= 0.002 / 0.008:
        return 0
    return min(np.pi / 4, np.arcsin(min(1, slope)) + np.deg2rad(5))


def open_rim(shell, piece, rim, thickness, role=STITCH, *, lining=6, movable=True, tilt=0):
    """Use the limb axis for sleeves. On flared hems fold upwards, even along an asymmetric tail."""
    rows = shell.rows[0][rim]
    points = rows[:, :3]
    axis = layers_drape.inward_axis(points)
    normal = unit(piece.values["normal"][rim])
    points -= thickness * normal
    fold = shell.add(rows)
    shell.band(fold, rim, role)
    facing = rows.copy()
    direction = axis
    if tilt:
        radial = (points - points.mean(axis=0)) * [1, 0, 1]
        direction = [0, np.cos(tilt), 0] - np.sin(tilt) * unit(radial)
    facing[:, :3] += 0.008 * direction - 0.002 * normal
    inside = shell.add(facing)
    shell.band(inside, fold, lining)
    shell.bindings.append((rim, fold))
    shell.bindings.append((rim, inside))
    if movable:
        layers_drape.release(shell, piece, rim, axis)


def underlap(piece, distance):
    """After exporting the cloth, extend the tattooed skin under the open edge in millimetres."""
    piece.material[piece.material >= CLOTH] = CLOTH
    piece.cut(distance, SKIN)
    if "waistHeight" in piece.values:
        waist = piece.values["waistHeight"] + 8
        snap = abs(waist) < 0.35
        piece.points[snap, 1] -= 0.001 * waist[snap]
        piece.cut(waist, LEGS, SKIN)


def gauge(style):
    """Finished double layers in metres, from light woven ties to reinforced cuffs."""
    if style in ("knot", "tie", "lace", "cowl", "carmen", "slash", "ring") or style.startswith("halter_"):
        return 0.001
    if style in ("hood", "track", "gothic", "laceup", "busk", "crochet"):
        return 0.002
    return 0.0014


def settle(v):
    """Spend excessive ease on longer folds before the hem can stand out sideways at the wrist."""
    x, _, z = v["untucked"].T
    along = fade(167, 16, v["hem"]) * fade(228, 172, abs(v["x"]))
    offset = (v["outer"] - v["untucked"]) * [1, 0, 1]
    excess = np.maximum(0, np.linalg.norm(offset, axis=1) - 0.027)
    angle = np.arctan2(x, -z - 0.032)
    fold = np.sin(9 * angle + 0.008 * v["hem"] + 0.5 * np.cos(3 * angle))
    tuck = along * excess * fade(0, 0.020, excess) * (0.60 - 0.10 * fold)
    v["outer"] -= tuck[:, None] * unit(offset)
    lift = np.maximum(0, v["outer"][:, 1] - v["untucked"][:, 1] - 0.006)
    v["outer"][:, 1] -= 0.43 * tuck + along * lift * fade(101, 42, v["waistHeight"])


def fit(piece, cut):
    """Draw bindings down to the underlayer, keeping the bralette bridge and flared sleeves."""
    v = piece.values
    if cut.style == "peplum":
        pleat_hips(piece)
    thickness = gauge(cut.style)
    neck = fade(70, 5, v["neck"]) * fade(-265, -212, v["y"])
    arm = fade(58, 8, v["arm"])
    if loose_sleeve(cut):
        arm *= 1 - fade(180, 218, abs(v["x"])) * fade(0.20, 0.84, v["sleeve"])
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
    settle(v)
    v["clothNormal"] = normals(v["outer"], piece.faces)


def turn(shell, piece, cut):
    """Bind the neck and tight openings. Hide a separate strip of skin inside every free edge."""
    v = piece.values
    bands = np.unique(piece.faces[piece.material == BAND])
    overlap = []
    for rim in loops(shell.faces[0]):
        edge = min(("neck", "arm", "hem"), key=lambda field: np.median(abs(v[field][rim])))
        bound = edge == "neck" or (edge == "hem" and (cut.outside or cut.sleeve))
        role = BAND if bound and np.isin(rim, bands).mean() > 0.5 else STITCH
        if edge == "hem" and (cut.drop >= 300 or cut.style == "knot"):
            open_rim(shell, piece, rim, gauge(cut.style), role, lining=role, tilt=hem_tilt(piece, rim))
            overlap.append(np.maximum(v["hem"] - 55, abs(v["x"]) - 222))
            continue
        if edge == "arm" and loose_sleeve(cut) and np.median(v["sleeve"][rim]) > 0.5:
            open_rim(shell, piece, rim, gauge(cut.style), role, lining=role)
            side = np.sign(v["x"][rim].mean())
            depth = 94 if cut.style in FLARES else 52
            overlap.append(np.maximum.reduce((v["arm"] - depth, 100 * (0.28 - v["sleeve"]), -side * v["x"])))
            continue
        inside = shell.rows[0][rim]
        inside[:, :3] = piece.points[rim]
        shell.band(shell.add(inside), rim, role)
    if overlap:
        shell.underlap = np.minimum.reduce(overlap)
