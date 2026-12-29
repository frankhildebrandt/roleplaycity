"""Windows of the visitor house and the cedar walls around them, in metres."""

from house_palette import CEDAR

# Middle, clear height and clear widths. Windows sit in pairs left and right of the middle of a wall.
MIDDLE, HEIGHT = 2.15, 1.99
FRONT, FLANK = (4.61, 2.66), (2.09, 2.61)
FRAME = 0.105
BASE, TOP = 0.02, 4.05


def place(model, color, along, across, z, width, depth, height, side):
    """Put a box into a wall that runs along x, or along y on the sides."""
    x, y, w, d = (across, along, depth, width) if side else (along, across, width, depth)
    model.box(color, x, y, z, w, d, height)


def ring(model, color, along, across, width, depth, side):
    """Fill the edge of an opening and leave its clear size free."""
    for s in (-1, 1):
        place(model, color, along + s * (width + FRAME) / 2, across, MIDDLE, FRAME, depth, HEIGHT + 2 * FRAME, side)
        place(model, color, along, across, MIDDLE + s * (HEIGHT + FRAME) / 2, width, depth, FRAME, side)


def wall(model, begin, end, across, windows, side=False):
    """A cedar wall with openings, given as centre and clear width."""
    def piece(a, b, low, high):
        place(model, CEDAR, (a + b) / 2, across, (low + high) / 2, b - a, 0.30, high - low, side)

    half = HEIGHT / 2 + FRAME
    for along, width in sorted(windows):
        left, right = along - width / 2 - FRAME, along + width / 2 + FRAME
        piece(begin, left, BASE, TOP)
        piece(left, right, BASE, MIDDLE - half)
        piece(left, right, MIDDLE + half, TOP)
        begin = right
    piece(begin, end, BASE, TOP)
