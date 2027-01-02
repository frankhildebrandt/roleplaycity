"""Quarter-sawn oak and overlapping traces of work on the tinsmith's bench."""

from functools import lru_cache

import numpy as np
from PIL import Image, ImageDraw

from surfaces import grain

# Dimensions of the flat cap inside the 18 mm edge radius.
WIDTH, DEPTH = 3.363, 1.058
SIZE = 960, 304


def scores(rng):
    """Antialias knife cuts, impacts and the line of pale fibres along each cut."""
    mask = Image.new("L", tuple(3*d for d in SIZE), 128)
    pen = ImageDraw.Draw(mask)
    for x, y, n in ((.035, -.06, 47), (.606, .096, 34), (-.68, -.202, 28), (1.14, .16, 16)):
        for _ in range(n):
            u = 3*SIZE[0]*(.5+rng.normal(x, .123)/WIDTH)
            v = 3*SIZE[1]*(.5-rng.normal(y, .073)/DEPTH)
            angle, length = rng.normal(.4, .94), rng.uniform(4, 97)
            a, b = u+length*np.cos(angle), v+length*np.sin(angle)
            pen.line((u, v+2, a, b+1), int(rng.integers(150, 203)), 2)
            pen.line((u, v, a, b), int(rng.integers(55, 102)), int(rng.integers(1, 3)))
        for _ in range(56):
            u = 3*SIZE[0]*(.5+rng.normal(x, .097)/WIDTH)
            v = 3*SIZE[1]*(.5-rng.normal(y, .083)/DEPTH)
            pen.ellipse((u, v, u+rng.uniform(1, 6), v+rng.uniform(1, 4)), int(rng.integers(25, 115)))
    return np.asarray(mask.resize(SIZE, Image.Resampling.LANCZOS), float)-128


def transfer(x, y, fleck, damp):
    """Let pressure and pooled oil vary around each partial pipe impression."""
    mark = np.zeros_like(x)
    for cx, cy, r, strength in ((-.045, .028, .138, 1), (.657, .067, .14, .75),
                                (.74, .093, .14, .41), (-.619, .272, .145, .72),
                                (-.274, .272, .145, .64), (-1.05, -.154, .246, .75)):
        u, v = x-cx, y-cy
        d = np.hypot(u, v)-r+.0011*fleck
        wet = np.clip(.44+.24*damp+.11*fleck+1.6*v-.93*u, 0, 1)
        core = np.exp(-(d/(.002+.006*wet))**2)
        mark += strength*wet*(55*core + 17*np.exp(-((d+.003)/.018)**2))
    return mark


@lru_cache
def used_oak():
    """Follow long split staves around knots and burnish the hand-rest at the front."""
    rng = np.random.default_rng(133)
    j, i = np.indices(SIZE[::-1])
    x, y = WIDTH*((i+.5)/SIZE[0]-.5), DEPTH*(.5-(j+.5)/SIZE[1])
    fleck = grain(rng, x.shape, 4)
    damp = grain(rng, x.shape, 16)
    knot = np.hypot((x-.46)*.34, y+.404)
    course = 283*y+1.6*np.sin(x*5+12*y)+.62*np.sin(x*15-9*y)
    course += 5*np.exp(-knot*29)*np.tanh(115*(y+.404))
    phase = course+.54*np.sin(course*.65+1.3*x)
    fibre = 5*np.sin(phase*1.41)+4*np.cos(course*.51)-5*np.cos(phase*2)**8
    joints = np.array([-.414, -.261, -.10, .063, .21, .324, .444])
    index = np.searchsorted(joints, y)
    joint = np.min(abs(y[:, :1]-joints), axis=1)[:, None]+.00026*fleck
    tone = fibre + np.choose(index, [3, -6, 8, 0, 3, -6, 7, -2]) + 3*damp + 2*fleck
    tone -= 40*np.exp(-(joint/.0022)**2) + 32*np.exp(-knot*75)
    tone += 12*np.exp(-((y+.49)/.068)**2) + scores(rng)
    tone -= 19*np.exp(-((x+.41)/.44)**2-((y-.19)/.28)**2)*np.clip(.77+damp*.34, 0, 1)
    tone -= transfer(x, y, fleck, damp)
    colour = [159, 110, 73] + np.rint(tone[..., None])*[1, .83, .67]
    return Image.fromarray(colour.clip(0, 255).astype("uint8")).quantize(
        32, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
