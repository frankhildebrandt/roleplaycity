"""Small UV swatches for the Strandläufer furniture and fittings."""

from functools import partial

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from palette import BRASS, CEDAR, GOLD, HONEY, OAK, PETROL, SEA, WALNUT, WHITE


def tinted(color, shade):
    rgb = np.array(ImageColor.getrgb(color))
    return Image.fromarray((shade[..., None] * rgb).round().clip(0, 255).astype("uint8"))


def timber(color, vertical=False):
    """Follow the length of a board without painting false joints across the grain."""
    y, x = np.indices((96, 160))
    grain = y + 1.5*np.sin(.052*x + .17*y) + 2.8*np.sin(.019*x - .055*y)
    tone = 1 + .055*np.sin(grain*.64) + .038*np.sin(grain*2.9) + .02*np.sin(grain*4.6)
    image = tinted(color, np.round(tone*36)/36)
    return image.transpose(Image.Transpose.ROTATE_90) if vertical else image


BIRCH = partial(timber, HONEY)
JOINERY = partial(timber, OAK, True)
VENEER = partial(timber, WALNUT)


def worktop():
    """Waxed birch with curved grain around two pin knots and a paler, handled front edge."""
    y, x = np.indices((168, 648))
    grain = y + 1.8*np.sin(x*.024+y*.08) + .61*np.sin(x*.062-y*.12)
    wear = .065*np.exp(-((y-162)/9)**2)
    for u, v in ((109, 44), (492, 103)):
        r = ((x-u)/23)**2 + ((y-v)/8)**2
        grain += (y-v)*1.8*np.exp(-r)
        wear -= .22*np.exp(-r*9)
    tone = 1 + wear + .06*np.sin(grain*.51) + .047*np.sin(grain*2.71) + .024*np.sin(x*.37+grain*5)
    image = tinted(HONEY, np.round(tone*36)/36)
    d = ImageDraw.Draw(image, "RGBA")
    for x, y, length in ((236, 142, 17), (229, 139, 9), (534, 120, 23), (374, 151, 14)):
        d.line((x, y, x+length, y-3), fill=(105, 53, 24, 58))
        d.line((x, y+1, x+length, y-2), fill=(255, 227, 167, 107))
    return image


def tabletop():
    image = BIRCH().resize((192, 192))
    draw = ImageDraw.Draw(image)
    for edge, ink, width in ((2, CEDAR, 2), (5, GOLD, 2), (9, CEDAR, 1)):
        draw.ellipse((edge, edge, 191-edge, 191-edge), outline=ink, width=width)
    return image


def weave(color):
    y, x = np.indices((128, 128))
    nap = np.where((x//2 + y//2) % 2, x, y)
    tone = np.where(nap % 2, .95, 1.04) + .04*np.sin((x + y)*np.pi/8)
    return tinted(color, tone)


def towel():
    image = weave(WHITE)
    y, x = np.indices((128, 128))
    folds = np.cos(.21*x + .35*np.sin(.053*y)) + .45*np.cos(.38*x)
    tone = 1 - .08*np.maximum(0, folds)
    return Image.fromarray((np.asarray(image) * tone[..., None]).astype("uint8"))


def glaze(color, trim):
    """A pair of hand-painted lines and faint wheel marks on a turned vessel."""
    y, x = np.indices((96, 96))
    tone = 1 + .024*np.sin(.5*y + .3*np.sin(x*np.pi/24)) + .012*np.sin(2.5*y)
    image = tinted(color, tone)
    draw = ImageDraw.Draw(image)
    for i, ink in ((22, trim), (26, GOLD), (78, trim)):
        draw.line((0, i, 95, i), fill=ink, width=2)
    return image


ENAMEL = partial(glaze, PETROL, SEA)
CELADON = partial(glaze, SEA, PETROL)


def spun_brass():
    y, x = np.indices((96, 64))
    tone = .96 + .05*np.cos(.27*y) + .022*np.cos(2.6*y) + .04*np.sin(x*np.pi/8)
    return tinted(BRASS, tone)


def foliage():
    y, x = np.indices((48, 96))
    veins = np.abs(np.sin(.52*x + .24*np.abs(y-24)))
    return tinted("#6BA050", .77 + .26*veins + .25*(y == 24) + .15*y/48)


def saddle_leather():
    grain = np.random.default_rng(39).integers(-2, 3, (96, 48))
    image = tinted(CEDAR, 1 + .027*grain)
    draw = ImageDraw.Draw(image)
    for x in (4, 43):
        for y in range(2, 96, 8):
            draw.line((x, y, x, y+4), fill=HONEY)
    return image
