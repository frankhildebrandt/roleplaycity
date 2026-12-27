"""Roof silhouettes, roofline reliefs and the exposed structure visible from inside."""

from math import atan2, cos, degrees, hypot, pi, sin

import greenware as gw

from finishes import BRASS, FUND, GLASS, HAVN, LIGHT, MILK, OAK, PINE, RUST, SEIDE, WIND, walnut


def relief(m, paint, outline, front, depth):
    m.put(paint, gw.loft([outline], depth, axis="-y", at=(0, front + depth, 0), crease_deg=40))


def slope(m, paint, a, b, y, depth, thickness):
    x, z = a
    w, h = b[0] - x, b[1] - z
    m.box(paint, (x + w / 2, y, z + h / 2), (hypot(w, h), depth, thickness),
          turn=(0, -degrees(atan2(h, w)), 0))


def factory(m):
    d = FUND
    for i in range(3):
        x = -9.83 + i * 6.57
        end = x + 6.52
        relief(m, d.body, [(x, 4.12), (end, 4.12), (end, 5.55)], 0.186, 17.68)
        slope(m, d.dark, (x, 4.198), (end, 5.628), 9, 17.96, 0.169)
        m.solid(f"shed_{i}", (end - 1.72, 9, 4.53), (3.44, 17.64, 0.76))
        if m.near:
            slope(m, d.trim, (x, 4.16), (end, 5.59), 0.052, 0.081, 0.082)
            relief(m, GLASS, [(x + 1.69, 4.29), (end - 0.18, 4.29), (end - 0.18, 5.357)], 0.149, 0.067)
            for j in range(1, 7):
                h = 1.10 - j * 0.154
                m.box(d.dark, (end - 0.7 * j, 0.148, 4.29 + h / 2), (0.068, 0.096, h))
            m.box(d.dark, (end - 0.08, 0.14, 4.879), (0.134, 0.108, 1.327))
        if m.fine:
            for j in range(1, 10):
                m.box(MILK, (x + j * 0.652, 9, 4.289 + j * 0.143), (0.045, 17.89, 0.048))
    if m.near:
        for y in (1.7, 6.62, 11.74):
            m.box(d.dark, (0, y, 3.654), (19.69, 0.164, 0.123))
            if m.fine:
                for j in range(20):
                    a, b = (3.665, 4.01) if j % 2 else (4.01, 3.665)
                    slope(m, d.trim, (-9.8 + 0.98 * j, a), (-8.82 + 0.98 * j, b), y, 0.078, 0.071)


def mountains(m):
    """Three separate planes of peaks and snow below the ridge pole."""
    m.disc(WIND.accent, (0.97, 0.172, 5.572), 0.335, 0.063, "+y", 32)
    for x, z, width, colour, y in ((-1.44, 5.46, 1.78, "#699b8c", 0.121),
                                   (1.61, 5.26, 1.78, "#579080", 0.104),
                                   (-0.16, 5.95, 1.93, "#237478", 0.077)):
        base = 4.349
        relief(m, colour, [(x - width, base), (x + width, base), (x, z)], y, 0.087)
        span = width * 0.37
        h = z - (z - base) * 0.37
        relief(m, MILK, [(x - span, h), (x - span * 0.32, h + 0.12), (x, h - 0.097),
                         (x + 0.24 * span, h + 0.088), (x + span, h), (x, z)], y - 0.013, 0.023)


def lodge(m):
    relief(m, WIND.dark, [(-6.19, 4.09), (6.19, 4.09), (0, 6.783)], 0.202, 17.62)
    m.solid("ridge", (0, 9, 4.845), (6.14, 17.85, 1.38))
    for side in (-1, 1):
        a, b = (0, 6.842), (side * 6.226, 4.153)
        slope(m, WIND.dark, a, b, 9, 17.982, 0.208)
        m.box(WIND.body, (side * 8.034, 9, 4.258), (3.904, 17.979, 0.186))
        if m.near:
            slope(m, OAK, (0, 6.681), (side * 6.028, 4.081), 0.109, 0.166, 0.159)
            slope(m, WIND.accent, (0, 6.844), b, 0.043, 0.059, 0.046)
            m.box(WIND.accent, (side * 8.034, 0.048, 4.279), (3.891, 0.073, 0.062))
        if m.fine:
            for i in range(1, 12):
                m.box(WIND.body, (side * 0.514 * i, 9, 6.964 - i * 0.222), (0.059, 17.89, 0.073))
            for j in range(4, 11):
                h = 2.394 - j * 0.213
                m.box(WIND.body, (side * j * 0.495, 0.181, 4.15 + h / 2), (0.038, 0.065, h))
    m.box(RUST, (0, 9, 6.904), (0.267, 17.99, 0.216))
    mountains(m)
    if m.near:
        for y in (1.64, 6.61, 11.65):
            m.box(OAK, (0, y, 3.805), (19.594, 0.256, 0.389))
            if m.fine:
                m.box(PINE, (0, y, 3.613), (19.609, 0.27, 0.044))
                for side in (-1, 1):
                    slope(m, OAK, (side * 9.612, 2.711), (side * 8.164, 3.701), y, 0.172, 0.159)
                    m.box(WIND.dark, (side * 8.957, y, 3.794), (0.172, 0.276, 0.397))


