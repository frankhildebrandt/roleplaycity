"""Shapes for sportswear patterns. Every field is a distance in millimetres and positive inside the cloth."""

from functools import reduce

import numpy as np
from scipy.interpolate import PchipInterpolator


def curve(at, knots):
    """Follow smooth knots {position: value}. Return the value and the length of one step along the curve."""
    keys = sorted(knots)
    line = PchipInterpolator(keys, [knots[key] for key in keys])
    at = np.clip(at, keys[0], keys[-1])
    return line(at), np.hypot(1, line.derivative()(at))


def within(x, y, knots):
    """Keep the cloth between the middle and a half-width given by height."""
    width, step = curve(y, knots)
    return (width - x) / step


def below(x, y, knots):
    """Keep the cloth under an edge whose height is given by the distance from the middle."""
    height, step = curve(x, knots)
    return (height - y) / step


def scoop(x, y, inside, level, radius):
    """Keep the straps outside a neckline and the cloth below it, with rounded corners."""
    dx, dy = x - inside + radius, level - y + radius
    return np.hypot(np.maximum(0, dx), np.maximum(0, dy)) + np.minimum(0, np.maximum(dx, dy)) - radius


def strip(x, y, start, end):
    """Measure the signed distance from the straight line through two points."""
    start, end = np.array(start, float), np.array(end, float)
    along = (end - start) / np.linalg.norm(end - start)
    return (x - start[0]) * along[1] - (y - start[1]) * along[0]


def oval(x, y, across, along):
    """Keep an ellipse around the origin."""
    return across * (1 - np.hypot(x / across, y / along))


def either(*fields):
    """Join shapes."""
    return reduce(np.maximum, fields)


def both(*fields):
    """Keep only what lies inside every shape."""
    return reduce(np.minimum, fields)
