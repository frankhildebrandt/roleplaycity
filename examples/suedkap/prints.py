"""Printed surfaces: flags, cladding, brick, the fixture list and the match on the screen."""

from functools import cache
from math import cos, pi, sin, tau
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from examples.kneipe.brand import text

from colours import FLAG


@cache
def flag():
    """Black, red and gold in a fine weave with a stitched seam between the lengths of cloth."""
    image = Image.new("RGB", (240, 144))
    pen = ImageDraw.Draw(image)
    for i, colour in enumerate(FLAG):
        pen.rectangle((0, 48*i, 239, 48*i+47), colour)
        if i:
            pen.line((0, 48*i, 239, 48*i), "#3A1A12")
    cloth = np.asarray(image).astype(int)
    y, x = np.indices(cloth.shape[:2])
    shade = 5*((x + y) % 2) + 5*np.sin(x*.11 + .6*np.sin(y*.05)) - 4
    return Image.fromarray((cloth + shade[..., None]).clip(0, 255).astype("uint8"))


def _tarp(colour, seed):
    """Polyethylene with fold lines from its package, a few creases and the faint grid of its inner mesh."""
    rng = Random(seed)
    y, x = np.indices((256, 256))
    shade = 3*np.sin(tau*x/256 + 2*np.sin(tau*y/256)) + 2*np.sin(tau*(3*x + y)/256)
    shade -= 4*((x % 8 == 0) | (y % 8 == 0))
    for edge in (x, y):
        for at in (0, 128):
            shade += 9*np.exp(-((edge - at - 2) % 256)/2) - 9*np.exp(-((at - edge) % 256)/3)
    for _ in range(16):
        angle, offset, width = rng.uniform(0, pi), rng.uniform(-90, 90), rng.uniform(10, 40)
        u = (x-128)*cos(angle) + (y-128)*sin(angle) - offset
        v = (y-128)*cos(angle) - (x-128)*sin(angle)
        shade += 7*np.sign(u)*np.exp(-np.abs(u)/2.5)*np.exp(-(v/width)**2)
    return Image.fromarray((np.array(colour) + shade[..., None]).clip(0, 255).astype("uint8"))


@cache
def green_tarp():
    return _tarp((66, 92, 47), 3)


@cache
def blue_tarp():
    return _tarp((134, 168, 196), 7)


@cache
def black_tarp():
    return _tarp((30, 31, 36), 11)


def _boards(pitch, colour):
    """Tongue and groove: a bright edge, a dark joint and an even board between them."""
    y, _ = np.indices((128, 64))
    shade = np.where(y % pitch == 0, -62, np.where(y % pitch == 1, -30, np.where(y % pitch == 2, 8, 0)))
    return Image.fromarray((np.array(colour) + shade[..., None]).clip(0, 255).astype("uint8"))


@cache
def slats():
    """Eight horizontal boards to the metre."""
    return _boards(16, (231, 232, 229))


@cache
def cladding():
    """The same white boards standing upright."""
    return _boards(16, (225, 228, 226)).transpose(Image.Transpose.ROTATE_90)


@cache
def brick():
    """Hand-moulded facing bricks between buff and dark red with light joints. One tile is 1 m by 0.6 m."""
    rng = Random(8)
    image = Image.new("RGB", (512, 320), "#D9CDB6")
    pen = ImageDraw.Draw(image)
    tones = ("#B4694E", "#C27D5C", "#CF9C74", "#DAB48A", "#A85A45", "#C98F6C", "#75544C")
    for row in range(8):
        for k in range(-1, 5):
            x, y = k*128 + (row % 2)*64, row*40
            tone = rng.choice(tones)
            # Both halves of a stone at the seam share one colour.
            for shift in (0, 512) if x < 0 else (0,):
                pen.rounded_rectangle((x+3+shift, y+4, x+124+shift, y+36), 4, tone)
    face = np.asarray(image).astype(int)
    noise = np.random.default_rng(5).normal(0, 9, face.shape[:2])
    return Image.fromarray((face + noise[..., None]).clip(0, 255).astype("uint8"))


