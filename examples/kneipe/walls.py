"""Bay construction for the empty pub shell. Each wall faces local +Z."""

from math import ceil


def brickwork(m, x, y, w, h):
    """Split large brick areas into bays, keeping the mortar joints to a similar scale."""
    nx, ny = max(1, round(w / 2.5)), max(1, round(h / 1.94))
    for ix in range(nx):
        for iy in range(ny):
            cx = x + (ix + .5 - nx / 2) * w / nx
            cy = y + (iy + .5 - ny / 2) * h / ny
            m.panel("brick", (cx, cy, .12), w / nx, h / ny)


def pier(m, left, right, h=3.36, *, lined=False):
    x, w = (left + right) / 2, right - left
    omit = ("front", "back") if lined else ("front",)
    m.box("ivory" if m.near else "rust", (x, h / 2, 0), (w, h, .24), omit=omit if m.near else ())
    if m.near:
        brickwork(m, x, h / 2, w, h)


def wainscot(m, left, right, inset=(0, 0)):
    """Keep the exterior plinth continuous and butt the interior rails at corners."""
    if not m.near:
        return
    m.box("teal", ((left + right) / 2, .149, .145), (right - left, .298, .05))
    m.box("night", ((left + right) / 2, .4555, -.132), (right - left, .911, .024))
    left, right = left + inset[0], right - inset[1]
    x, w = (left + right) / 2, right - left
    m.box("beam", (x, .946, -.162), (w, .07, .084))
    if m.close:
        n = ceil(w / .43)
        for i in range(n):
            xx = left + (i + .5) * w / n
            m.box("paint", (xx, .481, -.154), (w / n - .031, .723, .028))
        m.box("beam", (x, .053, -.167), (w, .106, .046))
        m.box("gold", (x, .905, -.169), (w, .012, .05))


def window(m, x, w):
    """Open sashes with a fixed coloured transom and a view through the lower lights."""
    pier(m, x - w / 2, x + w / 2, .936)
    m.box("night", (x, 2.994, 0), (w, .732, .24), omit=("front",) if m.near else ())
    m.box("honey", (x, 2.408, 0), (w, .442, .104))
    m.box("beam", (x, .965, 0), (w + .11, .083, .4))
    if not m.near:
        m.box("night", (x, 1.595, 0), (w, 1.222, .09))
        m.box("brass", (x, 1.595, .05), (.062, 1.222, .034))
        return
    brickwork(m, x, 2.994, w, .732)
    m.box("oak", (x, 1.017, 0), (w + .17, .041, .44))
    for side in (-1, 1):
        m.box("night", (x + side * w / 2, 1.809, 0), (.134, 1.76, .313))
        m.box("teal", (x + side * w / 2, 1.824, .164), (.066, 1.768, .038))
    for h in (2.193, 2.646):
        m.box("night", (x, h, 0), (w + .23, .104, .352))
    count = 4 if w > 2.6 else 3
    for i in range(1, count):
        m.box("night", (x + w * (i / count - .5), 1.81, 0), (.062, 1.618, .139))
    if m.close:
        for i in range(count):
            cx = x + w * ((i + .5) / count - .5)
            for side in (-1, 1):
                with m.at((cx, 2.416, side * .057), yaw=90 - 90 * side, roll=45):
                    m.panel("teal", (0, 0, 0), .237, .237)
                    m.panel("ivory", (0, 0, .006), .127, .127)
        for side in (-1, 1):
            m.box("brass", (x, 2.197, side * .18), (w + .22, .026, .016))
            with m.at((x + side * (w / 2 - .155), 2.006, 0), roll=side * 45):
                m.box("beam", (0, 0, 0), (.069, .409, .176))


def doorway(m, x, width):
    m.box("night", (x, 2.891, 0), (width, .938, .268))
    if m.near:
        for side in (-1, 1):
            px = x + side * (width / 2 + .088)
            m.box("night", (px, 1.256, 0), (.191, 2.512, .413))
            m.box("teal", (px, 1.3, .214), (.12, 2.09, .043))
            if m.close:
                for h in (.151, 2.363):
                    m.box("brass", (px, h, 0), (.224, .083, .445))
                m.box("gold", (px, 1.29, .243), (.021, 2.065, .017))
        m.box("beam", (x, 2.472, 0), (width + .47, .137, .45))
        m.box("gold", (x, 2.562, 0), (width + .54, .047, .47))
        m.box("teal", (x, 2.84, .144), (width + .32, .42, .033))
        if m.close:
            for i in range(-2, 3):
                with m.at((x + i * width * .17, 2.813, .17), roll=45):
                    m.panel("honey", (0, 0, 0), .123, .123)
    m.box("brass", (x, .009, 0), (width, .018, .39))


def exterior(m):
    for side in (-1, 1):
        with m.at((0, 0, 0) if side == 1 else (0, 0, -9.6), yaw=0 if side == 1 else 180):
            if side == 1:
                doorway(m, 0, 2.04)
                for s in (-1, 1):
                    pier(m, *sorted((s * 1.02, s * 1.88)))
                    window(m, s * 3.48, 3.20)
                    pier(m, *sorted((s * 5.08, s * 5.8)))
                    wainscot(m, *sorted((s * 1.02, s * 5.8)), inset=(.204, 0) if s < 0 else (0, .204))
            else:
                doorway(m, 4.48, 1.2)
                for left, right in ((-5.8, 3.88), (5.08, 5.8)):
                    pier(m, left, right)
                    wainscot(m, left, right, inset=(.204, 0) if left < 0 else (0, .204))
        with m.at((side * 5.8, 0, -4.8), yaw=side * 90):
            pier(m, -4.8, -3.82)
            window(m, -2.71, 2.22)
            pier(m, -1.6, 1.6)
            window(m, 2.71, 2.22)
            pier(m, 3.82, 4.8)
            wainscot(m, -4.8, 4.8)
            m.box("night", (0, 3.219, .126), (9.82, .315, .112))
            if m.near:
                for x in (-4.78, -1.54, 1.54, 4.78):
                    m.box("beam", (x, 1.676, 0), (.193, 3.352, .415))
                m.box("gold", (0, 3.064, .185), (9.73, .038, .045))
        m.solid("Laengswand" + str(side), (side * 5.8, 1.68, -4.8), (.24, 3.36, 9.6))
        m.solid("Schaufenster" + str(side), (side * 3.41, 1.68, 0), (4.78, 3.36, .24))
    m.solid("Heck_L", (-5.44, 1.68, -9.6), (.72, 3.36, .24))
    m.solid("Heck_R", (.96, 1.68, -9.6), (9.68, 3.36, .24))
    m.solid("Sturz_vorn", (0, 2.88, 0), (2.04, .96, .45))
    m.solid("Sturz_hinten", (-4.48, 2.88, -9.6), (1.2, .96, .45))
