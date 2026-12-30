"""Portrait campaigns of the eight fashion labels sold on Klint."""

from pathlib import Path
from typing import NamedTuple

from PIL import Image, ImageDraw, ImageFont

from examples.klint_ads.marks import stamp

MOTIFS = Path(__file__).with_suffix("")
SYSTEM = Path("/System/Library/Fonts")
FACE = "HelveticaNeue.ttc"


class Label(NamedTuple):
    name: str
    ground: str
    ink: str
    font: str
    face: int
    size: int
    tracking: int
    line: str
    shop: str


LABELS = {
    "seradine": Label("Seradine", "#241a2e", "#ecd2a8", "Supplemental/Didot.ttc", 0, 150, 4,
                      "Stay for the encore.", "CUTLER & PIKE"),
    "strobelle": Label("STROBELLE", "#14131f", "#ff3f8e", "Supplemental/Futura.ttc", 4, 164, 10,
                       "Seen in flashes.", "SLATE ROW"),
    "stoopline": Label("STOOPLINE", "#2b2f36", "#f15a29", "Supplemental/Impact.ttf", 0, 178, 4,
                       "Best seats on the block.", "SLATE ROW"),
    "plainfare": Label("Plainfare", "#e9dcc3", "#2f5d7c", "Supplemental/GillSans.ttc", 4, 168, 0,
                       "Good clothes. No occasion.", "IRONHOOK FIELD"),
    "ironhook": Label("IRONHOOK ATHLETIC", "#1c3f94", "#fff1d6", "Supplemental/Rockwell.ttc", 2, 90, 1,
                      "One more lap.", "SPINDLE YARD"),
    "kilnhand": Label("KILNHAND", "#3a2a24", "#ff7a2f", "Supplemental/DIN Condensed Bold.ttf", 0, 224, 10,
                      "Built for the second shift.", "SPINDLE YARD"),
    "pennyloom": Label("Penny Loom", "#b3372f", "#fbe6c2", "Supplemental/SuperClarendon.ttc", 7, 122, 0,
                       "Old steps. New soles.", "SLATE ROW"),
    "offgrain": Label("offgrain", "#e7e6e1", "#141414", FACE, 1, 168, -7, "Cut against it.", "SPINDLE YARD"),
}


def face(file, size, index):
    return ImageFont.truetype(str(SYSTEM / file), size, index=index)


def span(d, text, font, tracking):
    return sum(d.textlength(c, font) + tracking for c in text) - tracking


def spaced(d, y, text, font, ink, tracking):
    """Centre text with letter spacing on the baseline y."""
    x = 512 - span(d, text, font, tracking) / 2
    for c in text:
        d.text((x, y), c, ink, font, anchor="ls")
        x += d.textlength(c, font) + tracking


def lettering(d, label):
    size = label.size
    font = face(label.font, size, label.face)
    while span(d, label.name, font, label.tracking) > 900:
        size -= 2
        font = face(label.font, size, label.face)
    spaced(d, 1340, label.name, font, label.ink, label.tracking)


def faded(art, ground):
    """Fade the artwork into the ground colour below the picture."""
    w, h = art.size
    mask = Image.new("L", art.size)
    mask.paste(Image.linear_gradient("L").resize((w, 130)), (0, h - 460))
    mask.paste(255, (0, h - 330, w, h))
    return Image.composite(Image.new("RGB", art.size, ground), art, mask)


def poster(key):
    label = LABELS[key]
    image = faded(Image.open(MOTIFS / f"{key}.jpg"), label.ground)
    d = ImageDraw.Draw(image)
    lettering(d, label)
    spaced(d, 1430, label.line, face(FACE, 40, 10), label.ink, 1)
    small = face(FACE, 25, 1)
    spaced(d, 1496, label.shop, small, label.ink, 7)
    edge = 512 - span(d, label.shop, small, 7) / 2 - 24
    for line in ((62, 1487, edge, 1487), (1024 - edge, 1487, 962, 1487)):
        d.line(line, label.ink, 3)
    d.rectangle((0, 0, 219, 219), label.ground)
    stamp(image, key, 48, 48, 124, label.ink)
    return image.resize((640, 960), Image.Resampling.LANCZOS)
