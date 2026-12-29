"""Revierwechsel. Draw four new fronts on the existing adjustable head rig."""

from eyewear.front import Front
from eyewear.profiles import Cut


def customs():
    """Turn the top bar into a little brass ruler above a low, clipped wire frame."""
    cut = Cut("M10 5 L17 13 Q19 16 24 16 L57 16 Q60 16 62 13 L68 6",
              "L65 -8 Q64 -11 61 -12 L42 -18 Q39 -19 35 -18 L20 -13 Q16 -12 15 -8 L10 5",
              2.2, bend=11)
    front = Front(42, cut, maker=0, tint=2)
    front.metal = "gold"
    front.lens.sweep([(0, 16, 170), (21, 16, front.depth(21)+.4), (29, 16, front.depth(29))],
                     [3.8, 3.8, 1.9], 2.9, "gold", flat=True)
    for x in (4, 8, 12, 16, 20):
        y = 16.8 if x % 8 else 16
        front.lens.sweep([(x, y-.7, front.depth(x)+1.9), (x, 17.8, front.depth(x)+1.9)],
                         .75, .6, "grip", sides=6)
    front.lens.sweep([(62, 13, front.depth(62)), (68, 6, front.depth(68)), (67, 1, front.depth(67))],
                     [2.4, 5.6, 2.4], 3.2, "gold", flat=True)
    front.lens.stud((67, 6, front.depth(67)+1.8), (1.1, 1.1, .6), "grip")
    return front


def radio():
    """A two-tone round bezel and tuning dial flank the keyhole bridge."""
    cut = Cut("M11 4 C13 19 25 24 37 24 C50 24 60 17 62 6",
              "C66 -12 52 -24 37 -24 C21 -24 8 -11 11 4", 6.2, bridge="key", bend=9, finish="shell")
    front = Front(43, cut, maker=1, tint=2)
    line = [(x, y, front.depth(x)+2.4) for x, y in front.lower]
    front.lens.sweep(line, 2, 1.4, "copper", sides=8)
    front.frame.sweep([(60, 6, front.depth(60)), (67, 6, front.depth(67)), (72, 6, front.depth(72))],
                      [14, 12, 8], 5.5, "shell", flat=True)
    z = front.depth(66)+2.6
    front.lens.stud((66, 6, z), (5, 5, 1.7), "gold", sides=16)
    front.lens.stud((66, 6, z+1.35), (3.3, 3.3, 1), "grip", sides=16)
    front.lens.sweep([(66, 6, z+2.35), (68, 8.4, z+2.15)], .95, .7, "rose")
    return front


def glacier():
    """Fold a dark gusset back from each round lens. Bind its two hems in copper."""
    cut = Cut("M10 3 C12 34 61 34 64 4",
              "C69 -36 6 -37 10 3", 4.2, bridge="flat", bend=16, finish="rubber")
    front = Front(44, cut, maker=2, tint=26)
    front.metal = "steel"
    path = [(60, -1, front.depth(60)-1), (64, -1, 153), (70, 0, 144), (74, 1, 131),
            (75, 4, 118), (75, 7, 107), (75, 8, 103)]
    heights = [29, 37, 41, 37, 28, 16, 6]
    front.lens.sweep(path, 2.6, heights, "grip", flat=True, axis=(0, 1, 0))
    for side in (-1, 1):
        hem = [(x, y+side*h*.46, z) for (x, y, z), h in zip(path, heights)]
        front.lens.sweep(hem, 2, 2, "copper", axis=(0, 1, 0))
    for x, y, z in ((69, -11, 146), (72, -10, 139), (74, -9, 132), (75, -7, 125)):
        front.lens.sweep([(x, y, z), (x+1.9, y, z)], 3.5, 3.5, "steel", axis=(0, 1, 0))
        front.lens.sweep([(x+1.9, y, z), (x+2.2, y, z)], 2, 2, "grip", axis=(0, 1, 0))
    front.lens.sweep([(0, 14, 171), (8, 14, 170), (14, 13, front.depth(14))],
                     [17, 18, 19], 4.2, "grip", flat=True)
    front.lens.stud((6, 14, 172.6), (2.1, 2.1, 1), "copper")
    return front


def club():
    """Step the ends of the continuous mirror down into three bright fader rails."""
    cut = Cut("M0 13 L21 13 L53 18 L72 18 Q75 18 74 14 L71 7",
              "L61 -5 L46 -12 L21 -13 L15 -10 L7 1 Q5 4 0 4", 3.4, "upper", "shield", 23)
    front = Front(45, cut, maker=3, tint=29)
    for i, x in enumerate((55, 61, 67)):
        a = 1 + 6*i
        line = [(x, a-7, front.depth(x)+1), (x+5, a, front.depth(x+5)+1),
                (x+13-i*3, a, front.depth(x+13-i*3))]
        front.lens.sweep(line, [1.4, 3.4, 2.1], 2.3, "enamel" if i == 1 else "rose", flat=True)
    return front


def territories():
    for draw in (customs, radio, glacier, club):
        yield draw()
