"""Recolourable 2D previews derived from the runtime masks, with no shader in the UI."""

from PIL import Image, ImageChops

FLOWERS = (10, 11, 37, 38, 39, 40)
SIZE = 128
WHITE = (249, 240, 216)
NAVY = (27, 43, 65)


def inks(pattern, pale, warm):
    """Match the two sets of contrasting inks in fabricDye and the three shirt inks."""
    a, b = (NAVY, (212, 92, 36)) if pale else (WHITE, (250, 176, 74))
    if pattern == 0:
        return (a, b, (105, 185, 183) if pale else (20, 33, 54))
    if pattern in FLOWERS:
        return (a, (255, 184, 71) if warm else (235, 64, 66),
                (36, 89, 71) if pale else (148, 191, 125))
    if pattern == 12 or 17 <= pattern <= 23:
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
    if pattern == 12 or 17 <= pattern <= 23:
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
    """Pack 64 bases and two sets of inks, six warm flowers and two sets of decals."""
    sheet = Image.new("RGBA", (16*SIZE, 16*SIZE))

    def put(slot, image):
        sheet.paste(image, (slot%16*SIZE, slot//16*SIZE))

    def patch(entry):
        _, x, y, side = entry
        half = 3*side//8
        source = texture.crop((x-half, y-half, x+half, y+half))
        return source.resize((SIZE, SIZE), Image.Resampling.LANCZOS)

    for i, entry in enumerate(tiles[:64]):
        mask = patch(entry)
        if i+1 in FLOWERS:
            put(i, Image.new("RGB", mask.size, "white"))
            put(192+FLOWERS.index(i+1), paint(mask, i+1, warm=True))
        else:
            relief = mask.getchannel("B").point(lambda x: x+127)
            put(i, Image.merge("RGB", (relief,)*3))
        put(64+i, paint(mask, i+1))
        put(128+i, paint(mask, i+1, pale=True))
    for i, entry in enumerate(motifs):
        mask = patch(entry)
        put(198+i, paint(mask, 0))
        put(222+i, paint(mask, 0, pale=True))
    return sheet
