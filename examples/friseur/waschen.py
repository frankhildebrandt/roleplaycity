"""Backwash unit with a neck cut-out, a recessed ceramic bowl and a flexible hand shower."""

from math import cos, sin, tau

import greenware as gw

from examples.friseur.polster import pad

from material import BLACK, BRASS, CHARCOAL, CHROME, DEEP, INK, LINEN, PEARL, STEEL, TEAL, WALNUT
from stuhl import armrests


def bowl(m):
    """Follow a set of oval sections from the pedestal to the drain via a lowered front lip."""
    n = 56 if m.fine else 20
    rings = [(.204, .174, .618, 0), (.346, .292, .739, .22), (.394, .346, .942, .95),
             (.392, .345, .975, 1), (.367, .32, .994, 1), (.334, .29, .956, 1),
             (.298, .245, .811, .28), (.218, .171, .742, 0), (.053, .053, .712, 0)]
    points, faces = [], []
    for i, (w, d, z, dip) in enumerate(rings):
        for j in range(n):
            angle = j*tau/n
            recess = max(0, -sin(angle))**30
            points.append((w*cos(angle), .649+d*sin(angle)+.054*dip*recess, z-.114*dip*recess))
            if i:
                a = (i-1)*n+j
                b = (i-1)*n+(j+1) % n
                faces += [(a, b, b+n), (a, b+n, a+n)]
    m.put(PEARL, gw.mesh(points, faces, crease_deg=57))
    m.disc(STEEL, (0, .649, .702), .061, .023, sides=24)
    if m.fine:
        m.disc(CHARCOAL, (0, .649, .716), .041, .007)
        for x in (-.023, -.0115, 0, .0115, .023):
            m.box(CHROME, (x, .649, .72), (.005, .064, .005))
        m.rail(BLACK, [(-.147, .334, .977), (-.093, .34, .938), (0, .358, .866),
                       (.093, .34, .938), (.147, .334, .977)], .025, .04)


def shower(m):
    m.disc(BRASS, (.122, .954, 1.012), .037, .099)
    m.box(CHROME, (.121, .923, 1.064), (.056, .117, .019), .008)
    m.rail(STEEL, [(-.108, .949, .978), (-.109, .957, 1.123), (-.08, .824, 1.178),
                   (-.063, .798, 1.144)], .026, .031)
    m.disc(CHROME, (-.063, .798, 1.133), .051, .053, sides=16)
    if m.fine:
        m.disc(BLACK, (-.063, .798, 1.106), .043, .009, sides=16)
        m.rail(CHARCOAL, [(-.11, .958, 1.039), (-.19, 1.045, 1.008),
                           (-.247, 1.088, .645), (-.228, 1.052, .236),
                           (-.091, 1.044, .167), (.05, .979, .343), (.074, .823, .593)],
               .011, .066, 6)


def waschplatz(m):
    m.solid("sessel", (0, -.012, .426), (.825, .731, .852))
    m.solid("becken", (0, .672, .51), (.767, .707, 1.02))
    if not m.near:
        m.box(DEEP, (0, -.021, .225), (.792, .616, .45))
        m.box(TEAL, (0, .218, .62), (.687, .167, .496), turn=(-18, 0, 0))
        m.box(PEARL, (0, .646, .827), (.754, .671, .31))
        m.box(INK, (0, .62, .355), (.428, .474, .71))
        return
    m.slab(WALNUT, (0, -.016, .171), (.663, .583, .342), .106)
    m.slab(BRASS, (0, -.016, .084), (.675, .59, .021), .11)
    pad(m, DEEP, (0, -.038, .336), (.675, .606, .126), .104)
    pad(m, TEAL, (0, .26, .641), (.646, .494, .154), .109, (-18, 0, 0))
    armrests(m, TEAL)
    foot = .066 if m.fine else 0
    m.slab(INK, (0, .621, .333+foot/2), (.438, .448, .666-foot), .14)
    m.slab(BRASS, (0, .621, .104), (.446, .456, .028), .139)
    if m.fine:
        m.slab(BLACK, (0, .621, .033), (.488, .496, .066), .143)
        m.slab(LINEN, (0, -.038, .377), (.677, .609, .008), .106)
    bowl(m)
    shower(m)
