"""The corner house. X runs along Nordwall, positive Y leads away from it, Z is height in metres."""

from math import atan, degrees, hypot

from facade import storeys
from materials import (AMBER, BARK, BRASS, CELADON, CREAM, HONEY, IRON, LINEN, MOSS, OAK, UMBER, WHITE,
                       boards, tiles)
from walls import between, polygon

LEFT, RIGHT, DEPTH, CUT, CEILING = -10, 9.96, 10.4, 3.2, 3.6
# Counterclockwise from the right end of the front on Nordwall.
OUTLINE = [(LEFT+CUT, 0), (RIGHT, 0), (RIGHT, DEPTH), (LEFT, DEPTH), (LEFT, CUT)]
DOOR, HEAD = 2.4, 2.66
# Windows as left, right, sill and head along the front and along Marktgasse.
FRONT = [(.55, 3.55, .5, 2.95), (4.35, 8.45, .5, 2.95), (10.2, 12.8, .9, 2.95), (13.5, 16.1, .9, 2.95)]
SIDE = [(.95, 2.45, 1, 2.6), (4.05, 6.65, .5, 2.95)]
REAR = [(2.08, 3.28, 0, 2.36), (5.08, 6.68, 1.9, 2.8), (8.48, 10.08, 1.9, 2.8)]
DIVIDER, SCREEN, NIGHT = 6.85, 2.6, -3.05


def joinery(run, openings):
    """Timber frames with a band of coloured glass above the shop windows."""
    m = run.m
    for left, right, sill, head in openings:
        if not sill:
            continue
        shop = sill < .95
        run.box(HONEY if shop else CREAM, left-.06, right+.06, sill-.05, sill+.03, -.09, .32)
        if not m.near:
            continue
        for u in (left, right):
            run.box(UMBER, u-.045, u+.045, sill, head, .03, .22)
        run.box(UMBER, left, right, head-.06, head+.02, .03, .22)
        count = max(1, round((right-left)/1.35))
        for i in range(1, count):
            u = left+(right-left)*i/count
            run.box(UMBER, u-.03, u+.03, sill, head, .08, .18)
        if not shop:
            continue
        run.box(UMBER, left, right, head-.53, head-.46, .07, .19)
        panes = count*4
        step = (right-left)/panes
        for i in range(panes):
            paint = (CELADON, HONEY, LINEN)[i % 3]
            run.box(paint, left+step*(i+.06), left+step*(i+.94), head-.46, head-.06, .115, .125)
            if m.fine and i:
                run.box(UMBER, left+step*i-.012, left+step*i+.012, head-.46, head-.06, .09, .17)


def front(m):
    nord = between(m, "nord", (LEFT+CUT, 0), (RIGHT, 0))
    corner = between(m, "ecke", (LEFT, CUT), (LEFT+CUT, 0))
    # Different paints never share a plane where the yard wall meets the two sides.
    market = between(m, "markt", (LEFT, DEPTH-.01), (LEFT, CUT))
    rear = between(m, "hof", (RIGHT-.02, DEPTH), (LEFT+.02, DEPTH))
    half = (corner.length-DOOR)/2
    gate = [(half, half+DOOR, 0, HEAD)]
    for run, openings in ((nord, FRONT), (corner, gate), (market, SIDE), (rear, REAR)):
        run.wall(CREAM if run == rear else AMBER, LINEN, openings, CEILING)
        joinery(run, openings)
        if not m.near or run == rear:
            continue
        # Panelled pilasters and stall boards stop at the edges of the openings.
        edges = [0, *(u for o in openings for u in o[:2]), run.length]
        for left, right in zip(edges[::2], edges[1::2]):
            if right-left > .3:
                run.box(UMBER, left+.07, right-.07, .34, 3.0, -.035, 0)
                run.box(AMBER, left+.14, right-.14, .42, 2.92, -.05, 0)
            run.box(BARK, left, right, 0, .28, -.07, 0)
        for left, right, sill, _ in openings:
            if sill:
                run.box(BARK, left, right, 0, .2, -.05, 0)
                run.box(UMBER, left+.07, right-.07, .24, sill-.09, -.02, 0)
    for run in (nord, corner, market):
        run.box(UMBER, 0, run.length, 3.06, 3.54, -.05, 0)
        run.box(BRASS, 0, run.length, 3.5, 3.535, -.065, 0)
    # A pale stone lintel over the yard door.
    rear.box(MOSS, 1.93, 3.43, 2.36, 2.52, -.04, 0)
    m.box(CREAM, (RIGHT-.075, DEPTH/2, CEILING/2), (.15, DEPTH-.02, CEILING))
    m.box(LINEN, (RIGHT-.225, DEPTH/2, CEILING/2), (.15, DEPTH-.4, CEILING))
    m.solid("party", (RIGHT-.15, DEPTH/2, CEILING/2), (.3, DEPTH, CEILING))


def block(m, paint, x1, x2, y1, y2, low=0, high=CEILING):
    at, size = ((x1+x2)/2, (y1+y2)/2, (low+high)/2), (x2-x1, y2-y1, high-low)
    m.box(paint, at, size)
    m.solid(f"wand_{len(m.boxes)}", at, size)


