"""Common ground floors. Windows admit daylight above a low glazed privacy screen."""

from finishes import boards, clinker, paving, planks, reflection

SKINS = {"brick": clinker, "cloud": boards}
THICK = .24


def veneer(m, finish, x, z, width, height, y=-.122):
    if finish in SKINS and m.lod < 2:
        m.panel(SKINS[finish](), (x, y, z), width, height, tiles=(width/1.76, height/.88))


def sill(m, x, width, finish):
    m.box(finish, (x, -.035, .903), (width+.24, .45, .108))
    if m.lod == 0:
        m.box("putty", (x, -.137, .83), (width+.14, .16, .055))


def window(m, x, w, top, trim):
    h = top-.91
    if m.lod == 2:
        m.box("glass", (x, -.13, .91+h/2), (w, .035, h))
        return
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
        u = x+side*(width/2+.082)
        m.box(trim, (u, 0, height/2), (.164, .38, height))
        if m.lod < 2:
            m.box("ink", (u, 0, .142), (.17, .397, .284))
            m.box("gold", (u, 0, 1.18), (.168, .405, .06))
            if not m.lod:
                m.box("blue", (u, 0, height/2), (.092, .391, height))
                if handles:
                    for face in (-1, 1):
                        m.box("brass", (u, face*.207, 1.16), (.048, .052, .47), .009)
    m.box(trim, (x, 0, height+.065), (width+.35, .39, .13))


def paneling(m, width, x, base):
    """Interior lining and the continuous skirting sit inside the structural wall."""
    m.box(base, (x, .133, .45), (width, .045, .9))
    m.box("oak", (x, .138, .904), (width, .082, .079))
    if not m.lod:
        m.box("ink", (x, .145, .079), (width, .066, .158))
        m.box("maple", (x, .147, .952), (width, .08, .022))


def wall(m, name, width, h, finish, base, trim, windows=(), door=None, high=()):
    """Render a punched facade. Use one collision span per side of the door."""
    def piece(x, w, low, high):
        z, height = (low+high)/2, high-low
        m.box(finish, (x, 0, z), (w, THICK, height))
        veneer(m, finish, x, z, w, height)
        if m.lod == 0 and high > 1:
            m.box("lime", (x, .109, z), (w, .03, height))

    spans = [(-width/2, width/2)]
    if door:
        x, w, top = door
        spans = [(-width/2, x-w/2), (x+w/2, width/2)]
        piece(x, w+.05, top+.04, h)
        m.solid(name+"_lintel", (x, 0, (top+h)/2), (w, .39, h-top))
        portal(m, x, w, top, "navy")
    for i, (start, end) in enumerate(spans):
        centre, length = (start+end)/2, end-start
        m.solid(name+str(i), (centre, 0, h/2), (length, THICK, h))
        if door:
            if i == 0:
                end -= .025
            else:
                start += .025
            centre, length = (start+end)/2, end-start
        if m.lod == 0:
            paneling(m, length, centre, base)
            m.box("slate", (centre, -.109, .156), (length, .107, .312))
            m.box(trim, (centre, -.128, .342), (length, .112, .065))
        last = start
        for x, w in sorted((*windows, *high)):
            if not start < x < end:
                continue
            top = h-.52
            privacy = (x, w) in high
            if m.lod < 2:
                piece((last+x-w/2)/2, x-w/2-last, 0, h)
                piece(x, w, 0, top-.64 if privacy else .91)
                piece(x, w, top, h)
                last = x+w/2
            if privacy:
                if m.lod < 2:
                    with m.frame((x, 0, top-2.7)):
                        clerestory(m, 0, w, bars=False)
                else:
                    m.box("glass", (x, -.127, top-.32), (w, .038, .68))
            else:
                window(m, x, w, top, trim)
        piece((last+end)/2, end-last, 0, h)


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
    m.box("putty", (0, depth/2, -.049), (w, depth+THICK, .112))
    if ceiling:
        m.box("ivory", (0, depth/2, h+.062), (w, depth+THICK, .124))
        m.solid("ceiling", (0, depth/2, h+.062), (w, depth+THICK, .124))
    if m.lod < 2:
        floor = planks() if finish == "cloud" else paving()
        m.panel(floor, (0, depth/2, .009), w-.38, depth-.18, (-90, 0, 0), (w/3, depth/2))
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
