"""Pleats, asymmetric hemlines and the room each skirt needs around a moving figure."""

import numpy as np

from complexion import fade


def gather(cut, t, fall, angle):
    """Measure pleats from the waist, and open the silhouette continuously below the hip."""
    wave = angle * cut.folds
    roll = 0.38 * np.sin(angle * 3 + t * 1.8)
    flare, fold = fall**1.15, np.cos(wave + roll) * t
    if cut.style == "aline":
        flare = fall
    elif cut.style == "sheath":
        flare = 0.77 * fade(0, 0.88, fall)
    elif cut.style == "evening":
        flare = 0.26 * fall + 0.74 * fade(0.57, 1.01, fall)
        fold *= fade(0.38, 0.96, t)
    elif cut.style == "tiered":
        level = fade(0.34, 0.38, t) + fade(0.66, 0.70, t)
        flare = 0.77 * fall + 0.115 * level
        fold = np.cos(wave + roll + 1.25 * level) * (0.62 + 0.19 * level) * fade(0, 0.32, t)
    elif cut.style in ("tennis", "sailor"):
        flare = fall**1.62
        fold = (np.cos(wave) + 0.33 * np.sin(2 * wave)) * fade(0.28, 1, t)
    elif cut.style == "ball":
        flare = fall**0.98
        fold *= 1.3 - 0.30 * t
    elif cut.style == "cocktail":
        flare = fall**1.45
    elif cut.style == "gothic":
        flare = fall**1.95
        fold = np.sin(wave + 1.8 * t) * t**1.4
    elif cut.style == "punk":
        flare = fall**1.55
        fold = np.cos(wave + 2.4 * t) * fade(0.38, 0.92, t)
    elif cut.style == "fan":
        flare = fall**1.25 * (0.90 + 0.27 * np.sin(angle))
        fold = np.cos(wave - 2.7 * t) * t
    elif cut.style == "heart":
        godet = fade(0.54, 1.02, fall)
        flare = 0.19 * fall + godet * (0.81 - 0.14 * np.cos(angle))
        fold = -np.cos(wave) * godet
    elif cut.style == "cabana":
        flare = fall**1.48
        fold = np.tanh(2.2 * np.cos(wave)) * fade(0.24, 0.85, t)
    elif cut.style == "ruche":
        flare = 0.45 * fall + 0.55 * fall**1.6
        fold = np.cos(wave - 0.85 * np.sin(angle)) * np.sqrt(t)
    return flare, cut.ripple * fold


def press_sides(points, hip, gender, hem):
    """Let the folds give locally where the fingers rest, keeping the back of the skirt full."""
    x, y, z = points.T
    reach = 0.217 if gender == "male" else 0.122
    release = min(reach + 0.363, hip * (1 - hem) + 0.012)
    palm = fade(-0.045, 0.085, hip - y) * fade(release, reach - 0.015, hip - y)
    side = fade(-0.184 if hem < 0.30 else -0.155, -0.087, z) * fade(0.036, -0.003, z)
    room = np.maximum(0, abs(x) - 0.152) * fade(0.15, 0.190, abs(x))
    x -= np.sign(x) * room * palm * side * 0.92
    x += 0.075 * x * palm * fade(0.012, 0.057, z)


def hemline(style, angle):
    """Bias cuts, shirttails, raised sides, and the longer back of the formal dresses."""
    if style == "wrap":
        return 0.038 * np.sin(angle) + 0.019 * np.cos(2 * angle - 0.5)
    if style == "cocktail":
        return 0.052 * np.sin(angle + 0.3)
    if style in ("shirt", "polo", "kaftan"):
        lift = {"shirt": 0.046, "polo": 0.022, "kaftan": 0.041}[style]
        return lift * np.sin(angle)**6
    if style in ("ball", "evening"):
        return 0.034 * np.cos(angle)
    if style == "gothic":
        return 0.111 * np.cos(angle) + 0.018 * np.cos(6 * angle)
    if style == "punk":
        return 0.038 * np.sin(angle) + 0.008 * np.cos(5 * angle)
    if style == "fan":
        return 0.112 * np.sin(angle - 0.6) + 0.032 * np.cos(3 * angle)
    if style == "heart":
        return 0.022 * np.cos(angle) - 0.026 * np.maximum(0, -np.cos(angle))**4
    if style == "ruche":
        return 0.038 * np.sin(angle + 0.3) - 0.023 * np.cos(2 * angle)
    if style == "revers":
        return 0.036 * np.sin(angle)**8
    return 0


def hem_at(rim, x):
    """Interpolate the finished front edge for the turned lining, button placket and wrap."""
    edge = rim[rim[:, 2] < -0.035]
    edge = edge[edge[:, 0].argsort()]
    return np.interp(x, edge[:, 0], edge[:, 1])


def godets(angle, t):
    """Open the two edges flanking each sixth vertex from a single dart into a wide satin wedge."""
    step = np.arange(len(angle)) % 6 - 3
    spread = 0.19 * np.clip((t - 0.62) / 0.38, 0, 1) - 0.116
    return angle + np.where(abs(step) == 1, step * spread * fade(0.48, 0.62, t), 0)


def long_sweep(cut, gender, hip, height, flare, fall, z):
    """Leave room for the swinging ankle, turning the front in slightly below the widest row."""
    front = fade(-0.50, 0.87, z)
    rear = (0.240 + 0.15 * cut.width) * (0.85 * flare + 0.15 * fall)
    reach = max(0, (hip - height) / (hip - 0.285))
    swing = reach**2.45 * (2.95 - 1.95 * reach)
    release = 0.382 if gender == "male" else 0.320
    if cut.style == "gothic":
        release -= 0.062
    forward = release * (0.15 * flare + 0.85 * swing)
    return rear * (1 - front) + forward * front
