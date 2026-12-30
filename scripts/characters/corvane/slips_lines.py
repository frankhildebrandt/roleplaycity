"""Waist and leg lines for briefs. Each function returns a distance in millimetres that is positive on the cloth."""

import numpy as np

from complexion import fade


def ease(share, power, start=0.05):
    """Raise a share to a power without the steep first step of a small exponent."""
    low = start**power
    return ((share + start)**power - low) / ((1 + start)**power - low)


def lateral(v, outer):
    """Measure sideways from the centre. The angle takes over at the hip, so that bumps of the thigh do not count."""
    x = abs(v["x"])
    hip = fade(0.50, 1, np.sin(v["round"] / 150)) * fade(45, 125, x)
    return x + hip * (outer - x)


def leg(side, front=1.0, back=0.5, seat=24):
    """Raise the leg to a height at the hip. An exponent above one hollows the panel, below one it fills it out."""
    outer = np.interp(side, [-60, 60], [190, 164])

    def line(v):
        x, y, rear = lateral(v, outer), v["y"], v["back"]
        beyond = 3 * np.maximum(0, y - side)
        ahead = ease(np.clip((y + 98) / (side + 98), 0, 1), front)
        behind = ease(np.clip((y + 103) / (side + 103), 0, 1), back)
        bib = np.interp(y, [-135, -98], [24, 39]) + ahead * (outer - 39)
        rump = np.interp(y, [-125, -103], [14, seat]) + behind * (outer - seat)
        return np.minimum(y + 131 - 12 * rear, bib + rear * (rump - bib) + beyond - x)
    return line


def level(outside, inside=-133):
    """Lead the leg almost straight around the thigh."""
    def line(v):
        rise = fade(24, 150, abs(v["x"]))
        return v["y"] - inside - rise * (outside - inside)
    return line


def waist(hip, front=None, back=None, width=140):
    """Dip the waist evenly towards both centres."""
    ahead, behind = (hip if centre is None else centre for centre in (front, back))

    def line(v):
        middle = ahead + v["back"] * (behind - ahead)
        return hip + (middle - hip) * fade(width, 0, abs(v["x"])) - v["y"]
    return line


def vee(hip, front, back, width=140):
    """Run the waist in straight lines to a point at both centres."""
    def line(v):
        middle = front + v["back"] * (back - front)
        return hip + (middle - hip) * np.maximum(0, 1 - abs(v["x"]) / width) - v["y"]
    return line


def slope(hip, tilt):
    """Lead the waist higher on one hip than on the other."""
    return lambda v: hip + tilt * v["x"] - v["y"]


def sweetheart(hip, front, back):
    """Round the front waist into both halves of a heart."""
    base = waist(hip, front, back)

    def line(v):
        x = abs(v["x"])
        return base(v) + (1 - v["back"]) * (15 * np.exp(-((x - 52) / 33)**2) - 24 * np.exp(-(x / 25)**2))
    return line


def scalloped(base, depth, count):
    """Turn a waist into arches. The count covers the whole circumference."""
    return lambda v: base(v) - depth * (1 - abs(np.cos(count * v["round"] / 300)))


def wavy(base, depth, pitch):
    """Let a leg line swing gently on its way from the crotch over the hip."""
    def line(v):
        climb = abs(v["x"]) + 0.8 * v["y"] - 0.8 * abs(v["side"])
        return base(v) - depth * (1 - np.cos(2 * np.pi * climb / pitch)) * fade(-92, -70, v["y"])
    return line


def notched(base, height, width):
    """Cut a rounded notch into the leg at the hip seam."""
    return lambda v: base(v) - height * np.exp(-(v["side"] / width)**2) * fade(80, 120, abs(v["x"]))
