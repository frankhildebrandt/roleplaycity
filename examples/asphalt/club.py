"""Club awning, suspended bill, backstage pocket wall and walkable stage."""

from examples.gaengeviertel.surfaces import driftwood
from examples.glow import lamp, sign

from fixtures import flight, slab
from paint import BLACK, GOLD, INK, IRON, PINK, STEEL, ZINC
from printshop import flyers, logo, pass_sign, stage_banner


def awning(m):
    m.box(IRON, (0, -.711, 2.894), (6.661, 1.445, .178))
    m.framed(BLACK, (0, -1.362, 3.529), (6.791, .257, 1.41), sign(logo), (6.64, 1.34))
    m.box(lamp(PINK), (0, -1.473, 2.791), (6.77, .078, .07))
    for side in (-1, 1):
        m.box(lamp(PINK), (side*3.342, -.705, 2.794), (.073, 1.516, .071))
        if m.near:
            m.rail(IRON, [(side*2.813, -.096, 4.358), (side*2.813, -1.283, 3.128)], .061, sides=6)
        if m.fine:
            for i in range(6):
                m.disc(ZINC, (side*(i+.54)*.594, -1.501, 2.847), .02, .044, "+y", 8)


def posters(m):
    m.framed(BLACK, (0, 0, 0), (3.026, .042, 1.646), flyers, (2.987, 1.611))
    if m.near:
        for side in (-1, 1):
            m.box(IRON, (0, -.012, side*.816), (3.084, .048, .046))
    if m.fine:
        for x in (-1.401, -.092, 1.061):
            m.box(ZINC, (x, -.032, .8), (.072, .023, .149), turn=(0, 13, 0))


def partition(m):
    """The sliding panel retracts between the two skins right of the 1.24 m opening."""
    for name, a, b in (("stage", -7.49, 4.33), ("pocket", 5.57, 7.49)):
        x, width = (a+b)/2, b-a
        m.solid(name, (x, 0, 2.3), (width, .32, 4.6))
        for side in (-1, 1):
            m.box(INK, (x, side*.128, 2.3), (width, .064, 4.6))
        if m.near:
            for y in (-.162, .162):
                m.box(BLACK, (x, y, .21), (width, .057, .42))
    m.solid("lintel", (4.95, 0, 3.52), (1.24, .32, 2.16))
    m.box(INK, (4.95, 0, 3.52), (1.24, .32, 2.16))
    m.framed(BLACK, (4.95, -.213, 2.794), (1.864, .11, .428), sign(pass_sign), (1.813, .356))
    for x in (4.288, 5.612):
        m.box(STEEL, (x, 0, 1.243), (.073, .394, 2.486))
    m.box(BLACK, (4.95, 0, 2.486), (1.475, .402, .119))
    m.framed(INK, (0, -.191, 2.784), (6.1, .084, 2.494), stage_banner, (6.054, 2.408))
    if m.near:
        for side in (-1, 1):
            x = side*3.258
            m.box(BLACK, (x, -.241, 2.517), (.224, .236, 3.949))
            m.box(lamp(PINK), (x, -.378, 2.66), (.078, .042, 3.275))
    if m.fine:
        for i in range(13):
            m.disc(ZINC, ((i-6)*.496, -.24, 4.007), .027, .046, "+y", 8)


def stage(m):
    """Leave a 2 m centre break in the footlights and one step down per 34 cm tread."""
    m.box(BLACK, (0, 2, .251), (7.2, 4, .502))
    slab(m, driftwood, -3.6, 3.6, 0, 4, 3.6, .51)
    flight(m, 0, -.68, 2, 2, .34, .17, IRON, GOLD)
    for side in (-1, 1):
        x = side*2.317
        m.solid(f"wing_{side}", (side*3.576, 2, .294), (.082, 4, .588))
        m.box(IRON, (side*3.576, 2, .54), (.082, 4, .096))
        m.solid(f"front_{side}", (x, .021, .294), (2.568, .094, .588))
        m.box(IRON, (x, .021, .496), (2.568, .094, .184))
        m.solid(f"cheek_{side}", (side*1.022, -.307, .204), (.084, .65, .408))
        m.box(IRON, (side*1.022, -.307, .204), (.084, .65, .408))
        m.box(lamp(PINK), (x, -.032, .486), (2.416, .024, .061))
        if m.near:
            for i in range(5):
                m.box(STEEL, (x-.983+.491*i, -.036, .211), (.067, .092, .402))
        if m.fine:
            for i in range(2):
                m.box(GOLD, (side*3.452, .34+.213*i, .516), (.204, .087, .012))
