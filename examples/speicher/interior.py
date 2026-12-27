"""Reversible baffles, true pocket walls and double-rebated sight windows."""

from examples.cladding import open_box
from finishes import ASH, BRASS, FELT, GOLD, INK, IRON, IVORY, MIST, NUT, OAK, PAPER, SLATE, TIDE, WAX, tiles
from plan import BACK, BOOTH, END, FRONT, HALF, HALL, HEAD, HEIGHT, JAMB, LOUNGE, OFFICES, PASSAGE, PORTALS, SKIN


class Wall:
    """Work along one wall axis. Collisions use the same cuts as the two visible skins."""

    def __init__(self, model, line, side=False, finish=PAPER):
        self.m, self.line, self.side, self.finish = model, line, side, finish

    def xyz(self, x, y, z):
        return (y, x, z) if self.side else (x, y, z)

    def block(self, colour, x, y, z, width, depth, height):
        self.m.box(colour, self.xyz(x, self.line+y, z), self.xyz(width, depth, height))

    def strip(self, colour, x, sign, z, w, d, h):
        """Only the outside and leading edges of a recessed skirting rail are visible."""
        axis, face = ("y", "x") if self.side else ("x", "y")
        back = ("-" if sign > 0 else "+") + face
        at = self.xyz(x, self.line + sign*(SKIN+d/2), z + (.003 if self.side else 0))
        self.m.put(colour, open_box(self.xyz(w, d, h), "-"+axis, "+"+axis, back, "-z", at=at))

    def panel(self, a, b, low=0, high=HEIGHT, pocket=False):
        w, h = b-a, high-low
        x, z = (a+b)/2, (low+high)/2
        at = self.xyz(x, self.line, z)
        self.m.solid(f"wall_{len(self.m.boxes)}", at, self.xyz(w, 2*SKIN, h))
        d = .027 if pocket else 2*SKIN
        hidden = ("+z",) if low == HEAD else ("-z", "+z")
        for offset in (-SKIN+d/2, SKIN-d/2) if pocket else (0,):
            self.m.put(self.finish, open_box(self.xyz(w, d, h), *hidden,
                                            at=self.xyz(x, self.line+offset, z)))
        if low == 0 and self.m.near:
            for sign in (-1, 1):
                self.strip(IRON, x, sign, .093, w, .022, .16)
                if self.m.fine and self.finish != MIST:
                    self.strip(BRASS, x, sign, .187, w, .018, .014)

    def opening(self, a, b, index):
        """Keep a clear passage under the lintel, with hardware outside the leaf sweep."""
        entry = PORTALS[index]
        x = entry.depth if self.side else entry.x
        assert self.line == (entry.x if self.side else entry.depth)
        right = index != 5
        self.panel(a, x-JAMB, pocket=not right)
        self.panel(x+JAMB, b, pocket=right)
        self.panel(x-JAMB, x+JAMB, HEAD)
        if self.m.near:
            for s in (-1, 1):
                self.block(IRON, x, s*.149, HEAD+.065, 1.50, .058, .13)
                for post in (x-JAMB-.055, x+JAMB+.055):
                    self.block(IRON, post, s*.152, HEAD/2, .11, .064, HEAD)
                    if self.m.fine:
                        self.block(BRASS, post, s*.19, 1.23, .017, .014, 2.39)

    def window(self, a, b):
        """The sill prevents crossing. Leave the bore open for camera and conversation rays."""
        low, top = .98, 2.68
        self.panel(a, b, high=low)
        self.panel(a, b, low=top)
        x, w = (a+b)/2, b-a
        for y in (-.11, .11):
            for z in (low+.04, top-.04):
                self.block(INK, x, y, z, w, .108, .08)
            for u in (a+.04, b-.04):
                self.block(INK, u, y, (low+top)/2, .08, .108, top-low-.16)
            if self.m.near:
                for u in (a-.06, b+.06):
                    self.block(NUT, u, y*1.3, (top+low)/2, .12, .046, top-low)
                self.block(NUT, x, y*1.3, top+.06, w+.24, .046, .12)
                if self.m.fine:
                    self.block(BRASS, x, y*1.55, top-.025, w, .013, .021)
        self.block(OAK, x, 0, low-.047, w+.36, .51, .094)
        self.block(IRON, x, 0, top-.019, w, .112, .038)


