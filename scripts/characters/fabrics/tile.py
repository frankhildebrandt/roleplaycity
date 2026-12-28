"""Periodic drawing surface. A complex point stores its horizontal and vertical coordinates."""

from itertools import product

from PIL import Image, ImageDraw


SIZE = 192
SCALE = 4
PLAIN = (0, 0, 128)


def curve(a, b, c, steps=20):
    """Sample a quadratic Bézier with its two endpoints."""
    return [a * (1-t)**2 + 2*b*t*(1-t) + c*t*t for t in (i/steps for i in range(steps+1))]


class Tile:
    def __init__(self, base=PLAIN):
        self.image = Image.new("RGB", (SIZE*SCALE, SIZE*SCALE), base)
        self.draw = ImageDraw.Draw(self.image)

    def copies(self, points, margin):
        """Repeat just the marks that cross a side or a corner."""
        xy = [(round(z.real*SCALE), round(z.imag*SCALE)) for z in points]
        period = SIZE*SCALE
        x, y = zip(*xy)
        for dx, dy in product((-period, 0, period), repeat=2):
            if max(x)+dx < -margin or min(x)+dx >= period+margin:
                continue
            if max(y)+dy < -margin or min(y)+dy >= period+margin:
                continue
            yield [(u+dx, v+dy) for u, v in xy]

    def stroke(self, points, color, width=1):
        pixels = max(1, round(width*SCALE))
        for path in self.copies(points, pixels):
            self.draw.line(path, color, pixels, joint="curve")

    def fill(self, points, color):
        for path in self.copies(points, 0):
            self.draw.polygon(path, color)

    def dot(self, at, radius, color):
        r = round(radius*SCALE)
        for ((x, y),) in self.copies([at], r):
            self.draw.ellipse((x-r, y-r, x+r, y+r), color)

    def padded(self, side, half=False):
        """Filter across the wrap before cropping the repeated one-eighth borders."""
        repeat = SIZE*SCALE//2 if half else SIZE*SCALE
        pattern = self.image.crop((0, 0, repeat, repeat)) if half else self.image
        pad = repeat//3
        image = Image.new("RGB", (repeat+2*pad, repeat+2*pad))
        for x, y in product((-repeat, 0, repeat), repeat=2):
            image.paste(pattern, (pad+x, pad+y))
        edge = side//8
        filtered = image.resize((side+2*edge, side+2*edge), Image.Resampling.LANCZOS)
        return filtered.crop((edge, edge, side+edge, side+edge))
