"""Freshly sawn spruce. Ends, edges and faces are cut from the same simulated growth rings."""

from functools import lru_cache
from math import tau

import numpy as np

from frachtatlas import SIZE, Atlas, Region, noise

ENDS = Region(0, 0, SIZE, 154)
EDGES = Region(0, 154, SIZE, 126)
FACES = Region(0, 280, SIZE, 160)
SKID = Region(0, 444, SIZE, 30)
STRAP = Region(0, 476, SIZE, 10)
HEART = Region(0, 488, 32, 24)
CLAMP = Region(40, 488, 64, 24)
ROWS, COLUMNS = 7, 4
LENGTH = 1.6
WIDTH, THICKNESS = .205, .0465

EARLY, LATE = np.array((232, 207, 154)), np.array((199, 152, 92))
KNOT, CRACK = np.array((116, 70, 40)), np.array((84, 57, 36))


def rings(across, depth, centre, spacing):
    """0 in pale spring wood, rising to 1 at the thin dark line that closes each year."""
    radius = np.hypot(across - centre[0], depth - centre[1])
    year = (radius/spacing) % 1
    return np.clip(year*1.5 - .5, 0, 1)**1.6 * np.clip((1-year)*7, 0, 1)


def blend(a, b, share):
    return a + (b-a)*np.asarray(share)[..., None]


def joint(v, width):
    """Darkness of the seam at both long edges of a board."""
    return np.clip(1 - np.minimum(v, 1-v)/width, 0, 1)


def lengthwise(atlas, region, rng, across, depth, knots):
    """Fibres run along u. The pith wanders, so a flat cut opens into long arches."""
    v, u = region.grid
    turn = tau*(u + rng.random())
    drift = .5*np.sin(turn) + .3*np.sin(2*turn + rng.random()*6) + .12*np.sin(5*turn)
    y, bend, eye = (v-.5)*across, 0, np.zeros_like(v)
    for _ in range(knots):
        centre, size = (rng.random(), rng.uniform(.25, .75)), rng.uniform(.008, .014)
        x = ((u-centre[0]+.5) % 1 - .5)*LENGTH
        gap = (v-centre[1])*across
        near = np.hypot(x/1.7 + .25*gap, gap)/size
        bend = bend + np.sign(gap)*size*.9*np.exp(-(x/(3.1*size))**2 - (gap/(2*size))**2)
        core = .62 + .3*np.clip(1.1-near*1.5, 0, 1) + .08*np.sin(near*15)
        eye = np.maximum(eye, np.clip((1.2-near)*2.6, 0, 1)*core)
    late = rings(y - bend, depth + .011*drift, (rng.uniform(-.4, .4)*across, 0), rng.uniform(.0045, .0065))
    fibre = noise(rng, v.shape, (1, 60)) + .7*noise(rng, v.shape, (1, 17))
    broad = noise(rng, v.shape, (region.h, 190))
    seam = joint(v, 1.3/region.h)
    colour = blend(EARLY, LATE, .62*late)*(1 + .034*fibre + .035*broad)[..., None]
    colour = blend(colour, KNOT, .85*eye)*rng.uniform(.93, 1.04)*(1 - .5*seam)[..., None]
    torn = np.clip(noise(rng, v.shape, (2, 26)) - 1.55, 0, 1)
    height = .62 + .11*late + .05*fibre - .45*seam - .3*torn + .1*eye
    atlas.paint(region, colour*(1 - .3*torn)[..., None], height,
                .9 - .12*late + .08*torn - .22*eye, open_=1 - .6*seam)


