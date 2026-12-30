"""Draw the waist and the leg line of each pair as heights in millimetres above and below the pelvis."""

import numpy as np

from complexion import fade


def level(front, back=None):
    """A waist that falls gently from the back to the front."""
    back = front + 6 if back is None else back
    return lambda c: front + c.back * (back - front)


def dip(side, front, back, *, point=False, width=140):
    """Lower the centre in front and behind. A point draws straight lines into it, else the line is a soft bow."""
    def line(c):
        share = np.maximum(1 - c.ax / width, 0) if point else fade(width, 0, c.ax)
        return side - share * (side - front + c.back * (front - back))
    return line


def waves(line, height, count):
    """Scallop any line around the hips."""
    return lambda c: line(c) + height * np.cos(np.radians(count * c.girth))


def straight(inside, outside=None):
    """Cut the leg level, or slanted from the inside of the thigh to the outside."""
    outside = inside if outside is None else outside
    return lambda c: inside + fade(24, 194, c.ax) * (outside - inside)


def cheeky(inside, front, behind):
    """Curve the leg line differently in front and behind."""
    def line(c):
        side = fade(22, 170, c.ax)
        return inside + side * (front - inside) + c.back * (side**1.6 * (behind - inside) - side * (front - inside))
    return line


def notch(line, height, width, *, at=90, rounded=False):
    """Open the leg line upwards at one angle, as a wedge or as the round vent of running shorts."""
    def cut(c):
        away = abs(c.away(at)) / width
        return line(c) + height * (np.exp(-away**2) if rounded else np.maximum(0, 1 - away))
    return cut


def petals(line, height, count, *, at=0):
    """Round the hem into petals that meet in sharp points."""
    return lambda c: line(c) + height * (1 - abs(np.cos(np.radians(count * (c.turn - at) / 2)))**0.8)


def tulip(line, height, *, at=0):
    """Let two rounded halves part at the given angle."""
    return lambda c: line(c) + height * fade(95, 0, abs(c.away(at)))**1.4


def uneven(left, right):
    """Choose another leg line on each side of the body."""
    return lambda c: np.where(c.x < 0, left(c), right(c))
