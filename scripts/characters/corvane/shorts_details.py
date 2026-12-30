"""Sew flies, pockets, plackets, cuffs and other fittings onto one pair of shorts."""

import numpy as np

from complexion import fade
from corvane.shorts_cloth import smooth_max
from corvane.shorts_panels import front, side_line, outside, oval, contour, ribs
from underwear.panels import BAND, CLOTH, LACE, LEGS, STITCH


def fly_y(cloth):
    """Tape the inverted Y of the classic men's front, with its opening on one side."""
    for sign in (-1, 1):
        cloth.seam(cloth.x + sign * 0.75 * np.maximum(0, -28 - cloth.y), 9, BAND,
                   np.minimum(front(cloth), 0.02 * (cloth.y + 112)))
    cloth.seam(cloth.x - 36 + 0.0026 * np.maximum(0, 40 - cloth.y)**2, 3, STITCH,
               np.minimum(front(cloth), 0.02 * (cloth.y + 92)))


def fly_across(cloth):
    """Open the front with one horizontal slot between two curved seams."""
    contour(58)(cloth)
    cloth.refine(9, lambda c: np.minimum(50 - c.ax, 14 - abs(c.y - 14)) - 90 * c.back)
    cloth.store("slot", np.maximum(abs(cloth.y + 0.12 * cloth.x - 14) - 5, cloth.ax - 40) + 200 * cloth.back)
    cloth.piece.cut(cloth.v["slot"], BAND)


def fly_wrap(*, side=1, role=BAND):
    """Lap one front over the other on a diagonal line down to the opposite leg."""
    def sew(cloth):
        cloth.lap(side * cloth.x - 0.62 * (cloth.y - 10) + 14 + 500 * fade(0.35, 0.6, cloth.back), 2.4)
        cloth.piece.seam(cloth.v["lap"] + 6, 9, role)
    return sew


def placket(low, *, width=30, role=None, height=2.2):
    """Raise a stitched strip down the centre front."""
    def field(cloth):
        return np.maximum(cloth.ax - width / 2, low - cloth.y) + 300 * cloth.back

    def sew(cloth):
        cloth.refine(14, lambda c: 7 - abs(field(c)))
        cloth.lap(field(cloth), height, role, edge=0 if role is not None else 2)
    return sew


def fall_front(half=74, low=-46):
    """Button a wide sailor's flap onto the front."""
    return lambda cloth: cloth.lap(np.maximum(cloth.ax - half, low - cloth.y) + 300 * cloth.back, 3, edge=3)


def pocket(at, top, *, width=58, depth=66, flap=0, sides=(-1, 1)):
    """Sew a raised patch pocket onto the outside of the leg, with an optional flap."""
    def sew(cloth):
        for side in sides:
            patch(cloth, side, at, top, width, depth, 2.6)
            if flap:
                patch(cloth, side, at, top + 8, width + 8, flap, 2.4, BAND)
    return sew


def patch(cloth, side, at, top, width, depth, height, role=None):
    """Raise one rectangle with cut corners at an angle around the leg."""
    def field():
        across = abs(np.where(abs((cloth.turn - at + 180) % 360 - 180) < 80, cloth.away(at), 200)) - width / 2
        level = abs(cloth.y - top + depth / 2) - depth / 2
        return np.maximum.reduce((across, level, (across + level + 9) * 0.7)) + 400 * (side * cloth.x < 0)
    cloth.refine(12, lambda c: 9 - abs(field()))
    cloth.lap(field(), height, role, edge=0 if role is not None else 2)


def seat_pocket(across, top, *, width=62, depth=70, side=1):
    """Sew one patch pocket onto the seat."""
    def sew(cloth):
        def field():
            beside = abs(side * cloth.x - across) - width / 2
            level = cloth.y - top
            tip = top - depth - 14 + 28 * abs(side * cloth.x - across) / width - cloth.y
            return np.maximum.reduce((beside, level, tip)) + 400 * (1 - cloth.back)
        cloth.refine(12, lambda c: 9 - abs(field()))
        cloth.lap(field(), 2.6, edge=2)
        cloth.seam(cloth.y - top + 13, 2, STITCH, -field() - 3)
    return sew


