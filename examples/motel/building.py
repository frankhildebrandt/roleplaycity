"""Single-storey and courtyard bays. Origin on the entrance wall, deck towards -Y, sleeping area towards +Y."""

from math import atan, degrees, hypot

import greenware as gw

import surfaces
from examples.cladding import open_box
from palette import CORAL, HONEY, INK, MINT, NAVY, OAK, PETROL, SEA, SHELL, WALNUT, WHITE


def floor(m, width, lobby):
    """Keep the tile path flush with the surrounding parquet."""
    edge = width/2 - .03
    at, size = (0, 3.535, -.039), (width-.06, 7.27, .098)
    m.put(WALNUT, open_box(size, "+z", at=at), last=1)
    m.box(WALNUT, at, size, first=2)
    outline = [(-edge, -.1)]
    if lobby:
        outline.extend([(-1.16, -.1), (-1.16, 4.16), (1.16, 4.16), (1.16, -.1)])
        m.print(surfaces.tiles, (0, 2.03, .01), 2.32, 4.26, (-90, 0, 0), 1)
    outline.extend([(edge, -.1), (edge, 7.17), (-edge, 7.17)])
    m.put(surfaces.parquet, gw.panel(outline, at=(0, 0, .01)), last=1)


def lining(m, x, y, width, angle=0):
    """The dado and upper plaster share one plane on the room side of the wall."""
    turn = (0, 0, angle)
    m.print(surfaces.paneling, (x, y, .57), width, 1.14, turn, 1)
    m.print(SHELL, (x, y, 2.09), width, 1.9, turn, 1)
    m.put(SHELL, gw.panel((width, 3.04), axis="-y", at=(x, y, 1.52), turn=turn), first=2)


def shell(m, width=6, lobby=False):
    half, clear = width/2, width-.3
    floor(m, width, lobby)
    m.box(SHELL, (0, 3.52, 3.108), (width-.04, 7.46, .136))
    m.solid("decke", (0, 3.52, 3.108), (width, 7.46, .136))
    m.solid("nord", (0, 7.11, 1.52), (clear, .18, 3.04))
    cladding(m, width)
    lining(m, 0, 7.02, clear)
    rails = ((.075, .15, NAVY), (1.14, .074, PETROL), (1.189, .024, HONEY))
    for z, h, color in rails:
        m.box(color, (0, 6.997, z), (clear-.12, .058, h), last=0)
    for side, name in ((-1, "west"), (1, "ost")):
        pos = ((half-.075)*side, 3.645, 1.52)
        m.solid(name, pos, (.15, 7.11, 3.04))
        lining(m, (half-.15)*side, 3.555, 6.93, -90*side)
        for z, h, color in (*rails, (2.98, .113, OAK)):
            m.box(color, (side*(half-.178), 3.55, z), (.064, 6.94, h), last=0)
        for y in (.22, 6.85):
            m.box(WHITE, (side*(half-.188), y, 1.52), (.088, .102, 3.04), last=0)
    for y in (.22, 2.45, 4.65, 6.85):
        m.box(HONEY, (0, y, 2.975), (clear, .122, .138), last=0)


def cladding(m, width):
    """Finish the ends of a standalone bay as well as the back of a continuous row."""
    m.print(surfaces.siding, (0, 7.2, 1.52), width, 3.04, (0, 0, 180))
    m.box(NAVY, (0, 7.217, .091), (width, .069, .182), last=1)
    for side in (-1, 1):
        x = side*(width/2+.008)
        m.put(SHELL, gw.panel((.02, 7.29), at=(side*(width/2-.01), 3.555, 3.04)))
        m.print(surfaces.siding, (side*width/2, 3.555, 1.52), 7.29, 3.04, (0, 0, side*90))
        m.box(NAVY, (x, 3.555, .091), (.05, 7.29, .182), last=1)
        m.box(SHELL, (x, 3.555, 2.962), (.066, 7.29, .119), last=1)
        for y in (.006, 7.128):
            m.box(WHITE, (x, y, 1.52), (.081, .179, 3.04), last=1)
        m.box(WHITE, (side*(width/2-.096), 7.219, 1.52), (.182, .095, 3.04), last=1)
    m.box(SHELL, (-1.71, 7.246, 2.284), (1.188, .105, .534), .016, 1)
    m.box(INK, (-1.71, 7.3, 2.284), (1.052, .044, .397), last=1)
    for i in range(5):
        m.box(MINT, (-1.71, 7.334, 2.128+i*.08), (1.022, .081, .034), last=0, turn=(-31, 0, 0))
    m.box(WHITE, (-1.71, 7.295, 2.562), (1.295, .239, .048), last=1, turn=(-9, 0, 0))


