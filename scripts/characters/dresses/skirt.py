"""Drape a continuous skirt over the hip and knee pivots of the two MakeHuman rigs."""

import numpy as np

from complexion import fade

from .shell import strip
from .stride import weights
from .sweep import gather, godets, hemline, long_sweep, press_sides


def sample(row, angle):
    """Resample the fitted waist, including skin weights and shape offsets, in polar order."""
    x, _, z = row[:, :3].T
    azimuth = np.arctan2(x / np.ptp(x), ((z.min() + z.max()) / 2 - z) / np.ptp(z))
    order = np.argsort(azimuth)
    knots = np.r_[azimuth[order], azimuth[order[0]] + 2 * np.pi]
    point = (angle - knots[0]) % (2 * np.pi) + knots[0]
    i = np.searchsorted(knots, point, side="right") - 1
    t = ((point - knots[i]) / (knots[i + 1] - knots[i]))[:, None]
    return (1 - t) * row[order[i]] + t * row[order[(i + 1) % len(order)]]


class Skirt:
    def __init__(self, model, cut, waist):
        self.model, self.cut = model, cut
        segments = max(48, 5 * cut.folds)
        self.angle = np.linspace(0, 2 * np.pi, segments + segments % 2, endpoint=False)
        self.top = sample(waist, self.angle)
        self.waist = waist[0, 1]
        self.hip = model.joints["thigh_r"][1]
        self.length = self.waist - self.hip * cut.hem
        self.waist_depth = (waist[:, 2].min() + waist[:, 2].max()) / 2
        self.size = np.ptp(waist[:, [0, 2]], axis=0) / 2
        self.deltas = self.hip_offsets()

    def hip_offsets(self):
        """Transfer each body target from the hip surface, smoothing across the centre line."""
        model = self.model
        ids = np.unique(model.faces)
        ids = ids[abs(model.points[ids, 1] - self.hip + 0.042) < 0.06]
        x, z = np.sin(self.angle), np.cos(self.angle)
        belt = np.column_stack((0.20 * x, -0.024 - 0.126 * z))
        distance = belt[:, None] - model.points[ids][:, [0, 2]]
        influence = np.exp(-np.sum(distance**2, axis=2) / 0.0025)
        influence /= influence.sum(axis=1, keepdims=True)
        return influence @ np.column_stack([d[ids] for d in model.deltas.values()])

    def ring(self, drop, puff=0, apron=False):
        """Ease from the tailored waist to an elliptical hip before opening into the sweep."""
        model, cut, angle = self.model, self.cut, self.angle
        t = drop / self.length
        if cut.style == "heart":
            angle = godets(angle, t)
        x, z = np.sin(angle), np.cos(angle)
        height = self.waist - drop
        fall = max(0, self.hip - height + 0.035) / (self.hip * (1 - cut.hem) + 0.035)
        flare, fold = gather(cut, t, fall, angle)
        ease = fade(-0.03, self.waist - self.hip + 0.09, drop)
        seat = 0.180 + 0.25 * cut.ease
        knee = model.joints["calf_r"][1]
        sweep = (cut.width - seat) * flare
        width = self.size[0] + (seat - self.size[0]) * ease + sweep
        depth = self.size[1] + (0.113 + 0.25 * cut.ease - self.size[1]) * ease
        depth += 0.024 * fade(self.hip, self.hip - 0.20, height)
        if cut.hem > 0.60:
            extra = 0.015 if cut.style == "tennis" else 0.008
            depth += extra * fade(self.hip - 0.12, self.hip - 0.22, height)
        if cut.hem < 0.30:
            depth += long_sweep(cut, model.gender, self.hip, height, flare, fall, z)
        else:
            depth += sweep * (0.075 + 0.52 * fade(knee + 0.165, 0.17, height))
        centre = self.waist_depth + (-0.013 - self.waist_depth) * ease
        centre += (model.joints["calf_r"][2] + 0.013) * fade(self.hip, knee, height)
        centre += 0.030 * fade(knee + 0.04, knee - 0.17, height)
        fold *= 0.20 + 0.80 * fade(0.04, 0.85, fall)
        edge = hemline(cut.style, angle) + 0.28 * fold
        if cut.hem < 0.30:
            edge += 0.024 * fade(0.58, 0.93, z)
        y = height + fade(0.21, 0.97, t) * edge
        box = 0.19 * ease * (1 - 0.68 * flare)
        points = np.column_stack((x * (width + fold + puff) * (1 + box * z**2),
                                  y, centre - z * (depth + fold + puff) * (1 + box * x**2)))
        if apron:
            points[:, 2] -= 0.009 * (z > 0.49)
        press_sides(points, self.hip, model.gender, cut.hem)
        fitted = self.top.copy()
        fit = fade(0, 0.155, drop)
        fitted[:, :3] = points + (self.top[:, :3] - np.column_stack((
            x * self.size[0], self.top[:, 1], self.waist_depth - z * self.size[1]))) * (1 - fit)
        fitted[:, 3:15] += (self.deltas - fitted[:, 3:15]) * ease
        fitted[:, 3:15] *= 1 - 0.67 * fade(0.23, 1, t)
        fitted[:, 15:] += (weights(model, points, cut, lined=True) - fitted[:, 15:]) * fade(0, 0.095, drop)
        return fitted

    def sew(self, shell, waist, finish=None):
        """Close the panels, allowing a garment to shape the finished skirt after weighting."""
        rows = []
        for drop, trim, puff in bands(self.cut.style, self.length):
            apron = self.cut.style == "dirndl" and 0.056 < drop <= self.length - 0.081
            row = self.ring(drop, puff, apron)
            if finish:
                finish(self.model, self.cut, row)
            ids = shell.add(row)
            if not rows:
                shell.sew(waist, ids[::-1])
            elif self.cut.style == "heart" and drop > 0.62 * self.length and not trim:
                insert = np.isin(np.arange(len(ids)) % 6, (2, 3))
                shell.panel(strip(rows[-1], ids), np.repeat(insert.astype(int), 2)[:, None])
            elif apron:
                front = np.cos(self.angle + np.pi / len(ids))
                colour = np.where(front > 0.55, 1, 0)
                seam = (front > 0.46) & ((front <= 0.55) | (drop > self.length - 0.09))
                shell.panel(strip(rows[-1], ids), np.repeat(np.where(seam, 2, colour), 2)[:, None])
            else:
                shell.band(rows[-1], ids, trim)
            rows.append(ids)
        return rows


