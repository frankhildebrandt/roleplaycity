"""Hand-drawn printing plates for the market square and the high street."""
from math import sin

from press import Print, ROMAN, ITALIC, GROTESK, HEAVY

PAPER = "fff0cf"


def salon():
    wine, gold, cream, dark = "762d47", "b18a20", "e3d3ad", "32192b"
    p = Print(cream)
    p.shape(gold, 0, 0, 331, 0, 0, 394)
    p.oval("c89a42", 728, 87, 309)
    p.rect(dark, 0, 407, 960, 233)
    for x in range(-400, 1300, 134):
        for y in range(411, 691, 41):
            p.shape("482036", x, y, x+63, y-16, x+63, y+21, x, y+37)
            p.shape("572238", x+67, y-16, x+130, y, x+130, y+37, x+67, y+21)
    p.rect(gold, 0, 419, 960, 8)
    p.mark(5, 151, 110, 142, PAPER)
    p.label("TAKT", wine, GROTESK, 65, 224, 29, 136)
    p.label("No. 125", wine, ITALIC, 65, 268, 27, 204)
    # A two-tone longwing stepping across a brass threshold.
    p.shape(dark, 589, 0, 879, 0, 852, 189, 639, 142)
    p.shape("493044", 658, 0, 735, 0, 700, 153, 637, 131)
    p.shape(gold, 639, 140, 862, 167, 858, 190, 623, 156)
    p.oval(dark, 526, 405, 364, 13)
    p.shape(dark, 216, 379, 623, 229, 885, 262, 879, 331, 747, 340, 733, 312, 644,
            319, 537, 379, 433, 411, 253, 406, 216, 396)
    p.shape(wine, 214, 372, 227, 347, 251, 331, 369, 302, 470, 254, 591, 123, 635, 112,
            699, 144, 788, 165, 866, 146, 889, 208, 885, 273, 740, 284, 643, 290,
            555, 325, 454, 376, 365, 390, 258, 391, 219, 386)
    p.shape("ab4253", 220, 361, 263, 334, 384, 302, 467, 261, 624, 128, 673, 153,
            579, 272, 466, 308, 393, 313, 412, 344, 279, 361)
    p.shape(dark, 827, 160, 880, 156, 894, 219, 883, 271, 769, 275, 800, 241)
    p.line(cream, 5, 234, 376, 355, 376, 428, 369, 541, 316, 651, 277, 878, 262)
    p.line(dark, 9, 346, 307, 401, 326, 403, 371)
    for i in range(5):
        x, y = 486+i*22, 234-i*19
        p.line(dark, 9, x, y, x+62, y+19)
        p.oval(cream, x+62, y+19, 5)
    p.star(PAPER, 327, 315, 41)
    p.label("Fleetleder", cream, ROMAN, 480, 447, 100, 774, center=True)
    p.label("Vom Kontor aufs Parkett.", "f3c665", ITALIC, 480, 566, 36, 674, center=True)
    return p


def coffee():
    ink, copper = "183747", "bd5328"
    p = Print(copper)
    p.oval("ee893e", 627, 339, 348)
    p.shape(ink, 0, 400, 960, 480, 960, 640, 0, 640)
    for x, y in ((57, 346), (141, 309), (209, 364), (287, 292), (362, 331), (413, 360)):
        p.rect(ink, x, y, 56, 121)
        p.shape(ink, x, y, x+26, y-40, x+56, y)
        for i in range(3):
            p.rect("ec9843", x+9+i*14, y+10, 7, 17)
    p.oval("071e2b", 609, 548, 309, 43)
    p.oval(PAPER, 792, 378, 128, 102)
    p.oval(ink, 798, 377, 86, 67)
    p.oval("ee893e", 803, 368, 74, 56)
    p.oval(PAPER, 592, 498, 296, 50)
    p.oval(copper, 594, 489, 231, 30)
    sky = p.image.crop(p.coords((360, 77, 820, 285)))
    p.oval("eab17d", 594, 297, 223, 210)
    p.oval(PAPER, 621, 300, 184, 199)
    p.image.paste(sky, p.coords((360, 77)))
    for x, y, h in ((513, 219, 146), (609, 203, 67), (698, 196, 24)):
        p.shape(PAPER, x, 279, x-22, y, x-2, y-54, x+28, h+42, x+10, h, x+54, h+25,
                x+56, h+65, x+16, y, x+44, 248)
    p.oval(PAPER, 594, 285, 223, 46)
    p.oval(ink, 594, 289, 201, 31)
    p.oval("592b22", 617, 297, 159, 21)
    p.label("Tiedje", PAPER, ROMAN, 42, 48, 132, 405)
    p.label("KAFFEERÖSTEREI", PAPER, GROTESK, 48, 204, 29, 338)
    p.mark(6, 609, 405, 134, PAPER)
    p.label("Morgens um fünf.", PAPER, ITALIC, 49, 568, 40, 589)
    return p


