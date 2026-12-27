"""Wall extents, floor finishes and rails shared by the shell and both rear wings."""

from math import atan2, degrees, hypot

from examples.cladding import open_box


def wall(m, name, x0, x1, y0, y1, low, high, paint="white"):
    """Build the visible panel and its exact collision from the same edges."""
    at = ((x0+x1)/2, (y0+y1)/2, (low+high)/2)
    size = (x1-x0, y1-y0, high-low)
    m.box(paint, at, size)
    m.solid(name, at, size)


def foundation(m, x0, x1, y0, y1):
    """Keep the original underside at -154 mm. The floor panels close the top at 12 mm."""
    m.add("stone", open_box((x1-x0, y1-y0, .166), "+z"), ((x0+x1)/2, (y0+y1)/2, -.071))


def floor(m, paint, x0, x1, y0, y1, pitch=4, z=.012):
    m.panel(paint, ((x0+x1)/2, (y0+y1)/2, z), x1-x0, y1-y0, (-90, 0, 0),
            repeat=((x1-x0)/pitch, (y1-y0)/pitch))


def brace(m, paint, a, b, y, depth, width):
    """Align a rectangular member between two nodes in an XZ elevation."""
    x0, z0 = a
    x1, z1 = b
    angle = -degrees(atan2(z1-z0, x1-x0))
    m.box(paint, ((x0+x1)/2, y, (z0+z1)/2), (hypot(x1-x0, z1-z0), depth, width),
          turn=(0, angle, 0))
