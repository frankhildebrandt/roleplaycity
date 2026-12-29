"""Drawing tools for the enamel marks and six-colour advertising prints."""
from math import cos, radians, sin
from pathlib import Path
from random import Random

from PIL import Image, ImageChops, ImageDraw, ImageFont

ASSETS = Path(__file__).resolve().parents[2] / "assets" / "brands"
SCALE = 3
FACES = Path("/System/Library/Fonts/Supplemental")
ROMAN, ITALIC = "Georgia Bold", "Georgia Bold Italic"
GROTESK, HEAVY = "Arial Bold", "Arial Black"
CONDENSED = "DIN Condensed Bold"


class Print:
    def __init__(self, base, size=(960, 640)):
        self.image = Image.new("RGB", tuple(SCALE * i for i in size), "#" + base)
        self.pen = ImageDraw.Draw(self.image)

    @staticmethod
    def coords(args):
        return [round(x * SCALE) for x in args]

    def rect(self, color, x, y, w, h):
        self.pen.rectangle(self.coords((x, y, x + w, y + h)), "#" + color)

    def oval(self, color, x, y, rx, ry=None):
        ry = ry if ry is not None else rx
        self.pen.ellipse(self.coords((x-rx, y-ry, x+rx, y+ry)), "#" + color)

    def shape(self, color, *args):
        self.pen.polygon(self.coords(args), "#" + color)

    def line(self, color, width, *args):
        self.pen.line(self.coords(args), "#" + color, width=round(SCALE*width), joint="curve")

    def star(self, color, x, y, r):
        self.shape(color, x, y-r, x+r*.2, y-r*.2, x+r*.8, y, x+r*.2, y+r*.2,
                   x, y+r, x-r*.2, y+r*.2, x-r*.8, y, x-r*.2, y-r*.2)

    def rays(self, color, x, y, radius, count):
        for i in range(count):
            corners = [radians((i+t)*360/count) for t in (0, .34)]
            self.shape(color, x, y, *(v for a in corners for v in
                                      (x+cos(a)*radius, y+sin(a)*radius)))

    def label(self, text, color, font, x, y, height, limit, angle=0, center=False):
        face = ImageFont.truetype(str(FACES / (font + ".ttf")), round(height*SCALE*1.35))
        a, b, u, v = face.getbbox(text)
        block = Image.new("L", (u-a, v-b))
        ImageDraw.Draw(block).text((-a, -b), text, 255, font=face)
        w = min(limit, height*block.width/block.height)
        ink = block.resize(self.coords((w, height)), Image.Resampling.LANCZOS)
        if angle:
            ink = ink.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)
        self.image.paste("#" + color, self.coords((x-w/2 if center else x, y)), ink)

    def mark(self, index, x, y, size, border=None):
        icon = Image.open(ASSETS / "emblems.png")
        col, row = (index-1) % 4, (index-1) // 4
        tile = icon.crop((col*256, row*256, col*256+256, row*256+256))
        tile = tile.resize(self.coords((size, size)), Image.Resampling.LANCZOS)
        mask = None
        if border:
            self.oval(border, x, y, size*.52)
            mask = Image.new("L", tile.size)
            ImageDraw.Draw(mask).ellipse((0, 0, tile.width-1, tile.height-1), fill=255)
        self.image.paste(tile, self.coords((x-size/2, y-size/2)), mask)

    def finish(self):
        return self.image.resize((self.image.width//SCALE, self.image.height//SCALE),
                                 Image.Resampling.LANCZOS)

    def paper(self, seed):
        # Coarse ink cells and small pinholes, baked once, away from the render loop.
        image = self.finish()
        random = Random(seed)
        draw = ImageDraw.Draw(image, "RGBA")
        for _ in range(3100):
            x, y = random.randrange(960), random.randrange(640)
            r = random.choice([0, 0, 0, 1, 2])
            draw.rectangle((x, y, x+r, y+r//2), (246, 222, 164, random.randrange(12, 72)))
        screen = Image.new("RGB", (4, 4), "#ffffff")
        screen.putpixel((0, 0), (231, 229, 228))
        screen.putpixel((2, 2), (238, 236, 232))
        grain = Image.new("RGB", image.size)
        for x in range(0, 960, 4):
            for y in range(0, 640, 4):
                grain.paste(screen, (x, y))
        return ImageChops.multiply(image, grain)