def bands(style, length):
    """Place actual seam and hem rows, with regular subdivisions through each bending zone."""
    belt = {"aline": 0.030, "wrap": 0.045, "shirt": 0.031, "sailor": 0.033, "ball": 0.023,
            "punk": 0.051, "dirndl": 0.041, "cabana": 0.030, "revers": 0.038}
    hems = {
        "tennis": [(0.036, 0), (0.027, 1), (0.020, 0), (0.014, 1), (0, 0)],
        "sailor": [(0.055, 0), (0.040, 1), (0.028, 0), (0.022, 1), (0, 0)],
        "sundress": [(0.047, 0), (0, 3)],
        "tiered": [(0.039, 0), (0, 3)],
        "ball": [(0.073, 0), (0.068, 2), (0, 3)],
        "kaftan": [(0.069, 0), (0.061, 2), (0.054, 0), (0.010, 1), (0, 2)],
        "knit": [(0.055, 0), (0.050, 2), (0, 1)],
        "polo": [(0.024, 0), (0.014, 1), (0, 0)],
        "gothic": [(0.092, 0), (0.085, 2), (0.067, 0), (0, 3)],
        "punk": [(0.032, 0), (0.025, 2), (0, 0)],
        "dirndl": [(0.041, 0), (0.032, 1), (0.019, 0), (0, 3)],
        "fan": [(0.058, 0), (0.013, 1), (0, 2)],
        "heart": [(0.019, 0), (0, 2)],
        "cabana": [(0.047, 0), (0.041, 2), (0.018, 0), (0, 1)],
        "ruche": [(0.105, 0), (0.092, 2), (0.028, 0), (0, 3)],
        "revers": [(0.024, 0), (0.018, 2), (0, 0)],
    }
    details = []
    if style in belt:
        details.extend([(0.015, 0, 0.003), (0.015 + belt[style], 1, 0.004)])
    if style == "tiered":
        for seam in (0.34, 0.66):
            details.extend([(length * seam, 0, 0.004), (length * seam + 0.014, 1, 0.010)])
    if style == "dirndl":
        details.extend([(length - 0.095, 0, 0), (length - 0.081, 0, 0)])
    if style == "heart":
        details.append((0.62 * length, 0, 0))
    hem = hems.get(style, [(0.014, 0), (0.008, 2), (0, 0)])
    details.extend((length - h, trim, 0) for h, trim in hem)
    previous = 0
    for end, trim, puff in details:
        steps = 1 if trim else max(1, round((end - previous) / 0.041))
        for i in range(1, steps):
            yield previous + (end - previous) * i / steps, trim, 0
        yield end, trim, puff
        previous = end
