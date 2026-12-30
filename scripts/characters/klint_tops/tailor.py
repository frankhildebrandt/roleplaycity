"""Shape inlaid panels and hems on the weighted block before attaching hardware."""

import numpy as np

from complexion import fade
from needlework import FACING
from underwear.panels import BAND, STITCH
from underwear.shifts import INSERT


def yoke(depth, slope, role=FACING, *, rise=0):
    """Join the shoulder panel to the sleeves and carry its piping across the back."""
    def insert(piece):
        v = piece.values
        v["yoke"] = -v["y"] - depth + slope * abs(v["x"]) + rise * v["back"]
        piece.seam(v["yoke"], 5, BAND)
        piece.cut(v["yoke"], role)
    return insert


def flank(bust, waist, hip, role=INSERT):
    """Ease a pair of curved side panels over the ribs into a separate hem width."""
    def insert(piece):
        v = piece.values
        width = np.interp(-v["y"], [-30, 130, 270, 450], [181, bust, waist, hip])
        v["side"] = width - abs(v["x"])
        piece.seam(v["side"], 6)
        piece.cut(v["side"], role)
    return insert


def sash(level, angle, width, role=BAND):
    """Follow a diagonal band around the waist, cutting both edges even where one triangle spans them."""
    def insert(piece):
        v = piece.values
        across = -v["y"] - level - angle * v["x"]
        piece.seam(np.where(abs(v["x"]) < 201, across, 1000), width, role)
    return insert


def flare(count, radius, length, slant=0):
    """Open radial gores from a fitted waist and turn their ends into a shaped hem."""
    def insert(piece):
        v = piece.values
        x, _, z = piece.points.T
        angle = np.arctan2(x, -z - 0.032)
        wave = np.cos(count * angle)
        skirt = fade(151, 0, v["hem"]) * fade(227, 170, abs(v["x"]))
        offset = 0.001 * radius * (1 + 0.34 * wave) * skirt
        v["outer"][:, 0] += offset * np.sin(angle)
        v["outer"][:, 2] -= offset * np.cos(angle)
        v["outer"][:, 1] -= 0.001 * skirt * (length + slant * np.sin(angle) + 4 * wave)
        piece.seam(v["hem"] - 128, 16, STITCH)
    return insert


def raglan(reach, slope, role=BAND):
    """Cut from the neck to the underarm, leaving the central print uninterrupted."""
    def insert(piece):
        v = piece.values
        v["raglan"] = reach - abs(v["x"]) - slope * v["y"]
        piece.seam(v["raglan"], 8, STITCH)
        piece.cut(v["raglan"], role)
    return insert
