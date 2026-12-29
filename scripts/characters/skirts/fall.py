"""Hang each gore from the fitted waist, leaving moving knees to the pose shader."""

import numpy as np

from complexion import fade
from dresses.skirt import Skirt
from dresses.stride import weights
from dresses.sweep import gather, godets, hemline
from packs import coarse

from .profiles import point_phase, shape


def folds(cut, angle, t, fall):
    """Release pressed pleats below the yoke and gather soft folds into the bias seams."""
    style = cut.style
    flare, fold = gather(cut, t, fall, angle)
    if style in ("heart", "evening", "tiered", "tennis", "fan"):
        return flare, fold
    phase = angle * cut.folds
    if style == "voltage":
        apron = fade(0.52, 0.80, np.cos(angle - 0.12))
        pleat = np.cos(phase) + 0.44 * np.sin(2 * phase)
        return fall**1.25, cut.ripple * pleat * (1 - apron) * fade(0.15, 0.73, t)
    if style == "swing":
        bias = 0.65 * np.sin(angle * 2 - t) + 1.04 * t
        wave = np.cos(phase + bias) - 0.14 * np.cos(2 * (phase + bias))
        return fall**1.45, cut.ripple * wave * fade(0.18, 1.02, t)
    if style in ("kilt", "pleats"):
        wave = np.cos(phase) + 0.46 * np.sin(2 * phase)
        return flare, cut.ripple * wave * fade(0.23, 0.87, t)
    bias = 0.54 * np.sin(3 * angle + 1.3 * t) + 0.31 * np.cos(5 * angle - t)
    if style == "points":
        bias += 0.7 * np.sin(2 * point_phase(angle)) * t
    if style == "tulip":
        bias += 2.4 * (1 - t) * np.maximum(0, np.cos(angle - 0.54))
        flare = fade(0.42, 1, t)
    phase += bias
    wave = np.cos(phase) - 0.20 * np.cos(2 * phase)
    depth = cut.ripple * (1 + 0.24 * np.cos(3 * angle + 0.7)) * fade(0.12, 0.98, t)
    return flare, depth * wave


def knee_room(cut, sweep, drop, front):
    """Clear the shin and calf inside the folds without spreading the side seams."""
    reach = 0.67 * sweep
    if cut.style in ("points", "pleats", "buttons"):
        reach += cut.ripple * fade(0.17, 0.47, drop) * (0.7 - 0.3 * front)
    return reach


class Fall(Skirt):
    """Use the dress block's waist, pivots and morph samples without its swept train."""

    def ring(self, drop):
        """Fit each row before skinning. Snap only the four panel morphs to a 1/65536 m grid."""
        cut, model = self.cut, self.model
        t = drop / self.length
        angle, deltas = self.angle, self.deltas
        if cut.style == "heart":
            angle = godets(angle, t)
            deltas = np.column_stack([np.interp(angle, self.angle, d) for d in deltas.T])
        x, z = np.sin(angle), np.cos(angle)
        fall = max(0, drop - 0.075) / (self.length - 0.075)
        flare, fold = folds(cut, angle, t, fall)
        male = model.gender == "male"
        seat = 0.191 + cut.ease
        sweep = (cut.width - seat) * flare
        width = seat + (0.012 if male else 0)
        depth = 0.128 + cut.ease
        centre = -0.022 if male else -0.032
        reach = knee_room(cut, sweep, drop, z)
        if cut.style == "tulip":
            width += 0.006 * (1 - flare)
        box = 0.31 * (1 - 0.75 * np.maximum(0, sweep) / 0.19)
        fit = 1 - max(0, 1 - drop / (0.215 if male else 0.185))**1.7
        edge = hemline(cut.style, angle) + 0.30 * fold
        row = self.top.copy()
        row[:, 0] += (x * width * (1 + box * z**2) - row[:, 0]) * fit + x * (sweep + fold)
        row[:, 1] = self.waist - drop + fade(0.22, 1, t) * edge
        row[:, 2] += (centre - z * depth * (1 + box * x**2) - row[:, 2]) * fit - z * (reach + fold)
        row[:, 2] -= (0.019 if male else 0.009) * fade(0, 0.18, drop) * np.maximum(0, z)
        shape(self, row, t)
        row[:, 3:15] += (deltas - row[:, 3:15]) * fit
        row[:, 3:15] = coarse(row[:, 3:15] * (1 - 0.30 * fade(0.15, 0.65, drop)), 16)
        support = weights(model, row[:, :3], cut, lined=True)
        row[:, 15:] += (support - row[:, 15:]) * fade(0, 0.095, drop)
        return row