def maison(m):
    n = (28, 16, 8)[m.lod]
    arch = [(4.34 * cos(pi * i / n), 4.463 + 1.061 * sin(pi * i / n)) for i in range(n + 1)]
    relief(m, SEIDE.body, [(-4.34, 4.08), (4.34, 4.08)] + arch, 0.204, 0.399)
    m.box(SEIDE.trim, (0, 0.353, 4.314), (19.973, 0.55, 0.372))
    m.solid("pediment", (0, 0.354, 4.679), (7.94, 0.599, 1.009))
    if not m.near:
        return
    for paint, y, gap, h in ((SEIDE.trim, 0.068, 0, 0.15), (SEIDE.accent, 0.047, -0.164, 0.04)):
        band = [(x, z + gap) for x, z in arch] + [(x, z + gap - h) for x, z in reversed(arch)]
        relief(m, paint, band, y, 0.212)
    for side in (-1, 1):
        m.box(SEIDE.dark, (side * 7.151, 0.111, 4.349), (5.616, 0.147, 0.109))
        for i in range(7):
            m.box(MILK, (side * (4.77 + i * 0.79), 0.086, 4.135), (0.217, 0.133, 0.244))
        for i in range(3):
            x = side * (1.321 + i * 0.396)
            m.box(BRASS, (x, 0.129, 4.79), (0.151, 0.076, 0.151), turn=(0, 45, 0))
    for i in range(-4, 5):
        angle = pi * i / 11
        slope(m, BRASS, (0, 4.517), (0.98 * sin(angle), 4.517 + 0.646 * cos(angle)), 0.135, 0.094, 0.051)
    m.disc(MILK, (0, 0.082, 4.566), 0.212, 0.115, "+y")
    for x in (-6.25, 0, 6.25):
        for side in (-1, 1):
            m.box(SEIDE.body, (x + side * 2.945, 6.86, 3.962), (0.088, 10.77, 0.099))
            m.box(SEIDE.body, (x, 6.86 + side * 5.37, 3.954), (5.954, 0.082, 0.116))


def gallery(m):
    for i, (x, w, top, depth) in enumerate(((-7.14, 5.712, 4.519, 13.42), (0.63, 9.82, 5.206, 3.224),
                                           (7.77, 4.455, 6.065, 6.951))):
        h = top - 4.138
        m.box(HAVN.dark, (x, depth / 2 + 0.13, top - h / 2), (w, depth, h))
        m.solid(f"parapet_{i}", (x, depth / 2 + 0.13, top - h / 2), (w, depth, h))
        m.box(HAVN.trim, (x, depth / 2 + 0.039, top), (w, depth + 0.072, 0.112))
        if m.near:
            m.box(HAVN.accent, (x, 0.049, top - 0.104), (w, 0.038, 0.037))
    if not m.near:
        return
    m.panel(walnut, (7.766, 0.125, 5.036), 4.455, 1.738, tiles=(1.87, 0.75))
    for i in range(14):
        m.box(HAVN.trim, (5.68 + i * 0.315, 0.094, 4.508), (0.066, 0.166, 2.803))
    for x in (-3.124, 3.124):
        m.box(HAVN.dark, (x, 6.86, 3.88), (0.266, 10.725, 0.24))
        m.box(LIGHT, (x, 6.86, 3.751), (0.078, 10.657, 0.031))
    if m.fine:
        for i in range(7):
            m.box(HAVN.trim, (-9.31 + 0.386 * i, 6.82, 3.93), (0.084, 10.743, 0.14))


def roof(m, design):
    {FUND: factory, WIND: lodge, SEIDE: maison, HAVN: gallery}[design](m)
    m.box(design.dark, (0, 0.277, 4.085), (19.976, 0.224, 0.218))
    if m.near:
        for side in (-1, 1):
            m.box(design.dark, (side * 9.892, 9, 4.146), (0.216, 18, 0.264))
        m.box(design.dark, (0, 17.863, 4.14), (19.735, 0.274, 0.275))
