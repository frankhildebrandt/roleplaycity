"""Soft towels compressed at the paper band of a collection parcel."""

from functools import cache
from math import sin, tau

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from paint import AQUA, BRASS, INK, IVORY, MINT, TEAL, WHITE
from signs import text
from weave import woven


@cache
def terry():
    """Three cottons share one print, with a woven stripe following the folds."""
    image = Image.new("RGB", (1152, 48))
    d = ImageDraw.Draw(image)
    for i, colour in enumerate((AQUA, MINT, WHITE)):
        start = 384*i
        d.rectangle((start, 0, start+383, 47), colour)
        for x, width in ((67, 5), (82, 15), (99, 3)):
            d.line((start+x, 0, start+x, 47), TEAL, width)
        d.line((start+82, 0, start+82, 47), IVORY, 2)
    return woven(image)


def wrap(m, stations, profiles, outline, layer, z):
    """Unroll the full fold once so pinched ends share the same yarns. Split UVs under the towel."""
    points, uv, faces = [], [], []
    n = len(outline)
    lengths = np.linalg.norm(np.diff(outline + outline[:1], axis=0), axis=1)
    distances = np.r_[0, lengths.cumsum()]
    for row, (x, profile) in enumerate(zip(stations, profiles)):
        loop = profile + profile[:1]
        for i, ((y, h), distance) in enumerate(zip(loop, distances)):
            distance += np.sign(y) * (h - outline[i % n][1])
            points.append((x, y, z+h))
            uv.append(((layer+.5+x/.48)/3, distance/.06))
            if row and i:
                j = len(points)-1
                faces.extend(((j-n-2, j-n-1, j), (j-n-2, j, j-1)))
    for row in (0, len(stations)-1):
        first = len(points)
        for y, h in profiles[row]:
            points.append((stations[row], y, z+h))
            uv.append(((layer+.5+(h-.046)/.48)/3, y/.06))
        cap = len(points)
        points.append((stations[row], 0, z+.046))
        uv.append(((layer+.5)/3, 0))
        for i in range(n):
            a, b = first+i, first+(i+1) % n
            faces.append((cap, a, b) if row else (cap, b, a))
    m.put(terry, gw.mesh(points, faces, uv0=uv, crease_deg=65))


def folded(m, layer, colour):
    """Press each layer level in the centre and vary the doubled front edge towards both ends."""
    w, z = .23-.004*layer, .092*layer
    if not m.near:
        m.box(colour, (0, 0, z+.046), (2*w, .39, .092))
        return
    outline = [(-.158, 0), (.158, 0), (.184, .008), (.196, .032), (.196, .059),
               (.184, .083), (.158, .092), (-.158, .092), (-.185, .083), (-.196, .065),
               (-.19, .053), (-.175, .046), (-.19, .041), (-.195, .025), (-.185, .01)]
    stations = [-w, -w+.023, -.128, -.025, .04, .122, w-.028, w]
    if not m.fine:
        outline = [outline[i] for i in (0, 1, 3, 5, 6, 7, 9, 13)]
        stations = [-w, -w+.023, .04, .122, w-.028, w]
    profiles = []
    for x in stations:
        tip = abs(x) == w
        pressed = .04 <= x <= .122
        section = []
        for y, h in outline:
            ripple = sin(x*27 + h*48 + layer*2)
            depth = y * (.85 if tip else 1 if pressed else .993+.037*ripple)
            offset = 0 if pressed else .006*ripple
            height = .046 + (h-.046)*.42 if tip else h + offset*sin(h*tau/.184)
            section.append((depth, height))
        profiles.append(section)
    if m.fine:
        wrap(m, stations, profiles, outline, layer, z)
    else:
        m.put(colour, gw.loft(profiles, path=[(x, 0, z) for x in stations], up=(0, 0, 1), crease_deg=65))


@cache
def docket():
    image = Image.new("RGB", (144, 192), WHITE)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 144, 42), TEAL)
    text(d, (72, 22), "WATTFEIN", 21, WHITE, weight=0)
    text(d, (72, 91), "042", 66, INK)
    for i, w in enumerate((4, 6, 3, 5, 5, 3, 4, 6, 2, 6, 2, 4)):
        x = 14 + i * 10
        d.rectangle((x, 137, x + w, 174), INK)
    return image


def parcel(m):
    """Wrap the bundle in an open-bottom sleeve, flush with the support plane."""
    for layer, colour in enumerate((AQUA, MINT, WHITE)):
        folded(m, layer, colour)
    band = [(-.2, 0), (-.196, 0), (-.196, .276), (.196, .276), (.196, 0), (.2, 0),
            (.2, .28), (-.2, .28)]
    m.put(TEAL, gw.loft([band], .081, axis="+x", at=(.0405, 0, 0)))
    if m.near:
        m.framed(BRASS, (.081, -.2085, .153), (.119, .017, .154), docket, (.106, .143), .005)
