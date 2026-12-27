"""Printed island chart and the small graphics seen from the seated camera."""

from functools import lru_cache

from PIL import Image, ImageDraw

from printshop import BLUE, GOLD, INK, MINT, NAVY, SEA, SNOW, label, mark


@lru_cache
def chart():
    image = Image.new("RGB", (1024, 640), "#9bd8dc")
    d = ImageDraw.Draw(image)
    for x in range(0, 770, 64):
        d.line((x, 0, x, 640), fill="#aee1df", width=2)
    for y in range(0, 640, 64):
        d.line((0, y, 770, y), fill="#aee1df", width=2)
    island = [(333, 72), (408, 133), (482, 100), (546, 147), (512, 199), (609, 210),
              (626, 269), (708, 309), (632, 358), (682, 421), (623, 465), (614, 523),
              (490, 547), (411, 602), (296, 541), (203, 564), (112, 486), (162, 411),
              (65, 364), (130, 324), (100, 235), (215, 187), (242, 109)]
    d.polygon(island, "#ece5bb", outline=SNOW, width=8)
    d.polygon(((140, 271), (134, 241), (234, 183), (254, 113), (333, 96), (398, 164),
               (454, 173), (395, 262), (240, 304)), "#9ab583")
    d.polygon(((257, 453), (324, 513), (218, 530), (159, 493), (193, 434)), "#a8c77d")
    d.ellipse((469, 235, 567, 282), fill="#64b4c6")
    for x, y in ((225, 214), (268, 166), (319, 202)):
        d.polygon(((x-25, y+5), (x, y-28), (x+32, y+5)), "#648877")
        d.polygon(((x-9, y-16), (x, y-28), (x+12, y-16)), SNOW)
    for i in range(4):
        for j in range(3):
            x, y = 321+39*i, 368+31*j
            d.rectangle((x, y, x+29, y+21), "#dfa975")
    for route in ((335, 98, 362, 176, 401, 235, 428, 302, 388, 374, 389, 454, 443, 560),
                  (101, 356, 194, 343, 304, 371, 389, 410, 476, 386, 637, 360),
                  (208, 493, 269, 418, 304, 371, 339, 318, 428, 302, 513, 319, 594, 265)):
        d.line(route, fill="#cf9c64", width=11, joint="curve")
        d.line(route, fill=SNOW, width=6, joint="curve")
    for x, y, name in ((380, 97, "Nordkap"), (502, 217, "Silbersee"), (172, 390, "Westhafen"),
                       (389, 472, "Altstadt"), (550, 546, "Südhafen")):
        label(d, (x, y), name, 23, NAVY)
    d.polygon(((68, 109), (87, 47), (106, 109), (87, 95)), NAVY)
    label(d, (87, 28), "N", 21, NAVY)
    d.rectangle((756, 0, 1024, 640), NAVY)
    mark(d, 889, 98, 71)
    label(d, (890, 208), "LINDENHOLM", 39, width=230)
    label(d, (890, 255), "Revierkarte", 33, MINT)
    stops = ((404, 401, "01", "Lotsentor"), (435, 303, "02", "Deichwinkel"), (570, 368, "03", "Möwenpier"))
    for i, (x, y, num, text) in enumerate(stops):
        tint = (BLUE, "#28867b", "#df653b")[i]
        for u, v in ((x, y), (805, 340+i*80)):
            d.ellipse((u-24, v-24, u+24, v+24), tint, outline=SNOW, width=3)
            label(d, (u, v), num, 22)
        label(d, (845, 340+i*80), text, 28, SNOW, "lm", width=156)
    d.rectangle((756, 593, 1023, 639), GOLD)
    label(d, (890, 616), "SCHEMA   /   LH", 22, NAVY)
    return image


