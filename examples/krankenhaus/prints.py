"""Hand-drawn artwork for the actual UV prints on the clinical props."""

from math import cos, exp, sin, tau

from PIL import Image, ImageDraw

from signs import MILK, MINT, NAVY, SEA, SUN, heart, label


def vitals(place="LINDENHOLM", heartbeat="EKG"):
    image = Image.new("RGB", (576, 336), "#101e2b")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 575, 40), "#22394b")
    label(d, (15, 20), f"{place}    /    MONITOR", 19, MILK, "lm")
    label(d, (557, 20), "10:09", 22, MILK, "rm")
    for x in range(15, 414, 18):
        d.line((x, 50, x, 326), "#1c3542")
    for y in range(50, 327, 18):
        d.line((15, y, 412, y), "#1c3542")
    for i, (name, value, colour) in enumerate([(heartbeat, "72", "#8ef793"), ("SpO2", "98", "#61e1ff"),
                                               ("RESP", "16", SUN)]):
        y = 97 + i * 95
        label(d, (428, y - 25), name, 18, colour, "lm")
        label(d, (556, y + 6), value, 64, colour, "rm")
        path = []
        for x in range(392):
            t = (x % 97) / 97
            if i == 0:
                v = sum(h * exp(-((t - a) / b)**2) for a, b, h in (
                    (.18, .06, .17), (.35, .03, -.29), (.4, .024, 1.15), (.45, .035, -.6), (.68, .09, .28)))
            elif i == 1:
                v = .85 * exp(-((t - .31) / .16)**2) + .43 * exp(-((t - .62) / .18)**2) - .35
            else:
                v = .58 * sin(tau * x / 183) + .095 * sin(tau * x / 91.5)
            path.append((x + 16, y - v * 34))
        d.line(path, colour, width=4, joint="curve")
    return image


def reception(name="Klinik Lindenholm", title="Anmeldung", mark=heart):
    image = Image.new("RGB", (512, 288), "#e8f3ee")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 55), SEA)
    mark(d, 32, 27, 21)
    label(d, (70, 28), name, 26, MILK, "lm")
    label(d, (26, 91), title, 24, NAVY, "lm")
    for i in range(4):
        y = 119 + i * 38
        d.rounded_rectangle((24, y, 485, y + 29), radius=6, fill="#ffffff")
        d.ellipse((35, y + 7, 50, y + 22), MINT if i != 1 else SUN)
        d.rectangle((69, y + 10, [204, 179, 123, 156][i], y + 18), "#a5c7c7")
        d.rectangle((287, y + 10, 438, y + 18), "#d0e5e3")
    return image


def appointment():
    """A blank pocket card in the same colours as the intake form."""
    image = Image.new("RGB", (340, 216), MILK)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 339, 63), SEA)
    heart(d, 46, 32, 23)
    label(d, (96, 32), "Ihr Termin", 37, MILK, "lm")
    for y, title in ((84, "Datum"), (115, "Uhrzeit")):
        label(d, (20, y), title, 20, NAVY, "lm")
        d.line((112, y + 9, 316, y + 9), "#79a7a5", 2)
    d.rectangle((0, 150, 339, 215), MINT)
    return image


def tissues():
    """Share one sheet between the embossed paper and the wraparound sunset."""
    sleeve = Image.new("RGB", (3072, 256), "#b3ded1")
    d = ImageDraw.Draw(sleeve)
    d.ellipse((2448, 32, 2576, 160), SUN)
    for y, phase, colour in ((31, 0, MINT), (40, 2, "#41aba4"), (51, 4, SEA)):
        wave = [(x, 4 * y + 24 * sin(tau * x / 768 + phase)) for x in range(3073)]
        d.polygon([(0, 256), *wave, (3072, 256)], colour)
    for x, y in ((2272, 72), (2364, 48)):
        d.line(((x - 24, y), (x, y + 12), (x + 24, y)), SEA, 8, joint="curve")
    image = Image.new("RGB", (768, 256), "#fffdf4")
    image.paste(sleeve.resize((768, 64), Image.Resampling.LANCZOS), (0, 192))
    d = ImageDraw.Draw(image)
    for x in range(8, 768, 16):
        for row in (15, 21):
            y = row + 3 * sin(tau * x / 128)
            d.ellipse((x - 3, y - 1, x + 3, y + 1), "#d8e6e5")
    return image


