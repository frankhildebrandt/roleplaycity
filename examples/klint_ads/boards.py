"""Landscape illustrations for waterfront and shopping district billboards."""

from math import sin

from examples.klint_ads.press import ITALIC, SERIF, stock, type_at


def mercer():
    navy, sand, clay, mist = "#193143", "#f0cd91", "#bb5b3b", "#76918e"
    image, d = stock(navy, wide=True)
    d.circle((886, 265), 229, sand)
    for x, y in ((630, 242), (690, 145), (1010, 187), (1136, 124)):
        d.line([(x, 358), (x, y), (x-106, y-44)], mist, 9)
        d.line([(x-85, y-37), (x, y-57), (x+32, y+5), (x-85, y-37), (x-85, y+65)], mist, 3)
        d.line([(x-32, 358), (x, y), (x+32, 358)], mist, 6)
    d.rectangle((598, 351, 1152, 504), navy)
    d.polygon([(671, 283), (1060, 259), (1034, 366), (737, 378)], navy)
    d.line([(692, 306), (923, 299), (1054, 280)], clay, 9)
    d.rectangle((799, 216, 976, 278), navy)
    d.rectangle((906, 140, 951, 228), navy)
    d.rectangle((906, 155, 951, 177), clay)
    d.rectangle((747, 182, 881, 276), navy)
    d.rectangle((730, 169, 895, 184), navy)
    d.line([(815, 185), (815, 57)], navy, 6)
    d.line([(784, 99), (845, 99)], navy, 6)
    d.line([(747, 169), (815, 73), (885, 169)], navy, 2)
    for x in range(755, 875, 25):
        d.rectangle((x, 192, x+17, 213), mist)
        d.line((x, 191, x+17, 191), sand, 3)
    for x in range(768, 1040, 56):
        d.circle((x, 300), 22, navy, mist, 2)
        d.circle((x, 300), 12, outline=mist, width=3)
    for i in range(8):
        d.line([(x, 362 + 17*i + 8*sin(x/21+i)) for x in range(585+16*i, 1152)],
               (mist, sand, mist, "#385869")[i % 4], 5)
    for flip in (-1, 1):
        d.line((300-52*flip, 46, 300+52*flip, 146), sand, 5)
        d.polygon([(300+52*flip, 157), (300+15*flip, 120), (300+18*flip, 106),
                   (300+32*flip, 105), (300+66*flip, 143)], sand)
    type_at(d, (300, 228), "MERCER", 105, sand, SERIF)
    type_at(d, (300, 324), "M A R I N E", 60, sand, SERIF)
    type_at(d, (300, 422), "TOWAGE   &   SALVAGE      /      MIST WHARF", 22, "#f5e1c4")
    return image


def cutler():
    coal, gold, wool, lining = "#20262b", "#d4b583", "#40474b", "#161c21"
    image, d = stock(coal, wide=True)
    # Pinstripes change direction at the seams of the jacket.
    for x in range(732, 1260, 14):
        d.line((x, 0, x-114, 504), "#464849", 2)
    d.polygon([(709, 0), (1110, 0), (921, 477)], "#eddfc9")
    d.polygon([(843, 0), (993, 0), (942, 97), (968, 377), (912, 489),
               (863, 353), (898, 97)], "#763f3c")
    for y in range(137, 402, 36):
        d.line((889-(y-137)/10, y, 942+(y-104)/11, y-33), "#bb8b6d", 5)
    for sign in (-1, 1):
        def cloth(points, colour):
            d.polygon([(920+sign*x, y) for x, y in points], colour)
        cloth([(32, 0), (160, 0), (91, 157)], "#b9ad9c")
        cloth([(36, 0), (160, 0), (92, 132)], "#f3e7d2")
        cloth([(0, 490), (120, 0), (225, 0), (143, 101), (246, 78), (11, 504)], lining)
        cloth([(3, 465), (135, 0), (213, 0), (131, 109), (227, 91), (3, 501)], wool)
        for x in range(106, 192, 10):
            start = 119 if x < 128 else 106
            d.line((920+sign*x, start, 920+sign*7, 485), "#54595a", 1)
        d.line((920+sign*216, 100, 920+sign*10, 479), "#8f8d80", 2)
    d.line((1065, 177, 1086, 136), gold, 6)
    d.line((55, 87, 597, 87), gold, 2)
    d.line((55, 418, 597, 418), gold, 2)
    type_at(d, (327, 159), "M A D E   T O   M E A S U R E", 22, gold)
    type_at(d, (325, 245), "Cutler & Pike", 84, "#f0ddba", SERIF)
    type_at(d, (327, 348), "Ravenmere Park", 41, gold, ITALIC)
    return image
