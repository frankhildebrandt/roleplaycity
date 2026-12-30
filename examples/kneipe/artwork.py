"""Original wall art, score slate and woven compass motif."""

from math import cos, sin, tau
from random import Random

from PIL import Image, ImageDraw, ImageColor

from brand import CREAM, GOLD, INK, MINT, NAVY, RED, badge, fascia, label, regulars, star, text, waves


def menu():
    image = Image.new("RGB", (960, 600), INK)
    d = ImageDraw.Draw(image)
    d.rectangle((15, 15, 944, 584), outline=GOLD, width=4)
    d.rectangle((25, 25, 934, 574), outline="#996E42", width=2)
    for x in (100, 860):
        star(d, x, 94, 23)
        waves(d, x - 45, 135, 90, 4, MINT, 3)
    text(d, 480, 108, "Kuttermond", 91, CREAM, "script", width=627)
    text(d, 480, 192, "F R I S C H   V O M   F A S S", 32, GOLD, "sans")
    for j, (name, desc, price) in enumerate((
        ("Kaigold", "Kellerbier", "3,80"),
        ("Roter Priel", "Dunkles", "4,20"),
        ("Sanddorn", "Limonade", "3,20"),
    )):
        y = 273 + j * 84
        text(d, 81, y, name, 47, CREAM, "slab", "lm", 339)
        text(d, 467, y, desc, 46, MINT, "script", "lm", 220)
        text(d, 875, y, price, 49, CREAM, "slab", "rm")
        d.line((79, y + 42, 881, y + 42), fill="#497073", width=2)
    text(d, 480, 531, "L I N D E N H O L M    •    0,3 l", 29, GOLD, "sans")
    return image


def darts():
    board = Image.new("RGB", (736, 736), INK)
    d = ImageDraw.Draw(board)
    order = [20, 1, 18, 4, 13, 6, 10, 15, 2, 17, 3, 19, 7, 16, 8, 11, 14, 9, 12, 5]
    for i, number in enumerate(order):
        a = i * 18
        text(d, 368 + sin(tau * i / 20) * 322, 368 - cos(tau * i / 20) * 322, str(number), 46, CREAM, "sans")
        main = CREAM if i % 2 else INK
        band = "#11886B" if i % 2 else "#D53B33"
        for r, color in ((279, band), (265, main), (175, band), (161, main)):
            box = (368 - r, 368 - r, 368 + r, 368 + r)
            d.pieslice(box, a - 99, a - 81, color, outline="#B99F77", width=2)
    for r, color in ((26, "#11886B"), (11, "#D53B33")):
        d.ellipse((368 - r, 368 - r, 368 + r, 368 + r), color, outline=CREAM, width=2)
    return board


def chalk():
    board = Image.new("RGB", (288, 468), "#20373A")
    d = ImageDraw.Draw(board)
    text(d, 144, 46, "301", 64, GOLD, "script")
    d.line((144, 89, 144, 445), fill=CREAM, width=3)
    d.line((16, 147, 272, 147), fill=CREAM, width=3)
    for x, name, scores in ((76, "Mia", (241, 196, 146, 96, 56)), (212, "Jan", (261, 188, 144, 104, 72))):
        text(d, x, 112, name, 41, MINT, "script")
        for j, score in enumerate(scores):
            y = 183 + 54 * j
            text(d, x, y, str(score), 42, CREAM, "script")
            if j < 4:
                d.line((x - 42, y + 13, x + 42, y - 10), fill=CREAM, width=3)
    return board


