"""An arched clear span between two flat wings. Nothing stands in the central aisle."""

import greenware as gw

HALF_SPAN = 8.4


def height(x):
    return 4.38 + 2.26*(1-(x/HALF_SPAN)**2)


def vault(m):
    steps = (24, 10, 6)[m.lod]
    curve = [(x, height(x)) for x in (HALF_SPAN*(2*i/steps-1) for i in range(steps+1))]

    def arch(paint, y, depth, low, high, path=curve):
        outline = [(x, z+low) for x, z in path] + [(x, z+high) for x, z in reversed(path)]
        m.add(paint, gw.loft([outline], depth, axis="-y", crease_deg=32), (0, y+depth/2, 0))

    arch("cream", 7.79, 17.28, 0, .12)
    arch("petrol", 7.79, 17.36, .12, .236)
    cap = [(-HALF_SPAN, 4.24), (HALF_SPAN, 4.24)] + curve[::-1]
    m.add("mist", gw.loft([cap], .26, axis="-y"), (0, 16.13, 0))
    if m.lod == 2:
        return
    edge = HALF_SPAN - .04
    trim = [(-edge, height(edge)), *curve[1:-1], (edge, height(edge))]
    for y in (-.86, 16.47):
        arch("navy", y, .21, -.172, .255)
        arch("gold", y, .278, -.046, .022, trim)
        arch("foam", y, .278, .18, .24, trim)
    beams = (.22, 4, 8, 12, 15.78) if not m.lod else (4, 8, 12)
    for y in beams:
        arch("oak", y, .215, -.225, .012)
        m.box("cream", (0, y, 4.235), (23.78, .204, .193))
        if not m.lod:
            arch("cedar", y, .234, -.244, -.187)
            for x in (-5.6, -2.8, 0, 2.8, 5.6):
                top = height(x)-.212
                m.box("ash", (x, y, (4.322+top)/2), (.09, .118, top-4.322))
    for i in range(-7, 8):
        x = i*1.05
        h = height(x) - 4.283
        m.box("navy", (x, -.082, 4.283+h/2), (.074, .1, h))
    if m.lod == 0:
        for x, z in curve[1:-1]:
            m.box("lagoon", (x, 7.77, z+.251), (.042, 17.22, .069))
        for x in (-6.3, -3.15, 0, 3.15, 6.3):
            m.box("white", (x, 8, height(x)-.061), (.106, 15.84, .121))
        m.box("petrol", (0, -.09, 4.96), (14.33, .125, .069))


def roof(m):
    vault(m)
    for s in (-1, 1):
        m.box("cream", (s*10.278, 7.79, 4.394), (4.04, 17.37, .223))
        m.box("petrol", (s*10.35, 7.79, 4.578), (4.13, 17.48, .145))
        if m.lod < 2:
            m.box("navy", (s*10.362, -.871, 4.39), (4.12, .18, .335))
            m.box("gold", (s*10.362, -.981, 4.39), (4.1, .073, .058))
            m.box("navy", (s*12.356, 7.799, 4.38), (.143, 17.4, .425))
            m.box("gold", (s*12.425, 7.78, 4.395), (.04, 17.41, .061))
        m.solid(f"fluegel_{s}", (s*10.34, 7.79, 4.436), (4.11, 17.36, .292))
        m.solid(f"bogen_{s}", (s*6.28, 7.79, 5.488), (4.19, 17.36, .22))
    m.solid("first", (0, 7.79, 6.49), (8.4, 17.36, .242))
