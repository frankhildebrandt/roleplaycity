"""Bake Klint police uniforms and removable vests from the shipped duty rigs."""

from math import cos, pi, sin
import re

from duty_badges import back, bars, shoulder
from duty_cloth import Cloth, INK, STEEL, WHITE
from duty_police import shirt
from kcpd_vests import ATLAS, EQUIPMENT_OFFSET, bake
from source import ROOT

GOLD, NAVY, BLUE = "#d9b670", "#101e2b", "#253d51"
FABRICS = ("#829fb5", "#345677", "#284662", "#20374e", "#182d40")


def shield(c, x, y, r):
    """Match the gold star and clipped shield on the Klint City station seal."""
    path = [(0, -1), (.86, -.83), (.86, .16), (.68, .51), (0, 1),
            (-.68, .51), (-.86, .16), (-.86, -.83), (0, -1)]
    points = [(x+u*r, y+v*r) for u, v in path]
    c.polygon(points, NAVY)
    c.line(points, GOLD, .07*r)
    star = []
    for i in range(10):
        radius = (.71 if i % 2 == 0 else .31)*r
        star.append((x+radius*sin(i*pi/5), y-.07*r-radius*cos(i*pi/5)))
    c.polygon(star, GOLD)


def uniform(rank, role, field=False):
    base = FABRICS[rank-1]
    thread = GOLD if rank >= 4 else STEEL
    c = Cloth(base)
    c.panel(0, 0, 1536, 174, NAVY)
    c.panel(1418, 0, 118, 177, "#d5e0e8" if rank >= 4 else INK)
    shirt(c, 3 if field else rank, base, NAVY, thread)
    if rank >= 4 and not field:
        c.polygon([(1463, 46), (1477, 46), (1473, 55), (1477, 132),
                   (1470, 142), (1463, 132), (1467, 55)], NAVY)
        c.panel(1464, 89, 11, 2, GOLD)
    shoulder(c, rank, thread)
    back(c, "KCPD", role, rank, thread, stripe=NAVY if rank == 1 else thread)
    x = 138 if rank >= 4 and not field else 169
    c.panel(x-54, 201, 108, 57, NAVY, 5, thread, 1.5)
    c.label(x, 218, 79, 21, "KCPD")
    c.label(x, 242, min(98, len(role)*9), 11, role, thread)
    shield(c, 512-x, 230, 34)
    c.panel(1234, 292, 92, 161, NAVY, 21, GOLD, 3)
    c.label(1280, 315, 65, 17, "KCPD")
    shield(c, 1280, 355, 29)
    bars(c, 1280, 391, rank, thread)
    c.panel(1024, 662, 512, 96, NAVY)
    for i in range(rank):
        c.panel(1024, 651-i*12, 512, 7, thread)
    c.seam(1026, 672, 508, NAVY)
    c.save(f"kcpd-{rank}" + ("-field" if field else ""))


def webbing(c, x, y):
    """Rows of sewn loops with alternating highlights and recessed ends."""
    for row in range(3):
        v = y + row*32
        c.panel(x-210, v, 420, 22, "#1c2b39")
        c.seam(x-209, v+19, 418, BLUE)
        for u in range(x-200, x+200, 40):
            c.panel(u, v, 38, 17, "#354556", 2)
            c.panel(u+3, v+1, 32, 2, "#455668")


def equipment(c):
    """A clipped radio, lens with a recording lamp and a pair of press-stud pouches."""
    y = EQUIPMENT_OFFSET
    c.panel(137, y+306, 75, 141, INK, 7, STEEL, 2)
    c.panel(144, y+317, 61, 26, "#719d99", 4, "#090f17", 4)
    for i in range(7):
        c.panel(150, y+349+i*6, 49, 3, "#405060", 1)
    c.dot(158, y+405, 7, "#e67636")
    c.dot(189, y+405, 7, STEEL)
    c.panel(223, y+292, 66, 83, "#13191f", 8, "#556573", 3)
    for r, color in [(20, STEEL), (17, INK), (12, "#314b60"), (8, "#080f19")]:
        c.dot(256, y+324, r, color)
    c.dot(261, y+319, 3, WHITE)
    c.dot(237, y+357, 4, "#f05d3e")
    for x in (263, 337):
        c.panel(x-33, y+398, 66, 111, NAVY, 6, STEEL)
        c.panel(x-32, y+400, 64, 43, "#37485a", 5, INK, 2)
        c.seam(x-29, y+437, 57, BLUE)
        c.snap(x, y+426)
        c.panel(x-13, y+468, 26, 34, BLUE, 2, "#536473")


def vest(style):
    armored = style != 1
    bright = style != 2
    base = "#d0e93f" if bright else "#223242"
    c = Cloth(base, ATLAS)
    c.panel(0, 552, ATLAS[0], ATLAS[1]-552, NAVY)
    for x in (256, 768):
        for side in (-1, 1):
            u = x + side*113
            if bright:
                c.panel(u-24, 0, 48, 421, "#657064")
                c.panel(u-21, 0, 42, 421, "#e1ecea")
            else:
                c.panel(u-33, 0, 66, 172, NAVY, 8, "#485569", 2)
                for v in range(65, 159, 24):
                    c.panel(u-29, v, 58, 15, "#3a4855", 3)
        if armored:
            webbing(c, x, 305)
            webbing(c, x, 402)
        if bright:
            for v in (389, 463):
                c.panel(x-254, v, 508, 49, "#697262")
                c.panel(x-254, v+3, 508, 43, "#e6efec")
        c.panel(x-254, 524, 508, 52, NAVY)
        c.seam(x-250, 531, 500, BLUE)
    if not armored:
        c.panel(245, 0, 22, 532, BLUE)
        for v in range(110, 532, 5):
            c.panel(253, v, 7, 2, STEEL)
        c.panel(251, 191, 10, 28, STEEL, 4, NAVY)
    c.panel(639, 186, 258, 105, NAVY, 7, GOLD, 2)
    c.label(768, 239, 218, 58, "KCPD")
    c.panel(132, 218, 107, 53, NAVY, 5, GOLD, 2)
    c.label(185, 244, 83, 24, "KCPD")
    shield(c, 337, 245, 36)
    if armored:
        equipment(c)
    c.save(f"kcpd-vest-{style}")


if __name__ == "__main__":
    catalog = (ROOT / "games/linden/duty/kcpd.lua").read_text(encoding="utf-8")
    ranks = re.findall(r'"([^"]+)"', catalog.split("}", 1)[0])
    assert len(ranks) == 5
    for i, title in enumerate(ranks, 1):
        uniform(i, title.upper())
        if i >= 4:
            uniform(i, title.upper(), field=True)
    for i in range(1, 4):
        vest(i)
    for body in ("male", "female"):
        bake(body)
