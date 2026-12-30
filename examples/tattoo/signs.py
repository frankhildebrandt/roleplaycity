"""One fascia, hanging blade and framed flash selection for each studio."""

from functools import lru_cache, partial

from PIL import Image, ImageDraw, ImageFont

from examples.glow import sign
from finishes import BRASS, GOLD, HARBOUR, INK, PAPER, RED
from flash import Print, anchor, compass, crescent, moth, poppy, sail, star


def label(d, x, y, words, size, colour, weight=0):
    """Use Pillow's bundled typeface so a second build never depends on system fonts."""
    font = ImageFont.load_default(size=size)
    l, t, r, b = font.getbbox(words)
    d.text((x-(l+r)/2, y-(t+b)/2), words, font=font, fill=colour, stroke_width=weight)


def stamp(d, design, x, y, r):
    p = Print(d, x, y, r)
    p.dot(0, 0, 100, GOLD)
    p.dot(0, 0, 95, design.trim)
    p.dot(0, 0, 89, PAPER)
    (anchor if design == HARBOUR else poppy)(p)


@lru_cache
def header(design):
    image = Image.new("RGB", (1920, 320), design.trim)
    d = ImageDraw.Draw(image)
    dock = design == HARBOUR
    d.rounded_rectangle((11, 11, 1908, 308), 20, outline=GOLD, width=5)
    stamp(d, design, 174, 160, 127)
    name = "STICH & STURM" if dock else "Mohn & Tinte"
    label(d, 1093, 118, name, 166 if dock else 187, PAPER, 3 if dock else 1)
    label(d, 1093, 248, "T A T T O O   S T U D I O", 65, GOLD, 1)
    for sign in (-1, 1):
        for y in (242, 255):
            d.line((1093+sign*416, y, 1093+sign*614, y), BRASS, 4)
        star(Print(d, 1093+sign*660, 247, 25), 0, 0, 90, GOLD)
    return image


@lru_cache
def crest(design):
    image = Image.new("RGB", (512, 512), design.trim)
    stamp(ImageDraw.Draw(image), design, 256, 256, 238)
    return image


@lru_cache
def collection(design):
    """Print the three sheets together so all details use just one texture batch."""
    image = Image.new("RGB", (1536, 704), design.trim)
    d = ImageDraw.Draw(image)
    prints = (sail, anchor, compass) if design == HARBOUR else (moth, poppy, crescent)
    for i, draw in enumerate(prints):
        x = i*512+256
        d.rectangle((x-238, 12, x+238, 691), PAPER)
        d.rectangle((x-221, 29, x+221, 674), outline=BRASS, width=4)
        for y in (80, 621):
            star(Print(d, x, y, 21), 0, 0, 94, RED if i == 1 else design.accent)
            for s in (-1, 1):
                d.line((x+s*43, y, x+s*185, y), BRASS, 3)
        draw(Print(d, x, 350, 235))
    return image


def fascia(m, design):
    h = .95 if design == HARBOUR else .716
    m.framed(BRASS, (0, -.092, .034+h/2), (5.66, .184, h), sign(partial(header, design)), (5.46, h-.052), .014)
    if m.near:
        m.box(design.trim, (0, -.112, h+.066), (5.8, .224, .064))
        m.box(design.trim, (0, -.114, .017), (5.77, .227, .034))
        if design == HARBOUR:
            for x in (-2.72, 0, 2.72):
                m.box(INK, (x, .021, .409), (.084, .042, .766))
    if m.fine:
        for x in (-2.782, 2.782):
            for z in (.12, h-.055):
                m.disc(GOLD, (x, -.189, z), .022, .021, "+y", 12)


def blade(m, design):
    """Two-sided street sign hung off the corner pier by a wrought bracket."""
    m.box(INK, (0, -.711, 1.14), (.081, 1.27, .071))
    m.box(design.trim, (0, -.038, .911), (.134, .076, .646))
    m.disc(BRASS, (0, -.803, .46), .46, .099, "+x", 48)
    image = sign(partial(crest, design))
    for side in (-1, 1):
        m.panel(image, (side*.052, -.803, .46), .875, .875, (0, 0, 90*side), circle=True)
        m.disc(INK, (0, -.803+.17*side, .972), .021, .264, sides=10)
    if m.near:
        m.rail(INK, [(0, -.024, .632), (0, -.493, 1.125)], .024)
        m.oval(GOLD, (0, -1.347, 1.14), (.064, .064, .064))
    if m.fine:
        for y in (-.973, -.633):
            m.disc(GOLD, (0, y, 1.054), .03, .038, sides=10)


def gallery(m, design):
    m.framed(design.timber, (0, -.039, .91), (3.644, .078, 1.712),
             partial(collection, design), (3.54, 1.6225), .012)
    if m.near:
        for x in (-.59, .59):
            m.box(BRASS, (x, -.091, .909), (.037, .026, 1.636))
        m.box(BRASS, (0, -.064, .027), (3.686, .128, .054))
    if m.fine:
        for x in (-1.18, 0, 1.18):
            m.box(INK, (x, -.126, 1.762), (.036, .211, .035))
            m.disc(GOLD, (x, -.224, 1.735), .036, .562, "+x", 20)
            for s in (-1, 1):
                m.disc(BRASS, (x+s*.278, -.224, 1.735), .041, .029, "+x", 16)
            m.box(PAPER, (x, -.207, 1.704), (.508, .024, .012), .005)
