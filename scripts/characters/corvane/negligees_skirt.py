"""Hang a skirt of any silhouette from a level seam, with slits, wrapped fronts and uneven hems."""

import numpy as np
from scipy.interpolate import PchipInterpolator

from complexion import fade
from dresses.bindings import shifted
from dresses.contour import contour
from dresses.movement import clear_hands
from dresses.shell import loops, strip, unit
from dresses.skirt import Skirt, sample
from dresses.stride import weights
from dresses.sweep import press_sides
from gltf import normals
from underwear.panels import CLOTH, LACE, STITCH

HEM = 7
STEP = 0.038


class Drape(Skirt):
    """Return the finished cloth for any direction in radians, 0 at the front, and any drop below the seam."""

    def __init__(self, model, gown, seam):
        super().__init__(model, gown, seam)
        self.seam = seam
        self.flare = PchipInterpolator(*np.array(gown.flare).T)

    def level(self, height):
        """Count from the seam at 0 over the hip at 1 to the hem at 2."""
        low = self.hip * self.cut.hem
        above = 1 - (height - self.hip) / (self.waist - self.hip)
        return np.where(height > self.hip, above, 1 + (self.hip - height) / (self.hip - low)).clip(0, 2.1)

    def folds(self, angle, s):
        """Let soft folds wander and keep pleats regular."""
        cut = self.cut
        wave = angle * cut.folds
        if cut.pleat:
            fold = np.tanh(2.4 * np.cos(wave))
        else:
            fold = np.cos(wave + 0.45 * np.sin(3 * angle + 0.9 * s) + 0.3 * np.sin(angle))
        return cut.ripple * fold * fade(cut.start, cut.start + 0.8, s) * (0.55 + 0.45 * fade(0.8, 2, s))

    def outline(self, angle, height, s, sweep):
        """Place each point around the hips and legs before the cloth meets the seam."""
        model, cut = self.model, self.cut
        x, z = np.sin(angle), np.cos(angle)
        fold = self.folds(angle, s)
        ease = fade(-0.03, self.waist - self.hip + 0.09, self.waist - height)
        knee = model.joints["calf_r"]
        width = self.size[0] + (0.182 - self.size[0]) * ease + sweep + fold
        depth = self.size[1] + (0.114 - self.size[1]) * ease + 0.024 * fade(self.hip, self.hip - 0.20, height)
        depth += cut.round * sweep + fold
        centre = self.waist_depth + (-0.013 - self.waist_depth) * ease
        centre += (knee[2] + 0.013) * fade(self.hip, knee[1], height)
        centre += 0.030 * fade(knee[1] + 0.04, knee[1] - 0.17, height)
        box = 0.19 * ease * (1 - 0.68 * np.clip(sweep / 0.2, 0, 1))
        points = np.column_stack((x * width * (1 + box * z**2), height, centre - z * depth * (1 + box * x**2)))
        points[:, 2] += cut.train * fade(1.25, 2, s) * np.maximum(0, -z)**1.5
        self.clear(points, sweep)
        return points

    def clear(self, points, sweep):
        """Give way to hands and legs. A narrow skirt hangs clear of the hands on its own."""
        pressed = points.copy()
        press_sides(pressed, self.hip, self.model.gender, self.cut.hem)
        clear_hands(pressed, self.hip, self.model.gender, 0.014)
        points += (pressed - points) * fade(0, 0.05, sweep)[:, None]
        contour(self.model).clear(points)

    def surface(self, angle, drop, lift=0):
        """Follow the body to the hips, open into the sweep below and carry weights and body shapes along."""
        angle, drop = np.broadcast_arrays(np.asarray(angle, float), drop)
        x, z = np.sin(angle), np.cos(angle)
        top = sample(self.seam, angle)
        height = self.waist - drop
        s = self.level(height)
        sweep = self.flare(np.minimum(s, 2))
        points = sum(share * self.outline(angle + turn, height, s, sweep)
                     for turn, share in ((-0.07, 0.25), (0, 0.5), (0.07, 0.25)))
        row = top.copy()
        rest = np.column_stack((x * self.size[0], top[:, 1], self.waist_depth - z * self.size[1]))
        row[:, :3] = points + (top[:, :3] - rest) * (1 - fade(0, 0.155, drop))[:, None]
        turn = np.append(self.angle, 2 * np.pi)
        deltas = np.column_stack([np.interp(angle % (2 * np.pi), turn, np.append(d, d[0])) for d in self.deltas.T])
        ease = fade(-0.03, self.waist - self.hip + 0.09, drop)[:, None]
        row[:, 3:15] += (deltas - row[:, 3:15]) * ease
        row[:, 3:15] *= 1 - 0.67 * fade(0.23, 1, drop / self.length)[:, None]
        row[:, 15:] += (weights(self.model, row[:, :3], self.cut, lined=True) - row[:, 15:]) * fade(0, 0.095, drop)[:, None]
        contour(self.model).clear(row[:, :3], 0.006)
        row[:, :3] += np.asarray(lift)[..., None] * unit(np.column_stack((x, np.zeros_like(x), -z)))
        return row

    def reach(self, angle):
        """Measure the length of the cloth down to its own hem."""
        return self.length - self.cut.edge(angle)

    def rows(self):
        """Yield the drop of every row at every column with the material above it."""
        belt = 0.001 * self.cut.belt[-1][0] if self.cut.belt else 0
        border = [(0.001 * mm, role) for mm, role in self.cut.border]
        lower = border[0][0] if border else 0
        end = lambda angle: self.reach(angle) - lower
        for mm, role in self.cut.belt:
            yield (lambda angle, d=0.001 * mm: np.full_like(angle, d)), role
        lapped = any(spread < 0 for _, _, spread in self.cut.slits)
        for drop in (0.004, 0.018) if lapped else (0.004,) if self.cut.gores and not belt else ():
            yield (lambda angle, d=drop: np.full_like(angle, d)), CLOTH
            belt = drop
        steps = max(4, round((self.length - belt - lower) / STEP))
        for i in range(1, steps + 1):
            yield (lambda angle, t=i / steps: belt + (end(angle) - belt) * t), CLOTH
        for (_, role), (low, _) in zip(border, border[1:] + [(0, None)]):
            yield (lambda angle, d=low: self.reach(angle) - d), role


