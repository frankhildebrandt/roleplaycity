"""Seams and panels drawn into the cloth itself. Every maker returns a step that works on both halves of a corsage."""

import numpy as np

from underwear.panels import BAND, LACE, STITCH

REAR, FRONT, ROUND = 1, 0, None


def facing(f, place):
    """Push everything on the other half of the body out of reach."""
    if place is ROUND:
        return 0
    return 400 * (f.back if place == FRONT else 1 - f.back)


def waist(front, side, back, *, reach=135, power=1.0):
    """Return a height around the body in millimetres above the shared ring, with a point or an arc in the centre."""
    def height(f):
        share = np.clip(f.side / reach, 0, 1)**power
        return f.h - side + (side - f.split(front, back)) * (1 - share)
    return height


def chest(front, side, back, *, reach=135, power=1.0):
    """Return a height around the body in millimetres below the shoulder."""
    def height(f):
        share = np.clip(f.side / reach, 0, 1)**power
        return f.y + side - (side - f.split(front, back)) * (1 - share)
    return height


def tapered(f, offset, spread=0.28):
    """Follow a vertical seam that comes closest to the centre at the waist."""
    return f.side - offset * (1 - spread + spread * np.minimum(1.6, ((f.h - 10) / 110)**2))


def bones(*offsets, width=5, role=BAND, spread=0.28, place=ROUND):
    """Run channels for the bones from the neckline into the hip."""
    def step(f):
        for offset in offsets:
            f.line(tapered(f, offset, spread) + facing(f, place), width, role)
    return step


def rows(level, *gaps, width=3, role=STITCH, place=ROUND):
    """Repeat a line at even or free distances."""
    def step(f):
        for gap in gaps:
            f.line(level(f) + gap + facing(f, place), width, role)
    return step


def seam(level, width=3, role=STITCH, place=ROUND):
    return rows(level, 0, width=width, role=role, place=place)


def below(level, role=BAND):
    """Sew the brief part below a line from another cloth."""
    return lambda f: f.paint(level(f), role)


def above(level, role=LACE):
    return lambda f: f.paint(-level(f), role)


def centre(half, role=BAND, *, place=FRONT, spread=0.28, low=-900, high=900):
    """Set a tapered panel into the front or the back."""
    def step(f):
        outside = np.maximum(low - f.h, f.h - high)
        f.paint(np.maximum(tapered(f, half, spread) + facing(f, place), outside), role)
    return step


def girdle(narrow, wide, low, high, role=BAND):
    """Set a firm front panel with a slim waist, closed at both ends."""
    def step(f):
        half = narrow + (wide - narrow) * np.minimum(1, (f.h / 95)**2)
        f.paint(np.maximum.reduce((f.side - half + facing(f, FRONT), low - f.h, f.h - high + 0.35 * f.side)), role)
    return step


def sides(inner, role=BAND, spread=0.28):
    """Set in panels below the arms."""
    return lambda f: f.paint(-tapered(f, inner, spread), role)


def cups(radius=70, *, level=-104, middle=76, width=4, role=STITCH):
    """Draw the casing of the underwire."""
    def step(f):
        f.line(np.hypot(f.side - middle, np.minimum(0, f.y - level)) - radius + facing(f, FRONT), width, role)
    return step


def slash(offset, slope, width=4, role=STITCH, *, place=FRONT, signed=False):
    """Draw a straight diagonal, mirrored unless it is signed."""
    def step(f):
        f.line((f.x if signed else f.side) - offset - slope * f.y + facing(f, place), width, role)
    return step


def rays(centre, count, *, spread=1.2, start=30, width=3, role=STITCH, place=FRONT, aim=0.0):
    """Fan seams out of one point on the centre line."""
    def step(f):
        for angle in np.linspace(-spread, spread, count) + aim:
            across, along = np.cos(angle), np.sin(angle)
            distance = f.x * across - (f.y - centre) * along
            ahead = f.x * along + (f.y - centre) * across
            f.line(distance, width, role, inside=ahead - start - facing(f, place))
    return step


def edging(name, width, role=LACE):
    """Trim one edge of the cloth once more, wider than its binding."""
    return lambda f: f.piece.binding(getattr(f, name), width, role)


def folds(region, across, pitch=14, depth=3, *, knife=False):
    return lambda f: f.fold(region(f), across(f), pitch, depth, knife=knife)


def bib(half, low, high, *, spread=0.0):
    """Limit folds to a panel on the chest, measured from the shoulder."""
    def region(f):
        return np.minimum.reduce((half - spread * (f.y + 200) - f.side, f.y - low, high - f.y,
                                  f.neck - 7, f.arm - 7)) - 400 * f.back
    return region


def everywhere(low, high, margin=8):
    """Limit folds to a band around the body, measured from the shared ring."""
    return lambda f: np.minimum.reduce((f.h - low, high - f.h, f.neck - margin, f.arm - margin, f.hem - margin))