def gelato():
    sea, rose, yellow = "04706e", "d54c5e", "ffd052"
    p = Print("68c6bc")
    p.rays("83d3bf", 694, 270, 930, 17)
    p.oval(yellow, 693, 269, 286)
    p.rect(sea, 0, 448, 960, 192)
    for i in range(17):
        p.oval(sea, i*60, 446, 32, 14)
    p.shape(PAPER, 35, 361, 153, 264, 242, 395, 96, 402)
    p.line(rose, 13, 133, 286, 130, 411)
    p.label("Friedas", rose, ITALIC, 45, 70, 108, 407, 9)
    p.label("Friedas", PAPER, ITALIC, 39, 62, 108, 407, 9)
    p.label("EIS", sea, HEAVY, 169, 209, 113, 251, 9)
    p.shape("b04c33", 550, 313, 848, 313, 640, 650)
    p.shape("f19338", 569, 308, 767, 344, 649, 624)
    for i in range(5):
        p.line(yellow, 7, 556+i*40, 334, 602+i*15, 461+i*31)
        p.line("9a4c26", 8, 582+i*10, 382+i*49, 768-i*26, 329+i*60)
    for x, y, color, shadow in ((717, 155, rose, "b62b44"), (600, 266, PAPER, "eea981"),
                                 (791, 288, "5da866", sea)):
        p.oval(shadow, x, y+12, 118)
        p.oval(color, x-7, y, 108)
        p.oval(PAPER, x-49, y-52, 23, 14)
    p.star(PAPER, 890, 108, 57)
    p.star(PAPER, 468, 394, 41)
    p.mark(7, 109, 543, 118, PAPER)
    p.label("Drei Kugeln!", PAPER, ROMAN, 190, 512, 64, 346)
    return p


def bakery():
    cocoa, gold = "592b22", "db8429"
    p = Print("f2bb5f")
    p.oval(PAPER, 241, 130, 194)
    p.rect(cocoa, 0, 312, 960, 328)
    for x, y in ((32, 234), (173, 268), (475, 230), (860, 191)):
        p.shape(cocoa, x, 329, x+15, y, x+29, y, x+56, 329)
        p.line(cocoa, 10, x+18, y, x+118, y-100, x+118, y-42)
        p.line(cocoa, 5, x+22, y, x-9, y-78, x+101, y-81)
    p.oval("341f27", 504, 409, 398, 26)
    p.oval(cocoa, 521, 267, 341, 136)
    p.oval(gold, 496, 257, 336, 145)
    p.oval("ffad3d", 460, 243, 294, 123)
    for x, y in ((320, 132), (440, 104), (570, 101), (692, 125)):
        p.shape(cocoa, x, y, x+35, y+28, x+47, y+85, x+27, y+140, x+44, y+181,
                x+3, y+145, x+8, y+66)
        p.shape(PAPER, x, y, x+26, y+37, x+24, y+77, x+9, y+128, x-15, y+75)
    for i in range(28):
        x = 285+(i*157)%432
        y = 305+19*sin(i*25)
        p.line(PAPER, 5, x, y, x+11, y-7)
    p.label("HAFENBROT", PAPER, HEAVY, 40, 458, 109, 713)
    p.mark(8, 858, 509, 123, PAPER)
    p.label("Aus dem Steinofen", "ffbd61", ITALIC, 47, 580, 35, 589)
    return p
