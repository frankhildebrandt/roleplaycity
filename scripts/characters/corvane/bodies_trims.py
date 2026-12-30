"""Loose trim of the bodies: collars, stands, frills, bows and buttons. Every factory returns a step for one half."""

import numpy as np
from scipy.spatial import cKDTree

from complexion import fade
from underwear import ties
from underwear.flounces import Line, Trim, spread, trace, unit
from underwear.notions import anchor, fastener
from underwear.panels import BAND, BUTTON, CLOTH


def level(heights, closed, reach=6):
    """Smooth the heights of a rim over its neighbours."""
    row = np.pad(heights, reach, mode="wrap" if closed else "edge")
    return np.convolve(row, np.full(2 * reach + 1, 1 / (2 * reach + 1)), mode="valid")


class Finery(Trim):
    """Add shaped collars, stands and buttons to the ruffles, fringes and bows of the house."""

    def __init__(self, piece, block):
        super().__init__(piece, block)
        self.used = np.unique(block.faces)
        self.skin = cKDTree(block.values["points"][self.used])

    def strip(self, line, rows, free, role, swing=0):
        self.sheet(line, np.array(rows), np.asarray(free, dtype=float), role, np.zeros(len(rows)), swing)

    def lines(self, distance, keep, step):
        for values, run, closed in trace(self.piece, distance, keep):
            yield Line(values, run, closed, step)

    def settle(self, points, up, lift):
        """Set points to a height above the nearest skin that faces the same way. Return them with the normals there."""
        distance, near = self.skin.query(points, k=16)
        near = self.used[near]
        facing = np.sum(self.block.values["normal"][near] * up[:, None], axis=2)
        share = np.where(facing > 0.4, 1, 1e-6) / (0.004**2 + distance**2)
        share = (share / share.sum(axis=1, keepdims=True))[:, :, None]
        ground, up = (np.sum(share * self.block.values[key][near], axis=1) for key in ("points", "normal"))
        up = unit(up)
        return points + (lift - np.sum((points - ground) * up, axis=1))[:, None] * up, up

    def collar(self, distance, *, keep=None, lift=3, flare=0.05, role=BAND, step=0.007, taper=0.006, swing=0):
        """Lay a flat collar from a line down onto the cloth. The pattern value fall holds its depth at every point."""
        for line in self.lines(distance, keep, step):
            stride = (0.001 * line.values["fall"] * line.ends(taper))[:, None] / 6
            points, up = line.points, line.up
            rows = [points + 0.0006 * up]
            for s in np.linspace(0, 1, 7)[1:]:
                fall = np.array([0, -1.0, 0])
                points = points + stride * unit(fall - (up @ fall)[:, None] * up)
                points, up = self.settle(points, up, 0.001 * lift + flare * s * 6 * stride[:, 0])
                rows.append(points)
            self.strip(line, rows, np.linspace(0, 1, 7), role, swing)

    def stand(self, distance, height, *, keep=None, fold=0, role=BAND, step=0.008):
        """Raise a band around the throat. A fold turns it back outside like a roll neck."""
        for line in self.lines(distance, keep, step):
            axis = line.points.mean(axis=0)
            out = unit((line.points - axis) * [1, 0, 1])
            tall = 0.001 * height * line.ends(0.012) + level(line.points[:, 1], line.closed) - line.points[:, 1]
            narrow = np.column_stack((-0.42 * out[:, 0], np.ones(len(out)), np.full(len(out), -0.18)))
            profile = [(0, 2), (0.5, 3.4), (1, 3.4)]
            if fold:
                profile += [(1.04, 5.5), (0.98, 8), (0.98 - fold / 2, 9.5), (0.98 - fold, 9)]
            rows = [line.points + (up * tall)[:, None] * narrow + 0.001 * off * out - [0, 0.002, 0]
                    for up, off in profile]
            self.strip(line, rows, np.minimum(1, [up for up, _ in profile]), role)

    def button(self, x, height, scale=1.0, *, behind=False):
        """Sew a bevelled button onto the front, or onto the back."""
        face, mix = anchor(self.piece, height, x, back=behind)
        values = self.piece.values
        centre, normal = mix @ values["outer"][face], unit(mix @ values["normal"][face])
        across = unit(np.cross([0, 1, 0], normal))
        frame = np.array([across, np.cross(normal, across), normal])
        root = {key: mix @ values[key][face] for key in self.data}
        for local, faces, _ in fastener(False):
            points = centre + local @ frame * 0.001 * scale
            self.add(points, faces, BUTTON, spread(root, len(points)), np.zeros(len(points)))


def tied(piece, trim, block):
    """Close a halter with the bow of the house at the nape."""
    ties.bow(trim, role=BAND)


def buttons(places, scale=1.0, *, behind=False):
    """Sew on buttons at (millimetres beside the centre, height above the pelvis)."""
    def step(piece, trim, block):
        offset = piece.values["y"][0] - piece.values["h"][0]
        for x, height in places:
            trim.button(x, height + offset, scale, behind=behind)
    return step


def bow(x, height, scale, *, ribbons=60, depth=0.7):
    """Pin a bow with two loose ends to the front."""
    def step(piece, trim, block):
        trim.bow(x, height + piece.values["y"][0] - piece.values["h"][0], scale, ribbons=ribbons, depth=depth)
    return step


def frill(field, length, *, keep=None, **shape):
    """Gather a loose strip along a field of the pattern."""
    def step(piece, trim, block):
        v = piece.values
        trim.flounce(field(v), length, keep=None if keep is None else keep(v), **shape)
    return step


def collar(fall, *, gap=3, keep=None, **shape):
    """Turn a collar down from the neckline. Its depth is a function of the pattern."""
    def step(piece, trim, block):
        v = piece.values
        v["fall"] = np.broadcast_to(fall(v), v["neck"].shape).astype(float)
        trim.collar(v["neck"] - gap, keep=None if keep is None else keep(v), **shape)
    return step


def stand(height, *, gap=3, keep=None, **shape):
    """Raise a collar from the neckline."""
    def step(piece, trim, block):
        v = piece.values
        trim.stand(v["neck"] - gap, height, keep=None if keep is None else keep(v), **shape)
    return step


def pleats(field, length, **shape):
    """Hang an evenly pleated skirt."""
    return frill(field, length, **{"flare": 0.20, "fold": 5, "pitch": 30, "rows": 6, "step": 0.0055,
                                   "swing": 0.02, "role": CLOTH} | shape)


def sailor(v):
    """Depth of a sailor collar: narrow lapels in front and a wide square behind."""
    return 36 + 84 * fade(0.80, 0.97, v["back"])
