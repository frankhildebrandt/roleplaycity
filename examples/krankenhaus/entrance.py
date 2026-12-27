"""Freestanding canopy, forecourt, wayfinding and replaceable facade signs."""

from math import cos, sin, tau


def vorplatz(m):
    paving = "pflaster" if not m.lod else "paving"
    m.box(paving, (0, -2.825, -.067), (20.8, 5.85, .15))
    m.box(paving, (9.60, 3.19, -.067), (1.60, 6.18, .15))
    if m.lod == 2:
        return
    m.box("kerb", (0, -5.81, -.07), (21.04, .12, .17))
    for s in (-1, 1):
        m.box("kerb", (s * 10.46, -2.825, -.07), (.12, 5.85, .17))
        m.box("cream", (s * 1.33, -2.94, .012), (.172, 5.55, .006))
        if not m.lod:
            m.box("petrol", (s * 1.52, -2.94, .012), (.085, 5.55, .006))
            for i in range(14):
                m.box("cream", (s * (2.5 + .52 * i), -5.22, .012), (.26, .13, .006))


def vordach(m):
    m.box("petrol", (0, -1.65, 3.17), (6.87, 3.27, .395))
    m.collision("Roof", (0, -1.65, 3.12), (6.87, 3.27, .52))
    for s in (-1, 1):
        x = s * 2.95
        m.box("marine", (x, -2.87, 1.52), (.222, .222, 3.04))
        m.collision(f"Post{s}", (x, -2.87, 1.50), (.35, .35, 3.0))
        if m.lod < 2:
            m.box("cream", (x, -2.87, .327), (.37, .37, .624))
            m.box("gold", (x, -2.87, .647), (.387, .387, .061))
            m.box("cream", (x, -2.87, 2.83), (.34, .34, .23))
            m.beam("marine", (x, -2.87, 2.36), (x, -2.14, 2.94), .13)
        if not m.lod:
            m.beam("marine", (x, -2.87, 2.34), (s * 2.28, -2.87, 2.92), .118)
            m.box("gold", (x, -2.992, 1.65), (.057, .028, 1.82))
            m.box("slate", (x, -2.87, .092), (.414, .413, .155))
            m.box("marine", (x, -1.57, 2.92), (.218, 2.95, .15))
            for y in (-.94, -2.23):
                m.disc("brass", (s * 1.83, y, 2.89), .197, .049, 16)
                m.disc("lamp", (s * 1.83, y, 2.855), .164, .040, 16)
    if m.lod < 2:
        m.box("ridge", (0, -1.65, 3.44), (6.99, 3.38, .164))
        m.box("gold", (0, -1.65, 3.37), (6.97, 3.36, .053))
        m.box("birch", (0, -1.65, 2.96), (6.73, 3.19, .084))
    if not m.lod:
        for i in range(-13, 14):
            m.box("oak", (i * .24, -1.64, 2.906), (.045, 3.08, .036))
        m.box("cream", (0, -1.65, 3.533), (7.02, 3.44, .054))


def frame(m, colour, *rings, back=True):
    """Join the back, sides and rim. Only the artwork fills the opening in front."""
    n = len(rings[0])
    faces = [reversed(range(n))] if back else []
    for k in range(0, (len(rings) - 1) * n, n):
        for i in range(n):
            a, b = k + i, k + (i + 1) % n
            faces.append((a, b, b + n, a + n))
    m.part(colour, [point for ring in rings for point in ring], faces)


def schriftzug(m):
    def rectangle(w, h, y):
        return [(x * w / 2, y, z * h / 2) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]

    frame(m, "petrol", rectangle(6.89, .748, 0), rectangle(6.89, .748, -.167), rectangle(5.77, .67, -.167))
    if m.lod < 2:
        for s in (-1, 1):
            m.box("gold", (0, -.159, s * .36), (6.91, .044, .034))
    if not m.lod:
        m.box("marine", (0, -.089, -.393), (6.87, .14, .044))
    m.print("schrift", (0, -.167, 0), 5.77, .67)


def emblem(m):
    n = (48, 24, 12)[m.lod]

    def ring(r, y):
        return [(r * cos(i * tau / n), y, r * sin(i * tau / n)) for i in range(n)]

    edge = ring(.926 if m.lod < 2 else .874, -.184)
    frame(m, "brass", ring(.961, 0), ring(.961, -.184), edge)
    if m.lod < 2:
        frame(m, "snow", edge, ring(.926, -.233), ring(.874, -.233), back=False)
    m.dial("symbol", (0, -.233 if m.lod < 2 else -.184, 0), .874, n)


def wegweiser(m):
    m.box("marine", (0, 0, 1.2), (1.01, .169, 2.40))
    m.collision("Sign", (0, 0, 1.2), (1.01, .24, 2.40))
    if m.lod == 2:
        m.box("cream", (0, -.096, .994), (.91, .036, 1.22))
        return
    m.box("slate", (0, 0, .145), (1.08, .347, .29))
    m.print("plan", (0, -.088, 1.367), .933, 1.866)
    if not m.lod:
        m.rounded("brass", (0, 0, 2.39), (1.053, .24, .085), .062)
        m.box("gold", (0, -.097, .36), (1, .049, .045))
        for x in (-.398, .398):
            m.disc("chrome", (x, -.181, .146), .032, .027, 10, 1)


def plaque(m, image):
    if not m.lod:
        m.rounded("marine", (0, -.041, 0), (1.658, .082, .384), .045, .009, upright=True)
    else:
        m.box("marine", (0, -.041, 0), (1.658, .082, .384))
    if m.lod < 2:
        m.print(image, (0, -.085, 0), 1.608, .316)
