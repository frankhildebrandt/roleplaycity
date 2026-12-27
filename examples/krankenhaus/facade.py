"""Joinery in a wall-local frame. Outward normals face south, east, north or west."""

from math import pi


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


def window(wall, width, inside=False):
    m, layer = wall.m, wall.layer
    if m.lod == 2:
        if not inside:
            wall.picture("harbour", 2, width, 2.10, .074)
        return
    if m.lod and inside:
        return
    edge = "chalk" if not inside else "snow"
    layer(edge, 0, 2, width + .20, 2.30, .024, .065)
    if m.lod:
        layer("harbour", 0, 2, width, 2.10, .07, .032)
    else:
        trim = "steel" if inside else "petrol"
        for side in (-1, 1):
            layer(trim, side * (width + .035) / 2, 2, .035, 2.10, .067, .022)
            layer(trim, 0, 2 + side * 1.0675, width + .07, .035, .067, .022)
        wall.picture("licht" if inside else "glas", 2, width, 2.10, .078)
    layer(edge, 0, 2, .058, 2.12, .091, .043)
    layer(edge, 0, 2.48, width, .061, .104, .04)
    if m.lod:
        return
    for side in (-1, 1):
        layer(edge, side * width / 4, 2.765, .034, .54, .098, .036)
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
