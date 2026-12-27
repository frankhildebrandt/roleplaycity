"""Quiet wing. The origin is at the corridor entrance, 15 m right of the goods aisle."""

from anbau import parquet
from bau import floor, wall
from werkstoffe import esche, keramik, terrazzo

HEIGHT = 3.56


def opening(m, x, y):
    """A 1.40 m opaque sliding door disappears into the solid wall beside the jamb."""
    wall(m, f"kopf_{x}_{y}", x-.12, x+.12, y-.7, y+.7, 2.45, HEIGHT)
    m.box("petrol", (x, y, 2.504), (.342, 1.596, .118))
    for s in (-1, 1):
        m.box("navy", (x, y+s*.746, 1.225), (.329, .106, 2.45))
        if m.lod == 0:
            m.box("gold", (x, y+s*.742, 1.225), (.358, .038, 2.434))
    if m.lod < 2:
        m.box("steel", (x, y, .017), (.372, 1.392, .006))


def washroom(m, start, end, door):
    """A short return screens each WC from the corridor, leaving a wide turning area."""
    opening(m, -1.5, door)
    for a, b in ((start, door-.7), (door+.7, end)):
        wall(m, f"wand_{a}", -1.62, -1.38, a, b, 0, HEIGHT)
        if m.lod < 2:
            m.box("petrol", (-1.348, (a+b)/2, .133), (.092, b-a, .266))
    wall(m, f"sichtschutz_{start}", -4.816, -4.676, end-1.854, end-.12, 0, 1.965, "mist")
    m.box("petrol", (-4.746, end-.972, 1.963), (.167, 1.758, .084))
    if m.lod == 2:
        return
    y0 = max(start+.12, .16)
    y1 = end-.12
    m.panel("fliesen", (-4.24, y1-.008, .804), 5.238, 1.591, repeat=(3.5, 1))
    m.box("petrol", (-4.24, y1-.012, 1.626), (5.239, .051, .059))
    m.panel("fliesen", (-6.852, (y0+y1)/2, .804), y1-y0, 1.591, (0, 0, 90), repeat=(3.5, 1))
    m.box("petrol", (-6.846, (y0+y1)/2, 1.626), (.055, y1-y0, .059))
    m.box("ash", (-4.746, end-1.859, .996), (.155, .077, 1.965))
    if not m.lod:
        for i in range(-4, 5):
            m.box("stone", (-4.214+i*.111, y0+.045, 2.823), (.053, .131, .249))


def glazing(m, x, a, b, count):
    """Fixed office glazing with low sills, real view openings and a horizontal safety rail."""
    key = f"glas_{x}_{a}"
    wall(m, key, x-.12, x+.12, a, b, 0, .967)
    wall(m, key+"_sturz", x-.12, x+.12, a, b, 2.81, HEIGHT)
    for i in range(1, count):
        y = a+(b-a)*i/count
        wall(m, key+f"_{i}", x-.055, x+.055, y-.041, y+.041, .967, 2.81, "navy")
    if m.lod < 2:
        for z, paint, w in ((.979, "ash", .4), (1.335, "petrol", .099), (2.782, "navy", .229)):
            m.box(paint, (x, (a+b)/2, z), (w, b-a, .088))
        for y in (a, b):
            m.box("petrol", (x, y, 1.889), (.248, .093, 1.87))


def office(m):
    opening(m, 1.5, 5.4)
    for a, b in ((.16, .64), (3.566, 4.7), (6.1, 12.26), (14.2, 15.66)):
        wall(m, f"buero_{a}", 1.38, 1.62, a, b, 0, HEIGHT)
    glazing(m, 1.5, .64, 3.566, 2)
    wall(m, "pause", 1.38, 1.62, 12.26, 14.2, 2.582, HEIGHT, "petrol")
    for a, b in ((.16, 1.36), (9.13, 15.66)):
        wall(m, f"seite_{a}", 12.76, 13, a, b, 0, HEIGHT)
    glazing(m, 12.88, 1.36, 9.13, 5)
    for a, b in ((-6.86, 2.34), (11.4, 13)):
        wall(m, f"nord_{a}", a, b, 15.66, 16, 0, HEIGHT)
    wall(m, "nordbank", 2.34, 11.4, 15.66, 16, 0, .954, "petrol")
    wall(m, "nordsturz", 2.34, 11.4, 15.66, 16, 2.84, HEIGHT)
    for i in range(1, 6):
        x = 2.34+1.51*i
        wall(m, f"nordglas_{i}", x-.042, x+.042, 15.77, 15.91, .954, 2.84, "navy")
    if m.lod < 2:
        m.box("ash", (6.86, 15.791, .973), (9.241, .537, .097))
        m.box("navy", (6.86, 15.814, 2.403), (9.241, .088, .078))
        m.panel("esche", (1.629, 9.344, 1.765), 5.621, 3.508, (0, 0, 90), repeat=(3, 1))
        m.panel("esche", (12.75, 12.396, 1.776), 6.504, 3.544, (0, 0, -90), repeat=(3.5, 1))
        m.box("navy", (1.663, 9.112, .079), (.107, 6.001, .158))
        m.box("navy", (12.727, 7.909, .079), (.095, 15.499, .158))
        m.box("petrol", (12.965, 7.909, .186), (.131, 15.499, .372))


def nebenraum(m):
    m.images.update(estrich=terrazzo(), fliesen=keramik(), parkett=parquet(), esche=esche())
    m.box("stone", (3.071, 8.08, -.079), (19.858, 15.84, .15))
    floor(m, "estrich", -6.86, 1.5, .16, 10.8)
    floor(m, "parkett", 1.5, 13, .16, 16, 3.12)
    floor(m, "parkett", -6.86, 1.5, 10.8, 16, 3.12)
    wall(m, "decke", -6.86, 13, .16, 16, HEIGHT, 3.833)
    wall(m, "trennung", -6.86, -1.62, 5.28, 5.52, 0, HEIGHT)
    wall(m, "flurende", -6.86, 1.38, 10.68, 10.92, 0, HEIGHT)
    m.box("petrol", (0, 10.66, 1.786), (2.768, .112, 3.546))
    m.box("petrol", (12.939, 8.08, 3.763), (.222, 15.96, .37))
    m.box("petrol", (3.071, 15.941, 3.763), (19.97, .232, .37))
    if m.lod < 2:
        for x in range(-6, 13, 2):
            m.box("stone", (x, 8.04, 3.84), (.054, 15.695, .046))
        m.box("gold", (12.984, 8.08, 3.685), (.167, 15.967, .068))
        m.box("gold", (3.071, 15.946, 3.685), (19.98, .264, .068))
    washroom(m, .16, 5.4, 2.7)
    washroom(m, 5.4, 10.8, 8.1)
    office(m)
