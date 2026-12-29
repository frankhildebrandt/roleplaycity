"""Prints from Lindenholm's fishing port and seaside businesses."""
from math import cos, sin, tau

from press import Print, ROMAN, ITALIC, GROTESK, HEAVY, CONDENSED

PAPER = "fff0cf"


def lighthouse(p, x, y, height, ink, light):
    w = height*.18
    p.shape(ink, x-w, y, x-w*.49, y-height, x+w*.49, y-height, x+w, y)
    p.shape(light, x-w*.87, y-height*.25, x-w*.68, y-height*.59,
            x+w*.68, y-height*.59, x+w*.87, y-height*.25)
    p.rect(ink, x-w*.9, y-height, w*1.8, w*.28)
    p.rect(ink, x-w*.43, y-height-w*.8, w*.86, w*.83)
    p.rect(light, x-w*.27, y-height-w*.67, w*.54, w*.49)
    p.shape(ink, x-w*.8, y-height-w*.77, x, y-height-w*1.37, x+w*.8, y-height-w*.77)


def optics():
    blue, brass, water = "183a50", "e58938", "367c8c"
    p = Print(blue)
    p.oval(brass, 629, 253, 310)
    p.rect(water, 0, 248, 960, 167)
    p.rect(blue, 0, 415, 960, 225)
    for i in range(41):
        x, y = 11+((i*167) % 941), 249+((i*34) % 161)
        p.rect(blue if i%2 else "b5d3c4", x, y, 42+i, 4)
    for x in (267, 687):
        p.oval("071e2b", x, 239, 191, 170)
        p.oval(brass, x, 239, 171, 152)
        p.oval(PAPER, x, 239, 162, 143)
        p.oval("badbd6", x, 239, 148, 127)
        p.shape(blue, x-146, 247, x+146, 247, x+127, 304, x+71, 351, x-64, 352, x-126, 308)
        p.rect(PAPER, x-113, 278, 177, 6)
        p.rect(water, x-64, 301, 172, 5)
    p.line("071e2b", 32, 431, 194, 477, 177, 522, 194)
    p.line("071e2b", 28, 48, 177, 102, 188)
    p.line("071e2b", 28, 841, 188, 902, 177)
    p.oval(brass, 224, 172, 48)
    p.shape(PAPER, 316, 153, 275, 228, 316, 228)
    p.shape(PAPER, 322, 184, 353, 230, 322, 230)
    p.shape(brass, 257, 232, 364, 232, 349, 258, 284, 258)
    lighthouse(p, 705, 248, 114, blue, brass)
    p.star(PAPER, 811, 117, 51)
    p.mark(1, 142, 526, 142, PAPER)
    p.label("Kaimetrik", PAPER, GROTESK, 247, 447, 101, 638)
    p.label("Die Kimm im Blick.", brass, ITALIC, 253, 569, 38, 530)
    return p


def velo():
    ink, orange = "103e46", "e65625"
    p = Print(PAPER)
    p.shape(orange, 0, 0, 591, 0, 212, 640, 0, 640)
    p.shape("fa9b3b", 610, 0, 648, 0, 269, 640, 231, 640)
    for i in range(3):
        p.line(ink, 7, 0, 336+i*22, 415-i*28, 336+i*22)
    for x in (382, 779):
        p.oval(ink, x, 444, 148)
        p.oval(PAPER, x, 444, 129)
        for i in range(14):
            a = tau*i/14
            p.line("76938a", 3, x, 444, x+129*cos(a), 444+129*sin(a))
        p.oval(ink, x, 444, 15)
    p.line(ink, 19, 382, 444, 555, 444, 703, 246, 508, 246, 382, 444)
    p.line(ink, 16, 555, 444, 488, 199)
    p.line(ink, 18, 455, 199, 542, 199)
    p.line(orange, 21, 779, 444, 675, 162, 760, 162, 783, 187, 769, 221, 735, 221)
    p.oval(ink, 555, 444, 42)
    p.line(orange, 7, 510, 392, 595, 485)
    p.line(ink, 13, 577, 485, 627, 485)
    p.mark(9, 112, 532, 137, PAPER)
    p.label("VELTEN", ink, HEAVY, 42, 37, 116, 503)
    p.label("Rennrad 68", PAPER, ITALIC, 48, 182, 45, 349)
    return p


def surf():
    navy, teal, coral = "073f55", "00bca3", "ff7446"
    p = Print("a3dbcc")
    p.oval(coral, 748, 170, 239)
    p.shape(navy, 0, 447, 273, 415, 507, 353, 652, 275, 777, 219, 892, 236, 960, 288, 960, 640, 0, 640)
    p.shape(teal, 0, 467, 350, 425, 568, 349, 746, 271, 647, 394, 784, 537,
            629, 504, 441, 457, 241, 487, 0, 494)
    for i in range(16):
        p.oval(PAPER, 540+i*29, 337-124*sin(i*.158), 8+i%4*4)
    p.shape(PAPER, 388, 492, 805, 362, 867, 361, 781, 412, 467, 490)
    p.line(coral, 6, 471, 478, 824, 375)
    p.oval(navy, 644, 99, 32)
    p.line(navy, 46, 639, 119, 581, 172, 543, 285)
    p.line(navy, 24, 461, 124, 586, 152, 764, 70)
    p.line(coral, 39, 545, 251, 517, 306, 619, 290)
    p.line(navy, 25, 508, 310, 483, 352, 555, 439)
    p.line(navy, 25, 621, 291, 702, 300, 679, 405)
    p.line(PAPER, 9, 629, 95, 675, 96)
    p.star(PAPER, 674, 95, 24)
    p.mark(3, 112, 116, 144, PAPER)
    p.label("Flutlauf", navy, GROTESK, 40, 227, 92, 384)
    p.label("Gegen die Gischt.", PAPER, ITALIC, 48, 532, 63, 802)
    return p


def catch():
    ink, red = "16394a", "db4726"
    p = Print(ink)
    p.oval(red, 622, 210, 341)
    p.shape("78b3aa", 0, 372, 273, 351, 651, 382, 960, 348, 960, 640, 0, 640)
    p.rect(ink, 0, 400, 960, 240)
    for x, y in ((27, 47), (218, 263), (528, 32), (914, 162)):
        p.line(PAPER, 7, x, y, x+29, y+14, x+57, y-2)
    p.shape(ink, 681, 208, 880, 78, 841, 198, 911, 301, 703, 268)
    p.shape(PAPER, 133, 201, 230, 110, 371, 84, 565, 105, 761, 232, 550, 313,
            303, 309, 168, 251)
    p.shape("78b3aa", 308, 110, 537, 130, 699, 221, 341, 210)
    p.line(ink, 12, 340, 94, 299, 203, 361, 309)
    p.oval(ink, 235, 182, 29)
    p.oval(PAPER, 226, 172, 10)
    p.line(ink, 10, 151, 221, 218, 238)
    for i in range(8):
        x = i*33
        p.line(ink, 9, 379+x, 162+i*7, 403+x, 204+i*4, 385+x, 246)
    p.mark(11, 117, 527, 130, PAPER)
    p.label("FISCH KÜHL", PAPER, CONDENSED, 223, 411, 166, 701)
    p.label("Westhafen   /   Südhafen", "ffc667", GROTESK, 230, 590, 27, 669)
    return p
