"""Printed harbour scenes and painted advertising cards for the end panels."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

from finishes import grain
from lettering import gull, sailboat, text, waves
from model import BEECH, BLUE, CREAM, FOAM, GOLD, NAVY, RED, SEA, WHITE, WOOD


def print_frame(m, image, width, height):
    m.paint("motiv", image)
    m.paint("frame", grain(BEECH))
    m.eased(NAVY, (0, -.024, height / 2), (width, .048, height), .009)
    m.box("frame", (0, -.043, height / 2), (width - .031, .021, height - .031), "detail")
    m.print("motiv", (0, -.056, height / 2), width - .078, height - .078, "body")
    for x in (-width / 2 + .046, width / 2 - .046):
        for y in (.046, height - .046):
            m.disc(WOOD, (x, -.054, y), .009, .01, "fine", "y", 8)


def cottage(d, x, y, w, colour):
    d.rectangle((x, y - w, x + w, y), colour)
    d.polygon([(x - 5, y - w), (x + w / 2, y - 1.48 * w), (x + w + 5, y - w)], NAVY)
    d.rectangle((x + w * .41, y - w * .41, x + w * .61, y), NAVY)
    for i in (.12, .68):
        d.rectangle((x + w * i, y - w * .79, x + w * (i + .19), y - w * .55), BLUE)


def harbour(m):
    image = Image.new("RGB", (1280, 340), "#A5E0DF")
    d = ImageDraw.Draw(image)
    d.ellipse((842, 29, 1076, 263), GOLD)
    for x, y in ((18, 83), (368, 46), (978, 103)):
        d.rounded_rectangle((x, y, x + 250, y + 13), 7, fill=WHITE)
        d.rounded_rectangle((x + 71, y - 16, x + 160, y + 9), 13, fill=WHITE)
    d.rectangle((0, 208, 1280, 339), SEA)
    for x, w, colour in ((-32, 94, RED), (66, 75, CREAM), (144, 84, GOLD),
                         (230, 120, RED), (353, 81, WHITE), (440, 73, GOLD)):
        cottage(d, x, 205, w, colour)
    d.rectangle((0, 197, 595, 225), NAVY)
    for x in range(16, 596, 62):
        d.rectangle((x, 199, x + 15, 264), NAVY)
        d.rectangle((x, 187, x + 15, 200), CREAM)
    d.polygon([(953, 216), (1106, 166), (1280, 183), (1280, 233)], BLUE)
    d.polygon([(1081, 183), (1101, 60), (1145, 60), (1165, 183)], WHITE)
    for y in (70, 127):
        w = (y - 60) * .17 + 22
        d.polygon([(1123 - w, y), (1123 + w, y), (1127 + w, y + 26), (1119 - w, y + 26)], RED)
    d.rectangle((1094, 33, 1152, 65), NAVY)
    d.rectangle((1101, 39, 1146, 58), GOLD)
    d.polygon([(1083, 34), (1123, 8), (1163, 34)], NAVY)
    for x, y, r in ((543, 127, 40), (623, 61, 29), (875, 61, 23), (906, 95, 15)):
        gull(d, x, y, r)
    sailboat(d, 696, 260, 115, NAVY, WHITE, RED)
    sailboat(d, 928, 228, 70, NAVY, RED, CREAM)
    for i in range(18):
        x, y = (139 * i) % 1260, 241 + i % 4 * 24
        d.rounded_rectangle((x, y, x + 77 + i % 3 * 28, y + 6), 3, FOAM if i % 2 else BLUE)
    print_frame(m, image, 3.43, .963)


def dyke(m):
    image = Image.new("RGB", (1280, 340), "#FFF2C8")
    d = ImageDraw.Draw(image)
    d.ellipse((114, 36, 397, 319), "#FF9753")
    for x in (167, 751, 992):
        gull(d, x, 54 + x % 48, 40)
        gull(d, x + 68, 34 + x % 78, 20)
    for x, y, r, colour in ((982, 129, 757, SEA), (313, 151, 577, "#86A94C"), (1141, 210, 705, GOLD)):
        d.ellipse((x - r, y, x + r, y + 496), colour)
    cottage(d, 754, 219, 84, RED)
    cottage(d, 842, 211, 59, CREAM)
    for x in (41, 101, 421, 633, 1232):
        d.rectangle((x - 5, 151, x + 5, 213), NAVY)
        d.ellipse((x - 35, 83, x + 35, 175), BLUE)
    d.polygon([(466, 241), (509, 68), (563, 68), (605, 241)], CREAM)
    d.polygon([(489, 79), (538, 26), (585, 79)], RED)
    d.rectangle((516, 190, 555, 240), NAVY)
    for i in range(4):
        a = i * pi / 2 + .51
        d.polygon([(537 + u * cos(a) - v * sin(a), 103 + u * sin(a) + v * cos(a))
                   for u, v in ((0, -3), (114, -3), (114, 18), (44, 18), (44, 3), (0, 3))], NAVY)
    d.ellipse((527, 93, 547, 113), GOLD)
    for i in range(67):
        x, y = i * 19, 278 + 28 * sin(i * .49)
        d.line((x, 347, x + 12, y), BLUE, 6)
        d.ellipse((x, y - 15, x + 24, y + 12), [WHITE, RED, GOLD][i % 3])
    print_frame(m, image, 3.43, .963)


def apple_poster(m):
    image = Image.new("RGB", (480, 640), "#FFDC83")
    d = ImageDraw.Draw(image)
    text(d, 240, 56, "O B S T H O F", 32, NAVY)
    text(d, 240, 139, "Frisch vom", 78, NAVY, "italic", 417)
    text(d, 240, 226, "Deich", 109, NAVY, "serif")
    d.ellipse((-87, 471, 589, 923), SEA)
    d.ellipse((85, 335, 275, 559), "#AF3726")
    d.ellipse((168, 320, 392, 554), RED)
    d.ellipse((97, 335, 297, 514), RED)
    d.arc((111, 363, 226, 493), 184, 268, CREAM, width=17)
    d.line((226, 368, 279, 277), NAVY, 14)
    d.ellipse((141, 277, 247, 328), "#438247")
    text(d, 240, 600, "L I N D E N H O L M", 29, WHITE)
    print_frame(m, image, .809, 1.057)


def coffee_poster(m):
    image = Image.new("RGB", (480, 640), NAVY)
    d = ImageDraw.Draw(image)
    text(d, 240, 68, "R Ö S T E R E I", 33, GOLD)
    text(d, 240, 163, "Kai N° 7", 98, WHITE, "italic", 424)
    d.ellipse((68, 219, 391, 541), RED)
    d.ellipse((286, 355, 410, 459), outline=CREAM, width=18)
    d.rounded_rectangle((115, 348, 343, 489), radius=75, fill=CREAM)
    d.rectangle((115, 347, 343, 397), CREAM)
    d.rounded_rectangle((69, 482, 388, 499), radius=9, fill=GOLD)
    for x in (174, 231, 288):
        d.line([(x + sin(i / 13) * 11, 328 - i) for i in range(88)], CREAM, 9)
    waves(d, 144, 383, 171, SEA, 7, 9)
    text(d, 240, 589, "Hafenkaffee", 52, GOLD, "serif", 417)
    print_frame(m, image, .809, 1.057)
