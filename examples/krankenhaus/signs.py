"""Original heart-and-wave identity, entry signage and room directories."""

from functools import lru_cache
from math import cos, sin, tau

from PIL import Image, ImageDraw, ImageFont

NAVY, SEA, MINT, SUN, MILK = "#14394c", "#0c626a", "#78d4bf", "#ffcb68", "#fff8e6"


@lru_cache(maxsize=64)
def font(size, bold=True):
    variant = " Bold" if bold else ""
    for path in (f"/System/Library/Fonts/Supplemental/Arial{variant}.ttf",
                 f"C:/Windows/Fonts/arial{'bd' if bold else ''}.ttf",
                 f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if bold else ''}.ttf"):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default(size=size)


def label(d, xy, words, size, colour, anchor="mm", bold=True, width=None):
    while width and font(size, bold).getlength(words) > width:
        size -= 1
    d.text(xy, words, fill=colour, font=font(size, bold), anchor=anchor)


def heart(d, x, y, radius, ink=MILK, ground=SEA):
    """The break in the heart follows the same wave as the harbour murals."""
    def point(dx, dy):
        return x + dx * radius, y + dy * radius

    outline = [point(sin(a)**3, -.81*cos(a) + .313*cos(2*a) + .126*cos(3*a) + .063*cos(4*a) - .16)
               for a in (i * tau / 160 for i in range(160))]
    d.polygon(outline, ink)
    wave = [point(i / 80, offset + .125 * sin(i * 3.9 / 80))
            for offset, steps in [(-.11, range(-88, 89)), (.07, range(88, -89, -1))] for i in steps]
    d.polygon(wave, ground)
    d.ellipse((*point(.19, -.58), *point(.51, -.26)), SUN)


def device():
    image = Image.new("RGB", (512, 512), SEA)
    d = ImageDraw.Draw(image)
    d.ellipse((17, 17, 495, 495), outline=MINT, width=8)
    heart(d, 256, 254, 172)
    return image


def nameplate():
    image = Image.new("RGB", (1792, 208), SEA)
    d = ImageDraw.Draw(image)
    label(d, (896, 108), "Klinik Lindenholm", 166, MILK, width=1450)
    for x in (94, 1698):
        d.line((x - 55, 107, x + 55, 107), SUN, width=9)
    return image


def plaque(number, name, colour):
    image = Image.new("RGB", (896, 176), MILK)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 165, 176), colour)
    if number == "H":
        heart(d, 82, 88, 52, ground=colour)
    else:
        label(d, (82, 91), number, 89, MILK)
    label(d, (526, 91), name, 83, NAVY, width=678)
    d.rectangle((166, 162, 895, 176), colour)
    return image


def directory():
    image = Image.new("RGB", (512, 1024), MILK)
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 511, 365), SEA)
    heart(d, 256, 139, 103)
    label(d, (256, 284), "Lindenholm", 70, MILK, width=464)
    label(d, (256, 339), "K L I N I K", 31, SUN)
    label(d, (256, 435), "Haupteingang", 53, SEA, width=464)
    d.line((98, 554, 421, 554), SEA, width=24)
    d.line([(187, 475), (96, 554), (187, 633)], SEA, width=25, joint="curve")
    for i, (n, name, colour) in enumerate([("i", "Empfang", SEA), ("01", "Untersuchung", "#bc6141"),
                                          ("02", "Patientenzimmer", "#366f92")]):
        y = 723 + 100 * i
        d.rounded_rectangle((24, y - 34, 96, y + 34), radius=13, fill=colour)
        label(d, (60, y), n, 40, MILK)
        label(d, (119, y), name, 41, NAVY, "lm", width=371)
    return image


def generate(folder):
    sheets = {"symbol": device(), "schrift": nameplate(), "plan": directory()}
    for key, info in {
        "empfang": ("H", "Empfang", SEA), "warten": ("i", "Wartebereich", SEA),
        "untersuchung": ("01", "Untersuchung", "#bf6040"),
        "zimmer": ("02", "Patientenzimmer", "#366f92"),
        "ausgang": ("↑", "Seitenausgang", SEA),
    }.items():
        sheets[key] = plaque(*info)
    for name, sheet in sheets.items():
        sheet.save(folder / (name + ".png"))
