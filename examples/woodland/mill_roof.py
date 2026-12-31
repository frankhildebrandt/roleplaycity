"""Folded zinc on the two roof pitches at Balkenbruch. Coordinates run uphill from the eaves."""

from functools import cache
from math import hypot

import greenware as gw
import numpy as np
from PIL import Image

from examples.gaengeviertel.surfaces import grain, tile
from examples.restaurant.model import take_face
from examples.woodland.coating import coat, planar
from examples.woodland.materials import STEEL, ZINC

SCALE = 80


@cache
def zinc():
    """Align rolled streaks, lapped edges and rain deposits with the eighteen standing seams."""
    rng = np.random.default_rng(312)
    y, x = np.indices((1440, 288))
    joint = (y+.5) % SCALE-SCALE/2
    mist = grain(rng, x.shape, 24)
    pits = grain(rng, x.shape, 4)
    rolled = grain(rng, (1440, 24), 2).astype("float32")
    rollers = np.asarray(Image.fromarray(rolled).resize((288, 1440)))
    shade = rng.normal(0, 6, 19)[(y+40)//SCALE] + 4*mist + 4*pits + 4*rollers
    shade -= 33*np.exp(-((joint-2)/2.3)**2)
    shade += 46*np.exp(-((joint+.7)/1.2)**2)
    runoff = np.clip(.6+.25*mist+.24*pits+.28*rollers, 0, 1)
    patina = runoff*np.exp(-np.maximum(x-16, 0)/28)
    shade -= 21*np.exp(-((x-17)/2)**2)
    metal = [85, 118, 116]+shade[..., None]*[1, 1, .95]+patina[..., None]*[22, 38, 29]
    return coat(tile(metal).convert("RGB"), .44+.32*patina, .61-.43*patina, depth=.78)


def flashing(m, at, size, bevel, centre=.5):
    """Cut the drip edge, sill covers and toe plates from the same zinc strip."""
    short, across, along = np.argsort(size)
    part = m.box(zinc(), at, size, bevel)
    uv = planar(part, at, (across, along, short))
    part.uv0 = (centre, .5)+uv*SCALE/(np.array(zinc().size)-1)


def folds(m, length, height):
    """Crimp both ends down into the sheet, keeping the crown and each flank sharp."""
    profile = ((-.019, -.002, .004), (-.008, .027, .031),
               (.008, .027, .031), (.019, -.002, .004))
    faces = [(j, j+1, j+2) for j in (0, 2, 4)] + [(j+1, j+3, j+2) for j in (0, 2, 4)]
    faces.extend(((0, 2, 4), (0, 4, 6), (1, 5, 3), (1, 7, 5)))
    for i in range(18):
        points = [(x, i-8.5+y, height+z) for y, z, end in profile for x in (end, length-end)]
        m.put(ZINC, gw.mesh(points, faces, crease_deg=35))


def pitch(m, side, eave, ridge, depth, thickness):
    """Fold 80 texels per metre around both ends. Mirror the long pitch at a shared cut."""
    x, z = eave
    dx, dz = x-ridge[0], ridge[1]-z
    length = hypot(dx, dz)
    c, s = dx/length, dz/length
    rotation = np.array(((-side*c, 0, s), (0, -side, 0), (side*s, 0, c)))
    first = len(m.parts)
    span = np.array(zinc().size)-1
    cut = min(length, 3.28)
    for lo, hi in ((0, cut), (cut, length)):
        if lo == hi:
            continue
        at = ((lo+hi)/2, 0, 0)
        part = m.box(zinc(), at, (hi-lo, depth, thickness))
        if cut < length:
            take_face(part, 0, -1 if lo else 1)
        u, v, h = part.positions.T
        u = (2*cut-u if lo else u)+part.normals[:, 0]*(thickness/2-h)
        v = np.where(abs(part.normals[:, 1]) > .5, h, v)
        uv = np.column_stack((u, v))
        part.uv0 = ((20, span[1]/2)+SCALE*uv)/span
    if m.fine:
        folds(m, length, thickness/2)
    for _, part in m.parts[first:]:
        part.positions = part.positions @ rotation + (side*x, 8, z)
        part.normals = part.normals @ rotation


def roof(m):
    """Close the clerestory ridge and turn the lower sheet over a clipped drip edge."""
    flashing(m, (0, 8, 7.9915), (.216, 17.86, .061), .009)
    for side in (-1, 1):
        pitch(m, side, (7.96, 5.07), (2.18, 6.61), 17.86, .225)
        pitch(m, side, (2.96, 7.07), (0, 7.89), 17.82, .212)
        flashing(m, (side*7.906, 8, 5.01), (.14, 17.88, .22), .01, .04)
        if m.fine:
            m.box(ZINC, (side*7.962, 8, 4.903), (.034, 17.88, .027))
            for y in range(0, 17, 2):
                clip = m.box(STEEL, (side*7.975, y, 4.987), (.017, .089, .17))
                bolt = m.disc(ZINC, (side*7.983, y, 5.031), .013, .011, "+x", 6)
                take_face(clip, 0, -side)
                take_face(bolt, 0, -side)
