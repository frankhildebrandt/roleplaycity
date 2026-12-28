"""Comb short hair in lanes over the skull: forwards, backwards or across from a parting."""

import numpy as np
from scipy.ndimage import gaussian_filter1d

from groom import unit
from .geometry import PI, X, heading, ramp, relax, slerp, vector
from .mesh import Sheet, shade


def lane(side, along):
    """Point at a lane beside the crown. Side leans to the right, along turns from the front to the back."""
    return vector(np.sin(side), np.cos(side) * np.cos(along), np.cos(side) * np.sin(along))


def brow(skull, side):
    """Find where lanes beside the crown meet the front hairline, then leave it at the corner of the temple."""
    edge = skull.hairline(np.linspace(0, .16, 60))
    width, along = np.arcsin(edge[:, 0]), np.arctan2(edge[:, 2], edge[:, 1])
    return np.interp(abs(side), width, along) + 1.3 * np.maximum(abs(side) - width[-1], 0)


def comb(skull, start, end, lift, *, rows=26, bend=0., upright=0., ease=0):
    """Run strands between two rows of directions. The lift depends on the way along and across.

    Upright hair rises instead of spreading sideways once it stands off the scalp.
    A few steps of easing let a fringe hang over the brows instead of following them."""
    count = len(start)
    t, w = np.meshgrid(np.linspace(0, 1, rows), np.linspace(-1, 1, count), indexing="ij")
    rays = np.stack([slerp(start, end, np.full(count, k)) for k in t[:, 0]])
    if np.any(bend):
        rays = unit(rays + bend * np.sin(PI * t)[..., None])
    height = np.broadcast_to(lift(t, w), t.shape)
    low = np.minimum(height, 5 + (height - 5) * (1 - upright))
    paths = relax(skull.surface(rays, low) + (height - low)[..., None] * unit(rays * [.16, 1, .8]), ease)
    grown = ramp(0, .15, t)[..., None]
    return Sheet(paths, normals=unit(shade(paths) * grown + skull.normal(rays) * (1.02 - grown)))


def fan(skull, u, rows, **options):
    """Aim rows of directions from the whorl at the hairline. Strands never cross, not even at the sideburns."""
    edge = skull.hairline(u, **options)
    whorl = heading(PI, .35)
    front = np.cross(whorl, X)
    turn, reach = np.arctan2(edge @ X, edge @ front), np.arccos(np.clip(edge @ whorl, -1, 1))
    right = u >= 0
    turn[right] = np.maximum.accumulate(abs(turn[right]))
    turn[~right] = -np.maximum.accumulate(abs(turn[~right])[::-1])[::-1]
    around = np.cos(turn)[:, None] * front + np.sin(turn)[:, None] * X
    angle = (np.asarray(rows) * reach)[..., None]
    return np.cos(angle) * whorl + np.sin(angle) * around


def settled(lift, way, combed):
    """Let short hair lie down on the way from the whorl to the hairline. Combed hair does so more gently."""
    return lift * ramp(1.02, .80 if combed else .93, way) + .8


def cap(g, lift, density, *, rows=26, columns=97, light=1., relief=None, combed=False, curly=False):
    """Grow short hair from the whorl down to the hairline. Longer hair lies down in combed strands or in fine coils."""
    t, u = np.meshgrid(np.linspace(0, 1, rows), np.linspace(-1, 1, columns), indexing="ij")
    rays = fan(g.skull, u[0], t)
    ground = g.skull.surface(rays)
    height = settled(lift(ground), t, combed)
    if relief is not None:
        height = height + relief(t, u)
    paths = g.skull.surface(rays, height)
    bumps = shade(paths, closed=True) if relief else gaussian_filter1d(shade(paths, closed=True), 2., axis=1, mode="wrap")
    g.crop(Sheet(paths, normals=unit(bumps + .6 * g.skull.normal(rays))), rows, columns,
           density=density(ground, t), light=light, combed=combed, curly=curly)


def sides(low, high, edge=.955):
    """Fade the sides evenly between two heights and keep the front hairline crisp."""
    def density(p, t):
        height = p[..., 1] + 12 * ramp(-55, -90, p[..., 2])
        return np.clip((height - low) / (high - low), 0, 1) * np.clip((1 - t) / (1 - edge), 0, 1)
    return density


def crown(side, top, low=42., high=74.):
    """Keep the sides at one length and let it grow over the edge of the crown."""
    return lambda p: side + (top - side) * ramp(low, high, p[..., 1])
