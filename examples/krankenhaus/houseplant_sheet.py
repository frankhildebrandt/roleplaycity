"""One shared texture sheet for the potted houseplant. Blender and the painter read the same regions."""

NAME = "zimmergruen"
SIZE = 376, 252
GUTTER = 3

# Left, top, width and height in pixels. Leaves grow from the bottom of their column to its top.
TOPS = [(0, 0, 72, 140), (72, 0, 72, 140), (144, 0, 72, 140)]
UNDERSIDES = [(216, 0, 56, 140), (272, 0, 56, 140)]
CANE = 328, 0, 48, 140
POT = 0, 140, 264, 112
SOIL = 264, 140, 112, 112

# Distance along the leaf and half its width. A slim stalk widens into a blade with a drawn-out tip.
OUTLINE = [(0, .05), (.17, .11), (.34, .70), (.52, 1), (.70, .80), (.87, .35), (1, 0)]
# Old leaves have lost a piece of their right margin here, in half widths and along the leaf.
TEAR = .76, .70
POT_TOP = .578


def half_width(s):
    """Read the outline between its corners."""
    for (a, first), (b, last) in zip(OUTLINE, OUTLINE[1:]):
        if s <= b:
            return first + (last - first) * (s - a) / (b - a)
    return 0


def spot(region, u, v):
    """Turn a place inside a region, measured from its lower left corner, into Blender UVs."""
    left, top, width, height = region
    x = left + GUTTER + u * (width - 2 * GUTTER)
    y = top + height - GUTTER - v * (height - 2 * GUTTER)
    return x / SIZE[0], 1 - y / SIZE[1]
