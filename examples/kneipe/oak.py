"""Oiled oak with lengthwise pores, end grain and traces of service at real scale."""

from math import tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter


def moisture(size):
    """Partial wet rings, drying wipe arcs and small beads, clear of the board joints."""
    wet = Image.new("L", size)
    pen = ImageDraw.Draw(wet)
    rng = Random(197)
    w, h = size
    for u, v, r in ((.319, .475, .038), (.71, .813, .041), (.703, .253, .035)):
        x, y = u*w, v*h
        for offset, strength in ((0, 204), (-.004, 86), (.003, 53)):
            a = (r+offset)*h
            pen.arc((x-a, y-a, x+a, y+a), 44, 197, strength, 2)
            pen.arc((x-a, y-a, x+a, y+a), 236, 305, strength, 1)
        for _ in range(10):
            a, b = x+rng.gauss(0, .041*h), y+rng.gauss(0, .026*h)
            pen.ellipse((a, b, a+rng.randint(1, 3), b+1), rng.randrange(60, 242))
    for i in range(7):
        pen.arc((.35*w, .39*h+i, .69*w, .68*h+i), 193, 296-i, 24+i*4, 1)
    return np.asarray(wet.filter(ImageFilter.GaussianBlur(.65))) / 255


def heartwood(key):
    """Span 1.8 m from joint to joint. Both ends sample the same fibres."""
    frame = key in ("skirt", "lacquer")
    w, h = (180, 100) if frame else (504, 280)
    y, x = np.indices((h, w))
    u, z = tau*x/(w-1), y/(h-1)
    phase = z + .004*np.sin(2*u + z*18) + .002*np.cos(5*u - z*36)
    swell = np.exp(5*(np.cos(u - z*7) - 1))
    phase += .016*swell*np.sin(32*z + u)
    figure = phase*373 + 2.3*np.sin(phase*77) + .9*np.cos(phase*155)
    pores = (.5 + .5*np.cos(figure))**6
    bands = np.sin(figure*.46) + .68*np.sin(figure*.125 + 3*z)
    gain = 1 + .058*bands - .126*pores + .023*np.cos(figure*2.7 + .28*np.sin(12*u))
    base = {"skirt": (125, 68, 42), "lacquer": (31, 94, 96)}.get(key, (179, 110, 63))
    rough = 123 + 16*pores + 8*bands
    if key == "barwood":
        wear = np.exp(-((z-.574)/.035)**2) + np.exp(-((z-.922)/.039)**2)
        wet = moisture((w, h))
        gain += .044*wear - .25*wet
        rough -= (29 + 10*np.sin(u*3))*wear + 115*wet
    if key == "lacquer":
        gain = .62 + .38*gain
        rough += 12
    color = (gain[..., None]*base).clip(0, 255).astype("uint8")
    finish = np.zeros_like(color)
    finish[..., 0] = 255
    finish[..., 1] = rough.clip(28, 196).astype("uint8")
    return Image.fromarray(color), Image.fromarray(finish)


def endgrain():
    """Expose the growth rings on free ends, never along the grain."""
    y, x = np.indices((20, 200))
    rings = np.hypot(x-71, 2*y+86) + .36*np.cos(x*.3)
    gain = .94 + .067*np.sin(1.38*rings) + .046*np.cos(2.31*rings)
    paint = Image.fromarray((gain[..., None]*(153, 85, 49)).astype("uint8"))
    return paint, Image.new("RGB", paint.size, (255, 141, 0))
