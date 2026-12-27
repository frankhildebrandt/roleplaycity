"""Am Lotsentor. Brick civic hall with a clock gable and two quiet rooms."""

from stairs import enclosure, slab
from walls import paneling, portal, shell

WIDTH, DEPTH, HEIGHT = 16, 11.2, 3.68


def partition(m, name, x, w, left=0, right=0):
    at, size = (x, 0, HEIGHT/2), (w, .24, HEIGHT)
    m.solid(name, at, size)
    if m.lod == 1:
        m.box("lime", at, size)
    if not m.lod:
        x, w = x+(left-right)/2, w-left-right
        m.box("lime", (x, 0, HEIGHT/2), (w, .24, HEIGHT))
        paneling(m, w, x, "spruce")
        with m.frame((x, 0, 0), 180):
            paneling(m, w, 0, "spruce")


def rooms(m):
    """Both hall doors are independent of the exterior and of each other."""
    with m.frame((0, 6.05, 0)):
        start = -7.76
        for i, x in enumerate((-2.87, 4.52)):
            partition(m, f"hall{i}", (start+x-.88)/2, x-.88-start, .025*i, .025)
            at, size = (x, 0, (HEIGHT+2.42)/2), (1.76, .24, HEIGHT-2.42)
            m.solid(f"beam{i}", at, size)
            if m.lod == 1:
                m.box("lime", at, size)
            if not m.lod:
                m.box("lime", (x, 0, at[2]+.02), (1.81, .24, size[2]-.04))
                portal(m, x, 1.76, 2.42, "spruce")
            start = x+.88
        partition(m, "hall2", (7.76+start)/2, 7.76-start, .025)
    with m.frame((-.95, 8.625, 0), 90):
        partition(m, "divider", 0, 4.91)
    if not m.lod:
        m.box("oak", (1.8, 2.91, HEIGHT-.057), (11.94, .231, .114))
        for y in (6.05, 8.62):
            m.box("oak", (0, y, HEIGHT-.057), (15.54, .231, .114))


def portico(m):
    m.box("navy", (0, -.75, 3.22), (5.66, 1.74, .994))
    m.solid("canopy", (0, -.75, 3.22), (5.66, 1.74, .994))
    for side in (-1, 1):
        x = side*2.48
        m.box("lime", (x, -1.223, 1.353), (.365, .365, 2.706))
        m.solid(f"column{side}", (x, -1.223, 1.36), (.465, .465, 2.72))
        if m.lod < 2:
            m.box("slate", (x, -1.223, .236), (.476, .476, .47))
            m.box("sand", (x, -1.223, 2.586), (.505, .505, .299))
            if not m.lod:
                for z in (.479, .552, 2.395, 2.457):
                    m.box("brass", (x, -1.223, z), (.446, .446, .052))
                m.box("navy", (x, -1.406, 1.481), (.196, .044, 1.772))
    if m.lod < 2:
        for z, c in ((2.73, "gold"), (3.77, "sand"), (3.86, "slate")):
            m.box(c, (0, -.747, z), (5.86, 1.826, .108))
        if not m.lod:
            m.box("sun", (0, -.819, 2.718), (2.99, .66, .072))


def stadtwache(m):
    shell(m, WIDTH, DEPTH, HEIGHT, (0, 2.38, 2.60),
          ((-5.06, 3.79), (5.06, 3.79)), ((-3.1, 2.43), (2.85, 2.43)),
          ((4.39, 3.84),), "brick", "spruce", "ivory", east=((-3.1, 2.43),),
          back_door=(-3.08, 1.76, 2.42), ceiling=False)
    rooms(m)
    slab(m)
    enclosure(m, 0)
    portico(m)
    if not m.lod:
        for x, y in ((-7.43, -.229), (7.43, -.229), (-7.43, 11.429)):
            m.disc("zinc", (x, y, 1.92), .068, 3.84, sides=8)
            for z in (.45, 2.98):
                m.disc("ink", (x, y, z), .088, .122, sides=8)