def roof(m, lobby=False, width=6):
    """Run the long ridge across rooms and turn it ninety degrees over the reception."""
    half, rise = (3, 2.02) if lobby else (3.66, 1.13)
    pitch = degrees(atan(rise/half))
    outline = [(-half, 3.1), (half, 3.1), (0, 3.1+rise)]
    if lobby:
        m.put(PETROL, gw.loft([outline], 7.35, axis="-y", at=(0, 7.2, 0)))
        m.box(NAVY, (0, 3.47, 5.178), (.177, 8.04, .117))
        for x in range(-14, 15):
            height = rise*(1-abs(x*.2)/half)
            m.box(SEA, (x*.2, -.17, 3.1+height/2), (.045, .052, height), last=0)
        for side in (-1, 1):
            turn = (0, side*pitch, 0)
            length = hypot(half, rise)
            m.box(NAVY, (side*1.5, 3.47, 4.157), (length+.073, 8, .14), turn=turn)
            for y in (-.505, 7.425):
                m.box(WHITE, (side*1.5, y, 4.081), (length+.073, .16, .226), turn=turn)
                m.box(CORAL, (side*1.5, y, 4.192), (length+.073, .189, .05), last=1, turn=turn)
            for i in range(17):
                m.box(PETROL, (side*1.5, -.33+i*.47, 4.254), (length-.048, .038, .06),
                      last=0, turn=turn)
        m.box(SHELL, (0, -.26, 3.15), (5.92, .21, .16))
        return
    m.put(PETROL, gw.loft([outline], width-.12, axis="-y", at=(.06-width/2, 3.55, 0), turn=(0, 0, 90)))
    m.box(INK, (0, 3.55, 4.31), (width-.04, .20, .123))
    for side in (-1, 1):
        turn = (-side*pitch, 0, 0)
        y = 3.55 + side*1.98
        length = hypot(3.96, rise*3.96/half)
        m.box(NAVY, (0, y, 3.674), (width, length, .123), turn=turn)
        m.box(SHELL, (0, 3.55+side*3.946, 3.009), (width-.04, .125, .168))
        seams = round(width/.4)
        for i in range(seams):
            x = (i+.5)*width/seams - width/2
            m.box(PETROL, (x, y, 3.752), (.033, length-.024, .053), last=0, turn=turn)
            m.put(PETROL, gw.panel((.033, length-.024), axis="+z", at=(x, y, 3.766),
                                   turn=turn), first=1, last=1)


def window(m, x, width, sill):
    """The clear panes are open between mullions. A wall box still stops the player."""
    m.box(SEA, (x, 0, sill/2), (width, .18, sill))
    m.box(SHELL, (x, -.028, sill), (width+.152, .33, .09), .012, 1)
    m.box(NAVY, (x, -.02, 2.39), (width+.15, .235, .107), last=1)
    for offset in (-.5, .5):
        m.box(WHITE, (x+offset*width, -.052, 1.53), (.119, .216, 1.78), last=1)
        m.box(PETROL, (x+offset*width, -.165, 1.53), (.058, .026, 1.76), last=0)
    for offset in (-.236, .236):
        m.box(WHITE, (x+offset*width, .005, (2.36+sill)/2), (.052, .114, 2.36-sill), last=1)
    m.box(WHITE, (x, 0, 2.015), (width, .114, .057), last=1)
    m.put(SEA, open_box((width, .18, 2.36-sill), "-y", at=(x, 0, (2.36+sill)/2)), first=2)
    m.put(surfaces.glazing, gw.panel((width, 2.36-sill), axis="-y",
                                    at=(x, -.09, (2.36+sill)/2)), first=2)
    for i in range(1, 5):
        m.box(PETROL, (x+width*(i/5-.5), -.096, sill*.49), (.025, .026, sill*.94), last=0)


def frontage(m, half, left, right, z, height):
    """The end panels wrap the outermost piers of each bay."""
    omit = ["-y"]
    if left == -half:
        omit.append("-x")
    if right == half:
        omit.append("+x")
    x, width = (left+right)/2, right-left
    m.put(SEA, open_box((width, .18, height), *omit, at=(x, 0, z)))
    m.print(surfaces.siding, (x, -.09, z), width, height, last=1)
    m.put(SEA, gw.panel((width, height), axis="-y", at=(x, -.09, z)), first=2)


def facade(m, door, opening, windows, width=6):
    half = width/2
    left, right = door-opening/2, door+opening/2
    for name, lo, hi in (("links", -half, left), ("rechts", right, half)):
        m.solid(name, ((lo+hi)/2, 0, 1.18), (hi-lo, .186, 2.36))
    m.solid("sturz", (0, 0, 2.70), (width, .23, .68))
    frontage(m, half, -half, half, 2.7, .68)
    previous = -half
    for a, b in sorted([(left, right)] + [(x-w/2, x+w/2) for x, w, _ in windows] + [(half, half)]):
        frontage(m, half, previous, a, 1.18, 2.36)
        previous = b
    for x in (left, right):
        m.box(SHELL, (x, -.018, 1.19), (.106, .274, 2.38))
        m.box(NAVY, (x, -.166, 1.19), (.058, .037, 2.38), last=1)
    m.box(SHELL, (door, -.016, 2.388), (opening+.185, .3, .11))
    for x in (.085-half, half-.085):
        m.box(WHITE, (x, -.1365, 1.52), (.17, .093, 3.04))
    for x, span, sill in windows:
        window(m, x, span, sill)
    for start, end in ((.17-half, left), (right, half-.17)):
        m.box(NAVY, ((start+end)/2, -.085, .082), (end-start, .095, .164), last=1)


def room(m):
    shell(m)
    roof(m)
    facade(m, -1.53, 1.32, [(1.025, 2.72, .79)])


def module(m):
    """The same shell fits either storey. The eaves and cornice are separate pieces."""
    shell(m, 5.25)
    facade(m, -1.52, 1.32, [(.895, 2.28, .79)], 5.25)
    m.box(SHELL, (-2.338, .703, 1.52), (.274, 1.228, 3.04))
    m.box(PETROL, (-2.327, 1.333, 1.52), (.296, .056, 3.04), last=1)
    m.box(HONEY, (-2.327, 1.365, 1.143), (.298, .021, .051), last=0)
    m.solid("anschlag", (-2.266, .704, 1.52), (.418, 1.253, 3.04))


def lobby(m, gable=True):
    shell(m, lobby=True)
    if gable:
        roof(m, True)
    facade(m, 0, 1.82, [(-1.91, 1.62, .53), (1.91, 1.62, .53)])
