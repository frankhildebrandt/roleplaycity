"""Small UV swatches for the Strandläufer furniture and fittings."""

from functools import partial

import numpy as np
from PIL import Image, ImageColor, ImageDraw

from palette import BRASS, CEDAR, GOLD, HONEY, OAK, PETROL, SEA, WALNUT, WHITE


def tinted(color, shade):
    rgb = np.array(ImageColor.getrgb(color))
    return Image.fromarray((shade[..., None] * rgb).round().clip(0, 255).astype("uint8"))


def timber(color, vertical=False, *, size=(160, 96)):
    """Follow the length of a board without painting false joints across the grain."""
    y, x = np.indices(size[::-1])
    grain = y + 1.5*np.sin(.052*x + .17*y) + 2.8*np.sin(.019*x - .055*y)
    tone = 1 + .055*np.sin(grain*.64) + .038*np.sin(grain*2.9) + .02*np.sin(grain*4.6)
    image = tinted(color, np.round(tone*36)/36)
    return image.transpose(Image.Transpose.ROTATE_90) if vertical else image


BIRCH = partial(timber, HONEY)
JOINERY = partial(timber, OAK, True)
VENEER = partial(timber, WALNUT)


def worktop():
    """Keep two matching border texels for the height blur and the normal gradient at each join."""
    y, x = np.indices((456, 428))
    angle = x*(2*np.pi/427)
    grain = y + 3.2*np.sin(angle + y*.04) + 1.2*np.sin(2*angle - y*.06)
    wear = .065*np.exp(-((y-450)/19)**2)
    for u, v in ((107, 114), (317, 298)):
        r = ((x-u)/33)**2 + ((y-v)/10)**2
        grain += (y-v)*1.62*np.exp(-r)
        wear -= .15*np.exp(-r*9)
    tone = 1 + wear + .06*np.sin(grain*.21) + .038*np.sin(grain*1.1) + .018*np.sin(9*angle+grain*2.7)
    tone[:, -1] = tone[:, 0]
    tone = np.pad(tone, ((0, 0), (2, 2)), mode="edge")
    image = tinted(HONEY, np.round(tone*36)/36)
    d = ImageDraw.Draw(image, "RGBA")
    for x, y, length in ((83, 387, 22), (86, 394, 10), (346, 339, 17), (224, 416, 8)):
        d.line((x, y, x+length, y-3), fill=(105, 53, 24, 44))
        d.line((x, y+1, x+length, y-2), fill=(255, 227, 167, 91))
    return image


def rim():
    """Meet the grain at every wrap around the turned walnut rim."""
    y, x = np.indices((128, 192))
    angle = x*(2*np.pi/191)
    grain = y + 1.4*np.sin(angle + y*.09) + .42*np.sin(3*angle - y*.16)
    tone = 1 + .057*np.sin(grain*.68) + .034*np.sin(grain*2.7) + .023*np.cos(5*angle + grain)
    return tinted(WALNUT, np.round(tone*36)/36)


def tabletop():
    image = BIRCH().resize((192, 192))
    draw = ImageDraw.Draw(image)
    for edge, ink, width in ((2, CEDAR, 2), (5, GOLD, 2), (9, CEDAR, 1)):
        draw.ellipse((edge, edge, 191-edge, 191-edge), outline=ink, width=width)
    return image


def weave(color, size=(128, 128)):
    y, x = np.indices(size[::-1])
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
