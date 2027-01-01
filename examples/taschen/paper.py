"""A grocery bag of Rook Market and the take-away bag of Hopper's."""

import greenware as gw

from examples.taschen.materials import BAG, FOLD, KRAFT, LAMP, PAPER, SHADE, hare, tower
from examples.taschen.shapes import cord


def gusset(m, finish, size, height, pinch, last=2):
    """Four paper walls. The side walls fold inwards, the top is narrower than the floor."""
    w, d = size[0] / 2, size[1] / 2
    def contour(k, depth):
        return [(-w, -d * depth), (w, -d * depth), (w - k, 0), (w, d * depth), (-w, d * depth), (-w + k, 0)]
    rows = [contour(0, 1), contour(.002, 1), contour(pinch * .4, .93), contour(pinch, .8)]
    m.put(finish, gw.loft(rows, height), last)


def einkaufstuete(m):
    gusset(m, BAG, (.32, .15), .36, .030)
    m.box("#0c2b28", (0, 0, .3595), (.262, .108, .004), last=1)
    for side in (-1, 1):
        line = [(-.07, side * .055, .30), (-.07, side * .061, .355), (-.060, side * .034, .42), (-.036, side * .009, .470),
                (.036, side * .009, .470), (.060, side * .034, .42), (.07, side * .061, .355), (.07, side * .055, .30)]
        cord(m, LAMP, line, .0045, .016, 6)
        m.print(tower, (0, side * .0735, .17), .136, .17, (-2.2, 0, 180 if side > 0 else 0), 1)
    for x, tilt, color in ((-.085, 6, "#e9dcc0"), (.075, -5, "#d8573c")):
        m.box(color, (x, .004, .372), (.095, .06, .05), .006, 1, (0, tilt, 0))
    m.tube("#d9a766", [(.01, .02, .33), (.022, .027, .405)], .024, 1, sides=10)
    m.oval("#d9a766", (.0225, .0273, .405), (.024, .024, .02), 1)


def imbisstuete(m):
    """The mouth is rolled down twice. A hand closes around the roll."""
    gusset(m, PAPER, (.20, .115), .205, .024)
    neck = [[(-.1, -.046), (.1, -.046), (.076, 0), (.1, .046), (-.1, .046), (-.076, 0)],
            [(-.099, -.012), (.099, -.012), (.094, 0), (.099, .012), (-.099, .012), (-.094, 0)]]
    m.put(PAPER, gw.loft(neck, .062, at=(0, 0, .205)), 2)
    m.box(FOLD, (0, 0, .281), (.2, .022, .034), .007, 2)
    m.box(KRAFT, (0, -.0125, .268), (.199, .004, .004), last=0)
    for x in (-.099, .099):
        m.box(SHADE, (x, 0, .281), (.004, .016, .022), last=0)
    for side in (-1, 1):
        m.print(hare, (0, side * .0578, .102), .125, .1375, (-2.6, 0, 180 if side > 0 else 0), 1)
