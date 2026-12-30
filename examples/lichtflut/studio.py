"""Sound treatment, pocket doors, road cases and a radiused infinity cove for the film stage."""

from math import cos, pi, sin

import greenware as gw

from examples.cladding import open_box
from finishes import ASH, BLACK, CORAL, FOAM, HONEY, INK, LIGHT, METAL, PETROL, SLATE, WHITE, ash, carpet, felt


def door(m):
    at, size = (0, 0, 1.21), (1.32, .092, 2.42)
    m.solid("panel", at, size)
    m.framed(PETROL, at, size, ash, (1.17, 2.24), .012, both=True, tiles=(.61, 1.75))
    if m.near:
        for side in (-1, 1):
            m.box(INK, (0, side*.052, .168), (1.176, .012, .126))
            m.box(SLATE, (-.44, side*.054, 1.176), (.103, .016, .52), .007)
            m.box(METAL, (-.44, side*.075, 1.176), (.032, .027, .388), .01)
            if m.fine:
                for i, h in enumerate((.066, .116, .19, .148, .088)):
                    m.box(PETROL, ((i-2)*.057, side*.051, 1.714), (.034, .01, h))
                for z in (.958, 1.393):
                    m.disc(HONEY, (-.44, side*.068, z), .018, .012, "+y", 10)


def absorber(m):
    """Rear face flush to the wall. A slatted strip protects the fabric-covered wool."""
    m.framed(INK, (0, -.063, 1.03), (1.18, .126, 2.06), felt, (1.11, 1.992), .016, tiles=(4, 7))
    m.solid("panel", (0, -.082, 1.03), (1.18, .164, 2.06))
    if m.near:
        for i in range(5):
            m.box(ASH if i % 2 else HONEY, (-.505+i*.082, -.15, 1.03), (.045, .048, 2.018))
    if m.fine:
        m.box(CORAL, (.469, -.134, .117), (.112, .016, .042))


def cloud(m):
    """Suspended ceiling absorber with a pair of diffuse luminous strips on the underside."""
    m.box(PETROL, (0, 0, .084), (2.52, 1.14, .136), .028)
    for side in (-1, 1):
        m.box(LIGHT, (0, side*.39, .008), (2.28, .055, .016))
        if m.near:
            for x in (-1, 1):
                m.box(INK, (x, side*.416, .286), (.018, .018, .268))
        if m.fine:
            m.box(ASH, (0, side*.584, .089), (2.444, .028, .077))


def lamp(m):
    m.box(SLATE, (0, 0, .082), (1.62, .31, .092), .024)
    m.box(LIGHT, (0, 0, .018), (1.552, .234, .036), .013)
    if m.near:
        for side in (-1, 1):
            m.box(ASH, (0, side*.164, .071), (1.55, .018, .078))


def case(m):
    """A rolling flight case with corner protectors, flush catches and a folding handle."""
    m.solid("trunk", (0, 0, .377), (1.08, .68, .754))
    m.box(INK, (0, 0, .449), (1.06, .66, .598), .014)
    for z in (.16, .566, .738):
        m.box(METAL, (0, 0, z), (1.082, .682, .03))
    for side in (-1, 1):
        for x in (-.43, .43):
            m.disc(BLACK, (x, side*.236, .074), .074, .048, "+x", 12)
        if m.near:
            for x in (-.51, .51):
                m.box(METAL, (x, side*.315, .449), (.045, .046, .592))
                for z in (.164, .736):
                    m.box(SLATE, (x, side*.315, z), (.086, .091, .065), .013)
            m.box(METAL, (.314*side, -.349, .566), (.091, .016, .137), .006)
            if m.fine:
                m.box(BLACK, (.314*side, -.365, .566), (.056, .016, .094))
                m.box(METAL, (.314*side, -.382, .581), (.043, .018, .052))
    if m.near:
        m.box(BLACK, (0, -.336, .367), (.268, .012, .121))
        m.box(METAL, (0, -.352, .379), (.185, .02, .031))
        m.box(CORAL, (-.38, -.336, .314), (.122, .012, .061))


def rug(m):
    body = m.box(INK, (0, 0, .004), (3.2, 2.4, .008), .003)
    m.top(body, carpet)
    if m.fine:
        for side in (-1, 1):
            for i in range(48):
                y = (i-23.5)*.049
                end = side*(1.638+.006*sin(4*i))
                fringe = [(side*1.599, y-.021, .004), (end, y-.017, .001),
                          (end, y+.014, .001), (side*1.599, y+.021, .004)]
                if side < 0:
                    fringe.reverse()
                m.put(ASH if i%3 else HONEY, gw.mesh(fringe, [(0, 1, 2), (0, 2, 3)]))
    elif m.near:
        for side in (-1, 1):
            m.box(ASH, (1.62*side, 0, .0025), (.04, 2.34, .005))


def cyclorama(m):
    """Roll the stage floor through a 1.05 m quarter-circle into a 4.12 m wall without a seam."""
    n = (24, 12, 5)[m.lod]
    angles = [i*pi/(2*n) for i in range(n+1)]
    profile = [(-4.4, .012, 0)]
    profile.extend((1.05*(sin(a)-1), .012+1.05*(1-cos(a)), a) for a in angles)
    profile.append((0, 4.12, pi/2))
    points, normals, faces = [], [], []
    for i, (y, z, angle) in enumerate(profile):
        for x in (-3.35, 3.35):
            points.append((x, y, z))
            normals.append((0, -sin(angle), cos(angle)))
        if i:
            a = (i-1)*2
            faces.extend(((a, a+1, a+3), (a, a+3, a+2)))
    m.put(WHITE, gw.mesh(points, faces, normals=normals))
    m.put(FOAM, open_box((6.7, .11, 4.12), "-y", at=(0, .055, 2.06)))
    m.solid("curve", (0, -.326, 2.06), (6.7, .872, 4.12))
    for side in (-1, 1):
        edge = [(side*3.35, y, z) for y, z, _ in profile]
        edge.append((side*3.35, 0, .012))
        sides = [(len(edge)-1, j, j+1) for j in range(1, len(edge)-3)]
        if side > 0:
            sides = [(a, c, b) for a, b, c in sides]
        m.put(FOAM, gw.mesh(edge, sides))
        if m.near:
            m.box(METAL, (side*3.365, -2.729, .006), (.03, 3.342, .012))
        if m.fine:
            for i in range(6):
                m.box(CORAL, (side*3.298, -1.573-i*.516, .0135), (.063, .024, .003))
