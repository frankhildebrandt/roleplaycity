"""A pocket map of Lindenholm, with a guest's route from the Oststrand to the cape."""

from math import cos, pi, sin

from PIL import Image, ImageDraw

import art
import paper
from palette import (CORAL, FOAM, GOLD, INK, MINT, NAVY, PETROL, PINE, RUST, SAND, SEA,
                     SHELL, WHITE)

# The cape, three harbours and coves are deliberately exaggerated at pocket scale.
COAST = [
    (359, 54), (377, 37), (394, 49), (407, 69), (442, 57), (465, 59), (452, 73),
    (488, 93), (517, 86), (514, 105), (485, 120), (509, 135), (536, 125), (539, 150),
    (524, 173), (541, 189), (545, 217), (569, 235), (547, 232), (540, 245), (518, 252),
    (512, 278), (536, 287), (550, 276), (563, 289), (529, 308), (537, 329), (518, 343),
    (484, 346), (470, 364), (492, 382), (470, 389), (459, 376), (439, 383), (441, 404),
    (422, 406), (421, 398), (394, 407), (361, 395), (351, 372), (313, 363), (303, 342),
    (325, 329), (308, 315), (269, 324), (257, 303), (290, 267), (267, 258), (272, 248),
    (255, 227), (271, 214), (267, 192), (277, 170), (261, 150), (273, 131), (255, 106),
    (285, 89), (296, 69), (321, 56), (345, 73),
]


def compass(d, x, y):
    for r in (32, 38):
        d.ellipse((x-r, y-r, x+r, y+r), outline=NAVY, width=2)
    for i in range(8):
        a = i*pi/4
        c, s = cos(a), sin(a)
        r = 51 if i % 2 == 0 else 29
        for side in (-1, 1):
            d.polygon([(x, y), (x+c*r, y+s*r), (x+8*c-side*7*s, y+8*s+side*7*c)],
                      (CORAL if i == 6 else NAVY) if side > 0 else WHITE)
    art.lettering(d, (x, y-62), "N", 19, NAVY)


def landscape(d):
    for width, ink in ((20, MINT), (12, FOAM), (7, WHITE), (4, SEA)):
        d.line(COAST + [COAST[0]], fill=ink, width=width, joint="curve")
    d.polygon(COAST, SHELL)
    d.polygon([(280, 114), (323, 79), (343, 93), (383, 76), (426, 108), (468, 111),
               (445, 149), (469, 167), (414, 213), (358, 208), (309, 225), (287, 196),
               (313, 161)], "#B4CA91")
    d.polygon([(314, 308), (400, 296), (502, 309), (514, 334), (457, 348), (397, 379),
               (353, 357)], "#D3D69B")
    d.polygon([(466, 185), (479, 178), (498, 193), (492, 202), (503, 211), (483, 208),
               (473, 199)], SEA)
    for x, y in ((306, 141), (325, 129), (347, 142), (371, 119), (399, 153), (336, 160)):
        d.polygon([(x-13, y), (x, y-21), (x+16, y)], PINE)
        d.polygon([(x-7, y-9), (x, y-21), (x+9, y-9), (x, y-13)], WHITE)
    for x, y in ((296, 179), (309, 189), (323, 185), (435, 149), (450, 138), (462, 148)):
        d.polygon([(x-6, y), (x, y-16), (x+6, y)], PINE)
    for path in ([(270, 250), (328, 239), (409, 273), (489, 251), (537, 207)],
                 [(409, 273), (414, 312), (397, 342), (432, 399)],
                 [(410, 273), (434, 221), (399, 192), (377, 137), (391, 77), (377, 52)]):
        d.line(path, fill=SAND, width=6, joint="curve")
        d.line(path, fill=WHITE, width=3, joint="curve")
    d.line([(537, 207), (507, 222), (457, 198), (398, 192), (378, 137), (392, 78),
            (377, 52)], fill=CORAL, width=4, joint="curve")