class Slit:
    """Part the cloth at one column below a level. A negative spread laps the edges over each other."""

    def __init__(self, angle, top, spread):
        self.at, self.top, self.spread = angle % (2 * np.pi), top, spread

    def shift(self, angle, side, s):
        """Turn the neighbouring cloth aside and lift the upper lap."""
        away = (angle - self.at + np.pi) % (2 * np.pi) - np.pi
        side = np.where(abs(away) < 1e-6, side, np.sign(away))
        grow = fade(self.top, self.top + (0.07 if self.spread < 0 else 1.1), s)
        near = np.exp(-(away / 0.55)**2)
        lap = 0.007 * grow * near * (side > 0) if self.spread < 0 else 0
        return side * self.spread * grow * near, lap


def columns(drape, slits):
    """Spread the columns evenly and move the nearest one onto each slit."""
    count = max(drape.cut.columns, 5 * drape.cut.folds)
    angle = np.linspace(0, 2 * np.pi, count, endpoint=False)
    marks = {}
    for slit in slits:
        j = abs((angle - slit.at + np.pi) % (2 * np.pi) - np.pi).argmin()
        angle[j], marks[j] = slit.at, slit
    return angle, marks


def sew(shell, model, waist, gown):
    """Sew the rows below the seam and turn every open edge. Return the drape for the trims."""
    drape = Drape(model, gown, shell.rows[0][waist])
    slits = [Slit(*row) for row in gown.slits]
    angle, marks = columns(drape, slits)
    previous, first = None, len(shell.faces)
    for drop, role in drape.rows():
        s = drape.level(drape.waist - drop(angle))
        moved, raised = angle.copy(), np.zeros_like(angle)
        twin, over = angle.copy(), np.zeros_like(angle)
        for slit in slits:
            for turned, lift, side in ((moved, raised, -1), (twin, over, 1)):
                shift, lap = slit.shift(angle, side, s) if previous else (0, 0)
                turned += shift
                lift += lap
        left = shell.add(drape.surface(moved, drop(angle), raised))
        right = left.copy()
        for j, slit in marks.items():
            if previous and s[j] > slit.top + 1e-6:
                right[j], = shell.add(drape.surface(twin[[j]], drop(angle[[j]]), over[[j]]))
        if previous is None:
            shell.sew(waist, left[::-1])
        else:
            quilt(shell, previous, (left, right), role, gown.gores, angle)
        previous = left, right
    finish_edges(shell, np.vstack(shell.faces[first:]), previous)
    return drape


def quilt(shell, upper, lower, role, gores, angle):
    """Join two rows. Every column hangs from its right copy to the left copy of its neighbour."""
    a, b = upper[1], np.roll(upper[0], -1)
    c, d = lower[1], np.roll(lower[0], -1)
    faces = np.stack((a, b, c, b, d, c), axis=1).reshape(-1, 3)
    trim = np.full(len(faces), role)
    if gores is not None and role == CLOTH:
        trim = np.repeat(gores(angle + np.pi / len(angle)), 2)
    trim = np.repeat(trim[:, None], 3, axis=1)
    if role == LACE:
        trim = np.where(np.isin(faces, np.concatenate(upper)), 5, 3)
    shell.panel(faces, trim)


def finish_edges(shell, faces, last):
    """Fold the hem and the edges of the slits to the inside."""
    values = np.vstack(shell.rows)
    ring = max(loops(faces), key=lambda ids: np.isin(ids, np.concatenate(last)).sum())[::-1]
    smooth = normals(values[:, :3], faces)[ring]
    tangent = unit(np.roll(values[ring, :3], -1, axis=0) - np.roll(values[ring, :3], 1, axis=0))
    into = unit(np.cross(tangent, smooth))
    fold = shifted(values[ring], 0.007 * into - 0.0035 * smooth)
    inner = shell.add(fold)
    low = np.isin(ring, np.concatenate(last))
    shell.panel(strip(ring, inner), np.where(low & np.roll(low, -1), HEM, STITCH).repeat(2)[:, None])