def pocket(m, paint, along, line, first, last, door, side):
    """A divider with a 1.32 m doorway. Two skins on the given side hide the open leaf."""
    def part(a, b, low, high, shift=0, thick=.3, solid=True):
        if along == "x":
            at, size = ((a+b)/2, line+shift, (low+high)/2), (b-a, thick, high-low)
        else:
            at, size = (line+shift, (a+b)/2, (low+high)/2), (thick, b-a, high-low)
        if solid:
            m.solid(f"teil_{len(m.boxes)}", at, size)
        return at, size

    near, far = door-.66, door+.66
    start, stop = (near-1.46, near) if side < 0 else (far, far+1.46)
    spans = [(first, near), (far, last)]
    for a, b in spans:
        cuts = [(a, start, False), (start, stop, True), (stop, b, False)] if a <= start < b else [(a, b, False)]
        for u, v, hollow in cuts:
            if v-u < .01:
                continue
            at, size = part(u, v, 0, 2.44)
            if not hollow:
                m.box(paint, at, size)
                continue
            for shift in (-.13, .13):
                m.box(paint, *part(u, v, 0, 2.44, shift, .04, False))
    m.box(paint, *part(first, last, 2.44, CEILING))
    if m.near:
        for shift in (-.17, .17):
            m.box(AMBER, *part(near-.09, far+.09, 2.44, 2.55, shift, .05, False))
            for u in (near-.045, far+.045):
                m.box(AMBER, *part(u-.045, u+.045, 0, 2.44, shift, .05, False))


def partitions(m):
    pocket(m, LINEN, "x", DIVIDER, LEFT+.3, RIGHT-.3, 1.5, -1)
    pocket(m, LINEN, "y", NIGHT, DIVIDER+.15, DEPTH-.3, 7.85, 1)
    # The dispensary shows its work through a wide pane beside the counter.
    block(m, LINEN, SCREEN-.15, SCREEN+.15, .3, .9)
    block(m, LINEN, SCREEN-.15, SCREEN+.15, .9, 3.2, 0, 1)
    block(m, LINEN, SCREEN-.15, SCREEN+.15, .9, 3.2, 2.5)
    pocket(m, LINEN, "y", SCREEN, 3.2, DIVIDER-.15, 5.5, -1)
    if not m.near:
        return
    for z in (1, 2.5):
        m.box(AMBER, (SCREEN, 2.05, z), (.36, 2.42, .07))
    for y in (.9, 2.05, 3.2):
        m.box(AMBER, (SCREEN, y, 1.75), (.09, .07, 1.5))


def finishes(m):
    """Panelling and cornices for the sales room, plain skirting elsewhere."""
    def strip(paint, x1, x2, y1, y2, low, high):
        m.box(paint, ((x1+x2)/2, (y1+y2)/2, (low+high)/2), (x2-x1, y2-y1, high-low))

    back, screen = DIVIDER-.15, SCREEN-.15
    for a, b in ((LEFT+.3, .75), (2.25, screen)):
        strip(MOSS, a, b, back-.03, back, .12, 1.04)
        strip(AMBER, a, b, back-.06, back, 1.04, 1.1)
        strip(UMBER, a, b, back-.045, back, 0, .12)
    for a, b in ((.3, 4.75), (6.25, back)):
        top = .96 if a < 1 else 1.04
        strip(MOSS, screen-.03, screen, a, b, .12, top)
        strip(UMBER, screen-.045, screen, a, b, 0, .12)
    strip(AMBER, screen-.06, screen, 3.25, 4.75, 1.04, 1.1)
    if m.fine:
        for i in range(15):
            x = LEFT+.62+i*.69
            strip(CELADON, x-.26, x+.26, back-.037, back-.03, .24, .92)
    strip(WHITE, LEFT+.3, screen, back-.1, back, 3.44, 3.6)
    strip(WHITE, screen-.1, screen, .3, back, 3.44, 3.6)
    for x in (-5.6, -1.5):
        strip(WHITE, x-.09, x+.09, .3, back, 3.48, 3.6)
    # Glazed wall tiles behind the benches of the dispensary.
    strip(WHITE, SCREEN+.15, RIGHT-.3, back-.02, back, 0, 1.72)
    strip(WHITE, RIGHT-.32, RIGHT-.3, .3, back, 0, 1.72)
    strip(CELADON, SCREEN+.15, RIGHT-.3, back-.03, back, 1.6, 1.68)
    strip(CELADON, RIGHT-.33, RIGHT-.3, .3, back, 1.6, 1.68)
    for a, b in ((LEFT+.3, NIGHT-.15), (NIGHT+.15, RIGHT-.3)):
        strip(OAK, a, b, DEPTH-.33, DEPTH-.3, 0, .1)


def floors(m):
    back = DIVIDER
    sales = [(LEFT+CUT, 0), (SCREEN, 0), (SCREEN, back), (LEFT, back), (LEFT, CUT)]
    polygon(m, tiles, sales, .012, .8)
    polygon(m, tiles, [(SCREEN, 0), (RIGHT, 0), (RIGHT, back), (SCREEN, back)], .012, .8)
    polygon(m, boards, [(LEFT, back), (RIGHT, back), (RIGHT, DEPTH), (LEFT, DEPTH)], .012, 2)
    polygon(m, WHITE, OUTLINE, CEILING-.002, 1, False)


def shell(m):
    floors(m)
    front(m)
    partitions(m)
    if m.near:
        finishes(m)
    storeys(m, OUTLINE)
