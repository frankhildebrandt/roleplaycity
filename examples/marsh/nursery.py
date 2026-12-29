"""Curved conservatory, cutting beds and the trust box at Farbenrain."""

from functools import lru_cache, partial
from math import cos, pi, sin, tau
from random import Random

import greenware as gw
from PIL import Image, ImageDraw

from craft import block, brace, sheet
from masonry import carpet
from signs import text
from surfaces import (BEAM, BRASS, CREAM, DECK, IRON, OAK, PETROL, SOAP, WINE, ZINC, setts)

TRIM, MINT, BERRY = "#286059", "#88C7B5", "#9E3557"


def greenhouse(m):
    """Opal roof panes, open ventilation bays, and clear portals at both ends."""
    n = (18, 12, 8)[m.lod]
    arc = [(4.2*cos(pi*i/n), 2.85+2.581*sin(pi*i/n)) for i in range(n+1)]
    carpet(m, setts, -4.18, 4.18, 0, 12)
    for i, ((x, z), (u, h)) in enumerate(zip(arc, arc[1:])):
        paint = ("#89B6BE", "#A9CFD1", "#98C7CE")[i % 3]
        sheet(m, paint, [(x, 0, z), (u, 0, h), (u, 12, h), (x, 12, z)])
        if m.near:
            m.box(CREAM, (x, 6, z), (.045, 12.06, .063))
    for sign in (-1, 1):
        block(m, MINT, (sign*4.141, 6, .375), (.18, 12, .75))
        for y in (0, 12):
            block(m, MINT, (sign*2.824, y, .373), (2.616, .22, .746))
            m.box(TRIM, (sign*1.453, y, 1.53), (.147, .241, 3.06))
            m.solid(f"jamb_{len(m.boxes)}", (sign*1.453, y, 1.53), (.147, .241, 3.06))
            if m.near:
                for k in range(1, 5):
                    a = k*pi/5.5
                    brace(m, SOAP, (0, 2.915), (sign*4.2*cos(a), 2.85+2.581*sin(a)), y, .057)
                for x in (2.351, 3.247):
                    m.box(CREAM, (x*sign, y, 1.784), (.054, .11, 2.115))
                for z in (.789, 2.314):
                    m.box(TRIM, (sign*2.817, y, z), (2.645, .183, .091))
        for z in (.786, 2.836):
            m.box(TRIM, (sign*4.174, 6, z), (.201, 12.23, .125))
        if m.near:
            m.box(CREAM, (sign*4.145, 6, 2.193), (.074, 12, .068))
            for j in range(6):
                m.box(CREAM, (sign*4.151, 1+2*j, 1.772), (.066, .062, 2.003))
        if m.fine:
            for j in range(6):
                m.box("#B4D8D5", (sign*4.345, 1+2*j, 2.511), (.035, 1.84, .662),
                      turn=(0, -sign*28, 0))
    for j in range(0, 7, 1 if m.near else 2):
        y = 2*j
        m.rail(TRIM, [(x, y, z) for x, z in arc], .087 if j in (0, 6) else .067, sides=8)
        block(m, TRIM, (0, y, 2.865), (8.414, .117, .147))
        for side in (-1, 1):
            m.box(TRIM, (4.146*side, y, 1.432), (.151, .151, 2.864))
    m.box(TRIM, (0, 6, 5.466), (.19, 12.38, .142))
    for y in (0, 12):
        m.disc(BRASS, (0, y, 5.805), .042, .747, sides=8)
        m.oval(BRASS, (0, y, 6.149), (.11, .11, .17), sides=9)
    m.solid("roof", (0, 6, 5.02), (6.34, 12, .29))


@lru_cache
def instructions():
    image = Image.new("RGB", (432, 280), PETROL)
    d = ImageDraw.Draw(image)
    d.rounded_rectangle((7, 7, 424, 272), 13, outline=CREAM, width=4)
    for y, line, size in ((55, "HOFKASSE", 52), (121, "1 STIEL  /  1 MÜNZE", 33),
                          (190, "SCHERE BITTE", 31), (232, "ZURÜCKLEGEN", 31)):
        text(d, (216, y), line, size, CREAM, 1)
    return image


