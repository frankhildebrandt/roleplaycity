"""Braced timber bays, steel shoes and open clerestories at Balkenbruch."""

from functools import cache
from math import atan2, cos, hypot, sin

import greenware as gw
import numpy as np

from examples.gaengeviertel.surfaces import grain, tile
from examples.inselleben.finishes import wood
from examples.woodland.boards import siding
from examples.woodland.coating import coat
from examples.woodland.materials import CREAM, IRON, STEEL, ZINC, weather


@cache
def cladding(end=False):
    """Scale the joints, split ends and paired nail rows to roughly 19 cm boards."""
    rng = np.random.default_rng(216+end)
    size = (320, 240) if end else (96, 960)
    boards = siding(rng, size, [143, 79, 56], 20, 64)
    y, x = np.indices(size)
    checks = rng.random(size[1]//12)[x//12]
    boards[(x % 12 == 7) & (checks < .3) & (y < 13+7*grain(rng, size, 4))] -= [32, 27, 21]
    return coat(tile(boards).convert("RGB"), .76, depth=1.15)


@cache
def grain_strip():
    """Keep long saw marks and a lighter planed edge parallel to the fibres."""
    plank = np.asarray(wood("#855332", 2).resize((960, 64)), float)
    rng = np.random.default_rng(189)
    y, x = np.indices(plank.shape[:2])
    marks = grain(rng, (64, 120), 2).repeat(8, axis=1)*7 + 4*grain(rng, x.shape, 4)
    marks += 14*np.exp(-((y-1)/2)**2)-17*np.exp(-((y-63)/3)**2)
    marks[(abs(y-18-1.6*np.cos(x*.042)) < .72) & (x > 799)] -= 46
    image = tile(plank+marks[..., None]).convert("RGB")
    return coat(image, .68, depth=.8)


@cache
def galvanised():
    """Abraded zinc, rust flecks and a damp hem where the post shoes meet the slab."""
    image = weather("#68777A", True).resize((88, 112))
    return coat(image, .54, metal=.62, depth=.46)


@cache
def roofing():
    return coat(weather("#416761", True).resize((160, 128)), .52, metal=.32, depth=.32)


def seams(m, start, end, rise):
    """Fold a pair of flanks up from the roof sheet without buried end caps or undersides."""
    (x, z), (u, h) = sorted((start, end))
    angle = atan2(h-z, u-x)
    dx, dz = -sin(angle)*rise, cos(angle)*rise
    for i in range(18):
        y = i-.5
        vertices = [(x, y-.023, z-.02), (u, y-.023, h-.02),
                    (x+dx, y, z+dz), (u+dx, y, h+dz),
                    (x, y+.023, z-.02), (u, y+.023, h-.02)]
        m.put(STEEL, gw.mesh(vertices, [(0, 1, 2), (1, 3, 2), (2, 3, 4), (3, 5, 4)]))


def timber(m, at, size, bevel=0, angle=0):
    """Cut each member along the grain before rotating it into the truss."""
    paint = grain_strip()
    part = m.box(paint, (0, 0, 0), size, bevel)
    length = size.index(max(size))
    a, b = (length+1) % 3, (length+2) % 3
    span = size[a]+size[b]
    pixels = np.array(paint.size)-1
    density = min(pixels[0]/size[length], pixels[1]/span, 144)/pixels
    p = part.positions
    end = abs(part.normals[:, length]) > .99
    along = np.where(end, .5*(p[:, a]-p[:, b]), p[:, length])
    cross = p[:, a]+.92*p[:, b]
    offset = .45*sin(sum(at)+angle)*(1-size[length]*density[0])
    part.uv0[:] = np.column_stack((along, cross))*density + (.5+offset, .5)
    rotation = np.array(((cos(angle), 0, sin(angle)), (0, 1, 0), (-sin(angle), 0, cos(angle))))
    part.positions = p @ rotation + at
    part.normals = part.normals @ rotation


def brace(m, start, end, y, depth, width):
    x, z = start
    u, h = end
    timber(m, ((x+u)/2, y, (z+h)/2), (hypot(u-x, h-z), depth, width), .012, atan2(h-z, u-x))


def frame(m, y):
    """Tenons meet the tie beam under steel straps, clear of the entire truck passage."""
    timber(m, (0, y, 4.94), (14.5, .25, .31), .015)
    for side in (-1, 1):
        brace(m, (0, 5), (side*4.8, 5.94), y, .21, .19)
        brace(m, (side*6.96, 3.32), (side*5.25, 4.86), y, .24, .24)
        timber(m, (side*2.35, y, 6.05), (.22, .21, 2.19))
        if m.fine:
            m.box(IRON, (side*5.3, y, 4.92), (.22, .277, .385))
            m.box(IRON, (side*2.35, y, 6.52), (.28, .23, .28))
            for z in (4.82, 5.02):
                m.disc(ZINC, (side*5.3, y, z), .035, .304, "+y", 6)
    timber(m, (0, y, 6.39), (.2, .2, 2.74))


def windows(m, x):
    """Recess the opening lights behind the sill lip and the two-step mullions."""
    for z in (.22, 1.58, 3.69, 5.07):
        timber(m, (x, 8, z), (.31, 16.06, .17), .012)
    for y in range(1, 16):
        if y % 4:
            timber(m, (x, y, 2.63), (.15, .12, 2.12))
            if m.fine:
                m.box(CREAM, (x, y, 2.64), (.186, .047, 2.02))
    m.box(CREAM, (x, 8, 3.17), (.115, 16.014, .062))
    if m.fine:
        m.box(galvanised(), (x, 8, 1.674), (.358, 16.04, .032), .006)
        m.box(STEEL, (x, 8, 3.134), (.148, 16.014, .022))


def post(m, x, y):
    """Seat the upright in a folded socket with two through-bolts and a wider bearing plate."""
    at, size = (x, y, 2.6), (.42, .41, 5.2)
    m.solid(f"wall_{len(m.boxes)}", at, size)
    timber(m, at, size, .018)
    if m.near:
        m.box(galvanised(), (x, y, .31), (.49, .49, .62), .012)
        if m.fine:
            m.box(IRON, (x, y, .051), (.59, .58, .054), .008)
            for z in (.21, .485):
                m.disc(ZINC, (x, y, z), .039, .523, "+x", 6)


def doorway(m, side, y):
    """Protect the portal jambs and connect their diagonal braces to the toe rails."""
    x = side*3.35
    timber(m, (x, y, 2.5), (.31, .46, 5), .015)
    m.box(galvanised(), (side*5.12, y, .18), (3.47, .36, .36), .009)
    brace(m, (side*3.4, .45), (side*6.81, 3.81), y-.165, .11, .16)
    if m.fine:
        m.box(galvanised(), (x, y, .394), (.354, .491, .74), .012)
        for z in (.16, .63):
            m.disc(ZINC, (x, y, z), .035, .522, "+y", 6)
