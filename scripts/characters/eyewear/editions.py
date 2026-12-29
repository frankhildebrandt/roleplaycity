"""Lindenholm workshop and night-shift frames, drawn on the shared fittings and tint atlas."""

from eyewear.front import Front
from eyewear.profiles import Cut


def patched():
    """Leave a ridge and a loose fibre where the tape overlaps on the broken bridge."""
    cut = Cut("M11 5 Q12 15 24 18 Q43 24 63 13 L65 7",
              "L62 -7 Q60 -17 49 -20 L34 -22 Q20 -22 15 -11 L11 5",
              4.6, bridge="straight", finish="shell")
    front = Front(34, cut, maker=1, tint=2)
    for i, size in enumerate((7.9, 8.5, 7.6)):
        x = i * 2.45
        front.lens.sweep([(x, 6, 169.6), (x+2.55, 5.85, 169.6)], size, size, "pearl", flat=True)
    front.lens.sweep([(5, 2.5, 172.3), (6.6, 8.9, 173)], .9, .8, "copper", sides=6)
    front.lens.stud((61.5, 13.8, front.depth(61.5)+2.1), (1.45, 1.2, .75), "steel")
    return front


def workshop():
    """Carry the clear shield into the sides under the vented temple guards."""
    cut = Cut("M0 21 L47 22 L68 19 Q77 17 76 9",
              "L72 -15 Q71 -20 65 -21 L31 -24 Q21 -24 17 -16 L10 0 Q7 7 0 7",
              5.1, "upper", "shield", 29, "rubber")
    front = Front(35, cut, maker=2, tint=2)
    z = front.depth(75)
    front.lens.sweep([(73, -4, z), (77, -4, z-11), (78, 0, z-25), (77, 5, z-34)],
                     2.4, [28, 29, 20, 6], "edge", flat=True, axis=(0, 1, 0))
    for i in range(3):
        start = z - 7 - 5*i
        front.lens.sweep([(79.1, -8, start), (79.5, 1, start-3)], 1.8, 1.5, "grip", axis=(1, 0, 0))
    front.lens.sweep([(20, 21.3, front.depth(20)+2), (44, 21.8, front.depth(44)+2)],
                     2.3, 1.6, "enamel", flat=True)
    return front


def amber():
    """Drill the cropped amber pane at both ends and float a thin gold bar along the bevel."""
    cut = Cut("M12 4 L17 10 L55 13 L67 6",
              "L64 -5 L56 -11 L22 -12 Q17 -12 15 -7 L12 4",
              2.2, "bare", "straight", 12)
    front = Front(36, cut, maker=0, tint=20)
    front.metal = "gold"
    front.lens.sweep([(55, 13, front.depth(55)+.75), (67, 6, front.depth(67)+.75)],
                     2.4, 1.7, "gold", flat=True)
    front.lens.stud((61, 3.2, front.depth(61)+1), (1.1, 1.1, .9), "gold")
    return front


def box_seat():
    """Bevel a heavy acetate front and step three brass bars down each corner."""
    cut = Cut("M10 10 Q10 18 17 18 L67 18 Q72 18 72 13",
              "L69 -9 L56 -22 L30 -22 L16 -13 Q10 -8 10 10",
              8.3, bridge="straight", bend=15)
    front = Front(37, cut, maker=3, tint=19)
    front.metal = "gold"
    front.frame.sweep([(0, 17.8, 169.5), (19, 17.8, front.depth(19))], 8.9, 7.4, "polish", flat=True)
    for i in range(3):
        x = 56 + 5*i
        z = front.depth(x) + 3.8
        front.lens.sweep([(x-1, 13.5+i, z+.6), (x+1, 21.5, z)],
                         2.5, 1.5, "gold", flat=True)
    return front


def editions():
    for draw in (patched, workshop, amber, box_seat):
        yield draw()
