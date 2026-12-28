"""Resist dyeing with folded, tied and waxed grounds. All fields repeat at the tile edges."""

from math import tau

import numpy as np

from dye import X, Y, cloth, noise
from tile import SIZE


def grain(seed):
    """Disturb the wet edge at the scales of a crease, a knot and individual fibres."""
    return noise(seed, 9) + .5*noise(seed+1, 26) + .39*noise(seed+2, 67) + .24*noise(seed+3, 154)


def resist(white, gold):
    return cloth(230*np.clip(white, 0, 1), 222*np.clip(gold, 0, 1))


def spiral():
    x, y = X-96, Y-96
    bleed = grain(113)
    r = np.hypot(x, y)
    angle = np.arctan2(y, x)
    twist = angle*5 + .18*r + .91*bleed
    edge = np.clip((94-r+5*bleed)/19, 0, 1)*np.clip((96-r)/12, 0, 1)
    folds = .22*np.cos(5*twist-bleed) + .15*bleed
    return resist((.21+.61*np.cos(twist)+folds)*edge,
                  (.33+.62*np.cos(twist+2.42)+folds)*edge+.17*(bleed+.4))


def rings():
    white, gold = 0, 0
    warp = grain(76)
    for x, y, radius in [(32, 29, 48), (140, 62, 53), (84, 150, 43), (186, 152, 27)]:
        dx, dy = (X-x+96)%SIZE-96, (Y-y+96)%SIZE-96
        rays = np.cos(25*np.arctan2(dy, dx))
        r = (np.hypot(dx, dy) + 3*warp + rays)/radius
        white += np.exp(-((r-.78)/.12)**2) + .85*np.exp(-((r-1)/.07)**2)
        gold += np.exp(-((r-.41)/.13)**2)
    return resist(white+.13*warp, gold+.15*warp)


def burst():
    warp = grain(23)
    x, y = X-96, Y-96
    angle = np.arctan2(y, x)
    r = np.hypot(x, y)
    spokes = np.cos(26*angle + .64*warp*np.sin(2*angle)) + .51*np.cos(12*angle)
    fade = np.clip((118-r)/50, 0, 1)
    core = np.exp(-((r+3*warp)/28)**2)
    return resist((.32+.38*spokes+.2*warp)*fade+core, (.36-.43*spokes)*fade)


def folded():
    grainy = grain(116)
    path = (3*X-Y + 7*grainy)*tau/SIZE
    seam = noise(125, 48, 6)
    return resist(.27+.5*np.cos(path)+.21*seam+.2*np.cos(3*path),
                  .14-.36*np.cos(path)+.35*seam)


def shibori():
    """A folded square tie leaves four feathered edges around each bound point."""
    ripple = grain(55)
    u = np.sin(tau*(X+Y+2*ripple)/96)
    v = np.sin(tau*(X-Y+3*ripple)/96)
    edge = np.maximum(abs(u), abs(v))
    white = np.exp(-((edge-.76)/.19)**2)
    return resist(white+.13*ripple, .26*np.exp(-((u*v)/.16)**2))


def ice():
    rock = grain(14)
    pools = noise(36, 4)+.48*rock
    rim = np.exp(-((pools-.15)/.14)**2)
    return resist(.18+.65*pools+.28*rim, .23-.59*pools+.43*noise(13, 8))


def dip():
    fringe = grain(73) + noise(92, 82, 4)
    depth = np.cos(tau*(Y+fringe*3)/SIZE)
    return resist(.72*depth+.18*fringe, -.82*depth-.11*fringe)


def wax():
    """Stamp four curved petals in wax, then crack the resist before the second bath."""
    u, v = (X%64-32)/32, (Y%64-32)/32
    petals = np.hypot(.76*(abs(u)+abs(v)-.93), 1.26*(abs(u)-abs(v)))
    edge = np.exp(-((petals-.37)/.08)**2)
    center = np.hypot(u, v)
    seed = np.exp(-((center-.17)/.06)**2)
    cracks = np.exp(-((noise(7, 10)+.14*grain(62))/.08)**2)
    return resist((.85*edge+seed)*(1-cracks), (petals<.21)*.86+.44*cracks)


DESIGNS = (spiral, rings, burst, folded, shibori, ice, dip, wax)
