"""One fixed louvred door and one open hanging bay. The rail takes separate hangers."""

from functools import partial

import greenware as gw

import finishes
from turning import handle
from palette import BRASS, BRONZE, CEDAR, CORAL, GOLD, HONEY, INK, MINT, NAVY, OAK, PETROL, SEA, SHELL, WHITE


def wardrobe(m):
    """Floor pivot, front -Y. Rail centre at 1.784 m, inside the left-hand bay."""
    m.solid("korpus", (0, 0, 1.096), (1.25, .6, 2.192))
    m.box(NAVY, (0, 0, .074), (1.169, .536, .148), .014)
    m.box(finishes.VENEER, (0, .267, 1.132), (1.215, .043, 1.995))
    for x in (-.591, .591, 0):
        m.box(finishes.JOINERY, (x, 0, 1.133), (.048, .574, 1.99), .006, 1)
    for z, w in ((.154, 1.244), (2.136, 1.259)):
        m.box(finishes.BIRCH, (0, -.006, z), (w, .597, .056), .008, 1)
        m.box(HONEY, (0, -.305, z), (w-.016, .018, .041), .003, 0)
    m.box(finishes.BIRCH, (-.296, -.025, 1.851), (.552, .548, .055), .005, 1)
    m.box(PETROL, (0, 0, 2.169), (1.279, .623, .055), .012)
    m.box(BRASS, (0, -.313, 2.153), (1.24, .013, .014), last=1)
    m.box(SEA, (.298, -.286, 1.14), (.57, .046, 1.943), .008)
    for z, h in ((.525, .585), (1.463, 1.126)):
        m.box(PETROL, (.291, -.311, z), (.456, .019, h), last=1)
    for i in range(15):
        m.box(MINT, (.293, -.325, .951+i*.072), (.447, .04, .053), last=0, turn=(21, 0, 0))
    m.box(SEA, (.296, -.325, .52), (.387, .02, .498), last=1)
    for z in (.36, 1.101, 1.906):
        m.box(BRASS, (.588, -.314, z), (.047, .021, .089), .006, 0)
    handle(m, finishes.spun_brass, [(.093, -.319, .962), (.093, -.382, .962), (.093, -.382, 1.162),
                   (.093, -.319, 1.162)], .015, .021)
    m.disk(INK, (.093, -.334, .863), .015, .034, "y", 16, 0)
    m.box(finishes.BIRCH, (-.294, -.007, .398), (.552, .567, .039), last=1)
    m.box(PETROL, (-.294, -.026, .275), (.529, .52, .185), .009, 1)
    m.box(GOLD, (-.294, -.302, .28), (.126, .029, .028), .006, 1)
    m.disk(BRASS, (-.294, 0, 1.784), .014, .555, "x", 16, 1)
    for x in (-.562, -.027):
        m.disk(BRONZE, (x, 0, 1.784), .03, .014, "x", 16, 0)
    m.box(OAK, (0, 0, 1.125), (1.222, .557, 1.999), first=2)
    m.box(PETROL, (-.291, -.281, 1.14), (.52, .014, 1.9), first=2)


def linen(m):
    """A loose stack of three folded towels with the pivot at the shelf surface."""
    for i, color in enumerate((SHELL, CORAL, WHITE)):
        cloth = partial(finishes.weave, color)
        fold = gw.box(.42, .333, .072, at=(0, 0, .036+i*.073))
        m.put(cloth, gw.bevel(fold, .029, segments=3), last=0)
        m.put(cloth, fold, first=1, last=1)
        m.box(SHELL, (0, -.167, .033+i*.073), (.354, .004, .004), last=0)
        m.box(HONEY, (.135, -.169, .036+i*.073), (.022, .007, .043), last=0)
    m.box(SHELL, (0, 0, .109), (.42, .333, .218), first=2)


def hanger(m):
    """Pivot on the rail. The shoulders extend in depth inside a 56 cm cabinet."""
    m.tube(BRASS, [(0, .031, 0), (0, .016, .03), (0, -.02, .028), (0, -.033, -.003),
                   (0, 0, -.047), (0, 0, -.082)], .005, 0, .008, 6)
    for side in (-1, 1):
        m.box(HONEY, (0, side*.102, -.126), (.031, .228, .029), .005, 1,
              turn=(-23*side, 0, 0))
    m.tube(CEDAR, [(0, -.202, -.171), (0, .202, -.171)], .008, 1, sides=6)
    m.box(OAK, (0, 0, -.139), (.028, .404, .047), first=2)
