"""Joinery in a wall-local frame. Outward normals face south, east, north or west."""

from math import pi


CENTRE, HEIGHT = 2, 2.10
TRIM = .035


class Wall:
    def __init__(self, m, x, y, side=0):
        self.m = m
        self.x, self.y, self.side = x, y, side
        self.u, self.v = ((1, 0), (0, 1), (-1, 0), (0, -1))[side]

    def position(self, along, z, out):
        return self.x + along * self.u + out * self.v, self.y + along * self.v - out * self.u, z

    def layer(self, colour, along, z, w, h, out, depth):
        size = (w, depth, h) if self.u else (depth, w, h)
        self.m.box(colour, self.position(along, z, out), size)

    def picture(self, image, z, w, h, out):
        self.m.print(image, self.position(0, z, out), w, h, yaw=self.side * pi / 2)

    def band(self, colour, length, bottom, top, start, end):
        """Bound each finish by its neighbours, including on exposed wall ends."""
        self.layer(colour, 0, (bottom + top) / 2, length, top - bottom, (start + end) / 2, end - start)

    def pierced(self, colour, length, bottom, top, start, end, windows):
        """A band around the openings of its windows, given as world coordinate along the wall and width."""
        low, high = CENTRE - HEIGHT / 2 - TRIM, CENTRE + HEIGHT / 2 + TRIM
        origin = self.x if self.u else self.y
        holes = sorted(((at - origin) * (self.u + self.v), width / 2 + TRIM) for at, width, *_ in windows)
        if not holes or top <= low or bottom >= high:
            return self.band(colour, length, bottom, top, start, end)
        out, depth = (start + end) / 2, end - start
        left = -length / 2
        for along, half in [*holes, (length / 2, 0)]:
            right = along - half
            self.layer(colour, (left + right) / 2, (bottom + top) / 2, right - left, top - bottom, out, depth)
            for a, b in ((bottom, low), (high, top)):
                if half and b > a:
                    self.layer(colour, along, (a + b) / 2, 2 * half, b - a, out, depth)
            left = along + half


def frame(wall, width, colour, trim):
    """Line the opening from the face of the wall to its middle, where both halves meet."""
    w, h = width + 2 * TRIM, HEIGHT + 2 * TRIM
    for side in (-1, 1):
        wall.layer(colour, side * (w + .065) / 2, CENTRE, .065, h + .13, .024, .065)
        wall.layer(colour, 0, CENTRE + side * (h + .065) / 2, w, .065, .024, .065)
        wall.layer(trim, side * (width + TRIM) / 2, CENTRE, TRIM, HEIGHT, -.036, .228)
        wall.layer(trim, 0, CENTRE + side * (HEIGHT + TRIM) / 2, w, TRIM, -.036, .228)


def bars(wall, width, colour):
    wall.layer(colour, 0, 2, .058, 2.12, .091, .043)
    wall.layer(colour, 0, 2.48, width, .061, .104, .04)
    if not wall.m.lod:
        for side in (-1, 1):
            wall.layer(colour, side * width / 4, 2.765, .034, .54, .098, .036)


def window(wall, width, inside=False, film=False):
    """Up close an opening that the game glazes, farther away a painted pane. The bars sit outside.
    Frosted film hides a standing patient."""
    m, layer = wall.m, wall.layer
    if m.lod == 2:
        if not inside:
            wall.picture("harbour", 2, width, 2.10, .074)
        return
    if m.lod and inside:
        return
    edge = "chalk" if not inside else "snow"
    if m.lod:
        layer(edge, 0, 2, width + .20, 2.30, .024, .065)
        layer("harbour", 0, 2, width, 2.10, .07, .032)
        bars(wall, width, edge)
        return
    frame(wall, width, edge, "steel" if inside else "petrol")
    if not inside:
        bars(wall, width, edge)
        if film:
            layer("ice", 0, 1.425, width, .95, .046, .012)
    layer("birch" if inside else "cream", 0, .88, width + .36, .12, .10, .22)
    if inside:
        layer("cream", 0, 3.04, width + .19, .23, .134, .10)
        layer("birch", 0, 2.93, width + .18, .043, .137, .11)
    else:
        layer("cream", 0, 3.16, width + .34, .133, .069, .18)
        layer("petrol", 0, 3.245, width + .42, .052, .10, .245)
        for side in (-1, 1):
            layer("sand", side * (width / 2 + .053), .757, .136, .13, .071, .129)


def portal(wall, half, height, colour, glass=False):
    """Fixed-open passage with retracted doors, frame and a recessed transom."""
    layer = wall.layer
    for side in (-1, 1):
        layer(colour, side * (half - .032), height / 2, .095, height, 0, .37)
        if wall.m.lod == 0:
            layer("birch", side * (half + .034), height / 2, .045, height, 0, .395)
            layer("steel", side * (half - .032), .165, .101, .33, .002, .388)
    layer(colour, 0, height, 2 * half + .15, .12, 0, .37)
    if not glass or wall.m.lod == 2:
        return
    x, y, _ = wall.position(0, 0, .04)
    layer = Wall(wall.m, x, y, wall.side).layer
    for side in (-1, 1):
        x = side * (half + .60)
        layer("marine", x, (height + .01) / 2, 1.16, height - .01, .191, .078)
        layer("harbour", x, height * .5 + .08, 1.025, height - .32, .235, .024)
        layer("foam", x, 1.29, 1.05, .20, .256, .019)
        if not wall.m.lod:
            for z in (1.125, 1.45):
                layer("chalk", x, z, 1.05, .024, .26, .022)
            layer("steel", x, .14, 1.05, .17, .25, .02)
            layer("gold", x - side * .43, 1.32, .041, .54, .31, .06)
    layer("marine", 0, height + .09, 2 * half + 2.52, .23, .17, .21)
    if not wall.m.lod:
        layer("ink", 0, height + .085, .4, .105, .294, .064)
        layer("aqua", 0, height + .085, .166, .049, .329, .015)
