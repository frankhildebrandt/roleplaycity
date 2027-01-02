"""Freestanding lacquer samples and a handheld paint fan."""

from math import cos, radians, sin

from grafik import header, labels

FINISHES = {
    "coral": "Koralle", "honey": "Sanddorn", "gold": "Bernstein", "cream": "Muschel",
    "turquoise": "Gischt", "lagoon": "Lagune", "petrol": "Petrol", "navy": "Tiefblau",
    "white": "Elfenbein", "silver": "Nebel", "steel": "Stahl", "graphite": "Granit",
}


def lackwand(m, title="LACKFARBEN", names=FINISHES.values()):
    m.box("cream", (0, .057, 1.074), (2.169, .157, 1.913), .074)
    m.slab("navy", (0, 0, .087), (2.245, .51, .174), .063)
    m.solid("tafel", (0, 0, 1.008), (2.196, .451, 2.016))
    if m.lod == 2:
        return
    m.images["titel"] = header(title)
    m.box("navy", (0, -.031, 1.773), (2.148, .097, .424), .039)
    m.panel("titel", (0, -.1, 1.768), 1.562, .26)
    if not m.lod:
        m.images["muster"] = labels(names)
    for i, colour in enumerate(FINISHES):
        x, z = (i % 4-1.5)*.49, 1.286-(i//4)*.367
        m.box(colour, (x, -.082, z), (.367, .123, .234), .057)
        if not m.lod:
            m.box("chrome", (x-.073, -.144, z+.049), (.111, .007, .01), .002)
            m.box("navy", (x, -.044, z-.167), (.303, .048, .077))
            m.panel("muster", (x, -.076, z-.167), .3, .075, row=(i, len(FINISHES)))
    if not m.lod:
        for x in (-1.056, 1.056):
            m.box("oak", (x, -.044, .848), (.046, .069, 1.412))
        m.box("gold", (0, -.028, 1.538), (2.145, .109, .044))


def lackfaecher(m):
    count = (8, 4, 1)[m.lod]
    for i, colour in enumerate(list(FINISHES)[:count]):
        angle = -54+117*i/count
        x, y = -.103*sin(radians(angle)), .103*cos(radians(angle))-.039
        z = .002+i*.004
        m.slab(colour, (x, y, z), (.058, .245, .004), .009, (0, 0, angle))
        if not m.lod:
            m.panel("cream", (x*.47, (y+.039)*.47-.039, z+.0023),
                    .057, .045, turn=(-90, 0, angle))
    if m.lod < 2:
        m.disc("gold", (0, -.039, count*.004+.001), .009, .006, sides=16)
