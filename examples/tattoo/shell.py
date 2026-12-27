"""Wall skins replace the corresponding box caps. Doorways are physical openings at every LOD."""

from functools import partial

from examples.cladding import open_box

from finishes import BONE, BRASS, HARBOUR, PAPER, WHITE, boards, clinker, stone
from frontage import facade
from paint import garden_wall, studio_wall
from roof import dock_roof, garden_roof

HEIGHT = 3.48


def floor(m, design):
    half = design.half
    m.panel(boards if design == HARBOUR else stone, (0, 5.2, .012), half*2, 9.8,
            (-90, 0, 0), (half*.9, 5.8))
    m.box(BRASS, (0, .15, .007), (2.2, .3, .014))


def plaster(m, design, side):
    """Keep the ornamental plaster away from the towel rail, mirror and gallery hardware."""
    x = design.half*side
    turn = (0, 0, -90*side)
    if side == design.side:
        m.panel(design.plaster, (x, 5.2, 2.265), 10.4, 2.43, turn)
        return
    m.panel(design.plaster, (x, 1.925, 2.265), 3.85, 2.43, turn)
    m.panel(partial(studio_wall, design), (x, 5.65, 2.265), 3.6, 2.43, turn)
    m.panel(design.plaster, (x, 8.925, 2.265), 2.95, 2.43, turn)


def walls(m, design):
    """Provide one closed collision volume per side and a wainscot below the gallery rails."""
    half = design.half
    outer = clinker if design == HARBOUR else design.plaster
    for side in (-1, 1):
        x = side*(half+.15)
        at, size = (x, 5.2, HEIGHT/2), (.3, 10.4, HEIGHT)
        m.solid(f"side_{side}", at, size)
        m.put(design.trim, open_box(size, "-x", "+x", at=at))
        inside = (0, 0, -90*side)
        hidden = "+x" if side > 0 else "-x"
        finish = clinker if design == HARBOUR else garden_wall
        repeat = (5.2, 1.74) if design == HARBOUR else (1, 1)
        m.panel(finish, (x+side*.15, 5.2, HEIGHT/2), 10.4, HEIGHT, (0, 0, side*90), repeat)
        m.panel(design.accent, (half*side, 5.2, .525), 10.4, 1.05, inside)
        plaster(m, design, side)
        if m.near:
            for z, h, finish in ((.09, .155, design.trim), (1.05, .075, design.timber), (1.11, .018, BRASS)):
                m.put(finish, open_box((.036, 9.8, h), hidden, at=(side*(half-.018), 5.2, z)))
            for y in (.22, 3.5, 6.93, 10.18):
                m.put(design.trim, open_box((.08, .155, 3.37), "-x" if side > 0 else "+x",
                                            at=(side*(half+.34), y, 1.76)))
            for z in (.17, 2.97):
                m.box(design.trim, (side*(half+.325), 5.2, z), (.05, 10.4, .18))
        if m.fine:
            for i in range(26):
                y = .45+i*.376
                if side != design.side or not 6.9 < y < 7.28:
                    m.put(design.trim, open_box((.024, .044, .758), hidden,
                                                at=(side*(half-.012), y, .544)))
    at, size = (0, 10.25, HEIGHT/2), (half*2, .3, HEIGHT)
    m.solid("back", at, size)
    m.put(design.trim, open_box(size, "-y", "+y", at=at))
    m.panel(outer, (0, 10.4, HEIGHT/2), half*2, HEIGHT, (0, 0, 180), (half, 1.74))
    m.panel(design.accent, (0, 10.1, HEIGHT/2), half*2, HEIGHT)
    if m.near:
        m.box(design.trim, (0, 10.432, .174), (half*2, .064, .268))
        for x in (-half+.19, half-.19):
            m.disc(design.trim, (x, 10.51, 1.82), .066, 3.64, sides=12)
            for z in (.52, 2.88):
                m.disc(BRASS, (x, 10.51, z), .079, .062, sides=12)


def washroom(m, design):
    """The sliding panel retracts between two separate wall skins including its handles."""
    side, half = design.side, design.half
    start, centre = half-3.8, half-2.68
    left, right = centre-.66, centre+.66
    at, size = (side*(start+.1), 8.67, HEIGHT/2), (.2, 2.86, HEIGHT)
    m.put(design.plaster, open_box(size, "+z", "+y", "-z", at=at))
    m.solid("partition", at, size)
    for key, a, b, low in (("post", start, left, 0), ("lintel", left, right, 2.44), ("pocket", right, half, 0)):
        x, z = side*(a+b)/2, (low+HEIGHT)/2
        dimensions = b-a, .3, HEIGHT-low
        m.solid(key, (x, 7.09, z), dimensions)
        if key == "pocket":
            for y in (6.965, 7.215):
                m.put(design.plaster, open_box((b-a, .05, HEIGHT-low), "+z", "-z",
                                               "+x" if side > 0 else "-x", at=(x, y, z)))
        else:
            m.box(design.plaster, (x, 7.09, z), dimensions)
    if not m.near:
        return
    for a in (left-.048, right+.048):
        for y in (6.923, 7.257):
            m.box(design.trim, (a*side, y, 1.225), (.096, .034, 2.45))
    for y in (6.917, 7.263):
        m.box(design.trim, (centre*side, y, 2.498), (1.56, .046, .096))
    w = half - right - .132
    x = (half - .036 - w/2)*side
    m.box(design.accent, (x, 6.926, .52), (w, .028, 1.04))
    m.box(design.timber, (x, 6.91, 1.062), (w, .06, .044))


def shell(m, design):
    floor(m, design)
    walls(m, design)
    washroom(m, design)
    facade(m, design)
    at, size = (0, 5.2, 3.58), (design.half*2+.6, 10.4, .2)
    m.solid("ceiling", at, size)
    m.box(WHITE, at, size)
    if m.near:
        for i in range(4):
            m.put(design.timber if design == HARBOUR else BONE,
                  open_box((2*design.half, .16, .152), "+z", "+x", "-x", at=(0, .54+i*3.1, 3.404)))
    if m.fine:
        for side in (-1, 1):
            m.put(PAPER, open_box((.11, 9.8, .09), "+z", "+x" if side > 0 else "-x",
                                  at=(side*(design.half-.055), 5.2, 3.435)))
    if design == HARBOUR:
        dock_roof(m, design)
    else:
        garden_roof(m, design)
