"""One-storey custody wing. The open south edge mates with the duty room wall."""

from finishes import paving
from walls import clerestory, portal, veneer

WIDTH, DEPTH, HEIGHT = 10.32, 6.52, 3.12
BAYS = (-3.32, 0, 3.32)


def lining(m, span):
    """Washable wall finish with a sea-green dado and a darker inset skirting."""
    m.box("sage", (0, .003, .561), (span, .032, 1.122))
    m.box("spruce", (0, .012, 1.13), (span, .043, .083))
    if m.lod == 0:
        m.box("ivory", (0, .016, 1.199), (span, .034, .024))
        m.box("slate", (0, .015, .068), (span, .042, .136))


def wall(m, name, width, windows):
    def brick(x, w, low, high):
        z, h = (low+high)/2, high-low
        m.box("brick", (x, 0, z), (w, .24, h))
        veneer(m, "brick", x, z, w, h)
        m.box("lime", (x, .11, z), (w, .028, h))

    m.solid(name, (0, 0, HEIGHT/2), (width, .24, HEIGHT))
    if m.lod == 2:
        m.box("brick", (0, 0, HEIGHT/2), (width, .24, HEIGHT))
        for x in windows:
            m.box("glass", (x, -.127, 2.38), (1.72, .038, .68))
        return
    start = -width/2
    for x in windows:
        end = x-.86
        brick((start+end)/2, end-start, 0, HEIGHT)
        brick(x, 1.72, 0, 2.06)
        brick(x, 1.72, 2.7, HEIGHT)
        clerestory(m, x, 1.72)
        start = x+.86
    brick((start+width/2)/2, width/2-start, 0, HEIGHT)
    m.box("slate", (0, -.111, .155), (width, .109, .31))
    m.box("ivory", (0, -.126, .334), (width, .117, .057))
    with m.frame((0, .124, 0)):
        lining(m, width)


def entrance(m):
    """Split the right wall at the corridor, keeping the cell itself enclosed."""
    for name, x, span in (("south", -.99, .38), ("north", 2.95, 4.30)):
        with m.frame((x, 0, 0)):
            wall(m, name, span, ())
    portal(m, 0, 1.60, 2.38, "navy", handles=False)
    m.solid("beam", (0, 0, 2.75), (1.60, .39, .74))
    m.box("brick", (0, 0, 2.81), (1.60, .24, .62))
    veneer(m, "brick", 0, 2.81, 1.60, .62)
    if m.lod < 2:
        m.box("lime", (0, .112, 2.81), (1.60, .026, .62))
        m.box("slate", (.898, -.26, 2.436), (3.639, .174, .106))
        m.box("ivory", (0, 0, .007), (1.61, .437, .015))
        if not m.lod:
            m.box("ink", (.898, -.347, 2.409), (3.635, .03, .038))
            for x in (-.87, 2.657):
                m.box("brass", (x, -.279, 2.438), (.051, .19, .134), .012)


def roof(m):
    m.box("lime", (0, DEPTH/2, HEIGHT+.06), (WIDTH, DEPTH, .12))
    m.solid("ceiling", (0, DEPTH/2+.04, HEIGHT+.06), (WIDTH, DEPTH-.08, .12))
    m.box("slate", (0, 3.35, 3.351), (10.68, 6.7, .163))
    if m.lod < 2:
        m.box("ivory", (0, 3.32, 3.225), (10.54, 6.64, .128))
        m.box("zinc", (0, 3.309, 3.443), (10.48, 6.619, .046))
        for i in range(-9, 10):
            m.box("steel", (i*.564, 3.287, 3.48), (.03, 6.574, .048))
        for x in (-5.041, 5.041):
            m.box("ivory", (x, 6.394, 1.56), (.295, .314, 3.12))
            if not m.lod:
                m.disc("zinc", (x, 6.614, 1.61), .066, 3.197, sides=10)
                for z in (.321, 2.72):
                    m.disc("ink", (x, 6.614, z), .079, .091, sides=10)


def zellentrakt(m):
    """Leave the door fronts and every furnishing to the Lua placement."""
    m.box("putty", (0, DEPTH/2, -.049), (WIDTH, DEPTH, .112))
    if m.lod < 2:
        m.panel(paving(), (0, 3.15, .009), 9.91, 6.3, (-90, 0, 0), (4.95, 3.15))
        for y in (.32, 1.955):
            m.box("spruce", (0, y, .01), (9.803, .061, .003))
            m.box("brass", (0, y+.059, .01), (9.803, .023, .003))
    with m.frame((0, 6.40, 0), 180):
        wall(m, "back", WIDTH, BAYS)
    with m.frame((-5.04, 3.14, 0), -90):
        wall(m, "west", 6.28, (1.95,))
    with m.frame((5.04, 1.18, 0), 90):
        entrance(m)
    for side in (-1, 1):
        with m.frame((side*1.66, 4.31, 0), 90):
            size = (3.94, .16, HEIGHT)
            m.solid("partition"+str(side), (0, 0, HEIGHT/2), size)
            if m.lod < 2:
                m.box("lime", (0, 0, HEIGHT/2), size)
                for face in (-1, 1):
                    with m.frame((0, face*.08, 0), 90-90*face):
                        lining(m, 3.94)
                m.box("navy", (-1.953, 0, 1.56), (.067, .198, 3.12))
    roof(m)
