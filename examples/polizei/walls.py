"""Common ground floors. Windows admit daylight above a low glazed privacy screen."""

from examples.cladding import open_box
from finishes import boards, clinker, paving, planks, reflection

SKINS = {"brick": clinker, "cloud": boards}
THICK = .24
JAMB = .164
LINTEL = .13


def masonry(m, finish, x, z, width, height, lining=False, y=0, depth=THICK):
    """Keep the reveals, but let brickwork and plaster form the actual wall faces."""
    at, size = (x, y, z), (width, depth, height)
    if m.lod == 2:
        m.box(finish, at, size)
        return
    front = SKINS[finish]() if finish in SKINS else finish
    m.part(finish, open_box(size, "-y", "+y", at=at))
    m.panel(front, (x, y-depth/2, z), width, height, tiles=(width/1.76, height/.88))
    m.panel("lime" if lining else finish, (x, y+depth/2, z), width, height, (0, 0, 180))


def sill(m, x, width, finish):
    m.box(finish, (x, -.035, .903), (width+.24, .45, .108))
    if m.lod == 0:
        m.box("putty", (x, -.137, .83), (width+.14, .16, .055))


def window(m, x, w, top, trim):
    h = top-.91
    if m.lod == 1:
        m.box("navy", (x, 0, top-.202), (w, .14, .405))
        m.box("frost", (x, 0, 1.1), (w, .08, .38))
        m.box("navy", (x, 0, .91+h/2), (.094, .162, h))
        return
    sill(m, x, w, trim)
    m.box("navy", (x, 0, top-.046), (w+.06, .235, .092))
    m.box("sky", (x, 0, top-.238), (w-.04, .058, .31))
    m.box("navy", (x, 0, top-.415), (w, .167, .062))
    m.box("frost", (x, 0, 1.12), (w, .047, .34))
    m.box("navy", (x, 0, 1.31), (w, .13, .057))
    n = max(2, round(w/.84))
    for i in range(n+1):
        m.box("navy", (x+w*(i/n-.5), 0, .91+h/2), (.075, .162, h))
        m.box("white", (x+w*(i/n-.5), -.086, .91+h/2), (.032, .022, h))
    m.box(trim, (x, -.139, top+.067), (w+.28, .143, .143))
    for side in (-1, 1):
        m.box(trim, (x+side*(w/2+.033), -.126, .91+h/2), (.105, .13, h))
        m.box("mint", (x, .028*side, 1.155), (w, .012, .038))


def clerestory(m, x, span, bars=True):
    """Recessed privacy glass, visible on both sides of the brickwork."""
    m.box("frost", (x, 0, 2.38), (span, .052, .65))
    for z in (2.064, 2.697):
        m.box("navy", (x, 0, z), (span+.11, .219, .086))
    for side in (-1, 1):
        m.box("navy", (x+side*span/2, 0, 2.38), (.081, .216, .65))
    if m.lod == 0:
        m.box("ivory", (x, -.077, 2.794), (span+.32, .25, .143))
        m.box("sand", (x, 0, 1.987), (span+.23, .373, .101))
        if bars:
            for index in range(-3, 4):
                m.box("spruce", (x+index*span/8, .082, 2.38), (.029, .042, .582))
        for u in (-.25, 0, .25):
            m.box("blue", (x+u*span, -.085, 2.38), (.048, .058, .589))
        m.box("sky", (x, 0, 2.198), (span, .065, .061))


def portal(m, x, width, height, trim, handles=True):
    """The clear span is measured between the jambs, below the lintel."""
    for side in (-1, 1):
        u = x+side*(width+JAMB)/2
        m.box(trim, (u, 0, height/2), (JAMB, .38, height))
        if m.lod < 2:
            m.box("ink", (u, 0, .142), (.17, .397, .284))
            m.box("gold", (u, 0, 1.18), (.168, .405, .06))
            if not m.lod:
                m.box("blue", (u, 0, height/2), (.092, .391, height))
                if handles:
                    for face in (-1, 1):
                        m.box("brass", (u, face*.207, 1.16), (.048, .052, .47), .009)
    m.box(trim, (x, 0, height+LINTEL/2), (width+2*JAMB, .39, LINTEL))


def paneling(m, width, x, base):
    """Join the dado, skirting and rail to the wall without overlapping the exposed ends."""
    def course(paint, low, high, depth):
        m.box(paint, (x, THICK/2+depth/2, (low+high)/2), (width, depth, high-low))

    course(base, 0 if m.lod else .158, .8645, .0355)
    course("oak", .8645, .9435, .059)
    if not m.lod:
        course("ink", 0, .158, .058)
        course("maple", .9435, .963, .067)


