"""Two stations for the tin workshop. One for finishing, one for rolling sheet metal."""

from examples.tontechnik.finishes import front
from bench_tools import hammer, pipe
from surfaces import BEAM, BRASS, CREAM, IRON, OAK, OXIDE, PETROL, SOAP, STEEL, ZINC, boards
from tool_atlas import swatches
from vice import vice
from worktop import used_oak


def bench(m, workshop=False):
    """Keep the original rolling station independent of the fitted workbench."""
    m.solid("bench", (0, 0, .478), (3.399, 1.094, .956))
    slab = m.box(OAK, (0, 0, .889), (3.399, 1.094, .134), .018)
    if workshop and m.fine:
        front(m, slab, used_oak)
        edge = m.parts[-1][1].uv0
        edge[:, 1] = .896 + .092*edge[:, 1]
    surface = used_oak if m.near else OAK
    m.top(slab, surface if workshop else boards)
    m.box(STEEL, (0, 0, .213), (3.19, .955, .067))
    m.box(PETROL, (-.944, 0, .562), (1.121, .904, .614))
    m.box(IRON, (0, .466, .747), (3.205, .056, .182))
    for x in (-1.542, 1.542):
        for y in (-.442, .442):
            m.box(IRON, (x, y, .416), (.122, .131, .832))
    if m.near:
        for i in range(3):
            h = .359+.179*i
            m.box(STEEL, (-.931, -.471, h), (1.008, .041, .16))
            if workshop and m.fine:
                grip = [(-1.053, -.487), (-1.053, -.515), (-1.037, -.527),
                        (-.825, -.527), (-.809, -.515), (-.809, -.487)]
                m.rail(BRASS, [(x, y, h+.036) for x, y in grip], .012, sides=6)
            else:
                m.box(BRASS, (-.931, -.512, h+.036), (.271, .054, .03))
        for i in range(6):
            height = .262+i*.031 if workshop else .264+i*.034
            m.box((ZINC, SOAP, STEEL)[i % 3], (.646, .013, height),
                  (1.464, .762, .031), turn=(0, 0, (i % 3-1)*3))
    if m.fine:
        for x in (-1.542, 1.542):
            for h in (.215, .766):
                m.disc(ZINC, (x, -.511, h), .026, .026, "+y", 6)


def tools(m):
    """Vice, a jointed elbow, a flat hammer and two open zinc pipe sections."""
    bench(m, workshop=True)
    vice(m)
    hammer(m)
    pipe(m, -.619, .316, 45)
    pipe(m, -.274, .474, 135)
    swatches(m)


def rolls(m):
    bench(m)
    m.solid("rollers", (-.164, .05, 1.264), (2.126, .426, .618))
    for x in (-1.213, .889):
        m.box(PETROL, (x, .056, 1.306), (.147, .492, .532), .03)
        m.box(IRON, (x, .052, .998), (.285, .639, .084))
        if m.near:
            m.disc(STEEL, (x, .065, 1.608), .043, .193, sides=10)
            m.disc(OXIDE, (x, .065, 1.688), .129, .052, sides=14)
    for y, h in ((-.055, 1.156), (.194, 1.156), (.066, 1.431)):
        m.disc(ZINC, (-.165, y, h), .113, 1.962, "+x", 22)
        if m.fine:
            m.disc(BRASS, (.973, y, h), .072, .077, "+x", 14)
    m.box(SOAP, (-.131, -.246, 1.294), (1.248, .73, .017))
    m.disc(IRON, (1.091, -.055, 1.156), .041, .312, "+x", 10)
    m.box(OXIDE, (1.232, -.055, 1.347), (.09, .088, .448))
    m.disc(BEAM, (1.374, -.055, 1.532), .048, .316, "+x", 12)
    if m.near:
        m.box(CREAM, (-.131, -.279, 1.305), (1.211, .014, .012))
