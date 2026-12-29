"""Hand-cut lettering and a fictional bill pasted up at Reststrom."""

from random import Random

from PIL import Image, ImageDraw

from paint import BLACK, BONE, GOLD, MINT, PINK, distressed, typeface


def bolt(draw, x, y, size, colour):
    points = [(-.06, -.5), (.31, -.5), (.05, -.13), (.27, -.13),
              (-.27, .5), (-.06, .04), (-.29, .04)]
    draw.polygon([(x+u*size, y+v*size) for u, v in points], colour)


def logo():
    image = Image.new("RGB", (1092, 222), BLACK)
    draw, rng = ImageDraw.Draw(image), Random(619)
    for i, char in enumerate("RESTSTROM"):
        paper, ink = ((BONE, BLACK), (PINK, BLACK), (BLACK, BONE), (GOLD, BLACK), (BLACK, PINK))[i%5]
        offset = 12 if i%2 else 1
        block = Image.new("RGB", (106, 151), paper)
        typeface(block, char, (53, 78), (84, 125), ink, slant=i%3*4, stroke=5 if i%2 else 8)
        block = block.rotate(rng.randint(-8, 7), Image.Resampling.BICUBIC, expand=True, fillcolor=BLACK)
        image.paste(block, (19+i*111, 12+offset))
    bolt(draw, 1052, 98, 132, GOLD)
    draw.polygon([(7, 199), (1038, 183), (933, 208)], PINK)
    return distressed(image, 1712)


def flyers():
    """Three screen prints share the same texture and remain legible across the bar."""
    rng = Random(107)
    image = Image.new("RGB", (930, 496), "#252428")
    for i, (title, pigment, subtitle) in enumerate((
        ("KNIRSCH", GOLD, "KELLER  /  SA 22H"),
        ("FUNKEN", PINK, "AUS  DEM  OSTEN"),
        ("RISS", MINT, "RAUSCH  /  SA 20H"),
    )):
        paper = Image.new("RGB", (289, 435), pigment)
        draw = ImageDraw.Draw(paper)
        draw.rectangle((7, 7, 281, 427), outline=BLACK, width=5)
        typeface(paper, title, (144, 64), (241, 74), BLACK, slant=13, stroke=7)
        draw.rectangle((20, 119, 269, 357), BLACK)
        if i == 0:
            for j in range(7):
                x = 25+j*35
                draw.polygon([(x, 148), (x+32, 148), (x+13, 253)], BONE)
                draw.polygon([(x, 336), (x+34, 336), (x+12, 263)], pigment)
            draw.line((28, 255, 259, 236), PINK, 7)
        elif i == 1:
            for r in range(101, 11, -23):
                draw.circle((145, 236), r, outline=BONE, width=9)
            bolt(draw, 138, 243, 244, pigment)
        else:
            for j in range(12):
                y = 131+j*19
                draw.polygon([(26, y), (165, y), (142, y+12), (26, y+12)], pigment)
                draw.polygon([(263, y), (177, y), (151, y+12), (263, y+12)], BONE)
            bolt(draw, 149, 248, 231, BLACK)
        typeface(paper, subtitle, (144, 390), (239, 30), BLACK, stroke=4)
        for _ in range(39):
            x = rng.randint(8, 285)
            draw.polygon([(x, 433), (x+rng.randint(-12, 12), rng.randint(409, 432)), (x+11, 434)], BONE)
        patch = paper.rotate((-3, 5, -2)[i], Image.Resampling.BICUBIC, expand=True, fillcolor="#252428")
        image.paste(patch, (3+i*308, 11+i*7))
    return distressed(image, 4294)


def pass_sign():
    image = Image.new("RGB", (612, 120), BLACK)
    draw = ImageDraw.Draw(image)
    draw.rectangle((4, 4, 607, 115), outline=GOLD, width=6)
    typeface(image, "BACKSTAGE", (262, 60), (449, 72), BONE, slant=10, stroke=5)
    bolt(draw, 552, 61, 81, GOLD)
    return image


def stage_banner():
    image = Image.new("RGB", (1024, 408), BLACK)
    draw = ImageDraw.Draw(image)
    for i in range(-4, 5):
        x = i*54+512
        draw.polygon([(x, 201), (i*182+425, 409), (i*182+538, 409)], "#71243B")
        draw.polygon([(x, 201), (i*182+478, 0), (i*182+536, 0)], "#71243B")
    for x in (115, 905):
        draw.circle((x, 199), 91, BLACK, outline=BONE, width=8)
        bolt(draw, x, 199, 144, GOLD)
    typeface(image, "RESTSTROM", (508, 191), (560, 116), BONE, slant=24, stroke=5)
    typeface(image, "TRAFOHAUS  /  06", (499, 291), (346, 35), PINK, slant=9)
    return distressed(image, 2374)
