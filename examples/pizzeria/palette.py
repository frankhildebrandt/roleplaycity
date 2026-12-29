"""Glutmöwe finishes. Dimensions are metres, +Y runs from the entrance into the house."""

from functools import cache
from math import cos, pi, sin
from random import Random

from PIL import Image, ImageDraw

from examples.finish import Finish

INK, IRON, BRASS, GOLD = "#212B30", "#3A4546", "#C78C47", "#F8C36A"
PINE, MOSS, LEAF, BASIL = "#143E37", "#28604C", "#65A139", "#286C39"
CREAM, LINEN, BUTTER, MILK = "#F5DBB0", "#FFFFE7", "#FFDE88", "#F8F3DE"
WINE, RED, TOMATO, PEEL = "#772F2B", "#BC3930", "#E74828", "#EF8936"
COFFEE, OAK, HONEY, CRUST = "#56332A", "#91533A", "#C08450", "#E6974B"
STEEL, TIN, ICE, SALT = "#879690", "#C0CBC3", "#D1E6E3", "#F0EEE0"
PLASTER, STONE, CLAY, BRICK = "#EDB775", "#C0835B", "#B45535", "#8B3728"
HALF, BACK, HEIGHT = 8.7, 15.1, 3.78
PASS, SERVICE, STAIRS = 7.30, 11.80, 12.45
DROP, RUN = 2.7, 4.5


@cache
def bond():
    """Raked joints and soft, slightly uneven orange-red brick faces."""
    image = Image.new("RGB", (256, 256), "#B58D72")
    draw = ImageDraw.Draw(image)
    rng = Random(53)
    for row in range(16):
        for i in range(-1, 4):
            x, y = 64*i + 32*(row % 2), 16*row
            paint = rng.choice(("#A95139", "#99472E", "#A14932", "#B35D3F", "#B96648", "#894633"))
            draw.rounded_rectangle((x+1, y+1, x+63, y+15), 2, paint)
            draw.line((x+3, y+1, x+61, y+1), "#C58164")
            draw.line((x+3, y+15, x+61, y+15), "#6F352A")
            for _ in range(16):
                u, v = x+rng.randint(3, 60), y+rng.randint(3, 13)
                draw.line((u, v, u+2, v), rng.choice(("#9A503F", "#BF7353")))
    return image


@cache
def cotto():
    """Octagonal clay pavers with a glazed eight-petal insert at each junction."""
    image = Image.new("RGB", (256, 256), "#8A5643")
    draw = ImageDraw.Draw(image)
    rng = Random(41)
    for i, colour in enumerate(("#BD6541", "#CB7851", "#C46B49", "#B96246")):
        x, y = 128*(i % 2), 128*(i // 2)
        points = ((27, 2), (101, 2), (126, 27), (126, 101), (101, 126), (27, 126), (2, 101), (2, 27))
        draw.polygon([(x+u, y+v) for u, v in points], colour, "#E69861", width=2)
        for _ in range(250):
            u, v = x+rng.randint(7, 119), y+rng.randint(17, 111)
            draw.point((u, v), rng.choice(("#DF925D", "#884231")))
    for x in range(0, 257, 128):
        for y in range(0, 257, 128):
            draw.polygon(((x-24, y), (x, y-24), (x+24, y), (x, y+24)), CREAM)
            draw.polygon([(x+r*cos(a*pi/8), y+r*sin(a*pi/8)) for a in range(16)
                          for r in [16 if a % 2 == 0 else 6]], PINE)
            draw.ellipse((x-3, y-3, x+3, y+3), GOLD)
    return image


@cache
def tiles():
    """Glazed porcelain in a staggered bond with a sea-green trim."""
    image = Image.new("RGB", (256, 256), "#718883")
    d = ImageDraw.Draw(image)
    colors = ("#E4E7DB", "#E1E9E1", "#D7E4DA", "#DAE2D9")
    for row in range(8):
        for i in range(-1, 4):
            x, y = 64*i+32*(row % 2), 32*row
            shade = MOSS if row == 1 else colors[(i*3+row*2) % 4]
            d.rounded_rectangle((x+1, y+1, x+63, y+31), 3, shade)
            d.line((x+4, y+2, x+60, y+2), LINEN if row != 1 else "#619879")
    return image


@cache
def checks():
    image = Image.new("RGB", (128, 128), LINEN)
    draw = ImageDraw.Draw(image)
    for x in range(0, 128, 16):
        for y in range(0, 128, 16):
            shade = (LINEN, "#EEAD91", RED)[x//16 % 2 + y//16 % 2]
            draw.rectangle((x, y, x+15, y+15), shade)
    return image


FINISHES = {
    BRASS: Finish(.34, .68), STEEL: Finish(.42, .61), TIN: Finish(.32, .68),
    PINE: Finish(.51), MILK: Finish(.32), bond: Finish(.83, depth=1.22),
    cotto: Finish(.62, depth=.71), tiles: Finish(.30, depth=.63),
}
