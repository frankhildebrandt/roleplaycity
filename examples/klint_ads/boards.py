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


def thornvane():
    """A weathervane on a ridge, its arrow set against a low evening sun."""
    ochre, cream, umber, ember = "#5f4a1e", "#f1e2b8", "#2d2413", "#c8823a"
    image, d = stock(ochre, wide=True)
    d.circle((842, 236), 171, ember)
    for i, (rise, colour) in enumerate(((44, "#8a6a2c"), (25, "#4b3a18"), (0, umber))):
        ridge = [(x, 438 + 17*i - rise*sin(x/91 + i*1.7) - 9*sin(x/23 + i)) for x in range(560, 1160, 8)]
        d.polygon([(560, 504), *ridge, (1152, 504)], colour)
    d.polygon([(560, 0), (560, 504), (592, 504), (614, 0)], ochre)
    d.line((842, 172, 842, 452), cream, 13)
    d.rectangle((797, 426, 887, 440), cream)
    d.line((726, 186, 1004, 186), cream, 13)
    for x in (690, 730):
        for side in (-1, 1):
            d.line((x + 42, 186, x, 186 + side*46), cream, 13)
    d.polygon([(1033, 186), (974, 151), (988, 186), (974, 221)], cream)
    d.line((783, 296, 901, 296), cream, 7)
    for x in (783, 901):
        d.circle((x, 296), 10, cream)
    type_at(d, (303, 196), "Thornvane", 107, cream, SERIF)
    d.line((94, 274, 512, 274), ember, 4)
    type_at(d, (303, 327), "Bei jedem Wetter.", 43, cream, ITALIC)
    type_at(d, (303, 418), "17   C H A I N   S T R E E T", 21, "#dcc58d")
    return image


def tansy():
    """An ice cream soda with the house capsule leaning in the glass like a straw."""
    plum, yellow, cream, rose, syrup = "#472443", "#f5cb45", "#f3e9d8", "#e39a93", "#a8382c"
    image, d = stock(plum, wide=True)
    d.circle((868, 262), 218, "#5d3458")
    # Two thick strokes with round ends form the capsule. The glass covers its lower half.
    for a, b, colour in (((905, 246), (976, 134), cream), ((976, 134), (1026, 56), yellow)):
        d.line((*a, *b), colour, 78)
    d.circle((1026, 56), 39, yellow)
    d.line((984, 100, 1014, 53), "#fae39a", 11)
    d.polygon([(738, 208), (984, 208), (922, 424), (800, 424)], rose)
    d.polygon([(746, 236), (976, 236), (968, 264), (754, 264)], "#eeb6ac")
    for x, y, r in ((792, 196, 52), (930, 194, 50), (862, 176, 60)):
        d.circle((x, y), r, cream)
    d.polygon([(806, 156), (918, 156), (934, 192), (906, 184), (888, 212), (866, 186), (838, 206), (820, 182),
               (796, 194)], syrup)
    d.circle((846, 118), 25, "#c8202d")
    d.line([(848, 95), (838, 66), (812, 50)], "#8fb56a", 6)
    for x, y, r in ((812, 318, 9), (868, 294, 7), (902, 346, 10), (846, 376, 7), (884, 398, 5)):
        d.circle((x, y), r, outline="#f8dcd2", width=3)
    d.line((766, 226, 816, 408), "#f8dcd2", 7)
    d.rectangle((846, 424, 876, 458), cream)
    d.rounded_rectangle((790, 456, 932, 472), 8, cream)
    type_at(d, (316, 148), "Tansy Drugs", 92, yellow)
    d.line((70, 222, 562, 222), yellow, 4)
    type_at(d, (316, 284), "Erste Hilfe.", 56, cream)
    type_at(d, (316, 352), "Zweite Kugel.", 56, cream)
    type_at(d, (316, 436), "23   C I V I C   A V E N U E", 22, yellow)
    return image
