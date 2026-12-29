"""Shape a dipped deck glove and its flexible, flared storm cuff."""

import numpy as np

from armwear.hands import fitted, open_fingers
from armwear.mesh import WRIST, ring
from armwear.wash import GRIP
from dresses.shell import unit
from gltf import normals
from underwear.finish import garment
from underwear.panels import BAND, CLOTH, STITCH


def palm(arm):
    """Measure width towards the thumb, depth towards the back and reach along the metacarpals."""
    joints = arm.model.joints
    wrist = joints["hand_r"][1]
    row = np.array([joints[f"{f}_01_r"][1] for f in ("index", "middle", "ring", "pinky")])
    axis = row.mean(axis=0) - wrist
    scale = np.linalg.norm(axis) / 110
    back = unit(np.cross(axis, row[0] - row[-1]))
    across = unit(np.cross(back, axis))
    mirror = np.array([arm.sign, 1, 1])
    return wrist * mirror, scale * np.array([across, back, unit(axis)]) * mirror


def hands(arm):
    """Sweep the grip from the heel of the palm over all fingertips, leaving a dry back."""
    piece, block = fitted(arm)
    wrist, frame = palm(arm)
    x, y, z = ((piece.points - wrist) @ np.linalg.inv(frame)).T
    v = piece.values
    tips = [name.endswith("_03_" + arm.side.lower()) for name in arm.model.joints]
    distance = np.maximum(6 - z, y + 3 - 0.006*x*x - 38*(v["weights"][:, tips].sum(axis=1)**2))
    thickness = 0.00055 + 0.00076 * np.clip(-distance/4, 0, 1)
    outward = unit(normals(piece.points, piece.faces))
    v["outer"] = piece.points + thickness[:, None] * outward
    v["normal"] = normals(v["outer"], piece.faces)
    piece.points[:] -= 0.0033 * outward
    piece.cut(distance, GRIP)
    garment(piece, block, "faustwerkGlove" + arm.side)
    piece.material.fill(CLOTH)
    open_fingers(piece, arm.model.joints)
    garment(piece, block, "faustwerkOpen" + arm.side)


def gauntlet(s):
    """Roll the pitched mouth and fold short bellows over the tendons."""
    a = ring(32)
    mouth = 1.48 - 0.045*np.cos(a)
    h = np.vstack((mouth, mouth+0.009, mouth+0.018, mouth+0.03, mouth+0.055,
                   np.linspace(mouth+0.07, 1.76, 8), np.linspace(np.full_like(a, 1.78), WRIST, 13)))
    lift = 5.2 + 9.5 * np.maximum(0, 1 - (h-mouth)/0.31)**2
    lift += 1.2 * np.sin(3*a + 4*h)**2
    lift[:3] += np.array([[0.5], [2.4], [1.7]])
    lift[-12:-2:3] += 3.2
    role = np.full((len(h)-1, len(a)), CLOTH)
    role[:3], role[4:5], role[-3:] = GRIP, BAND, GRIP
    role[5:-3, (5, 26)] = STITCH
    s.panel(h, a, lift, role)
