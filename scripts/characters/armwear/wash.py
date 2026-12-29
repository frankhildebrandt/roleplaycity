"""Mould long laundry cuffs and dip the five articulated fingertips in a contrasting grip."""

import numpy as np

from armwear.hands import fitted, open_fingers
from armwear.mesh import WRIST, ring
from dresses.shell import unit
from gltf import normals
from underwear.finish import garment
from underwear.panels import BAND, CLOTH

MINT, GRIP = 12, 13


def fingertips(piece, arm):
    """Cut the dip perpendicular to each finger, just beyond the last knuckle."""
    joints = arm.model.joints
    distance = np.full(len(piece.points), 30.0)
    for finger in ("thumb", "index", "middle", "ring", "pinky"):
        names = [f"{finger}_0{i}_{arm.side.lower()}" for i in (2, 3)]
        middle, tip = (joints[name][1] for name in names)
        finger_ids = [list(joints).index(name) for name in names]
        keep = piece.values["weights"][:, finger_ids].sum(axis=1) > 0.1
        distance[keep] = 2 - 1000 * (piece.points[keep] - tip) @ unit(tip - middle)
    return distance


def hands(arm):
    """Keep the original hand weights under a half-millimetre coating."""
    piece, block = fitted(arm)
    v = piece.values
    distance = fingertips(piece, arm)
    dip = np.clip(-distance / 4, 0, 1)
    outward = unit(normals(piece.points, piece.faces))
    v["outer"] = piece.points + 0.00055 * dip[:, None] * outward
    v["normal"] = normals(v["outer"], piece.faces)
    piece.points[:] -= 0.0032 * outward
    piece.cut(distance, GRIP)
    garment(piece, block, "washGlove" + arm.side)
    piece.material.fill(CLOTH)
    open_fingers(piece, arm.model.joints)
    garment(piece, block, "washOpen" + arm.side)


def gauntlet(s):
    """Turn a beaded lip above the mint band and gather three small ribs at the wrist."""
    a = ring(32)
    top = 1.36 + 0.035 * np.sin(a)
    levels = np.array([0, .009, .021, .034, .047, .092, .106, .14, .20, .26, .32, .36])
    h = np.vstack((top + levels[:, None], np.linspace(np.full_like(a, 1.77), WRIST, 15)))
    flare = 8.5 * np.maximum(0, 1 - (h - top) / 0.38)**2
    lift = 4.3 + flare + 0.85 * np.sin(6 * a + 3 * h)**2
    lift[:3] += np.array([[1.2], [3.1], [2.4]])
    lift[-14:-2:4] += 2
    role = np.full((len(h) - 1, 1), CLOTH)
    role[:3], role[4:6], role[-4:-2] = GRIP, MINT, BAND
    s.panel(h, a, lift, role)
