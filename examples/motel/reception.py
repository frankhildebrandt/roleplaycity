"""Public desk, wall-mounted key cabinet and pendant."""

from functools import partial

import greenware as gw
from greenware.geom import profile_circle

import art
import finishes
import paint
import wrapping
from examples.finish import Finish
from palette import BRASS, BRONZE, CEDAR, GOLD, HONEY, INK, LIT, NAVY, OAK, PETROL, WALNUT
from turning import turned


def desk(m):
    """Fluted counter with an open staff side and worktop at exactly 1.08 m."""
    m.finishes = {finishes.worktop: Finish(.46, depth=.27), HONEY: Finish(.51), WALNUT: Finish(.5),
                  OAK: Finish(.57), CEDAR: Finish(.54), PETROL: Finish(.44), art.emblem: Finish(.29),
                  BRASS: Finish(.34, .78), GOLD: Finish(.27, .88)}
    m.box(NAVY, (0, 0, .075), (3.194, .738, .15), .018)
    m.box(PETROL, (0, -.301, .556), (3.194, .146, .812))
    m.box(WALNUT, (0, -.023, .987), (3.37, .88, .05), .01)
    slab = gw.bevel(gw.box(3.448, .914, .068, at=(0, -.023, 1.046)), .018, segments=2)
    height = wrapping.size(m, finishes.worktop)[1]
    for level in range(3):
        m.put(HONEY, wrapping.tiled_cap(slab, level, height), first=level, last=level, top=finishes.worktop)
    m.box(GOLD, (0, -.466, .987), (3.34, .006, .014), .002, last=1)
    for x in (-1.537, 1.537):
        m.box(OAK, (x, .073, .556), (.12, .602, .812), .009)
        m.box(BRASS, (x, -.395, .556), (.066, .042, .674), .006, last=1)
    fluting = [(-.033, 0), (-.033, -.027), (-.029, -.039), (-.02, -.044),
               (.02, -.044), (.029, -.039), (.033, -.027), (.033, 0)]
    for i in range(-19, 20):
        if abs(i) > 5:
            slat = gw.loft([fluting], .674, at=(i*.077, -.374, .219), crease_deg=56)
            m.put(HONEY if i%2 else OAK, slat, last=0)
    for z in (.1845, .9275):
        m.box(CEDAR, (0, -.4025, z), (3.192, .057, .069), .004, last=1)
        m.box(BRASS, (0, -.436, z), (3.177, .01, .014), .003, last=1)
    for level, count in enumerate((30, 21, 9)):
        radii = (.334, .334, .317) if level == 0 else (.334, .317)
        rings = [profile_circle(r, sides=count) for r in radii]
        badge = gw.loft(rings, .068, axis="-y", at=(0, -.374, .556), crease_deg=46)
        paint.faces(m, badge, BRASS, art.emblem, first=level, last=level)
    for x in (-.7625, .7625):
        m.box(OAK, (x, .044, .531), (1.429, .544, .041), last=1)
    m.box(CEDAR, (0, .052, .556), (.096, .56, .812), last=1)
    m.solid("empfang", (0, -.018, .54), (3.41, .889, 1.08))


STILE = partial(finishes.timber, OAK, size=(540, 40))
RAIL = partial(finishes.timber, HONEY, size=(900, 40))


def moulding(m, finish, centre, size, bevel):
    """Run the grain along a rail or stile at 375 texels per metre, including the chamfers."""
    shape = gw.bevel(gw.box(*size, at=centre), width=bevel, segments=1)
    for level in (0, 1):
        wrapping.projected(m, finish, shape, 375, level=level, vertical=size[2] > size[0])


def keys(m):
    """Mount above the dado on a recessed back. Two rows per storey follow the courtyard."""
    m.finishes = {BRASS: Finish(.36, .76), GOLD: Finish(.29, .83), art.labels: Finish(.49),
                  STILE: Finish(.53), RAIL: Finish(.53), WALNUT: Finish(.52)}
    m.box(WALNUT, (0, -.035, 0), (2.286, .024, 1.559), .007)
    m.box(WALNUT, (0, .0035, .15), (2.122, .053, 1.094), .009)
    board = gw.box(2.16, .016, 1.44, at=(0, -.055, 0))
    paint.faces(m, board, PETROL, art.labels)
    for s in (-1, 1):
        moulding(m, STILE, (s*1.13, -.09, 0), (.1, .086, 1.44), .013)
        moulding(m, RAIL, (0, -.1, s*.76), (2.4, .106, .08), .015)
        m.box(BRASS, (0, -.1625, s*.76), (2.318, .019, .021), .003, last=0)
    m.box(BRASS, (0, -.069, 0), (2.16, .012, .013), .002, last=1)
    for n in range(20):
        x, z = (n%5-2)*.432, .579-(n//5)*.36
        peg = gw.loft([profile_circle(.017, sides=8)], .077, axis="-y", at=(x, -.063, z), crease_deg=50)
        m.put(BRASS, peg, last=1)
        m.lathe(GOLD, (x, -.14, z), [(.024, 0), (.024, .025), (.019, .032)], 8, 0, axis="-y")


def pendant(m):
    """Anchor on the ceiling, with the centre of the glowing globe 0.53 m below."""
    m.disk(BRONZE, (0, 0, -.023), .086, .046, sides=28, last=1)
    m.disk(INK, (0, 0, -.207), .013, .366, sides=12, last=1)
    m.put(INK, gw.cylinder(.013, .39, at=(0, 0, -.39), sides=24), first=2)
    for level, rings in enumerate((12, 8, 6)):
        globe = gw.ellipsoid(.198, .198, .196, at=(0, 0, -.53), segments=28, rings=rings)
        m.put(LIT, globe, first=level, last=level)
    turned(m, finishes.ENAMEL, [(.25, -.473), (.248, -.453), (.24, -.432), (.211, -.389),
           (.17, -.354), (.123, -.333), (.077, -.321), (.06, -.31), (.049, -.29)],
           (0, 2, 4, 6, 8), (0, 4, 8), sides=36)
    m.disk(GOLD, (0, 0, -.472), .251, .018, sides=36, last=0)
    m.disk(BRASS, (0, 0, -.296), .054, .068, sides=20, last=0)
