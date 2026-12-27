"""Face-local material weights, evaluated once before any shape changes."""

import numpy as np


def fade(a, b, values):
    t = np.clip((values - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def masks(body, adult, gender):
    """Keep the beard, warm regions and reflectance attached to the same skin vertices."""
    eyes = sorted(body.groups["joint-l-eye"] | body.groups["joint-r-eye"])
    x, y, z = (adult - adult[eyes].mean(axis=0)).T
    x = abs(x)
    depth = -y * (1.0 if gender == "male" else 1.15)
    front = fade(-0.74, -0.5, z) * fade(1.40, 1.10, depth) * fade(0.75, 0.63, x)
    lip = fade(0.55, 0.59, depth) * fade(0.66 + x * 0.18, 0.61 + x * 0.18, depth) * fade(0.32, 0.23, x)
    jaw = fade(0.57, 0.73, depth + 0.5 * (x - 0.37) + 0.27 * np.maximum(0, -z))
    jaw *= fade(0.79, 0.91, depth + 0.15 * x) + fade(0.24, 0.34, x)

    def zone(cx, cy, width, height):
        return np.exp(-((x - cx) / width)**2 - ((depth - cy) / height)**2)

    cheek = zone(0.42, 0.28, 0.23, 0.21)
    nose = zone(0, 0.38, 0.16, 0.16)
    ears = fade(0.59, 0.73, x) * fade(-1.3, -0.9, z) * zone(0.76, 0.2, 0.24, 0.42)
    warmth = np.clip((cheek + nose * 0.76) * front + ears, 0, 1)
    lips = fade(0.25, 0.16, x) * fade(0.086, 0.039, abs(depth - 0.708)) * fade(0.1, 0.23, z)
    sheen = zone(0, -0.32, 0.47, 0.29) + zone(0, 0.18, 0.15, 0.34) + 0.53 * cheek
    sheen += 0.53 * nose + 0.42 * zone(0, 0.99, 0.20, 0.15)
    detail = np.column_stack((np.minimum(1, jaw) * front, lip * front, warmth))
    return detail, np.column_stack((np.minimum(1, sheen) * front, lips))
