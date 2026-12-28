"""Soft linen folds and kitchen blinds tailored to the window schedule."""

import greenware as gw

from finishes import ASH, BRASS, LINEN, MILK, SAND, WHITE
from plan import FLATS


def panel(m, x, y, side, tint, cloth):
    """Tie the fabric back halfway up, with an unbroken pleat from rail to hem."""
    if not m.near:
        m.box(cloth, (x-.132*side, y, 1.824), (.334, .055, 1.786))
        return
    sections = [(.923, .376, .094), (1.468, .186, .047), (2.688, .533, .204)]
    if m.fine:
        sections.insert(2, (2.031, .307, .106))
    folds = 6 if m.fine else 4
    profiles, path = [], []
    for z, width, inset in sections:
        pleat = [((i/folds-.5)*width-side*inset, (-1)**i*.027) for i in range(folds+1)]
        profiles.append(pleat + [(u, v+.012) for u, v in reversed(pleat)])
        path.append((x, y, z))
    m.put(cloth, gw.loft(profiles, path=path, up=(0, 1, 0), crease_deg=38))
    m.box(tint, (x-side*.047, y, 1.469), (.208, .104, .076))
    if m.fine:
        for i in range(4):
            m.box(BRASS, (x+side*(.033-i*.161), y, 2.699), (.031, .03, .073))
        m.box(BRASS, (x-side*.046, y, 1.464), (.105, .107, .042))


def pair(m, x, width, y, facing, colour, cloth):
    if m.near:
        m.disc(ASH, (x, y, 2.716), .022, width+.33, "+x", 10)
    for sign in (-1, 1):
        edge = x+sign*width/2
        panel(m, edge, y, sign, colour, cloth)
        if m.fine:
            m.disc(BRASS, (edge+sign*.116, y-facing*.064, 2.716), .018, .128, "+y", 8)
            m.oval(BRASS, (edge+sign*.174, y, 2.716), (.047, .039, .039), sides=6)


def blind(m, x, y, width, accent, yaw=0):
    turn = (0, 0, yaw)
    if not m.fine:
        m.box(LINEN, (x, y, 2.497), (width, .045, .409), turn=turn)
    else:
        for i, colour in enumerate((SAND, MILK, LINEN, WHITE)):
            m.box(colour, (x, y, 2.336+i*.108), (width, .05+.009*i, .108), turn=turn)
        m.box(ASH, (x, y, 2.74), (width+.057, .109, .051), turn=turn)
    if m.near:
        m.box(accent, (x, y, 2.289), (width+.013, .063, .036), turn=turn)


def curtains(m):
    for home in FLATS:
        cloth = (WHITE, "#FFE0BC", "#F0EBCC", "#BFD9D6")[home.number-1]
        pair(m, *home.bedroom_window, home.back-.428, -1, home.accent, cloth)
        pair(m, *home.living_window, home.front+.428, 1, home.accent, cloth)
        blind(m, home.side*4.43, home.front+.359, 2.014, home.accent)
        x = home.edge-.359*home.side
        blind(m, x, home.front+2.46, 1.76, home.accent, 90)
        if home.number in (2, 3):
            blind(m, x, home.back-1.92, 1.66, home.accent, 90)
