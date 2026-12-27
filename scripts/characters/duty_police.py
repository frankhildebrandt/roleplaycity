"""Patrol shirts, field jackets, service tape and embroidered insignia."""

from duty_badges import back, bars, beacon, shoulder
from duty_cloth import Cloth, INK, STEEL, shade

SILVER = "#deebf1"
GOLD = "#ffcf74"
FABRICS = [
    ("#91b8d5", "#203956", SILVER),
    ("#305d8b", "#142e4b", SILVER),
    ("#203957", "#101f36", SILVER),
    ("#24456a", "#12233b", SILVER),
    ("#192b45", "#101e33", GOLD),
]


def belt(c, x):
    c.panel(x-250, 609, 500, 94, "#203248")
    c.panel(x-250, 567, 500, 60, "#0e1925")
    c.seam(x-245, 572, 490, "#46505b")
    c.seam(x-245, 621, 490, "#46505b")
    for sign in (-1, 1):
        c.panel(x + sign*65-8, 563, 16, 68, "#242e39", 2, "#455362")
        c.panel(x + sign*116-31, 552, 62, 94, INK, 7, "#566371")
        c.panel(x + sign*116-30, 552, 60, 36, "#253445", 6, "#7d8b94", .8)
        c.snap(x + sign*116, 579, STEEL, 4)
    if x == 256:
        c.panel(218, 572, 76, 50, "#4e6171", 6, STEEL, 2)
        c.panel(226, 579, 60, 36, INK, 3)
        c.panel(249, 583, 14, 28, "#6a8393", 2)


def pocket(c, x, y, base, thread):
    c.panel(x-56, y, 112, 121, shade(base, .94), 8, shade(base, .53), 1.5)
    c.panel(x-52, y+4, 104, 113, None, 6, shade(base, 1.26), 1)
    c.panel(x-10, y+3, 20, 114, shade(base, .85), 2)
    c.panel(x-55, y, 110, 39, shade(base, .70), 4, shade(base, .49), 1)
    c.seam(x-51, y+34, 102, base)
    c.snap(x, y+23, thread, 5)


def shirt(c, rank, base, yoke, thread):
    """A buttoned placket and equipment belt on shirts, actual pocket flaps on field coats."""
    coat = rank >= 4
    for x in (256, 768):
        tape = "#c7e45b" if rank == 2 else thread
        c.panel(x-252, 173, 504, 12 if rank in (2, 4) else 5, tape)
        if rank == 3:
            c.panel(x-252, 161, 504, 4, SILVER)
        c.seam(x-250, 190, 500, base)
        if rank in (2, 4):
            c.panel(x-250, 463, 500, 17, SILVER)
            c.panel(x-250, 486, 500, 7, tape)
        if not coat:
            belt(c, x)
        for sign in (-1, 1):
            c.line([(x+sign*161, 299), (x+sign*134, 510), (x+sign*146, 660)], shade(base, .68), 2)
    if not coat:
        c.panel(241, 97, 30, 470, shade(base, .91), 0, shade(base, .55))
        c.line([(245, 108), (245, 565)], shade(base, 1.3))
        for y in range(190, 560, 78):
            c.snap(256, y, STEEL)
    for sign in (-1, 1):
        x = 256 + sign*(112 if coat else 86)
        if coat:
            for y in (278, 509):
                c.panel(x-63, y, 126, 48, yoke, 4, shade(base, 1.5))
                c.seam(x-58, y+41, 116, base)
                c.snap(x, y+29, thread)
        else:
            pocket(c, x, 267, base, thread)


def insignia(c, rank, role, thread):
    coat = rank >= 4
    shoulder(c, rank, thread)
    back(c, "POLIZEI", role, rank, thread, stripe=INK if rank == 1 else thread)
    x = 256 - (128 if coat else 87)
    width = 90 if coat else 118
    c.panel(x-width/2, 201, width, 56, INK, 4, thread, 1.5)
    c.label(x, 218, width-11, 19, "POLIZEI")
    c.label(x, 242, min(width-10, len(role)*8), 11, role, thread)
    x = 512 - x
    c.panel(x-width/2, 198, width, 63, INK, 7, thread, 1.5)
    beacon(c, x-width/4+2, 229, thread)
    bars(c, x+width/4, 226-(rank-1)*5, rank, thread, width*.36)
    c.panel(1234, 292, 92, 161, INK, 21, thread, 3)
    c.label(1280, 316, 72, 15, "POLIZEI")
    beacon(c, 1280, 356, thread)
    bars(c, 1280, 390, rank, thread)


def police(rank, role):
    base, yoke, thread = FABRICS[rank-1]
    c = Cloth(base)
    c.panel(0, 0, 1536, 174, yoke)
    c.panel(1024, 170, 512, 585 if rank >= 4 else 95, yoke)
    c.panel(1418, 0, 118, 177, "#d5e0e8" if rank == 5 else INK)
    if rank == 5:
        c.polygon([(1467, 53), (1473, 53), (1477, 134), (1470, 142), (1463, 134)], "#1e3755")
        c.polygon([(1463, 46), (1477, 46), (1473, 55), (1467, 55)], INK)
        c.line([(1464, 46), (1476, 46)], "#314b67", 2)
        c.panel(1464, 89, 11, 1.6, GOLD)
    shirt(c, rank, base, yoke, thread)
    insignia(c, rank, role, thread)
    c.panel(1024, 662, 512, 90, yoke)
    for i in range(rank):
        c.panel(1024, 651-i*12, 512, 7, thread)
    c.seam(1026, 672, 508, yoke)
    c.save(rank)
