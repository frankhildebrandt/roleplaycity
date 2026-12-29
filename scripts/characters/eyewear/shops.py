"""Counter readers, laundry frames, delivery navigators and a pair of vintage wings."""

from eyewear.front import Front
from eyewear.profiles import Cut


def readers():
    """Keep the top edge of the half-moon pane bare between the two small brass clamps."""
    cut = Cut("M11 3 Q11 5 14 5 L58 5 Q62 5 62 2",
              "C61 -27 13 -27 11 3", 2.4, "lower", "arch", 8)
    front = Front(38, cut, maker=0, tint=2)
    front.metal = "gold"
    for x in (13, 59):
        z = front.depth(x)
        front.lens.sweep([(x, 5, z), (x, 1, z+1)], 3.6, 2.3, "gold", flat=True)
        front.lens.stud((x, 2, z+2), (.86, .86, .56), "grip")
    return front


def splash():
    """Back each pane with a dark gasket and mould a ribbed teal insert around the hinge."""
    cut = Cut("M10 5 Q13 20 30 21 Q48 23 68 17 Q73 16 73 9",
              "L71 -9 Q68 -19 58 -20 L34 -22 Q17 -22 13 -6 L10 5",
              4.7, bridge="straight", bend=24, finish="rubber")
    front = Front(39, cut, maker=2, tint=2)
    gasket = front.bend(front.rim) - [0, 0, 5]
    front.lens.sweep(gasket, 7.8, 8, "grip", loop=True, sides=8)
    front.frame.sweep([(71, 0, 149), (77, 1, 142), (79, 3, 131), (77, 6, 119)],
                      3.2, [23, 24, 19, 8], "rubber", flat=True, axis=(0, 1, 0))
    for i, (start, end) in enumerate(((78.1, 79.3), (79.2, 80.4), (80.1, 79.7))):
        z = 142 - 6 * i
        front.lens.sweep([(start, -7 + i * 2, z), (end, 8, z - 4)], 2.6, 1.8, "enamel", axis=(1, 0, 0))
    return front


def navigator():
    """Float an amber square below a broad tortoiseshell brow and a fine brass crossbar."""
    cut = Cut("M10 6 Q10 18 18 19 Q42 23 66 19 Q71 18 71 10",
              "L68 -15 Q67 -25 56 -25 L34 -24 Q24 -24 19 -16 Q11 -5 10 6",
              6.4, "brow", "double", 16, "shell")
    front = Front(40, cut, maker=1, tint=24)
    front.frame.sweep([(0, 21, 169.5), (11, 21, 169), (27, 21, front.depth(27))],
                      [4.1, 4.6, 6.2], 4.5, "shell", flat=True)
    front.lens.sweep([(0, 16, 170), (18, 16, front.depth(18))], 1.5, 2, "gold")
    for x in (59, 64):
        front.lens.stud((x, 19.5, front.depth(x)+2.8), (1.25, 1.25, .65), "copper")
    return front


def wings():
    """Fan three pearl pins out along the rising edge of a two-tone cat-eye frame."""
    cut = Cut("M10 3 Q13 11 29 13 Q53 17 70 26 Q75 28 72 19 L68 9",
              "Q58 -18 36 -18 Q16 -18 10 3", 6.1, bridge="key", bend=12)
    front = Front(41, cut, maker=3, tint=18)
    line = [(x, y, front.depth(x)+3) for x, y in ((39, 15), (53, 19), (64, 24), (72, 27))]
    front.lens.sweep(line, [1.1, 4, 6, 3], 1.6, "pearl", flat=True)
    for x, y, r in ((54, 19, 1.2), (61, 22, 1.5), (68, 25.5, 1.9)):
        front.lens.stud((x, y, front.depth(x)+4), (r, r, 1), "rose")
    return front


def collection():
    for draw in (readers, splash, navigator, wings):
        yield draw()
