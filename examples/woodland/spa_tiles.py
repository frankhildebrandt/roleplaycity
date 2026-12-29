"""Old bathhouse finishes. Keep the missing glaze, mildew and hairline cracks in the atlas."""

from functools import cache
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.woodland.materials import CEDAR, OAK, weather

MINT, CERAMIC, STONE, COPPER = "#7C9F8F", "#DDD5BA", "#807967", "#44766B"


def cracks(image, count, colour):
    rng = Random(2607)
    d = ImageDraw.Draw(image)
    for _ in range(count):
        x = rng.randrange(image.width)
        y = rng.randrange(image.height)
        for _ in range(7):
            u, v = x+rng.randint(-12, 11), y+rng.randint(1, 13)
            d.line((x, y, u, v), colour, 1)
            if rng.randrange(3) == 1:
                d.line((u, v, u+9, v+1), colour)
            x, y = u, v
    return image


@cache
def plaster():
    rng = np.random.default_rng(7633)
    size = 320, 384
    y = np.indices(size)[0]
    rain = grain(rng, (80, 384), 8).repeat(4, axis=0)
    pores = grain(rng, size, 4)
    patch = grain(rng, size, 64)+.43*pores+.33*rain
    damp = np.exp(-y/49) + 1.24*np.exp((y-320)/38)
    colour = np.array([207, 194, 159]) + (5*pores + 8*rain + 10*patch - damp*21)[..., None]
    loss = np.clip((patch+1.5*damp-1.42)*2.1, 0, 1)
    rubble = np.array([122, 114, 91]) + rng.normal(0, 9, size)[..., None]
    colour += loss[..., None]*(rubble-colour)
    moss = np.clip(.77*damp+.32*pores-.26*rain-.65, 0, .88)
    colour += moss[..., None]*(np.array([66, 75, 38])-colour)
    return cracks(tile(colour).convert("RGB"), 14, "#746A54")


@cache
def mosaic():
    rng = Random(9043)
    image = Image.new("RGB", (432, 288), "#70634E")
    d = ImageDraw.Draw(image)
    for j in range(24):
        for i in range(36):
            x, y = i*12, j*12
            colour = CERAMIC if (i+j)%2 else MINT
            if min(i, 35-i, j, 23-j) == 1:
                colour = COPPER
            if rng.randrange(32) == 0:
                colour = STONE
            d.rectangle((x, y, x+10, y+10), colour)
            if rng.randrange(6) == 0:
                d.polygon([(x, y), (x+5, y), (x, y+7)], STONE)
    image = Image.blend(image, weather("#8F805D").resize(image.size), .33)
    noise = np.random.default_rng(9546)
    y, x = np.indices((image.height, image.width))
    edge = np.minimum.reduce((x, image.width-x, y, image.height-y))
    damp = grain(noise, x.shape, 24) + .4*grain(noise, x.shape, 6) + 1.65*np.exp(-edge/46)
    mask = Image.fromarray(np.clip((damp-1.08)*142, 0, 212).astype("uint8"))
    image = Image.composite(weather("#555633").resize(image.size), image, mask)
    return cracks(image, 19, "#635C48")


def rubble(m, x, y, heading):
    """Keep fallen splinters and chips of plaster below the players' ankles."""
    if not m.fine:
        return
    with m.frame((x, y, .024), heading):
        m.box(CEDAR, (0, 0, .019), (1.041, .154, .038))
        m.box(OAK, (-.149, .255, .012), (.741, .093, .024), turn=(0, 0, -19))
        for u, v, w in ((.33, -.238, .159), (.62, .315, .093), (-.156, -.287, .127),
                        (-.61, -.196, .072), (-.707, .426, .165), (.69, -.111, .071)):
            m.box(STONE if u*v > 0 else CERAMIC, (u, v, .016), (w, .62*w, .032), turn=(0, 0, u*123))


@cache
def cloudy():
    image = weather("#6D9392").copy()
    d = ImageDraw.Draw(image, "RGBA")
    d.polygon(((0, 62), (118, 0), (164, 0), (0, 96)), (207, 233, 217, 51))
    d.polygon(((35, 192), (256, 39), (256, 138), (197, 192)), (207, 233, 217, 37))
    for x, y in ((162, 85), (41, 143)):
        for edge in ((x-75, y-43), (x+31, y-78), (x+86, y-7), (x+18, y+94)):
            d.line(((x, y), edge), "#C8D1C0", 2)
        d.polygon(((x-21, y-16), (x+27, y-33), (x+19, y+26), (x+4, y+37)), "#34534E")
    return image