@lru_cache
def screen():
    image = Image.new("RGB", (512, 300), "#d8edf0")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 65), NAVY)
    mark(d, 36, 34, 24)
    label(d, (75, 35), "Wachbuch", 36, anchor="lm")
    label(d, (478, 35), "LINDENHOLM", 18, MINT, "rm")
    for i, (topic, state) in enumerate((("Schlüsselbund", "Fundbüro"), ("Schulweg", "Streife"),
                                          ("Hafenfest", "Planung"))):
        y = 106+i*70
        d.rounded_rectangle((14, y-26, 497, y+26), 6, SNOW)
        d.ellipse((34, y-11, 56, y+11), (GOLD, SEA, BLUE)[i])
        label(d, (80, y), topic, 23, NAVY, "lm")
        label(d, (472, y), state, 21, BLUE, "rm")
    return image


@lru_cache
def keys():
    image = Image.new("RGB", (448, 144), "#768c95")
    d = ImageDraw.Draw(image)
    for i in range(5):
        for j in range(14):
            colour = "#157288" if j == 13 and i == 2 else INK
            d.rounded_rectangle((j*32+2, i*28+2, j*32+30, i*28+26), 3, colour)
            d.line((j*32+8, i*28+10, j*32+16, i*28+10), "#a7bdc6", 3)
    d.rounded_rectangle((100, 114, 322, 138), 4, NAVY)
    return image


@lru_cache
def report():
    image = Image.new("RGB", (256, 352), SNOW)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 255, 66), NAVY)
    mark(d, 33, 32, 24)
    label(d, (70, 32), "FUNDAMT", 31, anchor="lm")
    label(d, (21, 94), "Lindenholm  /  LH-24", 20, BLUE, "lm")
    for y in range(124, 315, 25):
        d.line((22, y, 235, y), "#769ca5", width=2)
        d.line((22, y+8, 63, y+8), "#d0d5c6", width=3)
    d.ellipse((148, 222, 226, 300), outline="#d96447", width=5)
    label(d, (187, 260), "LH", 31, "#d96447")
    return image


@lru_cache
def channel():
    image = Image.new("RGB", (224, 96), MINT)
    d = ImageDraw.Draw(image)
    label(d, (12, 49), "LH  03", 54, NAVY, "lm", width=132)
    for i in range(4):
        d.rectangle((164+12*i, 56-13*i, 171+12*i, 75), NAVY)
    return image


@lru_cache
def notices():
    image = Image.new("RGB", (832, 496), "#b87f4c")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 832, 83), NAVY)
    label(d, (33, 40), "Rund um den Kai", 51, SNOW, "lm")
    label(d, (798, 40), "L I N D E N H O L M", 26, GOLD, "rm")
    for x, y, w, h, c in ((28, 122, 251, 335, SNOW), (305, 143, 226, 284, "#ffda8d"),
                          (553, 107, 249, 352, "#c8eddf")):
        d.rectangle((x+5, y+5, x+w+5, y+h+5), "#754927")
        d.rectangle((x, y, x+w, y+h), c)
        d.ellipse((x+w/2-9, y+5, x+w/2+9, y+23), fill="#c64635")
    label(d, (154, 196), "Radtreff", 49, BLUE)
    for x in (94, 210):
        d.ellipse((x-39, 279, x+39, 357), outline=INK, width=6)
    d.line(((94, 318), (122, 259), (147, 318), (94, 318), (122, 259),
            (194, 257), (147, 318), (194, 257), (210, 318)), fill=SEA, width=7)
    d.line((102, 254, 135, 254), INK, 8)
    d.line(((194, 257), (187, 236), (206, 236)), INK, 7)
    label(d, (154, 403), "Sa, 10 Uhr", 34, NAVY)
    label(d, (417, 216), "Gefunden?", 38, NAVY)
    d.ellipse((350, 258, 413, 321), outline=BLUE, width=14)
    d.line(((408, 295), (483, 295), (483, 319)), BLUE, 14)
    d.line((457, 296, 457, 313), BLUE, 11)
    label(d, (417, 374), "Zum Empfang", 30, NAVY)
    label(d, (677, 175), "HAFENFEST", 36, SEA)
    d.ellipse((649, 215, 748, 314), "#fa996b")
    d.polygon(((593, 331), (666, 222), (666, 331)), NAVY)
    d.polygon(((678, 247), (755, 331), (678, 331)), SNOW)
    d.polygon(((581, 340), (777, 340), (731, 381), (610, 381)), SEA)
    label(d, (677, 415), "Möwenpier", 31, INK)
    return image
