"""Bake markings into the pavement. Coordinates match the Lua plan in metres."""

from math import ceil, cos, sin
from random import Random

from PIL import Image, ImageColor, ImageDraw

from examples.baudi.hof.druck import CREAM, INK, STEEL, text

TAR = "#5B686B"
PAVERS = ("#C7C4B6", "#D1CDBC", "#CCC9BC", "#CAC9BF")


class Deck:
    def __init__(self, x, z, width, depth, scale):
        self.x, self.z, self.scale = x, z, 2*scale
        self.size = width*scale, depth*scale
        self.image = Image.new("RGB", (width*self.scale, depth*self.scale), TAR)
        self.d = ImageDraw.Draw(self.image)
        self.rng = Random(1248)

    def point(self, x, z):
        return (round((x-self.x)*self.scale), round((z-self.z)*self.scale))

    def rect(self, colour, x0, z0, x1, z1, radius=0):
        corners = self.point(x0, z0), self.point(x1, z1)
        self.d.rounded_rectangle(corners, radius=round(radius*self.scale), fill=colour)

    def line(self, colour, width, *points):
        self.d.line([self.point(*p) for p in points], fill=colour, width=max(1, round(width*self.scale)))

    def label(self, x, z, words, size, colour, width):
        text(self.d, self.point(x, z), words, round(self.scale*size), colour, self.scale*width, compact=True)

    def arrow(self, x, z, angle=0, size=1, colour=CREAM):
        """Angle zero points to the store. A positive angle turns towards +X."""
        outline = ((0, -1.6), (.79, -.28), (.22, -.46), (.22, 1.6),
                   (-.22, 1.6), (-.22, -.46), (-.79, -.28))
        pts = [self.point(x+size*(u*cos(angle)-v*sin(angle)), z+size*(u*sin(angle)+v*cos(angle)))
               for u, v in outline]
        self.d.polygon(pts, fill=colour)

    def paving(self, x0, z0, x1, z1, length=.75, depth=.5):
        """Offset concrete courses with a narrow joint and one light edge."""
        self.rect("#9FA49C", x0, z0, x1, z1)
        for j in range(ceil((z1-z0)/depth)):
            for i in range(-1, int((x1-x0)/length)+1):
                x, z = x0+length*(i+(j % 2)*.5), z0+j*depth
                a, b = self.point(max(x0, x), z)
                c, d = self.point(min(x1, x+length), min(z1, z+depth))
                if c-a < 3:
                    continue
                self.d.rectangle((a+1, b+1, c-1, d-1), fill=self.rng.choice(PAVERS))
                self.d.line((a+1, b+1, c-1, b+1), fill="#E4DECB")

    def finish(self, asphalt=True):
        """Antialias the stencils before adding small stones to the bare asphalt."""
        image = self.image.resize(self.size, Image.Resampling.LANCZOS)
        if not asphalt:
            return image
        pixels, tar = image.load(), ImageColor.getrgb(TAR)
        for _ in range(image.width*image.height//16):
            x, z = self.rng.randrange(image.width), self.rng.randrange(image.height)
            if pixels[x, z] == tar:
                pixels[x, z] = self.rng.choice(((78, 92, 94), (102, 113, 118), (126, 128, 123)))
        return image


def slab(m, face, width, depth, drains):
    """Keep the sidewalk flush. Only the top carries paint, with no blocking floor box."""
    m.panel(face, (0, 0, .009), width, depth, (-90, 0, 0))
    if m.near:
        m.box(STEEL, (0, 0, -.048), (width, depth, .065))
    if m.fine:
        for x, z in drains:
            m.box(INK, (x, -z, .006), (.52, .33, .021))
            for i in range(-4, 5):
                m.panel(STEEL, (x+i*.054, -z, .019), .027, .277, (-90, 0, 0))