@cache
def blocks():
    """Grey concrete blocks of 20 by 10 cm in running bond. One tile is 0.8 m square."""
    rng = np.random.default_rng(19)
    y, x = np.indices((256, 256))
    row = y//32
    u = (x + (row % 2)*32) % 256
    tone = rng.integers(-11, 12, (8, 4))[row, u//64]
    shade = tone + rng.normal(0, 6, x.shape)
    gap = np.minimum(np.minimum(u % 64, 63 - u % 64), np.minimum(y % 32, 31 - y % 32))
    shade += np.select((gap < 1, gap < 2), (-62, -22), 0)
    return Image.fromarray((np.array((122, 122, 122)) + shade[..., None]).clip(0, 255).astype("uint8"))


def weave(colour):
    """Flat synthetic cane: rounded weft over every second warp."""
    @cache
    def image():
        y, x = np.indices((64, 64))
        over = ((x//8 + y//8) % 2).astype(float)
        profile = np.sin(pi*(x % 8 + .5)/8) * np.sin(pi*(y % 8 + .5)/8)
        shade = 52*profile*(.45 + .55*over) - 18
        return Image.fromarray((np.array(colour) + shade[..., None]).clip(0, 255).astype("uint8"))
    return image


BLACK_CANE, BROWN_CANE = weave((30, 32, 34)), weave((92, 74, 62))


@cache
def cushion():
    """Broad brown and charcoal stripes with a narrow cream line."""
    image = Image.new("RGB", (160, 32), "#3A3431")
    pen = ImageDraw.Draw(image)
    for i in range(4):
        x = 40*i
        pen.rectangle((x, 0, x+14, 31), "#7C5B41")
        pen.rectangle((x+20, 0, x+22, 31), "#CDB794")
        pen.rectangle((x+28, 0, x+33, 31), "#54433A")
    return image


@cache
def fixtures(title="FUSSBALL-SOMMER 2026 · SPIELPLAN", group="GRUPPE"):
    """A fixture list for the summer on the island, ready to be filled in with a pen."""
    image = Image.new("RGB", (768, 460), "#16141F")
    pen = ImageDraw.Draw(image)
    for i in range(460):
        pen.line((256, i, 511, i), (38 + i//7, 26, 62 + i//12))
    text(pen, 384, 27, title, 27, "#F6F2E6", "sans", width=650)
    accents = ("#C5151F", "#2E7F76", "#D08A1D", "#3E5E9E")
    for side in range(2):
        for i in range(6):
            x, y = 16 + side*500 + (i % 2)*124, 56 + (i//2)*132
            pen.rectangle((x, y, x+114, y+17), accents[i % 4])
            text(pen, x+57, y+9, f"{group} {'ABCDEFGHIJKL'[side*6+i]}", 12, "#FFFFFF", "sans")
            for row in range(6):
                top = y + 21 + row*16
                pen.rectangle((x, top, x+114, top+12), "#EDEAE2" if row % 2 else "#DAD6CD")
                pen.line((x+5, top+6, x+44, top+6), "#67626E", 2)
                pen.rectangle((x+86, top+2, x+96, top+10), outline="#67626E")
                pen.rectangle((x+100, top+2, x+110, top+10), outline="#67626E")
    # A plain cup with two handles stands above the knockout rounds.
    pen.pieslice((352, 48, 416, 150), 0, 180, "#F0BE3A")
    pen.arc((334, 92, 366, 132), 70, 270, "#F0BE3A", 5)
    pen.arc((402, 92, 434, 132), 270, 110, "#F0BE3A", 5)
    pen.rectangle((379, 148, 389, 170), "#D79F23")
    pen.rectangle((362, 170, 406, 180), "#F0BE3A")
    for level, count in enumerate((4, 4, 2, 2, 1)):
        for i in range(count):
            w = 224/count
            x, y = 272 + w*i, 200 + 48*level
            pen.rectangle((x+4, y, x+w-4, y+32), "#EDEAE2")
            pen.line((x+12, y+11, x+w*.55, y+11), "#67626E", 2)
            pen.line((x+12, y+22, x+w*.55, y+22), "#67626E", 2)
    return image


def _player(pen, x, y, h, shirt, shorts, lean):
    """A running figure from the height of the main stand."""
    dark = "#3B2A22"
    hip, neck = y - h*.47, y - h*.84
    for s in (-1, 1):
        pen.line((x, hip, x + s*h*.2, y - h*.2, x + s*h*.17 - lean*3, y), dark, max(2, round(h*.09)))
        pen.line((x + lean*2, neck+2, x + s*h*.24, neck + h*.25), shirt, max(2, round(h*.08)))
    pen.line((x, hip, x + lean*2, neck), shirt, max(3, round(h*.21)))
    pen.line((x, hip, x, hip + h*.1), shorts, max(3, round(h*.21)))
    pen.ellipse((x+lean*2-h*.075, y-h, x+lean*2+h*.075, y-h*.85), "#A9764F")


@cache
def match():
    """A floodlit game between Lindenholm and Klint, seen from the main stand."""
    rng = Random(21)
    w, h = 960, 540
    image = Image.new("RGB", (w, h), "#101a2c")
    pen = ImageDraw.Draw(image)
    for _ in range(9000):
        x, y = rng.randrange(w), rng.randrange(28, 190)
        tone = rng.choice(("#2F3E57", "#46536B", "#7D3838", "#8C8F98", "#22304A", "#B59A4A"))
        pen.rectangle((x, y, x+2, y+3), tone)
    for i in range(5):
        pen.line((0, 60+i*30, w, 60+i*30), "#0D1524", 3)
    for i in range(12):
        pen.rectangle((i*80, 190, i*80+79, 212), ("#16324A", "#C5151F", "#E2DCCB")[i % 3])
    # The stripes of the lawn converge like the seats above them.
    for i in range(14):
        a, b = (i/14-.5)*w*1.05 + w/2, ((i+1)/14-.5)*w*1.05 + w/2
        c, d = (i/14-.5)*w*1.9 + w/2, ((i+1)/14-.5)*w*1.9 + w/2
        pen.polygon(((a, 212), (b, 212), (d, h), (c, h)), "#3E8A3A" if i % 2 else "#357A33")
    line = "#E9F1E3"
    pen.line((0, 234, w, 234), line, 3)
    pen.line((w/2, 234, w/2-26, h), line, 4)
    pen.ellipse((w/2-150, 318, w/2+110, 436), outline=line, width=4)
    pen.line((w-150, 234, w-20, 330, w, 342), line, 3)
    for x, y, tall, team, lean in ((212, 318, 62, 0, 1), (300, 452, 92, 1, 1), (420, 398, 80, 0, 1),
                                  (512, 300, 58, 1, -1), (618, 440, 90, 0, -1), (690, 340, 66, 1, -1),
                                  (806, 412, 84, 1, -1), (874, 296, 56, 0, -1), (98, 420, 84, 1, 1)):
        pen.ellipse((x-tall*.3, y-4, x+tall*.3, y+5), "#2A6129")
        _player(pen, x, y, tall, ("#F2F2EE", "#C2262B")[team], ("#22262B", "#F2F2EE")[team], lean)
    pen.ellipse((468, 404, 482, 418), "#FFFFFF", "#22262B")
    pen.rectangle((34, 30, 318, 70), "#0E1626")
    pen.rectangle((34, 30, 42, 70), "#F5C60B")
    text(pen, 92, 51, "LIN", 25, "#FFFFFF", "sans")
    text(pen, 172, 51, "2 : 1", 27, "#F5C60B", "sans")
    text(pen, 244, 51, "KLI", 25, "#FFFFFF", "sans")
    text(pen, 292, 51, "78", 19, "#A9C4D8", "sans")
    return image.filter(ImageFilter.GaussianBlur(.6))


@cache
def sunset():
    """The film in the home cinema opens with a sailing boat before the low sun."""
    w, h = 960, 540
    y, x = np.indices((h, w)).astype(float)
    sky = np.array([246, 150, 74])*(y/h*1.5).clip(0, 1)[..., None] + np.array([44, 42, 92])*(1-y/h*1.5).clip(0, 1)[..., None]
    sun = np.exp(-((x-610)**2 + (y-318)**2)/9000)
    sky += sun[..., None]*[120, 90, 40]
    sea = y > 340
    glint = np.sin(x*.05 + 3*np.sin(y*.19))*np.sin(y*.55)
    wet = np.array([38, 44, 82]) + (26*glint + 120*np.exp(-((x-610)/(40+.9*(y-340).clip(0)))**2))[..., None]*[1, .62, .34]
    sky[sea] = wet[sea]
    image = Image.fromarray(sky.clip(0, 255).astype("uint8"))
    pen = ImageDraw.Draw(image)
    pen.polygon(((300, 352), (430, 352), (410, 376), (322, 376)), "#16172A")
    pen.line((366, 352, 366, 176), "#16172A", 4)
    pen.polygon(((372, 180), (372, 340), (446, 340)), "#1E2038")
    pen.polygon(((360, 196), (360, 340), (306, 340)), "#262842")
    return image


@cache
def keg():
    """The party keg of Kaigold Pils: a white wrap with a chevron in the colours of the summer."""
    image = Image.new("RGB", (512, 256), "#F3F0E8")
    pen = ImageDraw.Draw(image)
    for side in range(2):
        x = 128 + 256*side
        for offset, colour in ((0, "#1A181D"), (17, "#C5151F"), (34, "#F5C60B")):
            pen.line(((x-128, 18+offset), (x, 92+offset), (x+128, 18+offset)), colour, 18)
        text(pen, x, 176, "KAIGOLD", 42, "#132D3F", "slab", width=200)
        text(pen, x, 212, "PILS · 5 LITER", 18, "#A3762B", "sans")
    return image


@cache
def can():
    """Peach iced tea without a maker's name."""
    image = Image.new("RGB", (192, 96), "#EE7A1C")
    pen = ImageDraw.Draw(image)
    for side in range(2):
        x = 48 + 96*side
        pen.ellipse((x-27, 15, x+27, 69), "#F9B03A")
        pen.ellipse((x-18, 24, x+20, 62), "#F58C55")
        pen.polygon(((x, 26), (x+20, 12), (x+15, 29)), "#4D7A35")
        text(pen, x, 80, "EISTEE", 16, "#FFF6E2", "sans")
    return image


@cache
def rings():
    """Light around both woofers runs from pink at the top to orange at the sides."""
    image = Image.new("RGB", (64, 16))
    for i in range(64):
        t = .5 - .5*cos(2*pi*i/32)
        colour = (255, round(36 + 96*t), round(160 - 140*t))
        ImageDraw.Draw(image).line((i, 0, i, 15), colour)
    return image


@cache
def water():
    """Warm whirlpool water with moving light on the seats below."""
    y, x = np.indices((192, 192)).astype(float)
    net = np.abs(np.sin(x*.105 + 1.7*np.sin(y*.071)) + np.sin(y*.098 + 1.9*np.sin(x*.066)))
    bright = np.exp(-net*3.4)
    face = np.array([58, 168, 178]) + bright[..., None]*[120, 76, 62]
    return Image.fromarray(face.clip(0, 255).astype("uint8"))


@cache
def teak():
    """Planed boards with a dark joint, four to the tile."""
    y, x = np.indices((128, 256)).astype(float)
    row = (y//32).astype(int)
    grain = y + 1.4*np.sin(x*.03 + row) + .6*np.sin(x*.082 - y*.15)
    shade = np.array([-8, 6, -3, 10])[row] + 7*np.sin(grain*.62) + 4*np.sin(grain*1.9)
    shade[y % 32 < 2] -= 60
    face = np.array([170, 112, 66]) + shade[..., None]*[1, .82, .6]
    return Image.fromarray(face.clip(0, 255).astype("uint8"))