def bays(m, start, end, height, finish, trim, windows=(), high=(), cells=False):
    """Use one jamb-to-jamb casing at distance. Tile its open face with glass and masonry."""
    if m.lod == 2:
        size = (end-start, THICK, height)
        m.part(finish, open_box(size, "-y", at=((start+end)/2, 0, height/2)))

    def piece(x, w, low, upper):
        z, h = (low+upper)/2, upper-low
        if m.lod == 2:
            m.panel(finish, (x, -THICK/2, z), w, h)
        else:
            masonry(m, finish, x, z, w, h, lining=cells or (m.lod == 0 and upper > 1))

    top = 2.7 if cells else height-.52
    last = start
    for x, w in sorted((*windows, *high)):
        if not start < x < end:
            continue
        privacy = (x, w) in high
        bottom = top-.64 if privacy else .91
        piece((last+x-w/2)/2, x-w/2-last, 0, height)
        piece(x, w, 0, bottom)
        piece(x, w, top, height)
        last = x+w/2
        if m.lod == 2:
            m.panel("glass", (x, -THICK/2, (bottom+top)/2), w, top-bottom)
        elif privacy:
            with m.frame((x, 0, top-2.7)):
                clerestory(m, 0, w, bars=cells)
        else:
            window(m, x, w, top, trim)
    piece((last+end)/2, end-last, 0, height)


def wall(m, name, width, h, finish, base, trim, windows=(), door=None, high=()):
    """Render a punched facade. Use one collision span per side of the door."""
    spans = [(-width/2, width/2)]
    if door:
        x, w, top = door
        spans = [(-width/2, x-w/2), (x+w/2, width/2)]
        bottom = top+LINTEL
        masonry(m, finish, x, (h+bottom)/2, w+2*JAMB, h-bottom, lining=m.lod == 0)
        m.solid(name+"_lintel", (x, 0, (top+h)/2), (w, .39, h-top))
        portal(m, x, w, top, "navy")
    for i, (start, end) in enumerate(spans):
        centre, length = (start+end)/2, end-start
        m.solid(name+str(i), (centre, 0, h/2), (length, THICK, h))
        if door:
            if i == 0:
                end -= JAMB
            else:
                start += JAMB
            centre, length = (start+end)/2, end-start
        if m.lod == 0:
            paneling(m, length, centre, base)
            m.box("slate", (centre, -.109, .156), (length, .107, .312))
            m.box(trim, (centre, -.128, .342), (length, .112, .065))
        bays(m, start, end, h, finish, trim, windows, high)


def foundation(m, width, depth, finish, tiles):
    """Terminate inside the walls and let the flooring close the slab at walking height."""
    m.part("putty", open_box((width, depth, .114), "+z", at=(0, depth/2, -.048)))
    m.panel(finish() if m.lod < 2 else "putty", (0, depth/2, .009), width, depth, (-90, 0, 0), tiles)


def shell(m, w, depth, h, door, front, sides, rear, finish, base, trim, east=None, back_door=None,
          ceiling=True):
    """Wall centres at Y=0 and depth. Floors stay below the server's blocking height."""
    wall(m, "front", w, h, finish, base, trim, front, door)
    with m.frame((0, depth, 0), 180):
        wall(m, "rear", w, h, finish, base, trim, rear, back_door)
    for side in (-1, 1):
        with m.frame((side*(w-THICK)/2, depth/2, 0), 90*side):
            openings = east if side == 1 and east is not None else sorted((side*x, span) for x, span in sides)
            wall(m, "side"+str(side), depth-THICK, h, finish, base, trim, openings)
    foundation(m, w-THICK, depth, planks if finish == "cloud" else paving, (w/3, depth/2))
    if ceiling:
        m.box("ivory", (0, depth/2, h+.062), (w, depth+THICK, .124))
        m.solid("ceiling", (0, depth/2, h+.062), (w, depth+THICK, .124))
    if m.lod < 2:
        for x in (-w/2+.113, w/2-.113):
            for y in (0, depth):
                m.box(trim, (x, y, h/2), (.274, .326, h))
        if not m.lod:
            for x in (-w/2+.264, w/2-.264):
                m.box(base, (x, depth/2, h-.084), (.142, depth-.27, .168))
            for y in (.16, depth-.16):
                m.box(base, (0, y, h-.084), (w-.58, .12, .168))


def upper_window(m, x, z, w, h):
    """An opaque, non-playable upper storey with reflected roofs."""
    m.box("ivory", (x, -.04, z), (w+.17, .124, h+.21))
    m.box("glass", (x, -.097, z), (w, .061, h))
    if m.lod == 0:
        m.panel(reflection(), (x, -.13, z), w, h)
        m.box("lime", (x, -.147, z), (.065, .065, h))
        m.box("lime", (x, -.151, z+h*.16), (w, .069, .074))
        m.box("sand", (x, -.07, z-h/2-.134), (w+.44, .29, .146))
        m.box("ivory", (x, -.06, z+h/2+.107), (w+.32, .23, .153))
