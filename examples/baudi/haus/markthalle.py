"""A 56-metre clear span. All truss bearings stay within 60 cm of the perimeter."""

from bau import floor, wall
from front import front
from werkstoffe import falz, spiegelung, terrazzo


def sidewall(m, side, start, end):
    """High ribbon windows above the impact rail keep the entire shop floor usable."""
    key = f"wand_{side}_{start}"
    length, y = end-start, (end+start)/2
    x = side*27.82
    wall(m, key, x-.18, x+.18, start, end, 0, 4.91)
    wall(m, key+"_kranz", x-.18, x+.18, start, end, 6.28, 7.64, "petrol")
    m.box("petrol", (x, y, .577), (.39, length, 1.154))
    if m.lod == 2:
        return
    m.images["falz"] = falz()
    m.panel("falz", (side*28.012, y, 6.96), length, 1.34, (0, 0, side*90), repeat=(length/2.5, 1))
    m.box("gold", (x, y, 1.161), (.416, length, .073))
    for h in (4.915, 6.27):
        m.box("navy", (x, y, h), (.415, length, .115))
    count = round(length/2.29)
    for i in range(count+1):
        m.box("navy", (x, start+length*i/count, 5.607), (.133, .092, 1.337))
    if m.lod == 0:
        m.box("mist", (x, y, 5.916), (.077, length, .088))
        m.box("slate", (x, y, .138), (.459, length, .261))
        for i in range(count):
            u = start+length*(i+.5)/count
            m.box("stone", (side*28.014, u, 3.06), (.048, .052, 3.705))
            m.box("cream", (side*27.626, u, 3.06), (.041, .047, 3.705))


def garden(m):
    """Keep 4 m clear at the garden threshold and recess the pockets behind X=28."""
    for lo, hi in ((7.6, 9.986), (14.014, 16.4)):
        wall(m, f"tasche_{lo}", 27.49, 27.81, lo, hi, 0, 3.24, "petrol")
        if m.lod < 2:
            for x, angle in ((27.486, -90), (27.821, 90)):
                m.panel("himmel", (x, (lo+hi)/2, 1.916), 2.185, 2.326, (0, 0, angle))
            m.box("gold", (27.649, (lo+hi)/2, .621), (.403, hi-lo, .184))
    wall(m, "garten", 27.59, 27.98, 7.6, 16.4, 3.24, 4.91, "petrol")
    wall(m, "gartenkranz", 27.64, 28, 7.6, 16.4, 6.28, 7.64, "petrol")
    m.box("navy", (27.94, 12, 3.267), (.406, 8.44, .126))
    for y in (9.939, 14.061):
        wall(m, f"rahmen_{y}", 27.478, 27.833, y-.061, y+.061, 0, 3.24, "gold")
    if m.lod < 2:
        m.images["himmel"] = spiegelung()
        for y in (7.6, 16.4):
            m.box("navy", (27.745, y, 1.613), (.612, .094, 3.226))
        for y in (9.8, 12, 14.2):
            m.box("navy", (27.82, y, 5.601), (.129, .097, 1.399))
        for h in (4.915, 6.27):
            m.box("navy", (27.82, 12, h), (.415, 8.8, .115))
        m.panel("falz", (28.012, 12, 6.96), 8.8, 1.34, (0, 0, 90), repeat=(3.52, 1))


def bearing(m, side, y):
    x = side*27.61
    wall(m, f"pfeiler_{side}_{y}", x-.12, x+.12, y-.16, y+.16, 0, 7.638, "navy")
    if m.lod < 2:
        m.box("ash", (side*27.477, y, 3.512), (.051, .279, 4.537))
        m.box("gold", (x, y, .602), (.317, .362, 1.204))
        m.box("navy", (x, y, .127), (.342, .422, .254))


def rear(m):
    """A 4.8 m goods aisle and a separate 3 m customer corridor open into the annex."""
    for a, b in ((-28, -2.4), (2.4, 13.5), (16.5, 28)):
        x, width = (a+b)/2, b-a
        wall(m, f"rueckwand_{a}", a, b, 32.84, 33.16, 0, 7.64)
        m.box("petrol", (x, 32.98, .562), (width+.036, .389, 1.124))
        if m.lod < 2:
            m.box("gold", (x, 32.98, 1.122), (width+.024, .411, .082))
            m.box("navy", (x, 33, .104), (width+.032, .493, .208))
    for x, width, height in ((0, 4.8, 4.12), (15, 3, 3.18)):
        wall(m, f"sturz_{x}", x-width/2, x+width/2, 32.84, 33.16, height, 7.64)
        m.box("navy", (x, 33, height+.085), (width+.314, .534, .186))
        for s in (-1, 1):
            u = x+s*(width/2+.074)
            m.box("navy", (u, 33, height/2), (.194, .523, height+.013))
            if m.lod < 2:
                m.box("gold", (u, 32.719, height/2), (.085, .046, height))
                m.box("gold", (u, 33.281, height/2), (.085, .046, height))
    if m.lod < 2:
        m.box("petrol", (0, 32.794, 6.467), (55.31, .123, 1.92))
        m.box("gold", (0, 32.753, 5.476), (55.31, .091, .124))
        m.panel("falz", (0, 33.176, 6.961), 56, 1.351, (0, 0, 180), repeat=(21, 1))


def halle(m):
    m.images["estrich"] = terrazzo()
    m.box("stone", (0, 16.58, -.079), (56, 33.16, .15))
    floor(m, "estrich", -28, 28, 0, 33.16)
    front(m)
    sidewall(m, -1, .535, 32.84)
    sidewall(m, 1, .535, 7.6)
    sidewall(m, 1, 16.4, 32.84)
    garden(m)
    for s in (-1, 1):
        for y in (3, 9, 15, 21, 27, 32.45):
            bearing(m, s, y)
    rear(m)
