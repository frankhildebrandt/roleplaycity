"""Short tailored cuffs, an open ring bracer and two strapped wrist guards."""

import numpy as np

from armwear.gala import fit
from armwear.mesh import WRIST, ease, ring
from armwear.wash import GRIP
from kaizeug.gauge import diver
from underwear.panels import BAND, BUTTON, CLOTH, STITCH


def driver(s):
    """Wrap a narrow wrist tab across the rounded mouth of the driving glove."""
    a = ring()
    edge = 1.80 + 0.032*np.cos(a)
    h = np.linspace(edge, WRIST, 6)
    roles = np.array([STITCH, CLOTH, CLOTH, CLOTH, BAND])[:, None]
    s.panel(h, a, ease(h)-0.8, roles)
    u = np.linspace(-1, 1, 12)
    v = np.linspace(-1, 1, 4)[:, None]
    h = 1.867-0.017*u + 0.045*v*(1-0.24*u**4)
    s.panel(h, 1.34*u, ease(h)+2.4, BAND, closed=False, thickness=3.5)
    s.stud(1.86, 0.52, 7.8, 6)


def valet(s):
    """Turn a slanted satin cuff back around a V-shaped vent and close it with two pearl buttons."""
    a = ring(32)
    mouth = 1.688 + 0.03*np.sin(a) + 0.095*np.maximum(0, 1-abs(a)/0.38)
    h = np.vstack((mouth, mouth+0.009, mouth+0.021, np.linspace(mouth+0.03, WRIST, 7)))
    lift = fit(h) + 1.5*((WRIST-h)/0.28)**2
    lift[1] += 1.1
    roles = np.full((len(h)-1, len(a)), CLOTH)
    roles[0], roles[2], roles[:-3, 17] = STITCH, BAND, STITCH
    s.panel(h, a, lift, roles)
    for level in (1.758, 1.825):
        s.stud(level, 0.35, 4.8, 4.4, base=fit)


def punk(s):
    """Thread two short leather tabs through the central ring, leaving the skin open between them."""
    for start in (1.49, 1.81):
        s.band(start, start+0.13, rows=5, rise=1)
        s.band(start+0.02, start+0.11, BAND, rows=3, rise=2.6)
        for a in (-1.88, -0.91, 0.91, 1.88):
            s.stud(start+0.065, a, 5, 6.7)
    for side in (-1, 1):
        a = np.linspace(-0.2, 0.2, 4)
        h = 1.715 + side*np.array([[0.068], [0.09], [0.12], [0.173]])
        rise = np.array([[8], [11], [6], [3]])
        s.panel(h, a, ease(h)+rise, closed=False, thickness=4)
        s.stud(1.715 + 0.147*side, 0, 4, 8)
    phi = ring()
    radius = np.array([[26], [24], [21], [19]])
    h = 1.715 + radius*np.sin(phi)/245
    a = radius*np.cos(phi)/41
    s.panel(h, a, ease(h)+np.array([[6], [9], [9], [6]]), BUTTON, thickness=4.5)


def guard(s):
    """Hold the curved back splint and the shorter palm splint under three straps."""
    for direction, start, width in ((0, 1.41, 0.75), (np.pi, 1.54, 0.52)):
        u = np.linspace(-1, 1, 9)
        h = np.linspace(start+0.054*u**4, WRIST-0.021*u**4, 15)
        roles = np.full((len(h)-1, len(u)-1), GRIP)
        roles[:, (0, -1)] = STITCH
        s.panel(h, direction+width*u, ease(h)+2.7+3.4*(1-u*u), roles, closed=False)
    for level in (1.54, 1.715, 1.88):
        a = ring()
        h = np.linspace(level-0.048, level+0.048, 4)[:, None]
        lift = 1+7.5*np.maximum(0, np.cos(a)**2)**2
        roles = np.array([BAND, CLOTH, BAND])[:, None]
        s.panel(h, a, ease(h)+lift, roles)
        s.stud(level, 0.95, 4.5, 6)
    for x in (-0.20, 0.20):
        h = np.linspace(1.43, 1.92, 12)[:, None]
        s.panel(h, x+np.array([-0.056, 0, 0.056]), ease(h)+[5, 8, 5], BAND, closed=False, thickness=3)


def workshop(s):
    """Roll the ribbed elastic into a high-contrast pull loop on the inside of the wrist."""
    a = ring(28)
    h = np.linspace(1.69, WRIST, 13)[:, None]
    lift = ease(h)+0.4+1.6*(np.arange(len(h))[:, None] % 2)
    roles = np.full((len(h)-1, len(a)), CLOTH)
    roles[:2], roles[4:6], roles[-3:] = GRIP, BAND, GRIP
    s.panel(h, a, lift, roles)
    v = np.linspace(0, np.pi, 10)[:, None]
    h = 1.709-0.112*np.sin(v)
    a = np.pi+np.linspace(-0.23, 0.23, 4)
    s.panel(h, a, ease(h)+6.5+5*np.cos(v), BAND, closed=False, thickness=2.2)


CUTS = (driver, valet, punk, guard, workshop, diver)
