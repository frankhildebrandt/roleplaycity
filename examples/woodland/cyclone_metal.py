"""Weathered sheet metal and painted steel on the Balkenbruch chip collector."""

from functools import cache
from math import tau

import numpy as np
from PIL import Image

from examples.gaengeviertel.surfaces import grain, tile
from examples.woodland.coating import coat

PROFILE = np.array([(.7, .35), (.72, 1.63), (1.58, 4.03), (1.58, 9.84), (.57, 10.69), (.55, 11.46)])
DISTANCE = np.r_[0, np.cumsum(np.linalg.norm(np.diff(PROFILE, axis=0), axis=1))]
HOOPS = (5.16, 6.37, 7.58)
MARGIN = 3
PANEL = 56
PITCH = PANEL//2


def rolled(rgb, rough, metal, depth):
    """Continue all channels across the cut, including the neighbours used by the normal map."""
    width = rgb.shape[1]
    columns = np.arange(-MARGIN, width+MARGIN+1) % width
    image = tile(rgb[:, columns]).convert("RGB")
    return coat(image, rough[:, columns], metal[:, columns], depth)


def fold(d):
    """Turn a dark lap into a narrow rolled lip, in texels."""
    return 40*np.exp(-((d+1)/1.07)**2)-39*np.exp(-((d-1)/1.42)**2)


def zinc(rng, shape):
    """Separate the spangle of rolled zinc from long rain marks and chalky patches."""
    spangle = grain(rng, shape, 4)
    chalk = grain(rng, shape, 32)
    marks = grain(rng, (shape[0]//8, shape[1]), 4)
    rows = np.arange(shape[0])
    streak = marks[rows//8]+(rows%8/8)[:, None]*(np.roll(marks, -1, 0)-marks)[rows//8]
    shade = 6*spangle+10*chalk+6*streak+rng.normal(0, 3, shape)
    wet = np.clip(.32+.18*chalk-.21*streak+.1*spangle, 0, 1)
    return shade, wet


@cache
def jacket():
    """Follow the cone and barrel in developed length. Run rust from the lower fasteners."""
    rng = np.random.default_rng(746)
    y, x = np.indices((832, 12*PANEL))
    z = np.interp((1-y/831)*DISTANCE[-1], DISTANCE, PROFILE[:, 1])
    shade, wet = zinc(rng, x.shape)
    theta = tau*x/x.shape[1]
    exposed = .55-.35*np.cos(theta)-.1*np.sin(theta)
    shade += rng.normal(0, 6, 12)[x//PANEL]+fold((x+PITCH)%PANEL-PITCH)
    lines = np.array([.56, 1.63, 3.955, *HOOPS, 8.52, 9.725, 10.69, 11.39])
    row = np.searchsorted((lines[:-1]+lines[1:])/2, z)
    drop = (lines[row]-z)*70
    dx = x%PITCH-PITCH/2
    head = np.hypot(dx, drop-4)
    shade += fold(drop)-51*np.exp(-(head/2.2)**2)+78*np.exp(-(head/1.12)**2)
    shade -= 28*np.exp(-np.maximum(drop, 0)/6)*(drop >= 0)
    trace = rng.uniform(.12, 1, (len(lines), 24))[row, x//PITCH]
    runoff = np.exp(-((dx+1.6*wet)/(1+2*trace))**2-np.maximum(drop-4, 0)/(6+35*trace))
    rust = (drop >= 4)*runoff*trace*(.45+exposed)*(.48+wet)*np.clip(1.6-drop/23, 0, 1)
    dust = np.clip((1.1-z)*1.3+.32*wet, 0, 1)
    oxide = np.clip(.56*wet+.25*exposed+rust+.6*dust, 0, 1)
    rgb = [145, 161, 162]+shade[..., None]+(wet*exposed)[..., None]*[12, 22, 18]
    rgb -= rust[..., None]*[32, 71, 89]+dust[..., None]*[44, 58, 70]
    return rolled(rgb, .38+.44*oxide, .78-.57*oxide, .86)


@cache
def belts():
    """Bake the three bolted split collars separately, with worn rims and broken paint."""
    rng = np.random.default_rng(1984)
    y, x = np.indices((128, 12*PANEL))
    shade, wet = zinc(rng, x.shape)
    edge = np.minimum.reduce([abs(y-k) for k in (0, 32, 96, 128)])
    rims = np.exp(-((edge-2)/1.5)**2)
    bare = np.clip(2.4*wet+1.45*rims+.32*grain(rng, x.shape, 2)-1.81, 0, 1)
    screw = np.hypot(x%PITCH-PITCH/2, edge-6)
    shade += fold((x+PANEL)%(2*PANEL)-PANEL)+24*rims-51*np.exp(-(screw/3)**2)
    bare = np.maximum(bare, np.clip(2.6-screw, 0, 1))
    rgb = [156, 63, 40]+shade[..., None]+bare[..., None]*[22, 106, 112]
    return rolled(rgb, .62-.26*bare+.13*wet, .06+.73*bare, .93)


@cache
def duct():
    """Mark the gores at the two bends and the lap halfway down the return pipe."""
    rng = np.random.default_rng(927)
    y, x = np.indices((640, 128))
    shade, wet = zinc(rng, x.shape)
    shade += fold((x+16)%64-32)
    for joint in (86, 108, 129, 151, 298, 445, 457, 468, 480):
        shade += fold(y-joint)
    shade -= 51*np.exp(-((y-498)/2.5)**2)+43*np.exp(-((y-517)/4)**2)
    rgb = [112, 132, 138]+shade[..., None]+wet[..., None]*[10, 4, -4]
    return rolled(rgb, .34+.36*wet, .8-.4*wet, .79)


@cache
def frame():
    """Scuff the stiles at hand height and darken the feet in the splash zone."""
    rng = np.random.default_rng(721)
    y, x = np.indices((768, 128))
    shade, wet = zinc(rng, x.shape)
    damp = np.clip((y-732)/29+.33*wet, 0, 1)
    grip = np.exp(-((y-650+10*wet)/31)**2)
    edge = np.exp(-((abs(abs(x-64)-48)-4.5)/1.9)**2)
    bare = np.clip(1.82*wet+2.42*grip*edge+.29*grain(rng, x.shape, 2)-1.6, 0, 1)
    rgb = [151, 63, 41]+shade[..., None]+bare[..., None]*[28, 112, 121]
    rgb -= damp[..., None]*[68, 23, 8]
    image = Image.fromarray(np.clip(rgb, 0, 255).astype("uint8"))
    return coat(image, .66-.3*bare+.16*damp, .06+.71*bare, .52)


@cache
def treads():
    """Reserve the bottom strip for the clamp faces below the rows of polished treads."""
    rng = np.random.default_rng(938)
    y, x = np.indices((160, 128))
    shade, wet = zinc(rng, x.shape)
    polished = np.clip(1.08-((x-64)/43)**2-.37*wet+.09*grain(rng, x.shape, 2), 0, 1)
    head = np.maximum(abs(x-64), .5*abs(x-64)+.866*abs(y-143))
    polished[y >= 128] = .21
    polished[head < 3.3] = 1
    shade -= 42*np.exp(-((head-4.1)/1.35)**2)
    shade += fold(abs(y-143)-9)
    rgb = [61, 75, 79]+shade[..., None]+polished[..., None]*[116, 113, 107]
    return coat(tile(rgb).convert("RGB"), .66-.4*polished, .52+.39*polished, .42)
