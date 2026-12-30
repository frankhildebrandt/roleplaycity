"""Divide the cloth of one pair of shorts with seams, inset panels and raised layers."""

import numpy as np

from complexion import fade
from underwear.panels import BAND, CLOTH, STITCH


def front(cloth):
    return 0.5 - cloth.back


def rear(cloth):
    return cloth.back - 0.5


def everywhere(cloth):
    return np.ones(len(cloth.piece.points))


def side_line(cloth, degrees=90):
    """Millimetres from the outer side seam, which runs over the hip into the waist, negative in front of it."""
    hips = np.radians(cloth.girth - 41 - degrees / 2) * np.hypot(cloth.ax, cloth.z + 25)
    outside = abs((cloth.turn - degrees + 180) % 360 - 180) < 100
    return np.where(outside, blend(hips, cloth.away(degrees), cloth), np.copysign(150, hips))


def blend(hips, legs, cloth):
    return hips + fade(-60, -160, cloth.y) * (legs - hips)


def outside(cloth, reach=90):
    """Select the outer half of the hip and the leg."""
    return reach - abs(side_line(cloth))


def oval(at, middle, half, tall):
    """Outline an oval at an angle around the leg."""
    def field(cloth):
        across = np.where(abs((cloth.turn - at + 180) % 360 - 180) < 95, cloth.away(at), 200)
        return (np.hypot(across / half, (cloth.leg - middle) / tall) - 1) * half * 0.8
    return field


def meridian(degrees, width=3, role=STITCH, *, low=None, high=None):
    """Run one seam down each leg at a fixed angle, between two heights if they are given."""
    def sew(cloth):
        def near(c):
            side = np.cos(np.radians(c.turn - degrees)) - 0.2
            side = np.minimum(side, 0.02 * (35 - c.y) if low is None else 0.02 * (c.y - low))
            return side if high is None else np.minimum(side, 0.02 * (high - c.y))
        cloth.seam(cloth.away(degrees), width, role, near(cloth))
    return sew


def curve(field, width=4, role=STITCH, within=None):
    """Sew one free line given as a function of the cloth."""
    return lambda cloth: cloth.seam(field(cloth), width, role, None if within is None else within(cloth))


def panel(field, role=BAND, *, seam=0, within=None):
    """Set another cloth into the negative side of a free line."""
    def sew(cloth):
        cloth.store("inset", field(cloth))
        with cloth.only(everywhere(cloth) if within is None else within(cloth)):
            cloth.piece.cut(cloth.v["inset"], role)
        if seam:
            cloth.seam(cloth.v["inset"] - seam / 2, seam, STITCH, None if within is None else within(cloth))
    return sew


def overlay(field, height=2.4, edge=2.5, role=None, within=None):
    """Raise the negative side of a free line as a second layer that ends softly at the given zone."""
    def sew(cloth):
        cloth.lap(field(cloth), height, role, edge=edge, within=within)
    return sew


def side_panel(front_edge=62, rear_edge=118, role=BAND, *, seam=0):
    """Set a strip of another cloth into the outside of the whole leg and the hip."""
    def sew(cloth):
        reach = np.interp(cloth.y, [-700, -300, 0, 120], [22, 34, 36, 30])
        centre = (front_edge + rear_edge) / 2
        width = reach * (rear_edge - front_edge) / 56
        cloth.store("panel", abs(side_line(cloth, centre)) - width)
        cloth.piece.cut(cloth.v["panel"], role)
        if seam:
            cloth.piece.seam(cloth.v["panel"] - seam, 2.5)
    return sew


def contour(width=54, *, role=None, seam=4, low=-104):
    """Outline a shaped front panel with two curved seams from the waistband to the gusset."""
    def sew(cloth):
        half = np.interp(cloth.y, [low, low + 30, -40, 20, 100], [0.40, 0.62, 0.92, 1.05, 1.1]) * width
        cloth.store("panel", np.maximum(cloth.ax - half, low - cloth.y) + 300 * cloth.back)
        if role is not None:
            cloth.piece.cut(cloth.v["panel"], role)
        cloth.seam(cloth.v["panel"] - (seam / 2 if role is not None else 0), seam, STITCH, front(cloth))
    return sew


def yoke(drop, side, *, role=BAND, where=None, point=1.0, width=4):
    """Join a shaped yoke below the waistband. The seam leaves the centre at drop and falls by side at the hips."""
    def sew(cloth):
        cloth.store("yoke", cloth.y - drop + side * (np.minimum(cloth.ax, 150) / 150)**point)
        if role is not None:
            with cloth.only(everywhere(cloth) if where is None else where(cloth)):
                cloth.piece.cut(-cloth.v["yoke"], role)
        cloth.seam(cloth.v["yoke"] + (width / 2 if role is not None else 0), width, STITCH,
                   None if where is None else where(cloth))
    return sew


def ribs(count, *, width=2.4, role=STITCH, top=-112):
    """Run fine upright ribs down both legs. Count is even."""
    def sew(cloth):
        cloth.refine(26, lambda c: top - c.y, upright=0.22)
        cloth.seam(np.sin(np.radians(cloth.turn * count / 2)) * 170 / count, width, role, top - cloth.y)
        cloth.seam(cloth.y - top, 5, BAND)
    return sew


def spiral(turns=1.0, width=5, role=BAND, *, start=0):
    """Wind two seams around each leg from the hip to the hem."""
    def sew(cloth):
        angle = start + 360 * turns * (-110 - cloth.y) / 300
        cloth.seam(np.sin(np.radians(cloth.turn - angle)) * 85, width, role, -112 - cloth.y)
    return sew


def blocks(*levels, role=BAND, slope=0.10):
    """Change between two cloths at every level down the legs."""
    def sew(cloth):
        for i, height in enumerate(levels):
            before, after = (role, CLOTH) if i % 2 else (CLOTH, role)
            cloth.store("block", cloth.leg - height - slope * (cloth.ax - 100))
            cloth.piece.cut(cloth.v["block"], after, before)
    return sew
