"""Balkenbruch. A drive-through mill under a raised ridge, with a working timber yard."""

from dataclasses import replace
from functools import cache
from math import cos, sin, tau

import numpy as np
from PIL import Image, ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.inselleben.finishes import wood
from examples.restaurant.model import take_face
from examples.woodland.boards import wall
from examples.woodland.coating import coat
from examples.woodland.materials import (
    CEDAR, CREAM, GOLD, IRON, OXIDE, STEEL, TAR, TEAL,
    beam, placard, printwork,
)
from examples.woodland.mill_floor import mill_floor
from examples.woodland.mill_frame import cladding, doorway, frame, post, roofing, seams, timber, windows
from examples.woodland.saw import machine


def hall(m):
    depth = 16
    zinc = roofing()
    mill_floor(m)
    m.solid("roof", (0, 8, 5.18), (14.7, depth, .23))
    for side in (-1, 1):
        x = side*7.1
        wall(m, cladding(), (x, 8, .805), (.2, depth, 1.61))
        wall(m, cladding(), (x, 8, 4.46), (.2, depth, 1.48))
        if m.near:
            windows(m, x)
        for y in (0, 4, 8, 12, 16):
            post(m, side*6.94, y)
        for y in (0, 16):
            wall(m, cladding(True), (side*5.15, y, 2.55), (3.74, .22, 5.1))
            if m.near:
                doorway(m, side, y)
        beam(m, zinc, (side*7.96, 5.07), (side*2.18, 6.61), 8, 17.86, .225)
        beam(m, zinc, (side*2.96, 7.07), (0, 7.89), 8, 17.82, .212)
        m.box(IRON, (side*7.91, 8, 5.01), (.14, 17.88, .22))
        timber(m, (side*2.38, 8, 6.52), (.175, 16.42, .18))
        timber(m, (side*2.38, 8, 7.05), (.175, 16.42, .16))
        if m.near:
            for y in (-.936, 16.936):
                beam(m, CREAM, (side*7.95, 5.07), (side*2.18, 6.61), y, .099, .25)
                beam(m, CREAM, (side*2.96, 7.07), (0, 7.89), y, .095, .23)
            for i in range(1, 13):
                m.box(STEEL, (side*2.38, i*1.25, 6.8), (.11, .08, .58))
        if m.fine:
            seams(m, (side*7.94, 5.19), (side*2.23, 6.712), .025)
            seams(m, (side*2.94, 7.175), (0, 8.0), .0235)
    for y in (0, 4, 8, 12, 16) if m.near else (0, 16):
        frame(m, y)
    if m.near:
        m.box(GOLD, (0, 8, 4.61), (.19, 16.6, .35))
        m.box(TAR, (0, 8, 4.415), (.31, 16.61, .056))
        m.box(OXIDE, (0, 3.68, 4.24), (.52, .77, .35), .035)
        m.disc(GOLD, (0, 3.68, 3.31), .154, .183, "+x")
        for y in (3.54, 3.82):
            m.rail(IRON, [(0, y, 3.31), (0, y, 4.19)], .019)
        m.rail(IRON, [(0, 3.68, 3.26), (0, 3.68, 3.06), (0, 3.54, 2.95),
                      (0, 3.41, 3), (0, 3.39, 3.11)], .034, .05)


def sign(m):
    placard(m, (0, 0, 0), (6.2, .16, 1.38),
            printwork("BALKENBRUCH", "SÄGEWERK  ·  HOLZ AB HOF", TEAL, CREAM), CEDAR)
    for x in (-2.44, 2.44):
        m.box(IRON, (x, .128, -.25), (.125, .162, 1.36))


def cyclone(m):
    """A tapered chip collector with a ring ladder and return duct to the west wall."""
    metal = "#92A5A2"
    m.solid("silo", (0, 0, 5.1), (2.79, 2.79, 10.2))
    m.lathe(metal, (0, 0, 0), [(0, .35), (.7, .35), (.72, 1.63), (1.58, 4.03),
                               (1.58, 9.84), (.57, 10.69), (.55, 11.46), (0, 11.46)], 24)
    m.rail(STEEL, [(0, 0, 8.96), (2.67, 0, 8.96), (4.49, 0, 5.95), (4.49, 0, 4.16)],
           .246, .44, 14)
    for side in (-1, 1):
        for y in (-1.04, 1.04):
            m.box(OXIDE, (side*1.02, y, 2.92), (.19, .19, 5.84))
            if m.near:
                beam(m, OXIDE, (side*1.02, .38), (-side*1.02, 2.84), y, .12, .13)
        if m.near:
            m.box(OXIDE, (side*.296, -1.69, 5.41), (.064, .064, 10.03))
    for z in (4.05, 8.82, 9.82):
        m.disc(OXIDE, (0, 0, z), 1.61, .19 if z != 8.82 else .6, sides=24)
    if m.near:
        for i in range(27):
            m.box(STEEL, (0, -1.69, .65+i*.37), (.59, .05, .047))
        for z in (5.16, 6.37, 7.58):
            m.disc(IRON, (0, 0, z), 1.596, .072, sides=24)
        if m.fine:
            for z in (4, 5.5, 7, 8.5, 10):
                arc = [(.37*cos(i*tau/20), -1.69-.46*sin(i*tau/20), z) for i in range(11)]
                m.rail(IRON, arc, .029, sides=6)


