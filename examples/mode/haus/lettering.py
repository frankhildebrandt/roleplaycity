"""Original high-contrast fascia artwork, baked straight into the models."""

from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

from finishes import BRASS, FUND, HAVN, MILK, SEIDE, WIND

FACES = {
    "display": ("Supplemental/SuperClarendon.ttc", 6),
    "block": ("Avenir Next Condensed.ttc", 8),
    "sans": ("Avenir Next.ttc", 0),
    "roman": ("Supplemental/Didot.ttc", 0),
    "serif": ("Supplemental/Baskerville.ttc", 4),
    "script": ("Supplemental/Baskerville.ttc", 2),
}


@lru_cache(maxsize=64)
def face(style, size):
    family, index = FACES[style]
    serif = style in ("roman", "serif", "script", "display")
    fallback = "DejaVuSerif" if serif else "DejaVuSans-Bold"
    for path, number in ((Path("/System/Library/Fonts") / family, index),
                         (Path("C:/Windows/Fonts") / ("georgia.ttf" if serif else "arialbd.ttf"), 0),
                         (Path("/usr/share/fonts/truetype/dejavu") / f"{fallback}.ttf", 0)):
        try:
            return ImageFont.truetype(str(path), size, index=number)
        except OSError:
            continue
    return ImageFont.load_default(size=size)


def text(draw, at, words, style, height, colour, width):
    """Scale to the visible glyph bounds and centre, respecting umlauts and descenders."""
    x, y = at
    a, b, c, d = face(style, 200).getbbox(words)
    font = face(style, max(1, int(200 * min(height / (d - b), width / (c - a)))))
    a, b, c, d = font.getbbox(words)
    draw.text((round(x - (a + c) / 2), round(y - (b + d) / 2)), words, colour, font)


def thrift():
    img = Image.new("RGB", (1152, 216), MILK)
    draw = ImageDraw.Draw(img)
    for x, y, colour in ((580, 86, FUND.trim), (574, 80, FUND.dark)):
        text(draw, (x, y), "Fundstück", "display", 133, colour, 1092)
    text(draw, (576, 178), "S E C O N D H A N D", "sans", 39, FUND.dark, 684)
    for x in (94, 1058):
        draw.rounded_rectangle((x - 79, 171, x + 79, 185), 7, FUND.trim)
    return img


def outdoor():
    img = Image.new("RGB", (1536, 224), WIND.dark)
    draw = ImageDraw.Draw(img)
    text(draw, (323, 82), "WIND", "block", 143, MILK, 567)
    text(draw, (689, 91), "und", "script", 85, WIND.accent, 196)
    text(draw, (1149, 82), "WETTER", "block", 143, MILK, 749)
    text(draw, (768, 192), "O U T D O O R", "sans", 38, WIND.accent, 475)
    for x in (40, 1009):
        draw.line((x, 192, x + 487, 192), WIND.accent, 5)
    return img


def tailoring():
    img = Image.new("RGB", (1536, 216), SEIDE.dark)
    draw = ImageDraw.Draw(img)
    text(draw, (367, 106), "Saum", "serif", 165, MILK, 574)
    text(draw, (762, 106), "&", "script", 140, BRASS, 173)
    text(draw, (1171, 106), "Seide", "serif", 170, MILK, 578)
    for x in (37, 1499):
        draw.polygon(((x, 76), (x + 17, 108), (x, 140), (x - 17, 108)), BRASS)
    return img


def atelier():
    img = Image.new("RGB", (1152, 300), HAVN.dark)
    draw = ImageDraw.Draw(img)
    text(draw, (576, 44), "A  T  E  L  I  E  R", "sans", 41, HAVN.accent, 593)
    text(draw, (576, 187), "H A V N", "roman", 171, HAVN.accent, 1101)
    for x in (91, 902):
        draw.line((x, 44, x + 159, 44), HAVN.trim, 4)
    return img
