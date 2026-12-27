"""Am Lotsentor. Brick civic hall with a clock gable and two quiet rooms."""

from roofs import hip
from walls import paneling, portal, shell, upper_window, veneer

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
        for i, x in enumerate((-3.48, 4.52)):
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
        for y in (2.91, 6.05, 8.62):
            m.box("oak", (0, y, HEIGHT-.057), (15.54, .231, .114))


def attic(m):
    m.box("brick", (0, 5.6, 5.23), (16, 11.44, 2.94))
    hip(m, WIDTH, DEPTH, 6.7)
    for z, w, d, h, finish in ((3.77, 16.27, 11.73, .22, "ivory"),
                               (6.59, 16.41, 11.83, .25, "sand"),
                               (6.74, 16.59, 11.95, .15, "ink")):
        m.box(finish, (0, 5.6, z), (w, d, h))
    for yaw, x, y, span in ((0, 0, -.12, 16), (180, 0, 11.32, 16),
                           (90, 8, 5.6, 11.44), (-90, -8, 5.6, 11.44)):
        with m.frame((x, y, 0), yaw):
            veneer(m, "brick", 0, 5.18, span, 2.65, -.003)
            for i in (-2, -1, 0, 1, 2):
                if yaw == 0 and not i:
                    continue
                u = i*span/5
                if m.lod == 2:
                    m.box("glass", (u, -.052, 5.15), (1.36, .12, 1.86))
                else:
                    upper_window(m, u, 5.15, 1.36, 1.84)
            if m.lod < 2:
                for s in (-1, 1):
                    m.box("ivory", (s*(span/2-.148), 0, 5.18), (.33, .244, 2.68))
                if not m.lod:
                    for j in range(1, round(span/.51)):
                        m.box("ivory", (j*.51-span/2, -.096, 6.374), (.21, .22, .192))
                    m.box("lime", (0, -.095, 3.96), (span, .14, .106))
    for side in (-1, 1):
        m.box("brick", (side*5.45, 7.14, 8.63), (.87, .78, 1.21))
        m.box("sand", (side*5.45, 7.14, 9.168), (1, .9, .164))
        if m.lod < 2:
            for dx in (-.185, .185):
                m.disc("rust", (side*5.45+dx, 7.14, 9.40), .14, .32)


def tower(m):
    """The clock itself is a reusable, Lua-mounted model."""
    for i in range(5):
        w = 4.82-.89*i
        low, h = (3.77, 3.53) if i == 0 else (7.30+(i-1)*.52, .52)
        m.box("brick", (0, -.094, low+h/2), (w, .75, h))
        m.box("ivory", (0, -.102, low+h-.047), (w+.16, .858, .115))
        veneer(m, "brick", 0, low+h/2, w, h-.02, -.472)
    if m.lod < 2:
        m.disc("sand", (0, -.52, 5.639), 1.254, .128, "+y", 48)
        m.disc("ivory", (0, -.6, 5.639), 1.152, .134, "+y", 48)
        for side in (-1, 1):
            m.box("ivory", (side*2.235, -.464, 5.51), (.267, .224, 3.44))
            m.box("sand", (side*2.235, -.511, 5.51), (.118, .225, 3.38))
        if not m.lod:
            for i in range(-2, 3):
                m.box("wine", (i*.40, -.49, 7.65), (.204, .081, .54+.19*(2-abs(i))))
            m.disc("brass", (0, -.558, 8.54), .241, .123, "+y", 16)
            m.disc("gold", (0, -.612, 8.54), .168, .053, "+y", 16)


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
          back_door=(-3.08, 1.76, 2.42))
    rooms(m)
    attic(m)
    tower(m)
    portico(m)
    if not m.lod:
        for x, y in ((-7.43, -.229), (7.43, -.229), (-7.43, 11.429)):
            m.disc("zinc", (x, y, 3.323), .068, 6.568, sides=8)
            for z in (.45, 2.98, 4.61):
                m.disc("ink", (x, y, z), .088, .122, sides=8)
