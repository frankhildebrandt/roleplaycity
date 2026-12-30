"""An unzipped oversized sweatshirt over a separate close-fitting black tank."""

import numpy as np

from coats.cuts import Cut
from coats.edges import release
from coats.fit import ease
from coats.open_front import crop
from coats.tailor import draft
from complexion import fade
from dresses.shell import unit
from street import hood, sleeves
from tops.cuts import Cut as Shirt
from tops.sewing import garment, sew
from tops.tailor import draft as shirt
from underwear.finish import skin
from underwear.panels import BAND, BUTTON, LEGS, STITCH


def patches(piece, joints):
    """Place a woven label on one rib cuff and a rounded badge above the other."""
    v = piece.values
    axis = unit(joints["hand_r"] - joints["lowerarm_r"])
    side = unit(np.cross([0, 0, 1], axis))
    front = unit(side - 0.45 * np.cross(axis, side))
    radial = v["outer"].copy()
    radial[:, 0] = abs(radial[:, 0])
    radial -= joints["lowerarm_r"]
    across = 1000 * (radial @ np.cross(axis, front))
    label = np.maximum(abs(v["wrist"] - 32) - 16, abs(across) - 12)
    badge = np.hypot(v["wrist"] - 126, across) - 25
    pattern = np.where(v["x"] > 0, label, badge)
    v["patch"] = np.maximum.reduce((pattern, -1000 * (radial @ front), 100 * (0.8 - v["arm"])))
    piece.cut(v["patch"], 5)
    piece.cut(v["patch"] + 6, BAND, 5)


def body(block):
    """Shape the dropped shoulders, rib cuffs and split zip placket before lining the edges."""
    cut = Cut("bomber", "hood", 1.86, 39, 36, 63, -70, 11, 48)
    piece = draft(block, cut._replace(drop=8), ease)
    v = piece.values
    x, _, z = v["outer"].T
    opening = np.interp(v["y"], [-30, 71, 173, 312, 495], [73, 83, 72, 50, 37])
    v["gap"] = np.maximum(1000 * abs(x) - opening, 1000 * (z + 0.065))
    wave = np.sin(v["wrist"] * 0.104 + v["x"] * 0.023)
    roll = fade(58, 84, v["wrist"]) * fade(223, 88, v["wrist"])
    fold = v["arm"] * (0.005 * wave + 0.007) * roll
    v["outer"] += fold[:, None] * v["clothNormal"]
    piece.cut(v["gap"], LEGS)
    crop(piece, block, cut)
    patches(piece, block.model.joints)
    piece.binding(v["gap"], 4, BUTTON)
    piece.binding(v["gap"], 15, BAND)
    piece.binding(v["wrist"], cut.cuff, BAND)
    piece.binding(v["hem"], cut.hem, BAND)
    piece.points[:] = v["outer"] - 0.005 * v["clothNormal"]
    shell = sew(piece, block.model)
    release(shell, piece, thickness=5)
    return piece, shell


def hoodie(block):
    """Keep the black tank on the torso while the two free zipper edges follow the jacket."""
    model = block.model
    lining = shirt(block, Shirt("bodice", 396, 128, 85, 111, 137, 0, 5, 5, 6))
    tank = sew(lining, model)
    piece, shell = body(block)
    layer = shell.add(np.vstack(tank.rows))
    shell.panel(layer[np.vstack(tank.faces)], STITCH)
    hood.attach(shell, block)
    shell.fall = np.pad(shell.fall, ((0, shell.count - len(shell.fall)), (0, 0)))
    garment(model, "topStreetHood", shell, piece, grain=lambda p: sleeves.grain(p, model.joints))
    skin(lining, model, "topTrimStreetHood")
