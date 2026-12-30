"""Hang the panels of a nightgown from any seam between the chest and the waist."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from dresses.contour import contour
from dresses.lining import hemline
from dresses.movement import clear_hands
from dresses.shell import strip
from dresses.skirt import Skirt, sample
from dresses.stride import weights
from dresses.sweep import press_sides
from underwear.panels import BAND, CLOTH, LACE, STITCH

STEP = 0.038
# Rows above the hem as millimetres, millimetres of loft and material.
BORDERS = {
    "plain": [(14, 0, CLOTH), (9, 0, STITCH), (0, 0, CLOTH)],
    "narrow": [(6, 0, CLOTH), (0, 0, STITCH)],
    "lace": [(56, 0, CLOTH), (52, 0, STITCH), (0, 2, LACE)],
    "deeplace": [(112, 0, CLOTH), (106, 0, BAND), (0, 4, LACE)],
    "band": [(48, 0, CLOTH), (44, 0, STITCH), (0, 0, BAND)],
    "deepband": [(128, 0, CLOTH), (122, 0, STITCH), (0, 0, BAND)],
    "rib": [(62, 4, CLOTH), (56, -9, STITCH), (0, -12, BAND)],
    "piping": [(9, 0, CLOTH), (0, 2, BAND)],
    "rails": [(66, 0, CLOTH), (52, 0, BAND), (44, 0, CLOTH), (34, 0, BAND), (28, 0, CLOTH), (22, 0, BAND), (0, 0, CLOTH)],
    "tucks": [(96, 0, CLOTH), (92, 5, STITCH), (88, 0, CLOTH), (74, 0, CLOTH), (70, 5, STITCH), (66, 0, CLOTH),
              (52, 0, CLOTH), (48, 5, STITCH), (44, 0, CLOTH), (0, 0, CLOTH)],
    "frill": [(96, 0, CLOTH), (91, 3, BAND), (86, 0, STITCH), (0, 26, CLOTH)],
    "widefrill": [(192, 0, CLOTH), (187, 4, BAND), (180, 0, STITCH), (0, 44, CLOTH)],
    "folk": [(104, 0, CLOTH), (92, 0, BAND), (84, 0, STITCH), (62, 0, BAND), (54, 0, STITCH), (42, 0, BAND), (0, 0, CLOTH)],
    "bubble": [(170, 26, CLOTH), (110, 60, CLOTH), (60, 62, CLOTH), (24, 36, CLOTH), (6, 4, CLOTH), (0, -16, STITCH)],
}


def edge(cut, angle):
    """Height of the shaped hem above its level, in metres. The front centre lies at angle zero."""
    side, front = np.sin(angle), np.cos(angle)
    curve = {
        "level": 0 * angle,
        "tails": abs(side)**3,
        "vent": np.exp(-((abs(side) - 1) / 0.022)**2),
        "highlow": fade(-0.9, 1, front),
        "bias": 0.5 + 0.5 * np.sin(angle + 0.2),
        "points": abs(np.sin(2 * angle)),
        "slant": 0.5 * (1 + side) * fade(-0.3, 0.5, front),
        "split": np.exp(-((angle - 0.55) / 0.13)**2),
        "tulip": np.exp(-((np.minimum(angle, 2 * np.pi - angle)) / 0.42)**2),
    }[cut.edge]
    return cut.dip * curve


def colours(cut, angle, drop, length, role):
    """Assign inset panels by segment, so that their seams stay sharp."""
    if role != CLOTH or not cut.panel:
        return np.full(len(angle), role)
    middle = angle + np.pi / len(angle)
    front, side = np.cos(middle), abs(np.sin(middle))
    row = int(drop / length * 7)
    mask = {
        "gores": np.cos(6 * middle) > 0.05,
        "sides": side > 0.92,
        "front": front > 0.90,
        "patchwork": (np.floor(middle * 14 / (2 * np.pi)).astype(int) + row) % 2 == 0,
        "lower": np.full(len(angle), drop > (cut.tiers or (0.52,))[0] * length - 0.009),
        "hoops": np.full(len(angle), row % 2 == 1),
        "swirl": np.cos(5 * middle) > 0.45,
    }.get(cut.panel)
    return np.full(len(angle), role) if mask is None else np.where(mask, BAND, CLOTH)


def stations(cut, length):
    """List every row as drop, loft and material. A tier folds back under its own edge."""
    marks = [(0.012, 0, CLOTH)]
    for at, width in cut.belt:
        at = 0.001 * at
        marks += [(max(0.016, at), 0.003, CLOTH), (at + 0.004, 0.005, STITCH), (at + 0.001 * width, 0.005, BAND),
                  (at + 0.001 * width + 0.004, 0.001, STITCH)]
    for level in cut.tiers:
        at = level * length
        marks += [(at - 0.008, 0.021, CLOTH), (at, 0.022, STITCH), (at - 0.010, 0.002, STITCH)]
    marks += [(length - 0.001 * up, 0.001 * loft, role) for up, loft, role in BORDERS[cut.border]]
    last, loft = 0, 0
    for drop, lift, role in marks:
        count = max(1, round((drop - last) / STEP))
        for i in range(1, count + 1):
            t = i / count
            yield last + (drop - last) * t, loft + (lift - loft) * t, role
        last, loft = drop, lift


class Hang(Skirt):
    """Drop the panels in straight lines and borrow the motion of the body right behind them."""

    def __init__(self, block, cut, waist):
        self.model, self.cut = block.model, cut
        count = max(60, 6 * cut.folds)
        self.angle = np.linspace(0, 2 * np.pi, count, endpoint=False)
        self.top = sample(waist, self.angle)
        self.waist = waist[0, 1]
        self.hip = self.model.joints["thigh_r"][1]
        self.length = self.waist - self.hip * cut.hem
        self.waist_depth = (waist[:, 2].min() + waist[:, 2].max()) / 2
        self.size = np.ptp(waist[:, [0, 2]], axis=0) / 2
        self.deltas = self.hip_offsets()
        near = np.unique(block.faces[block.torso | block.legs])
        points = block.values["points"][near]
        near = near[abs(points[:, 0]) < 1.02 * block.width]
        self.tree, self.body = cKDTree(block.values["points"][near]), block.values["weights"][near]

    def spine(self, points):
        """Average the torso weights around each point of the falling cloth."""
        distance, near = self.tree.query(points, k=14)
        share = 1 / (0.02**2 + distance**2)**2
        return np.einsum("nk,nkj->nj", share / share.sum(axis=1, keepdims=True), self.body[near])

    def section(self, drop):
        """Half width, half depth and centre of the row, clear of the hips and never narrower than its cut."""
        cut, height = self.cut, self.waist - drop
        t = drop / self.length
        below = self.waist - self.hip
        ease = fade(0, below + 0.03, drop)
        knee = self.model.joints["calf_r"]
        sweep = max(0, cut.width - self.size[0]) * t**cut.flare
        width = max(self.size[0] + (0.178 + 0.4 * cut.ease - self.size[0]) * ease, self.size[0] + sweep)
        full = fade(0.30, 0.46, cut.width)
        front, rear = self.size[1] - self.waist_depth, self.size[1] + self.waist_depth
        front = max(front + (0.128 + 0.4 * cut.ease - front) * ease, front + (0.30 + 0.45 * full) * sweep)
        rear = max(rear + (0.108 + 0.4 * cut.ease - rear) * ease, rear + (0.75 + 0.20 * full) * sweep)
        narrow = cut.pinch * np.exp(-((height - self.hip - 0.150) / 0.055)**2) if cut.pinch else 0
        depth, centre = (front + rear) / 2, (rear - front) / 2
        centre += (knee[2] + 0.013) * fade(self.hip, knee[1], height)
        centre += 0.030 * fade(knee[1] + 0.04, knee[1] - 0.17, height)
        return width - narrow, depth - narrow, centre

    def raised(self, t):
        """Lift the lower rows towards the shaped hem, over a longer stretch the higher it climbs."""
        return edge(self.cut, self.angle) * fade(np.clip(1 - 2.4 * self.cut.dip / self.length, 0.05, 0.9), 1, t)

    def ring(self, drop, lift=0):
        """Lay one row of cloth in folds at a drop below the seam, both in metres."""
        cut, angle, t = self.cut, self.angle, drop / self.length
        height = self.waist - drop
        width, depth, centre = self.section(drop)
        roll = 0.38 * np.sin(3 * angle + 1.8 * t)
        tier = sum(t > level - 0.004 for level in cut.tiers)
        wave = np.cos(cut.folds * angle + roll + 1.3 * tier) * (0.82 + 0.18 * np.cos(2 * angle + 1.1))
        if cut.panel == "pleats":
            wave = np.arcsin(np.sin(cut.folds * angle)) * 2 / np.pi
        fold = wave * (cut.gather + (cut.ripple - cut.gather) * fade(0.02, 0.95, t))
        reach = fold + lift * (1 + 0.45 * wave)
        turned = angle + 1.1 * t if cut.panel == "swirl" else angle
        x, z = np.sin(turned), np.cos(turned)
        box = 0.10 * fade(0, 0.2, drop) * (1 - 0.6 * t)
        points = np.column_stack((x * (width + reach) * (1 + box * z**2),
                                  np.full(len(angle), height) + self.raised(t),
                                  centre - z * (depth + reach) * (1 + box * x**2)))
        press_sides(points, self.hip, self.model.gender, cut.hem)
        fit = fade(0, 0.10, drop)
        values = self.top.copy()
        base = np.column_stack((x * self.size[0], self.top[:, 1], self.waist_depth - z * self.size[1]))
        values[:, :3] = points + (self.top[:, :3] - base) * (1 - fit)
        clear_hands(values[:, :3], self.hip, self.model.gender, 0.018)
        low = values[:, 1] < self.hip + 0.09
        cleared = values[low, :3]
        contour(self.model).clear(cleared)
        values[low, :3] = cleared
        ease = fade(0, self.waist - self.hip + 0.03, drop)
        values[:, 3:15] += (self.deltas - values[:, 3:15]) * ease
        values[:, 3:15] *= 1 - 0.67 * fade(self.hip - 0.10, self.hip - 0.60, height)
        values[:, 15:] = self.motion(values[:, :3], drop)
        return values

    def motion(self, points, drop):
        """Blend from the seam over the spine into the shared stride of all skirts."""
        spine = self.top[:, 15:] + (self.spine(points) - self.top[:, 15:]) * fade(0, 0.05, drop)
        legs = weights(self.model, points, self.cut, lined=True)
        share = fade(self.hip + 0.165, self.hip + 0.072, points[:, 1])[:, None]
        return spine + (legs - spine) * share


def sew(shell, block, cut, waist):
    """Close the panels below the seam and return the last ring."""
    skirt = Hang(block, cut, shell.rows[0][waist])
    previous = None
    for drop, lift, role in stations(cut, skirt.length):
        ids = shell.add(skirt.ring(drop, lift))
        if previous is None:
            shell.sew(waist, ids[::-1])
        elif role == LACE:
            shell.band(previous, ids, LACE)
        else:
            roles = colours(cut, skirt.angle, drop, skirt.length, role)
            shell.panel(strip(previous, ids), np.repeat(roles, 2)[:, None])
        previous = ids
    hemline(shell, previous)
    return skirt