def chart():
    image = Image.new("RGB", (816, 456), "#90CCC6")
    d = ImageDraw.Draw(image)
    for x in range(24, 800, 48):
        d.line((x, 18, x, 438), fill="#A4D6CB")
    for y in range(36, 436, 48):
        d.line((18, y, 798, y), fill="#A4D6CB")
    landscape(d)
    compass(d, 715, 106)
    for x, y, name, dx, dy in ((377, 52, "Nordkap", 54, -19), (537, 207, "Oststrand", 64, -10),
                                (457, 198, "Silbersee", 14, -29), (410, 273, "Lindenkai", -9, 21),
                                (270, 250, "Westhafen", -69, -14), (432, 399, "Südhafen", 72, 9)):
        d.ellipse((x-6, y-6, x+6, y+6), NAVY, WHITE, 2)
        art.lettering(d, (x+dx, y+dy), name, 20, INK, stroke_width=2, stroke_fill=WHITE)
    for i in range(10):
        d.line((252-i*15, 264, 245-i*15, 264), fill=PETROL, width=3)
    d.polygon([(92, 264), (106, 259), (106, 269)], PETROL)
    art.lettering(d, (90, 240), "Sandö", 19, NAVY, "name")
    d.rounded_rectangle((24, 29, 229, 134), 9, PETROL, WHITE, 3)
    art.lettering(d, (126, 67), "Lindenholm", 34, WHITE, "name", width=189)
    art.lettering(d, (126, 106), "K Ü S T E N W E G E", 17, GOLD, width=182)
    for x, y, r in ((537, 207, 16), (377, 52, 14)):
        d.arc((x-r-4, y-r, x+r+6, y+r), 31, 372, fill=RUST, width=3)
    d.ellipse((62, 314, 157, 409), fill=GOLD)
    art.plover(d, 113, 366, .67)
    d.line((56, 410, 166, 410), fill=SEA, width=3)
    for x, y in ((638, 302), (655, 335), (702, 343), (669, 372), (595, 279)):
        d.line([(x+i, y+2*sin(i*.36)) for i in range(34)], fill=FOAM, width=3)
    d.polygon([(637, 318), (732, 318), (714, 331), (661, 331)], NAVY)
    d.polygon([(680, 235), (680, 313), (641, 313)], WHITE)
    d.polygon([(686, 249), (728, 313), (686, 313)], CORAL)
    d.rectangle((6, 6, 809, 449), outline=SHELL, width=11)
    d.rectangle((12, 12, 803, 443), outline=PETROL, width=2)
    d = ImageDraw.Draw(image, "RGBA")
    paper.glass_ring(d, 723, 383, 85)
    for x in (204, 408, 612):
        d.line((x-2, 0, x-2, 455), fill=(99, 69, 40, 58), width=3)
        d.line((x+1, 0, x+1, 455), fill=(255, 246, 212, 161), width=3)
    d.line((0, 228, 815, 228), fill=(255, 244, 211, 121), width=3)
    return paper.rubbed(image, 61)


def folded(m):
    """Keep the ink continuous over four accordion panels and the worn cross fold."""
    folds = [(-.136, .0015), (-.068, .022), (0, .0015), (.068, .016), (.136, .0015)]
    creases = [(-.136, .0015), (-.127, .003), (-.072, .019), (-.068, .022), (-.064, .019),
               (-.009, .003), (0, .0015), (.006, .002), (.068, .016), (.128, .0015), (.136, .004)]
    rows = [(-.076, .002), (-.069, 0), (-.012, .001), (0, .004), (.007, .001), (.076, 0)]
    paper.spread(m, chart, creases, rows, 0, edge=SAND)
    paper.spread(m, chart, folds, [(-.076, 0), (0, .004), (.076, 0)], 1, edge=SAND)
    paper.spread(m, chart, folds, [(-.076, 0), (.076, 0)], 2, edge=SAND)
