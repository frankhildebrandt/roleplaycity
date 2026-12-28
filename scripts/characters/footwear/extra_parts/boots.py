"""Calf-high canvas, strapped leather and button-front gaiters."""

from math import cos, sin

from footwear import ACCENT, GOLD, GUM, LIGHT, LINING, MAIN, METAL, SHADE, SOLE, THREAD
from footwear.boots_parts.lacing import lace
from footwear.boots_parts.shaft import Shaft
from footwear.boots_parts.trim import buckle, quarter, tab, toe_arc, toe_cap, treads

from .trim import stripe


def high_top(s):
    """Run a continuous cord up a tall split canvas front, over a ribbed rubber toe."""
    s.sole(height=21, width=1.015, toe=3, role=GUM, rim=LIGHT)
    s.upper(collar=102, throat=122, toe=40)
    boot = Shaft(s, [(123, 2), (143, 3), (170, 2), (196, 4), (219, 4)],
                 crown=lambda a: 12 * cos(a) + 10 * cos(a) ** 4)
    boot.band(ACCENT, (205, 0), (209, 2), (218, 2), (219, 0))
    boot.panel(ACCENT, [(y, 165, 195) for y in boot.levels], 4)
    for side in (-1, 1):
        boot.panel(ACCENT, [(y, side * 24, side * 44) for y in boot.levels], 4)
        line = [(98, 134), (123, 117), (144, 106), (170, 100), (196, 91), (216, 84)]
        s.tube(THREAD, [boot.at(y, side * a, 2) for y, a in line], 1.7, 4)
        stripe(s, side, ACCENT, 7, 1.8)
    lace(boot, (181, 166, 151, 136), (111, 130, 149, 168, 187, 206), LIGHT, METAL)
    toe_cap(s, 211, LIGHT)
    for z in (219, 226, 233):
        s.tube(SHADE, toe_arc(s, z, 2.8), 1.2, 4)


def biker(s):
    """Three separate belts close over accordion padding and a deep lugged sole."""
    s.sole(height=32, heel=25, width=1.09, toe=7, style="block", rim=SOLE)
    s.upper(collar=122, throat=122, toe=49)
    boot = Shaft(s, [(138, 6), (156, 7), (185, 7), (210, 8), (244, 10), (275, 12), (288, 13)])
    boot.band(SHADE, (266, 1), (270, 7), (285, 7), (288, 0))
    tab(boot, 180, ACCENT)
    boot.panel(SHADE, [(y, -47, 47) for y in boot.levels[:-1]], 9)
    for y in (134, 172, 185, 218, 231, 268):
        boot.panel(MAIN, [(y - 5, -40, 40), (y, -45, 45), (y + 5, -40, 40)], 9, 4)
    for y in (151, 202, 249):
        buckle(boot, y, METAL, ACCENT)
    quarter(s, SHADE, [(8, 1, 28), (21, 1, 49), (44, 1, 45), (74, 1, 20), (120, 1, 6)])
    for z in (173, 182, 191):
        s.tube(ACCENT, toe_arc(s, z, 2.5, 28), 2.4, 5)
    treads(s, (22, 46, 70, 120, 145, 170, 195, 220, 245), 18, SHADE)


def spats(s):
    """Drape an asymmetric gaiter over a long shoe, with a curved row of brass studs."""
    s.sole(height=11, heel=47, width=0.97, toe=26, style="block", rim=GUM)
    s.upper(collar=131, throat=121, toe=37, role=SHADE)
    boot = Shaft(s, [(150, 4), (168, 5), (192, 7), (226, 7), (267, 7),
                     (310, 7), (354, 10), (384, 13)], crown=lambda a: 19 * sin(a) - 15 * cos(a))
    boot.band(ACCENT, (346, 0), (350, 4), (379, 5), (384, 1))
    boot.band(GOLD, (354, 5), (357, 5))
    front = [(131, 76), (150, 69), (168, 65), (192, 58), (226, 52),
             (267, 48), (310, 53), (354, 66), (384, 70)]
    boot.panel(ACCENT, [(y, -57, a) for y, a in front], 11, 3)
    s.tube(LINING, [boot.at(y, a, 4.2) for y, a in front], 2.6, 6)
    for y, a in front[1:-1]:
        s.tube(GOLD, [boot.at(y, a - 13, d) for d in (2, 8)], 6, 9)
    quarter(s, MAIN, [(8, 12, 38), (26, 6, 69), (56, 4, 70), (92, 3, 69),
                      (117, 6, 71), (136, 8, 65), (154, 12, 54)])
    s.grid(ACCENT, [toe_arc(s, z, 2.2, 22) for z in (157, 166, 180, 191)])
    s.tube(GOLD, toe_arc(s, 192, 2.4, 22), 1.7, 5)
