"""Fictional harbour beacon and pulse embroidery, shared between both base figures."""

from duty_cloth import INK, STEEL, WHITE


def beacon(c, x, y, color):
    """A lantern above two wave crests, with no government crest or seal."""
    c.polygon([(x-7, y-18), (x, y-24), (x+7, y-18)], color)
    c.panel(x-5, y-16, 10, 7, WHITE)
    c.polygon([(x-5, y-7), (x+5, y-7), (x+9, y+11), (x-9, y+11)], color)
    c.panel(x-2, y+3, 4, 9, INK)
    for sign in (-1, 1):
        c.polygon([(x+sign*7, y-12), (x+sign*20, y-16), (x+sign*20, y-9)], color)
    for dy in (14, 20):
        c.line([(x-19, y+dy+2), (x-10, y+dy-1), (x, y+dy+2), (x+10, y+dy-1), (x+19, y+dy+2)], WHITE, 2)


def pulse(c, x, y, color):
    c.line([(x-23, y+1), (x-13, y+1), (x-8, y-5), (x-3, y+10), (x+3, y-15),
            (x+9, y+5), (x+13, y+1), (x+23, y+1)], color, 3.5)


def bars(c, x, y, count, color, length=54):
    """A countable set of transverse bars, including on the dark sleeves."""
    for i in range(count):
        c.panel(x-length/2, y+10*i, length, 6, color, 1)
        c.line([(x-length/2+1, y+10*i), (x+length/2-1, y+10*i)], WHITE, .7)


def shoulder(c, rank, thread):
    """The same tab on both shoulders spans the ridge onto the front panel."""
    c.panel(1146, 73, 107, 65, INK, 12, thread, 2)
    c.panel(1150, 77, 99, 57, None, 9, STEEL, .7)
    c.snap(1164, 105, thread, 8)
    for i in range(rank):
        c.panel(1233 - i*13, 81, 8, 49, thread, 1)


def back(c, title, role, count, trim, base=INK, stripe=None):
    """Leave a second, wider identifier below the hair tips."""
    c.panel(615, 190, 306, 128, base, 10, trim, 2.5)
    c.label(768, 237, 256, 57, title)
    c.label(768, 291, min(238, len(role)*16), 24, role, trim)
    for i in range(count):
        c.panel(768 - count*17 + i*34 + 3, 331, 28, 12, stripe or trim, 1)