def honesty(m):
    block(m, TRIM, (0, 0, .456), (2.433, .92, .912))
    m.box(DECK, (0, -.053, .951), (2.579, 1.077, .078), .012)
    for sign in (-1, 1):
        x = sign*1.138
        m.box(OAK, (x, .353, 1.671), (.111, .133, 1.398))
        brace(m, TRIM, (0, 2.774), (sign*1.47, 2.19), 0, .118, 1.629)
        if m.near:
            brace(m, CREAM, (0, 2.779), (sign*1.498, 2.19), -.822, .181)
    m.box(OAK, (0, .395, 2.145), (2.534, .184, .151))
    m.framed(BEAM, (0, .264, 1.776), (1.22, .108, .78), instructions, (1.153, .72), .018)
    m.box(BERRY, (0, -.018, 1.161), (.536, .348, .342), .031)
    m.box(BRASS, (0, -.018, 1.348), (.563, .359, .035))
    m.box(IRON, (0, -.041, 1.369), (.178, .042, .009))
    if m.near:
        m.disc(IRON, (0, -.198, 1.182), .037, .033, "+y", 12)
        for i in range(-7, 8):
            m.box(MINT if i % 2 else SOAP, (i*.156, -.47, .486), (.144, .036, .827))
        for sign in (-1, 1):
            m.box(ZINC, (.598, -.294, 1.007), (.329, .032, .018), turn=(0, 0, sign*12))
            m.oval(WINE, (.744, -.294+sign*.063, 1.01), (.068, .045, .023), sides=8)
        if m.fine:
            m.disc(BRASS, (.554, -.294, 1.025), .023, .017, sides=10)


def flower(m, x, y, z, colour, tall):
    """Angle a star of petals and its seed head around the same axis."""
    n = 18 if m.fine else 10
    size = .167 if m.fine else .236
    tilt = .89 if tall else .23

    def ring(count, r, h, scallop):
        for j in range(count):
            angle = tau*j/count
            u = r*(scallop if j % 2 else 1)
            v = u*sin(angle)
            yield x+u*cos(angle), y+v*cos(tilt), z+v*sin(tilt)+h

    points = [(x, y, z-.059), (x, y, z+.019), *ring(n, size, .049, .65)]
    faces = []
    for j in range(n):
        a, b = 2+j, 2+(j+1) % n
        faces.extend(((0, b, a), (1, a, b)))
    m.put(colour, gw.mesh(points, faces, crease_deg=64))
    if m.fine:
        eye = [(x, y, z+.064), *ring(8, size*.39, .041, 1)]
        m.put("#58322A" if tall else BRASS, gw.mesh(eye, [(0, 1+i, 1+(i+1)%8) for i in range(8)]))


def field(m, colours, height):
    rng = Random(round(height*100))
    block(m, "#654032", (0, 0, .072), (1.36, 4, .144))
    if not m.near:
        m.box("#476235", (0, 0, height*.401), (1.24, 3.98, height*.61))
        for i, colour in enumerate(colours):
            m.oval(colour, (.031*cos(i), (i-1)*1.336, height*.805), (.677, .799, height*.199), sides=5)
        return
    for sign in (-1, 1):
        m.box(DECK, (sign*.68, 0, .092), (.055, 4, .184))
    count = 28 if m.fine else 15
    for i in range(count):
        x = ((i % 3)-1)*.383+rng.uniform(-.11, .11)
        y = -1.74+3.48*(i//3)/((count-1)//3)+rng.uniform(-.108, .108)
        h = height*rng.uniform(.78, 1.07)
        if i % 2 == 0 or not m.fine:
            m.oval(("#38582D", "#789348", "#537536")[i % 3], (x, y, height*.397),
                   (.323, .36, height*.321), sides=5)
        if m.fine:
            m.disc("#456536", (x, y, (h+.11)/2), .016, h-.11, sides=5)
            for side in (-1, 1):
                sheet(m, "#648633", [(x, y, h*.44), (x+.17*side, y-.091, h*.65),
                                     (x+.291*side, y, h*.737), (x+.171*side, y+.08, h*.635)])
        flower(m, x, y, h, colours[i % 3], height > 1)


flowers = {
    "mohn": partial(field, colours=("#E13435", "#FD6351", "#B21B34"), height=.78),
    "malven": partial(field, colours=("#8B4DA2", "#DB85C1", "#B25DC5"), height=.91),
    "sonnen": partial(field, colours=("#FFC541", "#F5AB23", "#FFDF59"), height=1.27),
}
