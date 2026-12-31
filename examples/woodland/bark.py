"""Broken pine bark for the infeed log and the stacked timber at Balkenbruch."""

from functools import cache
from math import cos, sin, tau

import numpy as np

from examples.gaengeviertel.surfaces import grain, tile
from examples.woodland.coating import coat


def layout(fresh):
    """Reserve enough repeated columns for the yard logs to turn without opening a seam."""
    return (384, 208, 8) if fresh else (448, 144, 20)


def scales(rng, u, v, columns, rows):
    """Keep neighbouring scales interlocked across the wrap, with a different tint per flake."""
    x, y = u*columns, v*rows
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    centres = rng.uniform(.04, .96, (rows, columns, 3))
    first = second = np.full(x.shape, np.inf)
    colour = np.zeros_like(x)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            a, b, tone = centres[(j+dy)%rows, (i+dx)%columns].transpose(2, 0, 1)
            distance = np.hypot(i+dx+a-x, j+dy+b-y)
            colour = np.where(distance < first, tone, colour)
            second = np.minimum(second, np.maximum(first, distance))
            first = np.minimum(first, distance)
    return second-first, colour-.5


def damage(rng, u, v, fibre, grit, fresh):
    """Expose torn inner bark along handling scrapes and a few sawn branch collars."""
    peeled = np.zeros_like(u)
    scars = [(.054, .31), (.44, .6), (.955, .85)] if fresh else [
        (.17, .082), (.38, .32), (.485, .77), (.68, .47), (.898, .58), (.276, .88)]
    for a, b in scars:
        across = ((u-a+.5)%1-.5)/rng.uniform(.021, .04)
        along = (v-b)/rng.uniform(.04, .075)
        edge = np.hypot(across+.28*along, along)+.33*fibre+.18*grit
        peeled = np.maximum(peeled, np.clip(1.93-1.68*edge, 0, .94))
    knots = [(.98, .615), (.375, .18)] if fresh else [(.07, .31), (.435, .91), (.56, .47)]
    knot = np.zeros_like(u)
    for a, b in knots:
        radius = np.hypot(((u-a+.5)%1-.5)*36, (v-b)*(71 if fresh else 119))+.075*grit
        knot += 34*np.exp(-((radius-1.42)/.26)**2)-46*np.exp(-((radius-1)/.23)**2)
        knot += (radius < .95)*(47+15*np.cos(17*radius))-69*np.exp(-(radius/.42)**2)
    return peeled, knot


@cache
def surface(fresh):
    """Break up the large plates with smaller flakes, transverse checks and damp undersides."""
    rng = np.random.default_rng(763 if fresh else 314)
    height, width, margin = layout(fresh)
    shape = height, width
    y, x = np.indices(shape)
    grit = grain(rng, shape, 2)
    coarse = grain(rng, shape, 16)
    fibre = grain(rng, (height, width*4), 8)[:, ::4]
    u = (x+1.25*coarse+.68*grain(rng, shape, 4)+.4*grit)/width
    v = (y+3.1*grain(rng, shape, 8)+1.2*grit)/height
    gap, face = scales(rng, u, v, 23, 12 if fresh else 21)
    split, chip = scales(rng, u, v, 42, 37 if fresh else 61)
    deep = np.exp(-(gap/.133)**2)*np.clip(.72+.47*coarse+.37*fibre, 0, 1)
    check = np.exp(-(split/.15)**2)*np.clip(.68+.45*fibre, 0, 1)
    lip = np.exp(-((gap-.21)/.095)**2)
    tone = 39*face+24*chip+11*coarse+7*grit+10*fibre+rng.normal(0, 4, shape)
    tone += 14*lip-58*deep-30*check
    dry = np.clip(.42+.34*coarse-.48*face, 0, 1)
    rgb = [109, 67, 41]+tone[..., None]*[1, .95, .88]+dry[..., None]*[-7, 14, 29]
    peeled, knot = damage(rng, u, v, fibre, grit, fresh)
    wood = [190, 132, 71]+(18*fibre+12*grit+6*coarse-27*check)[..., None]
    dirt = np.maximum(0, -np.sin(tau*x/width))**1.5
    rgb += peeled[..., None]*(wood-rgb)+knot[..., None]-dirt[..., None]*[30, 23, 16]
    rough = .87-.18*peeled-.09*dirt
    columns = np.arange(-margin, width+margin+1)%width
    image = tile(rgb[:, columns]).convert("RGB")
    return coat(image, rough[:, columns], depth=1.95)


def wrap(log, fresh, angle, length):
    """Slide and skew the yard logs on one long sheet, always closing a full turn at the cut."""
    height, width, margin = layout(fresh)
    u, v = log.uv0.T
    if fresh:
        y = 3+v*(height-7)
    else:
        u = u+.078*sin(1.2*angle+1)+.054*cos(1.7*angle)*(v-.5)
        span = length*(61+5*sin(2.16*angle))
        start = 3+(height-7-span)*((.1+.104*angle)%1)
        y = start+span*(v if cos(angle) > 0 else 1-v)
    log.uv0 = np.column_stack((margin+width*u, y))/(width+2*margin, height-1)
