"""Six men's frames on the shared Lindenholm head rig and material atlas."""

from eyewear.front import Front
from eyewear.profiles import Cut


class Salzgold(Front):
    """Keep the wider head's arms inside the rescue helmet and headphone pads."""
    tolerance = .25
    temple_spread = 7


def clerk():
    """Chamfer the glass at the cheeks and fork the temple mounts between two screws."""
    cut = Cut("M11 4 L11 12 L15 15 L60 15 L66 11 L66 4",
              "L66 -8 L58 -15 L21 -15 L15 -11 L11 4", 2, "bare", "straight", 8)
    front = Salzgold(46, cut, maker=0, tint=2)
    z = front.depth(62)
    front.lens.sweep([(66, 4, front.depth(66)), (62, -1, z+1), (58, -1, front.depth(58)+1)],
                     [2.4, 1.8, 1.5], 1.7, "steel", flat=True, sides=6)
    front.lens.stud((58, -1, front.depth(58)+2), (1.3, 1.3, .7), "gold", sides=6)
    front.lens.sweep([(0, 5, 170.7), (5, 5, 170.6)], .8, .9, "gold", sides=6)
    return front


def typesetter():
    """Cut a straight crown above the keyhole and pin a brass lozenge to each corner."""
    cut = Cut("M11 3 L15 14 L23 20 L53 20 L63 13 L64 6",
              "C64 -31 14 -33 11 3", 5.8, bridge="key", bend=9, finish="shell")
    front = Salzgold(47, cut, maker=1, tint=2)
    front.frame.sweep([(53, 20, front.depth(53)), (63, 13, front.depth(63)), (69, 6, front.depth(69))],
                      [6.8, 11, 8], 6, "shell", flat=True)
    front.lens.sweep([(58, 16, front.depth(58)+3), (62, 13, front.depth(62)+3.6),
                      (66, 10, front.depth(66)+3)], [.7, 4, .7], 1.1, "gold", sides=6)
    return front


def machinist():
    """Bend a grille around each outer rim, leaving actual openings between the wires."""
    cut = Cut("M11 3 C14 31 58 31 61 4",
              "C65 -30 8 -31 11 3", 3.3, bridge="double", bend=14, finish="rubber")
    front = Salzgold(48, cut, maker=2, tint=2)
    front.metal = "steel"
    rails = [(66, 150, 16), (72, 140, 16), (74, 129, 13), (75, 118, 7)]
    for row, x in ((-1, 56), (-.62, 59), (-.29, 60), (.05, 61), (.68, 61), (1, 59.5)):
        edge = abs(row) == 1
        line = [(x, 12*row-2, front.depth(x))]
        line.extend((u, h*row-2, z) for u, z, h in rails)
        front.lens.sweep(line, 2 if edge else .9, 2 if edge else .9, "copper" if edge else "steel",
                         axis=(1, 0, 0), sides=6 if edge else 4)
    for x, z, h in rails:
        front.lens.sweep([(x, -h-2, z), (x, h-2, z)], 1.6, 1.6, "steel", sides=4)
    return front


def aviator():
    """Suspend deep green teardrops under a padded brow with exposed brass sockets."""
    cut = Cut("M10 6 Q12 17 26 17 L51 17 Q66 17 68 7",
              "C73 -26 55 -34 39 -28 Q20 -21 10 6", 2.6, "upper", "double", 16)
    front = Salzgold(49, cut, maker=0, tint=18)
    front.metal = "gold"
    front.lens.sweep([(0, 20, 170), (15, 20, 169.5), (24, 18, front.depth(24))],
                     [6.4, 6.4, 5], 4.1, "grip", flat=True)
    front.lens.sweep([(19, 19.2, 169), (24, 18, front.depth(24))], 6.6, 5.1, "gold", flat=True)
    front.lens.stud((21.5, 19, 171.2), (1, 1, .7), "grip", sides=6)
    return front


def skater():
    """Recess a pale ply between the dark ledge and each thick squared endpiece."""
    cut = Cut("M11 6 L13 16 L65 16 L69 13 L69 6",
              "L65 -14 Q64 -18 59 -18 L26 -18 Q21 -18 19 -13 L11 6",
              7.5, bridge="straight", bend=14)
    front = Salzgold(50, cut, maker=1, tint=22)
    front.frame.sweep([(0, 16, 169.5), (16, 16, front.depth(16)), (29, 16, front.depth(29))],
                      [8.8, 8.6, 7.3], 7.1, "polish", flat=True)
    front.lens.sweep([(54, 17, front.depth(54)+3.5), (65, 17, front.depth(65)+3.6),
                      (70, 13, front.depth(70)+3.4), (70, 6, front.depth(70)+3.1)],
                     [1, 2.4, 2.4, 1], 1.6, "pearl", flat=True, sides=6)
    return front


def punk():
    """Set three steel spikes into the outboard plates of a slanted red trapezoid."""
    cut = Cut("M10 1 L15 8 L44 10 L69 16 L70 5",
              "L57 -7 L26 -12 L17 -8 L10 1", 4.6, bridge="straight", bend=18)
    front = Salzgold(51, cut, maker=3, tint=31)
    front.metal = "steel"
    front.frame.sweep([(66, 9, front.depth(66)), (70, 8, 153), (74, 6, 145)],
                      [15, 17, 7], 5.3, "polish", flat=True)
    for i, x in enumerate((58, 64, 69)):
        y = 13 + i
        z = front.depth(x)+2
        front.lens.sweep([(x, y, z), (x, y, z+1), (x+1, y+1, z+5+i)],
                         [4.6, 4.6, .6], [4.6, 4.6, .6], "steel", axis=(0, 1, 0), sides=6)
    return front


def salzgold():
    for draw in (clerk, typesetter, machinist, aviator, skater, punk):
        yield draw()