def cuff(width, *, height=2.6, role=None, edge=2, slack=0):
    """Turn the hem up into a wide cuff that stands off the leg."""
    def sew(cloth):
        cloth.lap(cloth.v["hem"] - width, height + slack, role, edge=0 if role is not None else edge)
    return sew


def rib(pitch=9, *, depth=1.0, role=BAND, width=60):
    """Knit upright ribs into the cuff of each leg."""
    def sew(cloth):
        cloth.refine(pitch / 2.4, lambda c: width - c.v["hem"], upright=0.12)
        edge = cloth.v["hem"]
        cloth.raise_by(depth * (1 + np.cos(np.radians(cloth.turn) * round(330 / pitch)))
                       * fade(width, width - 6, edge) * fade(0, 5, edge))
        cloth.piece.cut(cloth.v["hem"] - width, role)
    return sew


def quilt(low, high, *, at=0, half=62, pitch=32, height=2.6):
    """Pad an oval on each leg and cross it with quilting lines."""
    def field(cloth):
        across = np.where(abs((cloth.turn - at + 180) % 360 - 180) < 95, cloth.away(at), 200)
        return (np.hypot(across / half, 2 * (cloth.leg - (low + high) / 2) / (high - low)) - 1) * half * 0.8

    def sew(cloth):
        cloth.refine(26, lambda c: 6 - field(c))
        cloth.raise_by(height * fade(0, -9, field(cloth)))
        for sign in (-1, 1):
            across = np.where(field(cloth) < 25, cloth.away(at), 0)
            lines = np.sin(np.pi * (cloth.leg + sign * across) / pitch) * pitch / np.pi
            cloth.seam(lines, 2.2, STITCH, -field(cloth))
        cloth.seam(field(cloth), 3)
    return sew


def windows(*levels, at=90, width=26, tall=11):
    """Leave a ladder of slots open down the outside of each leg."""
    def sew(cloth):
        for height in levels:
            def field(c, height=height):
                across = np.where(abs((c.turn - at + 180) % 360 - 180) < 80, c.away(at), 200)
                return smooth_max(abs(across) - width, abs(c.y - height) - tall, 3)
            cloth.refine(12, lambda c, field=field: 14 - abs(field(c)))
            cloth.store("slot", field(cloth))
            cloth.piece.cut(cloth.v["slot"], LEGS)
            cloth.piece.binding(cloth.v["slot"], 5, BAND)
    return sew


def lacing(low, high, *, at=90, half=11, pitch=30):
    """Sew two eyelet tapes down the leg and cross a cord between them."""
    def ladder(cloth, margin):
        ends = np.minimum(cloth.y - low, high - cloth.y)
        return np.maximum(abs(side_line(cloth, at)) - half - margin, 3 - margin / 2 - ends)

    def sew(cloth):
        cloth.refine(13, lambda c: 5 - ladder(c, 8))
        cloth.store("tape", ladder(cloth, 8))
        cloth.piece.cut(cloth.v["tape"], BAND)
        cloth.store("gap", ladder(cloth, 0))
        cloth.piece.cut(cloth.v["gap"], CLOTH, BAND)
        for sign in (-1, 1):
            slope = cloth.y - low - sign * side_line(cloth, at) * pitch / (2 * half)
            cloth.seam(np.sin(np.pi * slope / pitch) * pitch / np.pi, 4, STITCH, -ladder(cloth, 0))
    return sew


def scallop(depth, count, *, role=LACE):
    """Bind the leg with lace whose inner line is scalloped too."""
    def sew(cloth):
        cloth.refine(13, lambda c: 0.35 * depth - abs(c.v["hem"] - depth))
        width = depth * (1 + 0.16 * np.cos(np.radians(count * cloth.turn)))
        cloth.store("across", cloth.v["hem"] / width)
        cloth.store("scallop", cloth.v["hem"] - width)
        cloth.piece.cut(cloth.v["scallop"], role)
        cloth.v["lace"] = np.minimum(cloth.v.get("lace", 1), np.clip(cloth.v["across"], 0, 1))
    return sew
