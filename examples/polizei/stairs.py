"""One return stair module between two finished floor levels."""

from examples.cladding import open_box
from finishes import paving, planks

HEIGHT, PITCH = 3.68, 3.84
START, END = 1.72, 4.52
CENTRE = -6.04
BAYS = (
    ("apron", 0, .8, 16, 1.84, .39),
    ("hall", 1.84, 3.825, 12.32, 4.21, 0),
    ("back", 0, 8.625, 16, 5.39, 0),
)


def floor(m, level):
    """Split the boards at the tiled washrooms instead of laying one finish over another."""
    if m.lod == 2:
        return

    def boards(left, right, start, end):
        w, d = right-left, end-start
        m.panel(planks(), ((left+right)/2, (start+end)/2, .009), w, d, (-90, 0, 0), (w/3, d/1.5))

    side = 2.34 if level == 1 else 7.76
    boards(-7.76, side, .12, START)
    boards(-4.32, side, START, 5.93)
    boards(-7.76, 7.76, 5.93, 11.08)
    if level == 1:
        boards(side, 7.76, 4.08, 5.93)
        m.panel(paving(), (5.05, 2.10, .009), 5.42, 3.96, (-90, 0, 0), (2.71, 1.98))


def slab(m, top=False):
    """Leave a continuous stairwell. The approach lip stays clear of capsule edges."""
    def segment(name, x, y, w, d, trim=0):
        m.box("ivory", (x, y, 3.759), (w, d, .158))
        m.solid(name, (x, y-trim/2, 3.755), (w, d-trim, .15))

    if top:
        segment("roof", 0, 5.6, 16, 11.44)
    else:
        for bay in BAYS:
            segment(*bay)
        m.box("ivory", (-7.88, 3.825, 3.76), (.24, 4.21, .16))
    for x in (-8, 8):
        m.box("sand", (x, 5.6, 3.757), (.20, 11.24, .18))
    for y in (-.12, 11.32):
        m.box("ivory", (0, y, 3.757), (16.21, .20, .18))


def enclosure(m, level):
    """The stairwell wall and the lower and upper end stops belong to their floor."""
    at, size = (-4.24, 3.78, HEIGHT/2), (.16, 4.30, HEIGHT)
    m.solid("stairwall", at, size)
    if m.lod < 2:
        for paint, width, low, high in (("spruce", .189, 0, .9955), ("oak", .221, .9955, 1.0505),
                                        ("lime", .16, 1.0505, HEIGHT)):
            m.box(paint, (-4.24, 3.8165, (low+high)/2), (width, 4.227, high-low))
        m.box("navy", (-4.24, 1.643, 1.84), (.226, .12, HEIGHT))
    if level == 0:
        m.solid("under", (-6.94, 1.81, 1.42), (1.63, .18, 2.84))
        if m.lod < 2:
            m.box("spruce", (-6.94, 1.81, 1.42), (1.63, .18, 2.84))
            m.box("blue", (-6.94, 1.706, 1.32), (1.41, .05, 2.39))
            for z in (.38, 2.17):
                for i in range(4):
                    m.box("navy", (-6.94, 1.669, z+.062*i), (1.14, .045, .031))
            m.box("brass", (-6.94, 1.66, 1.22), (.024, .061, 2.25))
    if level == 2:
        m.solid("stop", (-5.18, START, .59), (1.70, .12, 1.18))
        if m.lod < 2:
            m.box("spruce", (-5.18, START, .554), (1.70, .12, 1.108))
            m.box("oak", (-5.18, START, 1.129), (1.73, .154, .086), .019)
            m.box("spruce", (CENTRE, 3.06, .553), (.14, 2.8, 1.106))
            m.box("oak", (CENTRE, 3.06, 1.129), (.149, 2.811, .078), .017)
        m.solid("over", (CENTRE, 3.06, .59), (.14, 2.8, 1.18))


def flight(m, x, reverse):
    """Eleven treads per flight, with a continuous walking slope in Lua."""
    run, rise = (END-START)/11, PITCH/22
    with m.frame((x, END-START if reverse else 0, PITCH/2 if reverse else 0), 180 if reverse else 0):
        if m.lod == 2:
            m.box("oak", (0, 1.4, .844), (1.62, 3.4, .144), turn=(34.44, 0, 0))
            return
        for i in range(11):
            y, top = run*(i+.5), rise*(i+.5)
            m.box("ivory", (0, y, top-.122), (1.638, run+.006, .205))
            m.box("oak", (0, y, top-.02), (1.647, run+.019, .042))
            if not m.lod:
                m.box("gold", (0, y-run/2+.011, top+.003), (1.609, .032, .007))
        for side in (-1, 1):
            u = side*.743
            for y in (0, .7, 1.4, 2.1, 2.8):
                m.disc("spruce", (u, y, .43+y*1.92/2.8), .026, 1.038, sides=8)
            m.pipe("brass", [(u, 0, .954), (u, 2.8, 2.874)], .041)


def treppe(m):
    """Local origin on the centreline at the foot of the first flight."""
    flight(m, .86, False)
    flight(m, -.86, True)
    if m.lod == 2:
        m.box("ivory", (0, 3.505, 1.839), (3.424, 1.409, .161))
    else:
        m.part("ivory", open_box((3.424, 1.409, .1645), "+z", at=(0, 3.505, 1.84075)))
        m.panel(paving(), (0, 3.505, 1.923), 3.424, 1.409, (-90, 0, 0), (1.71, .705))
        m.box("navy", (0, 1.358, 1.914), (.141, 2.83, 3.828))
        m.box("oak", (0, -.044, 1.914), (.161, .073, 3.828))
        m.box("gold", (0, -.085, 1.20), (.171, .029, .061))
    m.solid("centre", (0, 1.358, 1.914), (.14, 2.83, 3.828))
