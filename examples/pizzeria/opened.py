"""The takeaway carton during a meal, with its lid up and one slice of the pizza gone."""

from math import cos, radians, sin

import greenware as gw

from brand import box_art
from ingredients import baked
from palette import BASIL, CREAM, CRUST, HONEY, LEAF, MILK, RED, TOMATO

WIDE, WALL, HIGH = .405, .006, .044
LID, LEAN = .417, 138
SLICE = 45


def tray(m):
    """Four low walls around the floor, so the pizza lies inside."""
    m.box(HONEY, (0, 0, .002), (WIDE, WIDE, .004))
    reach = (WIDE - WALL) / 2
    for side in (-1, 1):
        m.box(HONEY, (side * reach, 0, HIGH / 2), (WALL, WIDE, HIGH))
        m.box(HONEY, (0, side * reach, HIGH / 2), (WIDE - 2 * WALL, WALL, HIGH))
    if m.near:
        m.box(RED, (0, .205, .026), (.117, .008, .041))


def lid(m):
    """Hinged at the wall away from whoever eats, leaning back with the print on its outer face."""
    lean = radians(180 - LEAN)

    def hinged(x, along, above):
        return (x, above * sin(lean) - along * cos(lean) - WIDE / 2,
                HIGH + along * sin(lean) + above * cos(lean))

    turn = (LEAN - 180, 0, 0)
    m.box(CREAM, hinged(0, LID / 2, 0), (LID, LID, .005), turn=turn)
    if not m.near:
        return
    corners = [(x, along) for along in (.003, LID - .003) for x in (-.205, .205)]
    m.put(box_art, gw.mesh([hinged(x, along, -.003) for x, along in corners], [(0, 1, 3), (0, 3, 2)],
                           uv0=[(1, 0), (0, 0), (1, 1), (0, 1)]))
    for side in (-1, 1):
        m.box(CREAM, hinged(side * (LID / 2 - .0025), LID / 2, .009), (.005, LID, .013), turn=turn)
    m.box(CREAM, hinged(0, LID - .0025, .009), (LID - .010, .005, .013), turn=turn)


def pizza(m):
    """The gap of the slice looks at whoever eats."""
    start = SLICE / 2 + 90
    profile = [(0, .005), (.178, .006), (.182, .020), (.172, .031), (.158, .024), (0, .023)]
    pie = m.put(baked if m.near else CRUST, gw.revolve(
        profile, angle=360 - SLICE, sides=m.sides(32), crease_deg=38, turn=(0, 0, start)))
    if not m.near:
        return
    pie.uv0 = pie.positions[:, :2] / .368 + .5
    if not m.fine:
        return
    for i in range(7):
        angle = radians(start + SLICE * (i + .5))
        m.disc(MILK, (.118 * cos(angle), .118 * sin(angle), .025), .030, .003, sides=8)
        m.disc(TOMATO, (.066 * cos(angle), .066 * sin(angle), .025), .021, .003, sides=8)
        m.oval(BASIL if i % 2 else LEAF, (.092 * cos(angle + .3), .092 * sin(angle + .3), .027),
               (.022, .010, .004), (0, 0, i * 58), 6)


def carton_open(m):
    tray(m)
    lid(m)
    pizza(m)
