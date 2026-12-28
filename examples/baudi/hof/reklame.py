"""Freestanding roadside signs. Both faces read upright, local -Y exports to +Z."""

from examples.baudi.hof.druck import ALU, ASH, CREAM, DARK, GOLD, INK, OAK, PETROL, STEEL
from examples.baudi.hof.plakate import bluete, werkzeug
from examples.glow import lamp


def frame(m, print_face, width, height, centre):
    """Retain the complete print and its backing at every viewing distance."""
    m.box(DARK, (0, 0, centre), (width+.30, .28, height+.30), .032)
    for s in (-1, 1):
        m.panel(print_face, (0, s*.176, centre), width, height, (0, 0, 180 if s > 0 else 0))
        if m.near:
            m.box(PETROL, (s*(width/2+.088), 0, centre), (.137, .365, height+.29), .014)
            m.box(GOLD, (0, 0, centre+s*(height/2+.081)), (width+.014, .356, .116), .014)
        if m.fine:
            for x in (-1, 1):
                for z in (-1, 1):
                    m.disc(ALU, (x*(width/2+.084), s*.184, centre+z*(height/2+.059)),
                           .031, .024, "+y", 8)


def floodlights(m, z, spacing):
    if m.lod == 2:
        return
    for x in spacing:
        m.box(INK, (x, 0, z+.047), (.064, 1.02, .108), .012)
        for s in (-1, 1):
            m.box(PETROL, (x, s*.497, z+.014), (.619, .205, .119), .026)
            if m.fine:
                m.box(lamp(CREAM), (x, s*.493, z-.048), (.557, .166, .019))
                for k in (-1, 0, 1):
                    m.box(INK, (x, s*.493+k*.048, z+.081), (.515, .019, .026))


def reklame1(m):
    """Wide tool campaign. Leave a pedestrian route under the centre span."""
    frame(m, werkzeug, 6.24, 2.86, 4)
    floodlights(m, 5.58, (-2, 0, 2))
    m.solid("tafel", (0, 0, 4), (6.54, .36, 3.16))
    for s in (-1, 1):
        x = s*1.94
        m.box(STEEL, (x, 0, .097), (.76, .98, .194), .032)
        m.box(PETROL, (x, 0, 1.29), (.288, .314, 2.28), .013)
        m.solid(f"fuss{s}", (x, 0, .097), (.76, .98, .194))
        m.solid(f"mast{s}", (x, 0, 1.31), (.376, .356, 2.23))
        if m.near:
            m.box(GOLD, (x, 0, .477), (.371, .361, .126))
            for side in (-1, 1):
                m.box(ASH, (x, side*.16, 1.502), (.205, .035, 1.815))
        if m.fine:
            m.box(INK, (x, 0, .223), (.58, .678, .066), .014)
            for a in (-1, 1):
                m.box(DARK, (x+.161*a, 0, 1.29), (.047, .348, 2.26))
                for b in (-1, 1):
                    m.disc(ALU, (x+a*.222, b*.262, .278), .041, .047, sides=6)


def reklame2(m):
    """Portrait planter campaign on a fluted timber plinth."""
    frame(m, bluete, 2.70, 4.50, 3.31)
    floodlights(m, 5.71, (-.79, .79))
    m.box(INK, (0, 0, .117), (2.76, .912, .234), .042)
    m.box(OAK, (0, 0, .578), (2.21, .438, .702))
    m.solid("sockel", (0, 0, .117), (2.76, .912, .234))
    m.solid("fuss", (0, 0, .572), (2.21, .458, .676))
    m.solid("tafel", (0, 0, 3.31), (3, .36, 4.8))
    if m.near:
        m.box(GOLD, (0, 0, .258), (2.595, .694, .081), .017)
        for s in (-1, 1):
            m.box(PETROL, (s*1.086, 0, .593), (.145, .54, .654))
    if m.fine:
        for i in range(-8, 9):
            m.box(ASH, (i*.119, 0, .599), (.084, .488, .592), .007)
