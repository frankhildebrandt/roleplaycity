"""Lay out each train, slit, flounce and border on the shared skirt block."""

import numpy as np

from complexion import fade


# Remaining length in metres and the fabric of the band just above that row.
HEMS = {
    "dawn": ((0.011, 0), (0, 1)),
    "registry": ((0.021, 0), (0.015, 2), (0, 0)),
    "swan": ((0.078, 0), (0.071, 1), (0, 3)),
    "pleats": ((0.037, 0), (0.008, 1), (0, 2)),
    "siren": ((0.055, 0), (0, 3)),
    "flame": ((0.014, 0), (0, 1)),
    "garden": ((0.088, 0), (0.078, 2), (0, 3)),
    "pearl": ((0.058, 0), (0.012, 3), (0, 1)),
    "cloud": ((0.068, 0), (0, 3)),
    "plume": ((0.052, 0), (0.012, 1), (0, 4)),
    "confetti": ((0.035, 0), (0, 3)),
    "midnight": ((0.029, 0), (0.019, 1), (0, 3)),
    "shards": ((0.021, 0), (0, 2)),
    "storm": ((0.044, 0), (0, 3)),
    "lily": ((0.054, 0), (0.008, 3), (0, 4)),
    "eclipse": ((0.091, 0), (0.077, 4), (0.014, 1), (0, 4)),
    "ruff": ((0.112, 0), (0.106, 2), (0.027, 3), (0, 1)),
    "blossom": ((0.046, 0), (0.004, 3), (0, 2)),
    "weave": ((0.036, 0), (0.027, 1), (0.010, 0), (0, 1)),
    "wings": ((0.028, 0), (0.019, 4), (0, 2)),
}


def courses(style, length):
    """Turn each flounce under its own lower edge, then start the next gathered panel."""
    seams = [(0.011, 0, 0.001)]
    belt = {"registry": 0.033, "swan": 0.026, "garden": 0.046, "cloud": 0.057, "confetti": 0.035}
    if style in belt:
        seams.append((0.011 + belt[style], 1, 0.003))
    if style in ("siren", "plume"):
        seams.append((0.60 * length, 0, 0))
    tiers = {"garden": (0.65,), "pearl": (0.49, 0.76), "cloud": (0.39, 0.54, 0.69, 0.84),
             "confetti": (0.84,), "blossom": (0.76,), "storm": (0.46, 0.70)}
    for t in tiers.get(style, ()):
        end = length * t
        width = 0.029 if style == "confetti" else 0.052
        seams.extend(((end - width, 0, width * 0.62), (end, 3, width),
                      (end + 0.008, 1, 0.002)))
    seams.extend((length - h, trim, 0) for h, trim in HEMS[style])
    start = 0
    for end, trim, puff in seams:
        steps = 1 if trim else max(1, round((end - start) / 0.041))
        for i in range(1, steps):
            yield start + i * (end - start) / steps, 0, 0
        yield end, trim, puff
        start = end


def bias(style, a):
    """Amount taken up along each fold, measured from the uncut hem."""
    x, front = np.sin(a), np.cos(a)
    if style == "registry":
        return 0.086 * np.maximum(0, np.cos(a + 0.55))**6
    if style == "pleats":
        return 0.096 * (1 + x) + 0.018 * np.sin(3 * a)
    if style == "flame":
        return 0.362 * np.maximum(0, np.cos(a - np.pi / 6))**9 + 0.055 * (1 + x)
    if style == "plume":
        return 0.404 * fade(-0.2, 0.93, front) + 0.019 * (1 - np.cos(a * 7))
    if style == "midnight":
        return 0.042 * (1 - x) * fade(-0.48, 0.64, front)
    if style == "shards":
        return 0.098 * (1 - x) + 0.152 * np.arccos(np.cos(10 * a)) / np.pi
    if style == "storm":
        return 0.132 * (1 + np.sin(a + 0.41))
    if style == "lily":
        return 0.095 * (1 + np.cos(6 * a)) + 0.087 * (1 + front)
    if style == "eclipse":
        return 0.125 * (1 - np.abs(x)) * np.maximum(0, front)
    if style == "weave":
        return 0.103 * (1 - x) + 0.271 * np.maximum(0, np.cos(a + 0.65))**7
    if style == "wings":
        return 0.077 * (1 + front) + 0.134 * x**4
    return np.zeros_like(a)
