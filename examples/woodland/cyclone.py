"""The galvanised chip collector outside the west wall of Balkenbruch."""

from math import tau

import greenware as gw
import numpy as np

from examples.restaurant.model import take_face
from examples.woodland import cyclone_metal as metal
from examples.woodland.coating import planar
from examples.woodland.cyclone_duct import duct, lid, skin
from examples.woodland.materials import beam

COLLAR = 4.05
WIDTH = .19


def vessel(m):
    """Unroll each sheet with a hard crease at the changes of taper and a smooth circumference."""
    sides = m.sides(24)
    angle = np.arange(sides)*tau/sides
    circle = np.column_stack((np.cos(angle), np.sin(angle), np.zeros(sides)))

    def ring(radius, z):
        return radius*circle+(0, 0, z)

    jacket = metal.jacket()
    rows = (1-metal.DISTANCE/metal.DISTANCE[-1])*(jacket.height-1)
    hoops = [ring(r, z) for r, z in metal.PROFILE]
    for i in range(len(hoops)-1):
        skin(m, jacket, hoops[i:i+2], rows[i:i+2])
    lid(m, metal.duct(), hoops[0], 576, 70, bottom=True)
    lid(m, metal.duct(), hoops[-1], 576, 80)
    for z, width, row, half in ((COLLAR, WIDTH, 16, 15), (8.82, .6, 64, 31), (9.82, WIDTH, 112, 15)):
        lo, hi = ring(1.61, z-width/2), ring(1.61, z+width/2)
        skin(m, metal.belts(), [lo, hi], (row+half, row-half))
        lid(m, metal.frame(), lo, 128+2*row, 36, bottom=True)
        lid(m, metal.frame(), hi, 128+2*row, 36)
    if m.fine:
        for z in metal.HOOPS:
            row = np.interp(z, metal.PROFILE[:, 1], rows)
            lo, hi = ring(1.596, z-.036), ring(1.596, z+.036)
            skin(m, jacket, [lo, hi], (row+3, row-3))
            lid(m, metal.duct(), lo, 580, 33, bottom=True)
            lid(m, metal.duct(), hi, 580, 33)


def enamel(part, offset, density=56):
    """Keep the damp line at ground level on both the cross-braces and the uprights."""
    centre = part.positions.mean(axis=0)
    uv = planar(part, centre, (0, 2, 1))
    part.uv0 = ((offset, 758-centre[2]*72)+uv*(density, -72))/(np.array(metal.frame().size)-1)


def supports(m):
    """Stop the legs at the underside of the lower collar."""
    leg = COLLAR-WIDTH/2
    for side in (-1, 1):
        for y in (-1.04, 1.04):
            part = m.box(metal.frame(), (side*1.02, y, leg/2), (.19, .19, leg))
            enamel(part, 64+side*(22+11*y))
            if m.near:
                beam(m, metal.frame(), (side*1.02, .38), (-side*1.02, 2.84), y, .12, .13)
                enamel(m.parts[-1][1], 64)


def guard(m, z):
    """Curl a steel flat around the climber and return both ends into the stiles."""
    arc = np.linspace(0, tau/2, 9)
    path = np.column_stack((.37*np.cos(arc), -1.69-.46*np.sin(arc), np.full_like(arc, z)))
    path[[0, -1], 0] = .296, -.296
    strap = [(-.014, -.026), (.014, -.026), (.014, .026), (-.014, .026)]
    part = m.put(metal.duct(), gw.sweep(strap, path, crease_deg=61))
    uv = planar(part, (0, -1.93, z), (0, 1, 2))
    part.uv0 = ((68, 377)+uv*120)/(np.array(metal.duct().size)-1)


def saddle(m, x, z, *, anchored=False):
    """Face the bolt outwards and omit the buried end of each wall bracket."""
    depth = .248 if anchored else .094
    at = (x, -1.744+depth/2, z)
    part = m.box(metal.treads(), at, (.098, depth, .088))
    if anchored:
        take_face(part, 1, 1)
    uv = planar(part, at, (0, 2, 1))
    front = part.normals[:, 1] < -.5
    texels = (28, 94)+uv*150
    texels[front] = (64, 143)+uv[front]*240
    part.uv0 = texels/(np.array(metal.treads().size)-1)


def ladder(m):
    """Weld the rungs inside the rails and clamp both rails to all three painted collars."""
    back, front, height = 1.395, 1.78, 10.425
    m.solid("ladder", (0, -(front+back)/2, height/2), (.756, front-back, height))
    for side in (-1, 1):
        x = side*.296
        stile = m.box(metal.frame(), (x, -1.69, height/2), (.064, .064, height))
        enamel(stile, 64+side*48, 172)
        shoe = m.box(metal.treads(), (x, -1.69, .022), (.164, .18, .044))
        take_face(shoe, 2, -1)
        uv = planar(shoe, (x, -1.69, .022), (0, 1, 2))
        shoe.uv0 = ((22, 38)+uv*160)/(np.array(metal.treads().size)-1)
        saddle(m, x, 1.39)
        for z in (4.085, 8.665, 9.79):
            saddle(m, x, z, anchored=True)
    for i in range(27):
        at = (0, -1.69, .65+i*.37)
        tread = m.box(metal.treads(), at, (.59, .05, .047))
        for end in (-1, 1):
            take_face(tread, 0, end)
        uv = planar(tread, at, (0, 1, 2))
        tread.uv0 = ((64, 8+i*37%112)+uv*202)/(np.array(metal.treads().size)-1)
    if m.fine:
        for z in (4, 5.5, 7, 8.5, 10):
            guard(m, z)


def cyclone(m):
    m.solid("silo", (0, 0, 5.1), (2.79, 2.79, 10.2))
    vessel(m)
    duct(m)
    supports(m)
    if m.near:
        ladder(m)
