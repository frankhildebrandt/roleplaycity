"""Balkenbruch's concrete slab in metres from the centre of the machine hall."""

from functools import cache

import numpy as np
from PIL import ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.restaurant.model import take_face
from examples.woodland.coating import coat


def tyre_marks(x, y, grit, pores):
    """Overlap old passes, short braking marks and a curved approach to the loading side."""
    centre = .26*np.sin(.57*y-.7) + .55*(y/8)**3
    tyre = abs(x-centre)-.61
    tread = 1 + .21*np.sin(39*y+16*abs(tyre))
    contact = np.clip(.52+.28*pores+.17*grit-.39*np.cos(1.34*y+1.6*x), .025, 1)
    wear = 33*contact*tread*np.exp(-(tyre/(.106+.019*np.cos(y)))**4)
    for offset, strength in ((.32-.075*y, 12), (-.2+.013*y*y, 13)):
        distance = abs(x-offset)-.61
        wear += strength*np.exp(-(distance/.19)**2)*np.clip(.66+.19*grit+.18*pores, 0, 1)
    turn = np.hypot(x-4.9, y-2.67)-4.58
    arc = np.exp(-((abs(turn)-.61)/.126)**2 - ((y+.46)/2.43)**2)
    return wear + 32*arc*np.clip(.73+.24*pores+.08*grit, 0, 1)


def sweepings(x, y, grit, pores):
    """Dust gathers below the cut, against the frame and beside the feed rollers."""
    dx = x-3.2
    spill = ((dx-.113-.17*np.sin(1.7*y))/1.27)**2 + (y/1.76)**2
    fan = ((dx+.35-.36*y)/.87)**2 + ((y+.82)/2.1)**2
    dust = np.exp(-spill) + .64*np.exp(-fan)
    dust *= np.clip(.94+.26*pores+.27*grit, .1, 1.65)
    posts = ((abs(dx)-.78)/.32)**4 + (y/.54)**4
    feet = ((abs(dx)-.58)/.24)**2 + ((abs(y)-3.54)/.25)**2
    base = np.exp(-posts) + np.exp(-feet)
    under = np.exp(-(dx/.81)**4-(y/3.67)**8)
    return np.clip(dust, 0, 1), 42*base + 13*under


def concrete(rng, x, y):
    """Mix aggregate at centimetre scale and chipped edges along the saw cuts."""
    grit = grain(rng, x.shape, 4)+rng.normal(0, .74, x.shape)
    pores = grain(rng, x.shape, 24)
    shade = 6*grain(rng, x.shape, 36)+4*pores+5*grit
    shade -= 29*np.exp(-((abs(x)-6.95)/.54)**2)
    seam = np.minimum(abs(x % 4.8-2.4), abs((y+2) % 4-2))
    shade -= np.exp(-(seam/.012)**2)*np.clip(31+10*grit+8*pores, 5, 58)
    shade += 7*np.exp(-((seam-.024)/.014)**2)
    shade[grit < -2.52] -= 18
    shade[grit > 2.66] += 12
    return [137, 126, 111] + shade[..., None]*[1, .95, .87], grit, pores


@cache
def lane():
    """Only the lane and saw need a unique print, with both wheel paths uninterrupted."""
    rng = np.random.default_rng(907)
    y, x = np.indices((1440, 648))
    x, y = 7.2*x/647-2.4, 16*(.5-y/1439)
    slab, grit, pores = concrete(rng, x, y)
    wear = tyre_marks(x, y, grit, pores)
    slab -= wear[..., None]*[1, .95, .87]
    stripe = abs(abs(x)-1.75) < .048+.007*grit
    pigment = stripe*np.clip(.68+.25*grit+.18*pores, 0, 1)
    slab += pigment[..., None]*([207, 151, 51]-slab)
    dust, shadow = sweepings(x, y, grit, pores)
    slab += dust[..., None]*([168, 129, 83]+(10*grit)[..., None]-slab)
    image = tile(slab-shadow[..., None]).convert("RGB")
    draw = ImageDraw.Draw(image)
    for _ in range(610):
        u, v = rng.normal((500, 741), (78, 123))
        angle = rng.uniform(-np.pi, np.pi)
        length = rng.uniform(1, 6)
        draw.line((u, v, u+length*np.cos(angle), v+length*np.sin(angle)),
                  rng.choice(("#AF895B", "#8A6644", "#C29667", "#6F5439")))
    return coat(image, .82-.19*np.clip(wear/34, 0, 1)+.09*dust, depth=.44)


@cache
def apron():
    """One full-width pour beside the frame. The opposite half uses the same edge against the wall."""
    y, x = np.indices((360, 432))
    slab, _, _ = concrete(np.random.default_rng(485), 2.4+4.81*x/431, 4*y/359)
    return coat(tile(slab).convert("RGB"), .82, depth=.44)


def mill_floor(m):
    """Reuse the side slabs in four-metre bays with no overlapping floor triangles."""
    slab = m.box("#786B5E", (0, 8, .012), (14.42, 16, .024))
    take_face(slab, 2, 1)
    m.panel(lane(), (1.2, 8, .024), 7.2, 16, (-90, 0, 0))
    for i in range(4):
        for centre, width in ((-4.805, 4.81), (6.005, 2.41)):
            m.panel(apron(), (centre, 2+4*i, .024), width, 4, (-90, 0, 0))
            uv = m.parts[-1][1].uv0
            uv[:, 0] = (abs(centre+(uv[:, 0]-.5)*width)-2.4)/4.81
            if i % 2:
                uv[:, 1] = 1-uv[:, 1]
