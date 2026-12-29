"""Original paint design for the rear wall at Sprühwerft."""

from math import hypot, sin
from random import Random

from PIL import Image, ImageDraw

from paint import BONE, GOLD, MINT, PINK, distressed, typeface

INK, BLUE, GREEN = "#101E3B", "#116292", "#13B6AC"
RED, ORANGE, LIGHT = "#B82647", "#F44C32", "#FF8D31"


def curve(points):
    """Sample a Catmull-Rom centre line with a tapering brush radius."""
    points = [points[0], *points, points[-1]]
    for a, b, c, d in zip(points, points[1:], points[2:], points[3:]):
        for i in range(32):
            t = i/32
            yield tuple(.5*(2*q+(-p+r)*t+(2*p-5*q+4*r-s)*t*t+(-p+3*q-3*r+s)*t*t*t)
                        for p, q, r, s in zip(a, b, c, d))


def arm(draw, points, side):
    line = list(curve(points))
    for colour, trim, offset in ((INK, -7, 0), (RED, 0, 0), (ORANGE, .18, -.19), (LIGHT, .59, -.51)):
        for x, y, r in line:
            draw.circle((x, y+r*offset), r-trim if trim < 0 else r*(1-trim), colour)
    gap = 0
    for (x, y, r), (u, v, _) in zip(line, line[1:]):
        length = hypot(u-x, v-y)
        gap -= length
        if gap <= 0 and r > 10:
            x, y = x-side*(v-y)*r*.58/length, y+side*(u-x)*r*.58/length
            draw.circle((x, y), r*.28, RED)
            draw.circle((x, y-2), r*.21, BONE)
            draw.circle((x, y-2), r*.11, PINK)
            gap = r*.86


def surf(draw, rng):
    for x in range(-50, 1650, 47):
        y = 282+54*sin(x/100)
        draw.circle((x, y), rng.randrange(61, 110), INK)
        draw.circle((x-19, y+13), rng.randrange(45, 80), BLUE)
    for i, colour in enumerate((BONE, GREEN, INK, BLUE, MINT, INK)):
        points = [(x, 310+23*i+38*sin(x/104)+14*sin(x/41)) for x in range(0, 1539, 3)]
        draw.polygon([*points, (1536, 449), (0, 449)], colour)
    for x in range(0, 1536, 94):
        for i in range(5):
            draw.circle((x+rng.randint(-64, 64), rng.randint(251, 438)), rng.randint(2, 8), BONE)


def head(draw):
    draw.ellipse((574, 34, 908, 333), INK)
    draw.ellipse((584, 45, 897, 327), RED)
    draw.ellipse((598, 47, 896, 306), ORANGE)
    draw.ellipse((623, 50, 875, 274), LIGHT)
    draw.arc((623, 63, 866, 258), 206, 259, GOLD, 15)
    for x, y, r in ((720, 99, 11), (750, 81, 8), (699, 89, 5), (869, 162, 5)):
        draw.circle((x, y), r, ORANGE)
    for x, y, r in ((764, 192, 59), (858, 183, 41)):
        draw.circle((x, y), r+9, INK)
        draw.circle((x, y), r, BONE)
        draw.circle((x+r*.34, y), r*.54, GREEN)
        draw.circle((x+r*.38, y), r*.41, INK)
        draw.circle((x+r*.22, y-r*.22), r*.18, BONE)
        draw.arc((x-r-7, y-r-29, x+r+2, y+r-25), 221, 294, INK, 10)
    draw.arc((723, 205, 864, 289), 28, 146, INK, 10)
    draw.line([(745, 254), (728, 274)], INK, 8)


def spray(draw, rng):
    for x in range(1165, 1510):
        width = int((x-1165)*.24)
        for _ in range(4):
            draw.circle((x, 103+rng.randint(-width, width)), rng.randint(1, 4), GOLD)
    draw.rounded_rectangle((1103, 82, 1167, 134), radius=8, fill=INK)
    draw.rectangle((1113, 92, 1158, 118), BONE)
    draw.rounded_rectangle((1078, 117, 1196, 319), radius=21, fill=INK)
    draw.rounded_rectangle((1088, 126, 1186, 305), radius=13, fill=BONE)
    draw.rectangle((1088, 155, 1186, 277), GREEN)
    draw.rectangle((1101, 155, 1111, 277), MINT)
    draw.polygon([(1151, 163), (1120, 216), (1144, 216), (1125, 249),
                  (1173, 199), (1150, 199), (1170, 163)], INK)


def mural():
    image = Image.new("RGB", (1536, 448), INK)
    draw, rng = ImageDraw.Draw(image), Random(1337)
    for x in range(-30, 1650, 61):
        draw.circle((x, rng.randrange(105, 229)), rng.randrange(89, 175), BLUE)
    draw.circle((731, 252), 248, PINK)
    for x in range(0, 1536, 13):
        for y in range(9, 157, 13):
            if (x+y)%5:
                draw.circle((x, y), (155-y)*.025, GREEN)
    surf(draw, rng)
    arm(draw, [(729, 284, 54), (516, 221, 46), (447, 85, 32), (536, 64, 19), (511, 131, 7)], 1)
    arm(draw, [(836, 279, 54), (970, 197, 34), (979, 64, 25), (1044, 109, 12), (1017, 137, 6)], 1)
    arm(draw, [(830, 287, 47), (1073, 355, 46), (1356, 214, 36), (1435, 274, 23),
               (1354, 315, 14), (1371, 266, 5)], 1)
    arm(draw, [(673, 281, 49), (406, 355, 41), (214, 280, 36), (82, 303, 25),
               (125, 378, 15), (154, 334, 5)], -1)
    head(draw)
    spray(draw, rng)
    arm(draw, [(862, 295, 38), (965, 274, 39), (1108, 320, 31), (1215, 281, 24),
               (1147, 252, 14), (1162, 278, 6)], -1)
    arm(draw, [(679, 259, 44), (544, 285, 43), (393, 255, 33), (315, 313, 24),
               (379, 343, 15), (399, 312, 7)], -1)
    arm(draw, [(722, 312, 37), (679, 383, 38), (550, 377, 29), (447, 416, 16), (406, 392, 6)], -1)
    arm(draw, [(800, 323, 29), (911, 391, 32), (1003, 392, 19), (1021, 343, 12), (993, 355, 5)], 1)
    for x, y, colour in ((229, 155, INK), (222, 143, PINK), (215, 136, BONE)):
        typeface(image, "AHOI!", (x, y), (298, 114), colour, slant=52, stroke=6)
    draw.polygon([(45, 237), (373, 197), (326, 220)], GOLD)
    for x, y in ((51, 45), (332, 43), (1229, 188), (1473, 373), (565, 166)):
        draw.polygon([(x-26, y), (x-4, y-5), (x, y-27), (x+5, y-5),
                      (x+25, y), (x+4, y+4), (x, y+27), (x-5, y+4)], BONE)
    typeface(image, "KRAKE / 05", (1384, 415), (161, 21), BONE, slant=10)
    return distressed(image, 2849)
