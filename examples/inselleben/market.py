"""Open-backed market stalls, with the vendor's aisle clear behind the counter."""

import greenware as gw

from examples.tontechnik.finishes import front
from .awning import canopy
from .finishes import BRASS, CEDAR, HONEY, IRON, OAK, SEA, TEAL, wood
from .goods import bouquets, harvest
from .market_art import apron, nameplate, ticket
from .scale import scale


def structure(m, trim):
    for side in (-1, 1):
        x = side*1.103
        m.solid("rear_left" if side < 0 else "rear_right", (x, .636, 1.134), (.097, .099, 2.268))
        for end in (-1, 1):
            y = end*.636
            height = 2.272 if m.near else 2.355
            m.box(wood(OAK, 1, True), (x, y, height/2), (.092, .092, height), .007)
            if m.near:
                m.box(IRON, (x, y, .064), (.102, .103, .125), .005)
                m.box(trim, (x, y, 2.135), (.097, .097, .076), .005)
            if m.fine:
                m.disc(BRASS, (x, y+.048*end, 2.136), .012, .009, "+y", 8)
                brace = [(x, y, 1.875), (x, y*.387, 2.233)]
                m.put(wood(HONEY), gw.sweep((.052, .059), brace))
                brace = [(x, y, 1.92), (x*.724, y, 2.211)]
                m.put(wood(HONEY), gw.sweep((.049, .061), brace))
        if m.near:
            m.box(CEDAR, (x, 0, 2.241), (.08, 1.494, .079), .007)
            m.box(OAK, (x, 0, 2.427), (.067, .069, .373), .005)
            rafter = [(x, -.79, 2.232), (x, -.42, 2.38), (x, 0, 2.585),
                      (x, .42, 2.38), (x, .79, 2.232)]
            m.put(OAK, gw.sweep((.066, .038), rafter))
            m.box(trim, (0, side*.636, 2.234), (2.43, .082, .078), .006)
    if m.near:
        m.box(CEDAR, (0, 0, 2.569), (2.44, .078, .076), .007)


def counter(m, trim, flowers):
    m.solid("counter", (0, -.386, .586), (2.30, .742, 1.172))
    if not m.near:
        m.box(trim, (0, -.385, .442), (2.245, .704, .744))
        return
    m.box(wood(HONEY), (0, -.38, .786), (2.335, .738, .058), .007)
    m.box(wood(CEDAR), (0, -.357, .143), (2.19, .63, .048), .006)
    for s in (-1, 1):
        m.box(wood(OAK, 1, True), (s*1.084, -.073, .394), (.074, .081, .768), .005)
        m.box(trim, (s*1.095, -.349, .452), (.057, .502, .575), .004)
    if m.fine:
        for i in range(-7, 8):
            m.box(wood(trim, i%2, True), (i*.144, -.69, .438), (.141, .038, .658), .004)
        for z in (.153, .709):
            m.box(wood(CEDAR), (0, -.721, z), (2.257, .028, .071), .005)
            for x in (-1.064, -.789, .789, 1.064):
                m.disc(BRASS, (x, -.736, z), .009, .008, "+y", 8)
        for s in (-1, 1):
            m.box(wood(HONEY, 1, True), (s*1.104, -.704, .434), (.067, .033, .638), .005)
            m.box(wood(CEDAR), (s*.767, -.255, .264), (.402, .361, .194), .008)
            m.box(IRON, (s*.767, -.075, .288), (.129, .013, .037), .005)
    else:
        m.box(trim, (0, -.688, .438), (2.26, .046, .657))
    panel = m.box(CEDAR, (0, -.723, .427), (.886, .046, .312), .008)
    front(m, panel, apron(flowers))


def signage(m, flowers):
    for x in (-.473, .473):
        m.disc(CEDAR, (x, -.717, 2.158), .008, .302 if m.near else .369, sides=8)
        if m.fine:
            m.rail(BRASS, [(x, -.652, 2.236), (x, -.717, 2.236), (x, -.717, 2.189)], .011, .012)
    sign = m.box(HONEY, (0, -.715, 1.925), (1.273, .048, .261), .01)
    front(m, sign, nameplate(flowers))
    front(m, sign, nameplate(flowers), rear=True)
    if m.near:
        for i in range(4):
            x = (i-1.5)*.505
            m.box(BRASS, (x, -.737, .817), (.027, .04, .141), .003)
            card = m.box(CEDAR, (x, -.753, .902), (.279, .021, .137), .005)
            front(m, card, ticket(i, flowers))


def stall(m, flowers):
    m.solid("roof", (0, 0, 2.382), (2.57, 1.673, .52))
    colour = SEA if flowers else "#C54832"
    trim = TEAL if flowers else "#993627"
    structure(m, trim)
    canopy(m, colour)
    counter(m, trim, flowers)
    signage(m, flowers)
    if flowers:
        bouquets(m)
    else:
        harvest(m)
        scale(m)