def crosscut(atlas, region, rng, centre, across=WIDTH, depth=THICKNESS):
    """Curved years, rays, drying checks and a trace of the saw blade."""
    v, u = region.grid
    x, y = (u-.5)*across, (v-.5)*depth
    late = rings(x, y, centre, rng.uniform(.0055, .0085))
    angle = np.arctan2(y - centre[1], x - centre[0])
    radius = np.hypot(x - centre[0], y - centre[1])
    check = np.zeros_like(v)
    for _ in range(rng.choice((0, 0, 1, 1, 2))):
        at = np.arctan2(rng.uniform(-.4, .4)*depth - centre[1], rng.uniform(-.45, .45)*across - centre[0])
        inner = rng.uniform(.0, .06)
        width = np.abs(np.angle(np.exp(1j*(angle-at))))*radius
        reach = np.clip((radius-inner)*80, 0, 1)*np.clip((inner + rng.uniform(.03, .08) - radius)*60, 0, 1)
        check = np.maximum(check, np.clip(1.15 - width/.001, 0, 1)*reach)
    blade = np.sin(60*(u + .25*v) + rng.random()*6)
    damp = noise(rng, v.shape, (region.h/2, region.w/4))
    seam = np.maximum(joint(v, 1.5/region.h), joint(u, 1.5/region.w))
    colour = blend(EARLY*.95 + (4, -2, -8), LATE*.86, .85*late)*(1 + .02*blade + .05*damp)[..., None]
    colour = blend(colour, CRACK, .9*check)*rng.uniform(.88, 1.03)*(1 - .55*seam)[..., None]
    atlas.paint(region, colour, .6 + .12*late + .03*blade - .5*check - .45*seam,
                .97 - .05*late, open_=1 - .6*np.maximum(seam, check))


def bearer(atlas, rng):
    """The skid is older wood, greyed outside and crushed dark along its loaded upper edge."""
    lengthwise(atlas, SKID, rng, .14, .05, 3)
    crosscut(atlas, HEART, rng, (.012, -.02), .167, .14)
    for region, depth in ((SKID, 4), (HEART, 5)):
        v, _ = region.grid
        crush = .8*np.clip(1 - v*depth, 0, 1)
        old = atlas.colour[region.slices]
        old[:] = blend(old*(.71, .69, .7), CRACK, .42*crush)
        atlas.height[region.slices] -= .18*crush


def webbing(atlas, rng):
    """Woven polyester. Sun has taken the green, dirt has settled between the ribs."""
    v, u = STRAP.grid
    rib = np.sin(u*tau*128 + tau*v)
    fade = noise(rng, v.shape, (12, 32)) + .6*noise(rng, v.shape, (3, 5))
    hem = joint(v, .16)
    dirt = np.clip(noise(rng, v.shape, (4, 14)) - .5, 0, 1)
    colour = np.array((101, 116, 98))*(1 + .05*rib + .07*fade - .24*hem)[..., None]
    atlas.paint(STRAP, blend(colour, np.array((112, 96, 72)), .5*dirt), .55 + .08*rib - .2*hem,
                .84 + .1*dirt, open_=1 - .3*hem)


def zinc(atlas, rng):
    """Dull galvanised steel with rust where hands and hooks have worn the coat."""
    v, u = CLAMP.grid
    spangle = noise(rng, v.shape, (5, 6))
    rust = np.clip(joint(v, .14) + joint(u, .07) + .7*noise(rng, v.shape, (4, 5)) - .95, 0, 1)
    colour = np.array((172, 177, 176))*(1 + .06*spangle)[..., None]
    atlas.paint(CLAMP, blend(colour, np.array((112, 67, 42)), .8*rust), .55 + .05*spangle + .08*rust,
                .47 + .42*rust, .85*(1-rust))


@lru_cache
def timber():
    atlas, rng = Atlas(2.6), np.random.default_rng(1370)
    for row in range(ROWS):
        lengthwise(atlas, EDGES.part(0, row, 1, ROWS), rng, THICKNESS, rng.uniform(.03, .09), row % 3 == 1)
        for column in range(COLUMNS):
            centre = rng.uniform(-.07, .07), rng.choice((-1, 1))*rng.uniform(.012, .085)
            crosscut(atlas, ENDS.part(column, row, COLUMNS, ROWS), rng, centre)
    for column in range(COLUMNS):
        lengthwise(atlas, FACES.part(0, column, 1, COLUMNS), rng, WIDTH, rng.uniform(.012, .05), 1 + column % 2)
    bearer(atlas, rng)
    webbing(atlas, rng)
    zinc(atlas, rng)
    return atlas
