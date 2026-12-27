"""Small repeatable finishes for the back office, passage and washroom."""

from random import Random

from PIL import Image, ImageDraw

from model import BLUE, CREAM, FOAM, GOLD, NAVY, SEA, WHITE


def oak():
    image = Image.new("RGB", (432, 528), "#A56343")
    d = ImageDraw.Draw(image)
    rng = Random(23)
    for x in range(0, 432, 24):
        offset = 48 * rng.randrange(4)
        for y in range(offset - 192, 528, 192):
            colour = rng.choice(("#DE9F63", "#F2C18A", "#EBB57E", "#DFAC75"))
            d.rectangle((x, y, x + 22, y + 190), colour)
            d.line((x, y, x, y + 190), "#F7D8AA")
            for _ in range(6):
                u, v = x + rng.randrange(2, 22), y + rng.randrange(128)
                d.line((u, v, u, v + rng.randrange(12, 64)), rng.choice(("#EBBC82", "#D89A65")))
    return image


def tiles(cols, rows, wall=False):
    image = Image.new("RGB", (cols * 32, rows * 32), "#9EB4AC")
    d = ImageDraw.Draw(image)
    rng = Random(19)
    for row in range(rows):
        for col in range(cols):
            x, y = 32 * col, 32 * row
            if wall:
                tone = rng.choice(("#7BC7BB", "#93CFC4", FOAM, "#8FCBC5"))
                if row == 0:
                    tone = BLUE
            else:
                tone = rng.choice(("#E4DDCA", CREAM, "#F6ECDC", "#F8EDD5"))
            d.rounded_rectangle((x, y, x + 30, y + 30), radius=2, fill=tone)
            d.line((x + 2, y + 1, x + 28, y + 1), WHITE if not wall else "#C1EBDD")
            if (wall and row == 0) or (not wall and (row + col) % 2 == 0):
                cx, cy = x + 15, y + 15
                d.polygon([(cx - 9, cy), (cx, cy - 9), (cx + 9, cy), (cx, cy + 9)], GOLD if wall else SEA)
                d.rectangle((cx - 3, cy - 3, cx + 3, cy + 3), WHITE if wall else NAVY)
    return image


def glass():
    image = Image.new("RGB", (480, 208), "#94C8CF")
    d = ImageDraw.Draw(image)
    for y in range(208):
        d.line((0, y, 480, y), (178 - y // 4, 223 - y // 5, 226 - y // 6))
    for x, w in ((27, 24), (71, 72), (294, 42), (362, 14), (512, 38)):
        d.polygon([(x, 0), (x + w, 0), (x + w - 105, 208), (x - 105, 208)], "#D3ECE6")
    for x in range(3, 480, 8):
        d.line((x, 0, x, 208), "#BAE1DF")
    return image
