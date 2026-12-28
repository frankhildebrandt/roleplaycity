"""Recolourable 2D previews derived from the runtime masks, with no shader in the UI."""

from PIL import Image, ImageChops

FLOWERS = (10, 11, 37, 38, 39, 40, 97, 98, 99, 100, 101, 102, 103, 104)
LACE = (12, *range(17, 24), *range(93, 97))
SIZE = 128
WHITE = (249, 240, 216)
NAVY = (27, 43, 65)
SHADOW = (20, 33, 54)


def inks(pattern, pale, warm):
    """Match the two sets of contrasting inks in fabricDye and the three shirt inks."""
    a, b = (NAVY, (212, 92, 36)) if pale else (WHITE, (250, 176, 74))
    if pattern == 0:
        return (a, b, (105, 185, 183) if pale else SHADOW)
    if 65 <= pattern <= 92 or pattern in (121, 122):
        return WHITE, SHADOW
    if pattern in FLOWERS:
        return (a, (255, 184, 71) if warm else (235, 64, 66),
                (36, 89, 71) if pale else (148, 191, 125))
    if pattern in LACE:
        b = (252, 245, 230)
    elif 13 <= pattern <= 16:
        a = (22, 17, 34) if pale else (214, 207, 224)
        if pattern != 16:
            b = (135, 15, 46) if pale else (242, 48, 79)
    return a, b


def paint(mask, pattern, pale=False, warm=False):
    """Store straight alpha. The first draw tints the weave, the second adds the threads."""
    colors = inks(pattern, pale, warm)
    weights = mask.split()[:len(colors)]
    if pattern in LACE:
        weights = (weights[0].point(lambda x: x*.9), weights[1])
    zero = Image.new("L", mask.size)
    alpha = zero
    for ink in weights:
        alpha = ImageChops.add(alpha, ink)
    channels = []
    for shades in zip(*colors):
        channel = zero
        for ink, shade in zip(weights, shades):
            channel = ImageChops.add(channel, ink.point(lambda x: x*shade/255))
        channels.append(channel)
    return Image.merge("RGBa", (*channels, alpha)).convert("RGBA")


def samples(texture, tiles, motifs):
    """Pack bases, two sets of inks, warm flowers and two sets of decals in saved ID order."""
    sheet = Image.new("RGBA", (16*SIZE, 32*SIZE))
    count = len(tiles)-4
    decals = 3*count + len(FLOWERS)

    def put(slot, image):
        sheet.paste(image, (slot%16*SIZE, slot//16*SIZE))

    def patch(entry):
        _, x, y, side = entry
        half = 3*side//8
        source = texture.crop((x-half, y-half, x+half, y+half))
        return source.resize((SIZE, SIZE), Image.Resampling.LANCZOS)

    for i, entry in enumerate(tiles[:count]):
        mask = patch(entry)
        if i+1 in FLOWERS:
            put(i, Image.new("RGB", mask.size, "white"))
            put(3*count+FLOWERS.index(i+1), paint(mask, i+1, warm=True))
        else:
            relief = mask.getchannel("B").point(lambda x: x+127)
            put(i, Image.merge("RGB", (relief,)*3))
        put(count+i, paint(mask, i+1))
        put(2*count+i, paint(mask, i+1, pale=True))
    for i, entry in enumerate(motifs):
        mask = patch(entry)
        put(decals+i, paint(mask, 0))
        put(decals+len(motifs)+i, paint(mask, 0, pale=True))
    return sheet