def coast():
    image = Image.new("RGB", (832, 512), "#F09160")
    d = ImageDraw.Draw(image)
    for y in range(275):
        t = y / 275
        d.line((0, y, 832, y), fill=(int(100 + 145 * t), int(83 + 64 * t), int(121 - 30 * t)))
    d.ellipse((385, 50, 612, 277), fill="#FFDF87")
    d.polygon([(0, 243), (144, 215), (202, 233), (288, 228), (383, 269),
               (832, 261), (832, 512), (0, 512)], fill="#424C65")
    d.rectangle((0, 269, 831, 511), fill="#287383")
    for i in range(39):
        x, y = 438 + int(50 * sin(i * 1.41)), 279 + i * 6
        d.line((x, y, x + 153 - i * 3, y), fill=GOLD if i % 3 else CREAM, width=4)
        d.line(((i * 97) % 810, y, (i * 97) % 810 + 47, y), fill=MINT, width=3)
    for s in (-1, 1):
        d.polygon([(190, 82), (190, 120), (190 + s * 184, 140)], fill="#FFDA90")
    d.polygon([(0, 368), (134, 308), (218, 310), (346, 381), (0, 460)], fill=NAVY)
    d.polygon([(133, 321), (174, 137), (208, 137), (238, 321)], fill=CREAM)
    for x, y, w in ((162, 181, 59), (147, 252, 84)):
        d.polygon([(x, y), (x + w, y), (x + w + 5, y + 29), (x - 6, y + 29)], fill="#CC4836")
    d.rectangle((155, 117, 226, 137), fill=INK)
    d.rectangle((166, 86, 215, 117), fill=GOLD, outline=INK, width=5)
    d.polygon([(150, 87), (190, 51), (232, 87)], fill=INK)
    for y in (157, 227, 299):
        d.rectangle((184, y - 8, 198, y + 9), fill=INK)
    d.polygon([(578, 319), (775, 319), (731, 351), (615, 351)], fill=NAVY)
    d.polygon([(672, 310), (672, 145), (592, 310)], fill=RED)
    d.polygon([(683, 310), (683, 185), (752, 310)], fill=CREAM)
    for x, y in ((321, 111), (371, 81), (389, 135), (573, 98)):
        d.line((x - 18, y - 6, x, y + 2, x + 18, y - 7), fill=NAVY, width=4)
    d.rectangle((0, 418, 832, 512), fill=NAVY)
    text(d, 416, 461, "L I N D E N H O L M", 52, CREAM, "condensed")
    return image


def rug():
    image = Image.new("RGB", (736, 512), "#913C32")
    d = ImageDraw.Draw(image)
    for margin, color, width in ((6, INK, 9), (20, GOLD, 4), (30, NAVY, 33), (49, MINT, 4), (65, CREAM, 3)):
        d.rectangle((margin, margin, 735 - margin, 511 - margin), outline=color, width=width)
    for x in range(36, 710, 32):
        for y in (37, 474):
            star(d, x, y, 10, CREAM)
    for x in (139, 368, 597):
        y = 256
        r = 171 if x == 368 else 82
        for radius, color in ((r, NAVY), (.9 * r, MINT), (.84 * r, NAVY)):
            d.ellipse((x - radius, y - radius, x + radius, y + radius), fill=color)
        for i in range(8):
            a = tau * i / 8
            tip = (x + cos(a) * r * (.73 if i % 2 else .98), y + sin(a) * r * (.73 if i % 2 else .98))
            for s, color in ((1, CREAM), (-1, GOLD)):
                base = (x + cos(a + .52 * s) * r * .35, y + sin(a + .52 * s) * r * .35)
                d.polygon([(x, y), tip, base], fill=color)
        d.ellipse((x - 12, y - 12, x + 12, y + 12), fill=RED, outline=GOLD, width=3)
    return image


def bottle_wrap(flavour, paper, glass):
    """Bake the paper label and neck band into a cylindrical glass finish."""
    image = Image.new("RGB", (432, 424))
    d = ImageDraw.Draw(image)
    for x in range(image.width):
        angle = tau * x / image.width
        gain = .87 + .21 * cos(2 * angle) + .36 * cos(3 * angle + .7) ** 16
        colour = tuple(round(v * gain) for v in ImageColor.getrgb(glass))
        d.line((x, 0, x, 423), colour)
    for y, h, ink in ((0, 9, INK), (23, 40, paper), (24, 4, GOLD), (56, 4, GOLD),
                      (67, 2, GOLD), (395, 4, paper), (411, 13, INK)):
        d.rectangle((0, y, 431, y + h - 1), ink)
    for x in range(24, 432, 48):
        star(d, x, 42, 10)
    image.paste(label(flavour, paper), (136, 186))
    for x, width in ((105, 3), (112, 1), (307, 2)):
        d.rounded_rectangle((x, 169, x + width, 373), width, "#E4BA82")
    return image


def foam():
    image = Image.new("RGB", (96, 96), "#FFF1CD")
    d = ImageDraw.Draw(image)
    rng = Random(87)
    for _ in range(180):
        x, y = rng.randrange(96), rng.randrange(96)
        r = rng.choice((1, 1, 2, 3))
        d.ellipse((x - r, y - r, x + r, y + r), "#FFFAE3", "#EED6A6")
    return image


PRINTS = {
    "foam": foam,
    "badge": badge, "stamp": lambda: badge().resize((128, 128)), "title": fascia,
    "beer": lambda: bottle_wrap("KAIGOLD", NAVY, "#A54717"), "soda": lambda: bottle_wrap("SANDDORN", "#802834", "#23785A"),
    "dark": lambda: bottle_wrap("ROTER PRIEL", "#114C4A", "#63281B"),
    "menu": menu, "darts": darts, "slate": chalk, "seascape": coast, "rug": rug, "reserve": regulars,
}