@cache
def rings():
    """Vary the width of the latewood bands around an off-centre heart and split the drying ends."""
    rng = np.random.default_rng(42)
    y, x = np.indices((192, 192))
    edge = np.hypot(x-95.5, y-95.5)+grain(rng, x.shape, 4)
    radius = np.hypot(x-90, y-101)+1.8*grain(rng, x.shape, 24)+.34*grain(rng, x.shape, 6)
    phase = radius*1.52+1.66*np.sin(radius*.13)+.52*np.sin(radius*.54)
    late = (.5+.5*np.cos(phase))**5
    shade = rng.normal(0, 5, x.shape) + 6*grain(rng, x.shape, 8) - 42*late
    shade += 29*np.clip((edge-55)/29, 0, 1) - 22*np.exp(-radius/27)
    cut = [187, 131, 76]+shade[..., None]*[1, .95, .76]
    cut[edge > 89] = ([93, 62, 42]+.61*shade[..., None])[edge > 89]
    image = tile(cut).convert("RGB")
    draw = ImageDraw.Draw(image)
    for angle, start in ((.54, 4), (2.31, 47), (3.53, 65), (4.72, 31)):
        path = [(90+r*cos(angle)+rng.normal(), 101+r*sin(angle)+rng.normal()) for r in range(start, 104, 7)]
        draw.line(path, "#603823")
        draw.line(path[-5:], "#4E301F", 2)
    return coat(image, .74, depth=.38)


@cache
def bark():
    """Split the bark into narrow longitudinal scales and shade the sheltered underside."""
    rng = np.random.default_rng(42)
    ridges = grain(rng, (48, 224), 4).astype("float32")
    strips = np.asarray(Image.fromarray(ridges).resize((224, 384)))
    fissure = strips+.22*grain(rng, strips.shape, 4)
    shade = 14*strips + 9*grain(rng, strips.shape, 8) + rng.normal(0, 7, strips.shape)
    shade -= 39*np.exp(-(fissure/.19)**2)
    shade -= 22*np.maximum(0, -np.sin(np.linspace(0, tau, shade.shape[1])))
    return coat(tile([105, 75, 55]+shade[..., None]).convert("RGB"), .9, depth=1.6)


@cache
def sleeper():
    """Stain the oak against the ground and at the four load points under the bottom logs."""
    oak = np.asarray(wood("#72482F"), float)
    x = np.linspace(-1.385, 1.385, oak.shape[1])
    damp = np.linspace(1, 0, oak.shape[0])[:, None]**3
    load = np.exp(-((abs(abs(x)-.548)-.274)/.146)**2)
    return coat(tile(oak-(23*damp+25*load)[..., None]).convert("RGB"), .81, depth=.65)


@cache
def sleeper_end():
    """Keep the cut rings at trunk scale and stain the end grain near the soil."""
    woodcut = np.asarray(rings().crop((37, 45, 101, 109)), float)
    stain = np.linspace(.46, .64, 64)[:, None, None]
    return coat(tile(woodcut*stain).convert("RGB"), .84, depth=.43)


def trunk(m, at, length, angle, radius=.276, sides=12):
    """Rotate the checks on both ends and return the actual bearing height of the faceted log."""
    log = m.disc(bark(), at, radius, length, "+y", sides)
    if cos(angle) < 0:
        log.uv0[:, 1] = 1-log.uv0[:, 1]
    x, _, z = at
    rotation = np.array(((cos(angle), -sin(angle)), (sin(angle), cos(angle))))
    radial = log.positions[:, (0, 2)] - (x, z)
    uv = radial @ rotation / (2*radius) + .5
    if m.fine:
        theta = np.arctan2(radial[:, 1], radial[:, 0])
        knots = .024*np.sin(3*theta+angle)+.017*np.sin(7*theta-angle+log.positions[:, 1])
        log.positions[:, (0, 2)] += radial*(knots*np.sin(2*theta)**2)[:, None]
    for sign in (-1, 1):
        indices = take_face(log, 1, sign)
        m.parts.append((rings(), replace(log, indices=indices, uv0=uv.copy())))
    return log.positions[:, 2].min()


def logs(m):
    m.solid("stack", (0, 0, .68), (2.29, 5.64, 1.36))
    m.solid("top", (0, 0, 1.53), (1.15, 5.64, .46))
    bearing = np.inf
    for row in range(4):
        for i in range(4-row):
            k = 7*row+i
            x, z = (i-1.5+.5*row)*.548, .453+.475*row
            length = 5.58+.21*sin(k*2)
            bearing = min(bearing, trunk(m, (x, 0, z), length, k*2.39))
    for y in (-2, 2):
        beam = m.box(sleeper(), (0, y, bearing/2), (2.77, .18, bearing), .012)
        for sign in (-1, 1):
            face = take_face(beam, 0, sign)
            m.parts.append((sleeper_end(), replace(beam, indices=face, uv0=beam.uv0.copy())))
    if m.near:
        for side in (-1, 1):
            for y in (-2, 2):
                m.box(IRON, (side*1.196, y, .67), (.098, .21, 1.34))
                m.box(GOLD, (side*1.196, y, 1.27), (.103, .213, .089))


def saw(m):
    m.solid("track", (0, 0, .62), (1.29, 7.4, 1.24))
    m.solid("saw", (0, 0, 1.6), (1.87, .84, 3.2))
    bearing = trunk(m, (0, -1.97, 1.27), 3.24, .23, .244, 24 if m.fine else 16)
    machine(m, bearing)


models = {"wald_halle": hall, "wald_saegewerk": sign, "wald_abscheider": cyclone,
          "wald_rundholz": logs, "wald_gatter": saw}
