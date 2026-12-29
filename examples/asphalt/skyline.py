"""Fictional harbour silhouette and speed lines for the Tiefgang photo wall."""

from random import Random

from PIL import Image, ImageDraw

from paint import BONE, GOLD, INK, MINT, ORANGE, PINK, distressed, typeface


def skyline():
    water, violet, dusk = "#172141", "#413675", "#854979"
    image = Image.new("RGB", (1152, 448), water)
    d = ImageDraw.Draw(image)
    rng = Random(90)
    for i, colour in enumerate((INK, violet, dusk, "#CE5071", "#F87559", GOLD)):
        d.rectangle((0, 60+i*45, 1151, 347), colour)
    d.circle((849, 209), 151, "#FFF2C2")
    for i in range(7):
        y = 201+18*i
        d.rectangle((684, y, 1011, y+1+i), "#FF9D3A")
    for i in range(2):
        x = -24
        while x < 1152:
            w = rng.randint(25, 68)
            y = rng.randrange(199+i*37, 317)
            d.rectangle((x, y, x+w+1, 355), violet if i == 0 else water)
            d.polygon([(x, y), (x+w//2, y-rng.randint(0, 31)), (x+w, y)], violet if i == 0 else water)
            for u in range(x+6, x+w-5, 11):
                for v in range(y+12, 340, 16):
                    if rng.random() < .38:
                        d.rectangle((u, v, u+4, v+6), GOLD if not i else dusk)
            x += w
    for x, h in ((165, 169), (263, 211), (997, 171)):
        d.line((x-17, 347, x, h, x+17, 347), water, 10)
        d.line((x-51, h+47, x+105, h-33), water, 15)
        d.line((x-41, h+42, x, h-16, x+92, h-23), water, 4)
        d.line((x+87, h-27, x+87, h+44), water, 3)
        d.rectangle((x+81, h+36, x+93, h+49), water)
    d.polygon([(765, 301), (777, 161), (809, 161), (820, 301)], water)
    d.rectangle((772, 146, 814, 171), water)
    d.rectangle((778, 147, 808, 161), ORANGE)
    d.polygon([(768, 146), (794, 124), (819, 146)], water)
    d.rectangle((0, 344, 1151, 362), water)
    for _ in range(260):
        x, y = rng.randrange(1152), rng.randrange(361, 444)
        d.line((x, y, x+rng.randint(3, 83), y), rng.choice((dusk, violet, PINK, MINT)), 2)
    d.polygon([(0, 0), (783, 0), (711, 144), (0, 144)], water)
    for x, colour in ((15, PINK), (44, ORANGE), (73, GOLD)):
        d.polygon([(x, 118), (x+53, 23), (x+76, 23), (x+23, 118)], colour)
    typeface(image, "TIEFGANG", (372, 71), (449, 91), BONE, slant=45, stroke=5)
    typeface(image, "12", (669, 71), (94, 91), MINT, slant=45, stroke=5)
    return distressed(image, 1205)
