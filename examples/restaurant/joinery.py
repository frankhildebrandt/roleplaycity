"""A repeatable pocket-door assembly. Both pivots are in the clear opening."""

from colour import CEDAR, CREAM, GOLD, HONEY, INK, JADE, MINT, NAVY, NUT, SEA


def trennwand(m):
    """The 12 cm cavity takes a leaf with flush handles, including at the far LOD."""
    for face in (-1, 1):
        m.box(CREAM, (-1.43, face * 0.09, 1.66), (1.64, 0.06, 3.32))
    m.box(CREAM, (0.93, 0, 1.66), (0.64, 0.24, 3.32))
    m.box(CREAM, (0, 0, 2.87), (1.22, 0.24, 0.9))
    m.solid("pocket", (-1.43, 0, 1.66), (1.64, 0.24, 3.32))
    m.solid("jamb", (0.93, 0, 1.66), (0.64, 0.24, 3.32))
    m.solid("lintel", (0, 0, 2.87), (1.22, 0.24, 0.9))
    if not m.near:
        return
    m.box(INK, (0, 0, 2.414), (1.22, 0.24, 0.012))
    for face in (-1, 1):
        for x in (-0.677, 0.677):
            m.box(NAVY, (x, face * 0.14, 1.21), (0.144, 0.072, 2.42))
            if m.fine:
                m.box(GOLD, (x, face * 0.18, 1.21), (0.022, 0.021, 2.42))
        for x, w in ((-1.497, 1.506), (0.997, 0.506)):
            m.box(SEA, (x, face * 0.136, 0.488), (w, 0.032, 0.976))
            m.box(CEDAR, (x, face * 0.15, 1.011), (w, 0.06, 0.07))
            if m.fine:
                m.box(NAVY, (x, face * 0.164, 0.072), (w, 0.024, 0.144))
        m.box(NAVY, (0, face * 0.14, 2.481), (1.612, 0.108, 0.138))
        m.box(GOLD, (0, face * 0.157, 2.563), (1.658, 0.124, 0.026))


def schiebetuer(m):
    n = 40 if m.fine else 24
    m.box(SEA, (0, 0, 1.218), (1.216, 0.058, 2.396), 0.009)
    m.solid("leaf", (0, 0, 1.21), (1.216, 0.1, 2.42))
    for face in (-1, 1):
        m.box(NAVY, (0, face * 0.032, 1.24), (1.046, 0.014, 2.09))
        m.disc(MINT, (0, face * 0.046, 1.706), 0.218, 0.012, "+y", n)
        if not m.near:
            continue
        for z, h in ((0.628, 0.759), (1.693, 1.225)):
            m.box(SEA, (0, face * 0.039, z), (0.948, 0.009, h))
        m.box(GOLD, (0, face * 0.033, 0.101), (1.146, 0.012, 0.111))
        rim = [(0.276, -0.0045), (0.276, 0.0045), (0.214, 0.0045), (0.214, -0.0045)]
        m.lathe(GOLD, (0, face * 0.045, 1.706), rim, sides=n, turn=(90, 0, 0))
        m.box(NUT, (0.505, face * 0.044, 1.122), (0.102, 0.013, 0.362), 0.005)
        m.box(HONEY, (0.505, face * 0.052, 1.122), (0.077, 0.008, 0.339))
        if m.fine:
            m.box(INK, (0.505, face * 0.055, 1.122), (0.048, 0.005, 0.279))
            for i in range(-2, 3):
                m.box(JADE, (i * 0.177, face * 0.044, 0.632), (0.163, 0.006, 0.724))
            for x, z in ((0.243, 0), (-0.243, 0), (0, 0.243), (0, -0.243)):
                m.disc(INK, (x, face * 0.051, 1.706 + z), 0.012, 0.006, "+y", 8)
