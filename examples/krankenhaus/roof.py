"""Cross gable and standing seams. The ceiling underside is the local zero plane."""

from math import atan2, hypot


def prism(m, colour, start, end, outline, side=False):
    """Extrude a counter-clockwise gable section along the ridge."""
    def point(u, v, t):
        return (-t, u, v) if side else (u, t, v)

    n = len(outline)
    points = [point(u, v, t) for t in (start, end) for u, v in outline]
    faces = [range(n), reversed(range(n, 2 * n))]
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, i + n, j + n, j))
    m.part(colour, points, faces)


def wings(m):
    m.box("ceiling", (0, 6.10, .052), (17.83, 12.62, .104))
    m.collision("Ceiling", (0, 6.1, .10), (17.83, 12.62, .20))
    prism(m, "klinker" if not m.lod else "brick", -8.80, 8.80,
          [(-.14, .06), (12.34, .06), (6.1, 2.26)], True)
    for s in (-1, 1):
        m.box("roof", (0, 6.1 + s * 3.32, 1.17), (18.45, hypot(6.64, 2.3), .16),
              -s * atan2(2.3, 6.64))
        if m.lod == 2:
            continue
        m.box("marine", (0, 6.1 + s * 6.62, -.025), (18.51, .17, .205))
        m.box("cream", (0, 6.1 + s * 6.50, -.12), (18.33, .084, .087))
        for t in (-1, 1):
            m.beam("cream", (t * 9.18, 6.10, 2.32), (t * 9.18, 6.10 + s * 6.69, .002), .18)
        if not m.lod:
            for i in range(-16, 17):
                x = .55 * i
                m.beam("ridge", (x, 6.10, 2.425), (x, 6.10 + s * 6.65, .121), .042)
            for x in (-7.36, -4.25, 4.25, 7.36):
                m.box("cream", (x, 6.1 + s * 6.4, -.18), (.14, .46, .22))
    if m.lod < 2:
        m.box("ridge", (0, 6.10, 2.44), (18.55, .22, .165))
        for s in (-1, 1):
            m.box("cream", (8.81 * s, 6.10, 1.0), (.09, 1.16, 1.03))
            m.box("marine", (8.87 * s, 6.10, 1.0), (.06, .99, .88))
            if not m.lod:
                for i in range(-3, 4):
                    m.box("ridge", (8.907 * s, 6.10, 1 + .108 * i), (.053, .98, .037))


def pediment(m):
    prism(m, "chalk", -.49, 5.96, [(-3.23, -.09), (3.23, -.09), (3.23, 1.0),
                                    (0, 3.05), (-3.23, 1.0)])
    for s in (-1, 1):
        section = [(0, 3.03), (3.61, .753), (3.61, .932), (0, 3.21)]
        prism(m, "roof", -.88, 6.0, [(s * u, z) for u, z in (section if s > 0 else section[::-1])])
        if m.lod < 2:
            m.beam("petrol", (0, -.913, 3.1), (s * 3.66, -.913, .77), .188)
            m.beam("cream", (0, -.90, 2.91), (s * 3.43, -.90, .737), .087)
            m.box("marine", (s * 3.59, 2.58, .77), (.15, 6.94, .19))
            m.box("cream", (s * 3.06, -.544, .482), (.39, .157, 1.14))
        if not m.lod:
            for i in range(13):
                m.beam("ridge", (0, i * .51 - .78, 3.23), (s * 3.6, i * .51 - .78, .958), .041)
            for i in range(1, 20):
                x = i * .153
                top = 2.92 - x * .633
                m.box("cream", (s * x, -.503, top / 2), (.033, .035, top))
            m.box("birch", (s * 2.16, -.545, .778), (.78, .085, .76))
            m.box("marine", (s * 2.16, -.60, .778), (.69, .031, .67))
            for i in range(-2, 3):
                m.box("ridge", (s * 2.16, -.633, .778 + .117 * i), (.71, .065, .049))
    m.box("ridge", (0, 2.58, 3.19), (.17, 7.05, .161))
    if m.lod == 2:
        m.box("petrol", (0, -.51, .053), (6.73, .56, .30))
    else:
        m.box("petrol", (0, -.48, .013), (6.73, .37, .213))


def dach(m):
    wings(m)
    pediment(m)
    for s in (-1, 1):
        m.box("brick" if m.lod else "klinker", (s * 6.8, 7.0, 2.29), (.83, .78, 2.17))
        if m.lod < 2:
            m.box("cream", (s * 6.8, 7.0, 3.31), (1.01, .95, .19))
            m.box("marine", (s * 6.8, 7.0, 3.437), (1.05, 1.0, .068))
        if not m.lod:
            for dx in (-.212, .212):
                m.disc("rust", (s * 6.8 + dx, 7.0, 3.61), .129, .35, 10)
                m.disc("brick", (s * 6.8 + dx, 7.0, 3.755), .159, .105, 10)