def quay():
    """A small screen print of two sailboats off the red beacon."""
    image = Image.new("RGB", (768, 480), "#a1d9d4")
    d = ImageDraw.Draw(image)
    d.ellipse((439, 50, 622, 233), "#ffdf8d")
    d.polygon([(0, 198), (91, 188), (258, 231), (335, 234), (490, 269), (768, 221),
               (768, 481), (0, 481)], "#519c9d")
    d.rectangle((0, 267, 768, 479), "#2c7d8a")
    d.polygon([(0, 366), (120, 326), (229, 333), (333, 408), (701, 490), (0, 490)], "#f1bd76")
    for i in range(51):
        x, y = (127 * i) % 739, 269 + 87 * i % 204
        if x > 251 + (y - 327) * 2.8:
            d.line((x, y, x + 17 + (i % 5) * 11, y), "#8fcbbe" if i % 3 else MILK, width=4)
    for i, (x, y, s) in enumerate(((450, 331, 1), (669, 383, .72))):
        d.polygon([(x - 55*s, y - 12*s), (x + 54*s, y - 12*s), (x + 27*s, y + 8*s),
                   (x - 42*s, y + 8*s)], NAVY)
        d.polygon([(x, y - 132*s), (x, y - 21*s), (x - 57*s, y - 23*s)], MILK)
        d.polygon([(x + 7*s, y - 110*s), (x + 7*s, y - 21*s), (x + 38*s, y - 23*s)], "#fa9260")
    d.polygon([(115, 332), (143, 122), (212, 122), (238, 332)], MILK)
    for y in (172, 257):
        w = (y - 120) * .13 + 34
        d.polygon([(177 - w, y), (177 + w, y), (182 + w, y + 39), (172 - w, y + 39)], "#dd644b")
    d.rectangle((143, 78, 212, 130), NAVY)
    d.rectangle((154, 87, 201, 111), SUN)
    d.polygon([(125, 78), (177, 42), (229, 78)], "#dd644b")
    d.rectangle((130, 117, 226, 130), NAVY)
    for x, y, r in [(300, 103, 23), (370, 143, 17), (656, 95, 29)]:
        d.line([(x - r, y), (x, y + r * .42), (x + r, y)], NAVY, width=5, joint="curve")
    return image


def clock():
    image = Image.new("RGB", (256, 256), MILK)
    d = ImageDraw.Draw(image)
    for i in range(60):
        a = i * tau / 60
        r = 91 if i % 5 == 0 else 103
        d.line([(128 + sin(a) * r, 128 - cos(a) * r), (128 + sin(a) * 113, 128 - cos(a) * 113)],
               NAVY, width=6 if i % 5 == 0 else 2)
    d.ellipse((120, 120, 136, 136), "#e96741")
    return image


def newspaper(name="Inselpost", issue="L I N D E N H O L M    /    0 7", headline="Sommer am Kai", ink=SEA):
    image = Image.new("RGB", (352, 456), MILK)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 351, 86), ink)
    label(d, (176, 44), name, 68, MILK, width=326)
    label(d, (176, 107), issue, 18, ink)
    image.paste(quay().resize((320, 200)), (16, 136))
    label(d, (176, 369), headline, 34, NAVY)
    for i in range(5):
        for x in (16, 184):
            d.line((x, 404 + i * 7, x + 141 - 17 * (i % 3), 404 + i * 7), "#72948a", width=3)
    return image


GERMAN = ("1234567890ß", "QWERTZUIOPÜ", "ASDFGHJKLÖÄ", "YXCVBNM,.-")


def keyboard(rows=GERMAN):
    """Compact key layout, with bevels painted into the key bed."""
    image = Image.new("RGB", (432, 144), "#344651")
    d = ImageDraw.Draw(image)
    for j, row in enumerate(rows):
        offset = (4, 17, 26, 42)[j]
        y = 4 + 28 * j
        for i, key in enumerate(row):
            x = offset + 32 * i
            d.rounded_rectangle((x, y, x + 28, y + 24), 4, "#8099a2")
            d.rounded_rectangle((x, y, x + 28, y + 21), 4, "#d8edf0")
            label(d, (x + 14, y + 11), key, 13, NAVY)
    d.rounded_rectangle((381, 32, 427, 84), 5, MINT)
    label(d, (404, 58), "OK", 15, NAVY)
    for x, w in ((5, 47), (56, 41), (101, 218), (323, 46), (373, 53)):
        d.rounded_rectangle((x, 116, x + w, 139), 4, "#d8edf0")
    return image


def chart(title="Verlauf", mark=heart):
    image = Image.new("RGB", (168, 240), MILK)
    d = ImageDraw.Draw(image)
    d.rectangle((10, 26, 157, 50), SEA)
    mark(d, 24, 38, 9)
    label(d, (43, 38), title, 16, MILK, "lm")
    for x in range(10, 160, 12):
        d.line((x, 65, x, 125), "#b3ded1")
    for y in range(65, 126, 12):
        d.line((10, y, 154, y), "#b3ded1")
    d.line([(10 + i * 12, 113 - h) for i, h in enumerate((5, 11, 6, 25, 16, 29, 27, 38, 30, 21, 28, 19, 24))],
           "#dd6046", 2)
    for y in range(144, 227, 16):
        d.rectangle((10, y - 6, 17, y + 1), outline=SEA)
        d.line((24, y, 154, y), "#8099a2")
    return image


def generate(folder):
    for name, sheet in {"werte": vitals(), "anmeldung": reception(), "hafen": quay(),
                        "termin": appointment(), "tuch": tissues(),
                        "tasten": keyboard(), "kurve": chart(),
                        "zeit": clock(), "inselpost": newspaper()}.items():
        sheet.save(folder / (name + ".png"))
