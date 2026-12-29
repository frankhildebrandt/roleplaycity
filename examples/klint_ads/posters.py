"""Four portrait campaigns for the street furniture and ticket halls of Klint."""

from math import cos, sin, tau

from examples.klint_ads.press import BOLD, DIN, ITALIC, SERIF, stock, type_at


def signal():
    ink, mint, red, vinyl = "#312f3d", "#c4d2ba", "#de5334", "#16161d"
    image, d = stock(mint)
    d.polygon([(0, 160), (640, 0), (640, 682), (0, 826)], red)
    for r in range(354, 96, -5):
        d.circle((204, 349), r, vinyl if r == 354 else None, ink, 2)
        for sweep in (23, 203):
            d.arc((204-r, 349-r, 204+r, 349+r), sweep, sweep + 27, "#53505d", 2)
    d.circle((204, 349), 95, red)
    d.circle((204, 349), 88, outline=vinyl, width=2)
    d.circle((204, 349), 8, mint)
    type_at(d, (204, 306), "SIDE   A", 18, vinyl)
    type_at(d, (204, 390), "33  1/3", 19, vinyl)
    d.line([(675, -13), (535, 327), (423, 440)], vinyl, 35)
    d.line([(665, -13), (525, 323), (413, 435)], mint, 18)
    d.polygon([(399, 398), (455, 441), (392, 529), (333, 486)], ink)
    d.line([(394, 410), (446, 451)], red, 10)
    d.circle((371, 481), 8, mint)
    d.rectangle((0, 708, 640, 960), ink)
    for i, h in enumerate((18, 38, 64, 40, 22)):
        d.rectangle((36+i*19, 810-h, 45+i*19, 810+h), red)
    type_at(d, (372, 816), "SIGNAL RECORDS", 89, mint, DIN)
    d.line((32, 887, 608, 887), mint, 2)
    type_at(d, (320, 919), "NEW & USED VINYL     /     PRESS LANE", 24, mint)
    return image


def morrow():
    wine, cream, bronze, bone = "#52292a", "#f2cc91", "#af6440", "#fae7bc"
    image, d = stock(wine)
    d.rectangle((21, 21, 619, 939), outline=bronze, width=2)
    type_at(d, (320, 126), "Morrow’s", 112, cream, ITALIC)
    type_at(d, (320, 221), "S U P P E R    C L U B", 23, bone)
    for r, c in ((202, bronze), (198, wine), (190, cream), (183, bronze),
                 (179, bone), (153, cream), (151, bronze), (147, wine)):
        d.circle((320, 506), r, c)
    for i in range(112):
        a = i*tau/112
        d.line([(320+r*cos(a), 506+r*sin(a)) for r in (157, 175)], bronze, 2)
    # A red wine glass in negative space, with engraved reflections and a turned stem.
    d.chord((239, 322, 401, 540), -30, 210, cream)
    d.chord((247, 328, 393, 531), -29, 209, wine)
    d.chord((251, 334, 389, 527), 3, 177, bronze)
    d.ellipse((251, 424, 388, 446), fill="#802f2e", outline=cream, width=3)
    d.arc((258, 334, 382, 521), 128, 196, bone, 6)
    d.polygon([(305, 532), (335, 532), (324, 559), (324, 613),
               (364, 623), (276, 623), (316, 613), (316, 559)], cream)
    for x in range(60, 106, 13):
        d.rounded_rectangle((x, 344, x+5, 433), 3, cream)
    d.polygon([(60, 424), (104, 424), (88, 461), (94, 683), (70, 683), (76, 461)], cream)
    d.polygon([(563, 340), (569, 681), (544, 681), (548, 517), (526, 513),
               (531, 430), (541, 377)], cream)
    type_at(d, (320, 795), "Dinner by the park", 47, cream, SERIF)
    type_at(d, (320, 878), "R A V E N M E R E   P A R K", 22, bone)
    return image


def langford():
    teal, gold, paper = "#18272b", "#d7b67f", "#eedab9"
    image, d = stock(teal)
    for x in range(-1300, 2000, 57):
        d.line((320, 650, x, 0), "#42605a", 2)
    d.circle((320, 327), 196, gold)
    for x, y, w in [(18, 413, 73), (622, 374, 73), (141, 321, 60), (499, 290, 67),
                    (221, 404, 51), (419, 416, 54), (320, 118, 85)]:
        d.line((x, y-80, x, y), gold, 3)
        for step in range(3):
            edge = w*(step+1)//3
            top = y + step*44
            d.rectangle((x-edge, top, x+edge, 678), teal, gold, 3)
            d.polygon([(x-edge, top), (x, top), (x, 678), (x-edge, 678)], "#37514e")
            for u in range(x-edge+6, x+edge-1, 10):
                d.line((u, top+7, u, 678), gold if u < x else "#59645b", 2)
    d.rectangle((0, 624, 640, 960), teal)
    for y in (624, 631, 919):
        d.line((27, y, 613, y), gold, 2)
    type_at(d, (320, 711), "LANGFORD", 83, paper, SERIF)
    type_at(d, (320, 796), "T R U S T", 49, gold, BOLD)
    type_at(d, (320, 879), "PRIVATE BANKING    /    CROWN POINT", 22, paper)
    return image


def vega():
    ink, gold, cream, rust = "#26373e", "#cba365", "#f6e5bb", "#a53d2d"
    image, d = stock(gold)
    for s in (0, 32, 64):
        d.line((0, 310+s, 640, 20+s), rust, 22)
    x, y = 410, 459
    for r, c, size in ((387, ink, 57), (375, "#485357", 3), (343, cream, 6), (328, ink, 16)):
        d.circle((x, y), r, outline=c, width=size)
    for i in range(36):
        a = i*tau/36
        b = a + (-1 if i % 2 else 1)*.86
        d.line((x+38*cos(b), y+38*sin(b), x+320*cos(a), y+320*sin(a)), ink, 4)
        d.line((x+302*cos(a), y+302*sin(a), x+320*cos(a), y+320*sin(a)), ink, 9)
    for radius, colour in ((56, ink), (49, cream), (38, ink), (22, gold), (14, ink)):
        d.circle((x, y), radius, colour)
    d.polygon([(0, 634), (640, 513), (640, 960), (0, 960)], ink)
    d.line((0, 635, 640, 514), cream, 7)
    type_at(d, (302, 727), "VEGA", 184, cream, "Arial Bold Italic")
    type_at(d, (320, 840), "C Y C L E   R E P A I R", 39, gold)
    type_at(d, (320, 913), "WHEEL BUILDING    /    SLATE ROW", 23, cream)
    return image
