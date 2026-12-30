"""Mobile three-bay privacy screen with folded textile and a solid lower stripe."""

from wheels import caster


def stoff(m, a, b):
    """Use a single double-sided fabric surface for each fold."""
    steps = 14
    sections = [(.285, .339, "petrol"), (.339, .383, "chalk"), (.383, .445, "water"),
                (.445, 1.455, "vorhang"), (1.455, 1.498, "chalk"), (1.498, 1.702, "foam")]

    def edge(i):
        t = i / steps
        return (a[0] * (1 - t) + b[0] * t, a[1] * (1 - t) + b[1] * t + .022 * (i % 2))

    for i in range(steps):
        x1, y1 = edge(i)
        x2, y2 = edge(i + 1)
        for low, high, colour in sections:
            points = [(x1, y1, low), (x2, y2, low), (x2, y2, high), (x1, y1, high)]
            m.part(colour, points, [(0, 1, 2, 3)])


def trennwand(m):
    m.smooth_rounds = True
    m.collision("Screen", (0, 0, .906), (1.924, .286, 1.812))
    if m.lod == 2:
        m.box("jade", (0, 0, .965), (1.914, .123, 1.59))
        for s in (-1, 1):
            m.box("slate", (s * .90, 0, .1), (.061, .147, .2))
        return
    posts = [(-.935, -.094), (-.318, .094), (.318, -.094), (.935, .094)]
    for x, y in posts:
        m.disc("zinc", (x, y, .943), .022, 1.711, 6 if m.lod else 12)
        if m.lod:
            m.box("slate", (x, y, .062), (.054, .324, .124))
        else:
            m.box("slate", (x, y, .106), (.054, .324, .038))
            m.disc("petrol", (x, y, 1.803), .03, .043, 10)
            for s in (-1, 1):
                caster(m, x, y + s * .119, .037)
    if m.lod:
        for a, b in zip(posts, posts[1:]):
            points = [(*a, .28), (*b, .28), (*b, 1.71), (*a, 1.71)]
            m.part("jade", points, [(0, 1, 2, 3)])
        return
    for a, b in zip(posts, posts[1:]):
        stoff(m, a, b)
        for z in (.275, 1.755):
            m.rod("chrome", (*a, z), (*b, z), .017, 8)
        for i in range(5):
            t = (i + .5) / 5
            m.box("petrol", (a[0] * (1 - t) + b[0] * t, a[1] * (1 - t) + b[1] * t,
                             1.73), (.036, .028, .084))