def rooms(m):
    """Two public wings, a cross hall, a short studio corridor and an open rear green room."""
    for x in (-7.7, -3.1, 6.1, 9.2):
        Wall(m, x, True, MIST if x > 0 else WAX).panel(FRONT, OFFICES-SKIN)
    for index, (a, b) in enumerate(((-HALF, -7.7), (-7.7, -3.1+SKIN), (6.1-SKIN, 9.2), (9.2, HALF))):
        Wall(m, OFFICES).opening(a, b, index)
    for centre in (7.65, 10.75):
        m.panel(tiles, (centre, 2.78, .016), 3.1-2*SKIN, 5.2, (-90, 0, 0), (2, 3.5))
    for index, (a, b) in enumerate(((-HALF, -8.45), (-8.45, -PASSAGE+SKIN),
                                    (PASSAGE-SKIN, 7.8), (7.8, HALF)), 4):
        Wall(m, HALL, finish=TIDE).opening(a, b, index)
    vocal = Wall(m, -8.45, True, SLATE)
    vocal.panel(HALL+SKIN, 9.58)
    vocal.window(9.58, 12.69)
    vocal.panel(12.69, BOOTH-SKIN)
    Wall(m, 7.8, True, SLATE).panel(HALL+SKIN, BOOTH-SKIN)
    live = Wall(m, BOOTH, finish=FELT)
    live.panel(-HALF, -11.64)
    live.window(-11.64, -9.1)
    live.panel(-9.1, -7.28)
    live.window(-7.28, -2.72)
    live.panel(-2.72, -PASSAGE-SKIN)
    Wall(m, BOOTH, finish=SLATE).panel(PASSAGE+SKIN, HALF)
    for index, sign in enumerate((-1, 1), 8):
        Wall(m, sign*PASSAGE, True, TIDE).opening(HALL+SKIN, LOUNGE-SKIN, index)
        Wall(m, LOUNGE, finish=WAX).panel(*sorted((sign*(PASSAGE-SKIN), sign*(END+SKIN))))
        Wall(m, sign*END, True, WAX).panel(LOUNGE+SKIN, BACK)
    if m.near:
        for x in (-1.1, 1.1):
            m.box(BRASS, (x, 12.92, .014), (.035, 9.4, .004))
        for y in (5.97, 7.73):
            for sign in (-1, 1):
                m.box(BRASS, (sign*6.67, y, .014), (10.72, .042, .004))


def door(m):
    """A single acoustic leaf with low-profile pulls that slide inside the 186 mm pocket."""
    size = 2*JAMB, .096, 2.44
    m.solid("leaf", (0, 0, 1.22), size)
    m.box(IRON, (0, 0, 1.22), size)
    for s in (-1, 1):
        m.box(TIDE, (0, s*.052, 1.25), (1.1, .008, 2.21))
        m.box(BRASS, (0, s*.053, .073), (1.185, .01, .104))
        if m.near:
            m.box(INK, (-.432, s*.061, 1.14), (.15, .01, .54))
            m.box(GOLD, (-.432, s*.075, 1.14), (.045, .018, .385), .006)
            m.box(ASH, (0, s*.06, 1.985), (1.1, .008, .041))
            if m.fine:
                for i, h in enumerate((2, 4, 3, 7, 5, 9, 6, 3, 7, 4, 2)):
                    m.box(IVORY, ((i-5)*.045, s*.061, 1.68), (.024, .01, h*.028))
                for z in (.918, 1.362):
                    m.box(BRASS, (-.432, s*.072, z), (.082, .012, .05))
