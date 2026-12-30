"""Patterns use physical coordinates in metres, centred on the weaving frame."""

import numpy as np
from PIL import Image, ImageColor


def yarn(rgb, where, colour):
    rgb[where] = ImageColor.getrgb("#" + colour)


def flint(rgb, x, y, edge):
    """Eroded basalt, oxide, chalk and olive fields crossed by a continuous ink stroke."""
    rgb[:] = (211, 199, 175)
    yarn(rgb, x + .24*y < -.66, "b9ac94")
    yarn(rgb, (x > .25) & (y < .53), "c9b797")
    shale = np.hypot((x+1.13)/1.20, (y-.64-.14*x)/.98)
    yarn(rgb, shale < 1, "7f8068")
    yarn(rgb, (shale < .79) & (x < -.38), "565a4e")
    yarn(rgb, (shale < .6) & (y < .86), "434845")
    clay = np.hypot((x-.86)/.66, (y+.82)/.84)
    yarn(rgb, clay < 1, "ae7254")
    yarn(rgb, (clay < .79) & (x > .7), "985e45")
    arc = np.hypot((x-1.42)/1.57, (y-1.26)/1.53)
    yarn(rgb, (arc < .86) & (y > .29), "999071")
    yarn(rgb, (arc < .74) & (y > .29), "635e51")
    yarn(rgb, (abs(arc-.96) < .023) | (abs(arc-.885) < .006), "ede3cb")
    stroke = np.hypot((x+.86)/1.40, (y+1.29)/1.85)
    yarn(rgb, abs(stroke-1) < .022 + .009*np.cos(y*5), "393b37")
    yarn(rgb, abs(stroke-.947) < .005, "494840")
    yarn(rgb, (abs(x+.67) < .009) & (y < .7), "efdfbf")
    yarn(rgb, (abs(y+.43) < .011) & (x > -.9), "574a3e")
    yarn(rgb, (abs(x+.93) < .25) & (abs(y+.81) < .09), "a56243")


def crown(rgb, x, y, edge):
    """Offset octagonal links in graphite with a pair of bronze inset rules."""
    rgb[:] = (187, 176, 152)
    a = abs((x+.4) % .8-.4)
    b = abs((y+.4) % .8-.4)
    link = np.maximum(np.maximum(a, b), (a+b)/1.47)
    yarn(rgb, link < .30, "c4b99e")
    yarn(rgb, abs(link-.302) < .024, "454843")
    yarn(rgb, abs(link-.233) < .006, "696755")
    yarn(rgb, abs(link-.344) < .007, "e3d4b8")
    bridge = np.minimum(a, b)
    joint = np.maximum(a, b) > .248
    yarn(rgb, joint & (bridge < .09), "cdbb9a")
    yarn(rgb, joint & (abs(bridge-.074) < .014), "565447")
    yarn(rgb, (a+b > .717), "926144")
    yarn(rgb, edge < .158, "b3a68a")
    yarn(rgb, (edge < .143) & (edge > .089), "454843")
    yarn(rgb, abs(edge-.116) < .005, "997557")
    yarn(rgb, abs(edge-.056) < .006, "735f49")


def hotel(rgb, x, y, edge):
    """Worsted windowpane check on a smoky blue ground."""
    rgb[:] = (87, 100, 103)
    a, b = abs((x+.16) % .32-.16), abs((y+.16) % .32-.16)
    yarn(rgb, np.minimum(a, b) < .052, "4b585b")
    yarn(rgb, np.maximum(a, b) < .052, "394548")
    yarn(rgb, np.minimum(a, b) < .005, "b7a688")
    yarn(rgb, np.maximum(a, b) > .153, "7d8983")
    yarn(rgb, edge < .118, "384446")
    yarn(rgb, abs(edge-.09) < .012, "b89b72")
    yarn(rgb, abs(edge-.053) < .004, "c5bca4")


def hafen(rgb, x, y, edge):
    """Salt-washed indigo kilim with two diamond bands."""
    rgb[:] = (195, 183, 157)
    r = abs(x)
    yarn(rgb, (r > .71) | (r < .275), "495862")
    yarn(rgb, ((r+.018) % .139 < .033), "a49982")
    yarn(rgb, abs(r-.51) < .045, "a86c4d")
    yarn(rgb, abs(r-.96) < .15, "334650")
    diamond = abs(r-.96) + abs((y+.13) % .26-.13)
    yarn(rgb, abs(diamond-.115) < .022, "d6c6a9")
    yarn(rgb, diamond < .047, "b97c51")
    yarn(rgb, abs(r-.686) < .014, "efe2c8")
    yarn(rgb, abs(r-.317) < .017, "565d55")
    yarn(rgb, edge < .033, "8c806a")


def rund(rgb, x, y, edge):
    """Coiled flax with dyed bands and a plait following the perimeter."""
    radius = np.hypot(x, y)
    angle = np.arctan2(y, x)
    coil = radius/.027 + angle/(2*np.pi)
    rgb[:] = (189, 166, 132)
    yarn(rgb, radius < .52, "b29976")
    yarn(rgb, abs(radius-.75) < .05, "ac8d68")
    yarn(rgb, abs(radius-.943) < .027, "8f644e")
    yarn(rgb, abs(radius-1.223) < .111, "686954")
    yarn(rgb, abs(radius-1.219) < .061, "454d42")
    yarn(rgb, abs(radius-1.22) < .013, "c7b28a")
    yarn(rgb, radius > 1.395, "635a4c")
    braid = angle*np.rint(radius*54) + np.abs(coil % 1-.5)*5
    rgb += (11*np.cos(coil*2*np.pi) + 10*np.sin(braid))[:, :, None]


def weave(design, width, depth, pixels, seed):
    """Combine heathered yarn, dye-lot variations, tuft shadows and looped binding."""
    rng = np.random.default_rng(seed)
    size = pixels, round(pixels*depth/width)

    def dye(cols, rows):
        noise = rng.normal(size=(rows, cols)).astype("float32")
        return np.asarray(Image.fromarray(noise).resize(size, Image.Resampling.BICUBIC))

    j, i = np.indices(size[::-1], dtype="float32") + .5
    x, y = (i/pixels-.5)*width, (j/size[1]-.5)*depth
    if design is rund:
        edge = width/2 - np.hypot(x, y)
        along = np.arctan2(y, x)*width/2
    else:
        dx, dy = width/2-abs(x), depth/2-abs(y)
        edge, along = np.minimum(dx, dy), np.where(dx < dy, y, x)
    texture = np.empty((*i.shape, 3), dtype="float32")
    fuzz = rng.normal(size=i.shape).astype("float32")
    design(texture, x+.0018*dye(30, 17)+.0018*fuzz, y+.002*dye(27, 21)+.0016*fuzz, edge)
    yarn(texture, edge < .020, "716351" if design in (flint, rund) else "46463d")
    warp = 5*np.sin(i*2.35 + .35*fuzz) + 4*np.cos(j*2.8 + np.sin(i*1.21))
    nap = 5*dye(11, 8) + 5*dye(16, 110) + 5*dye(60, 2) + 6*dye(pixels//4, size[1]//2)
    stitching = 24*np.cos(along*495) - 25*np.cos(edge*305)
    value = np.where(edge < .02, stitching, warp + nap) + 10*fuzz
    value[edge < -.01] = 0
    return Image.fromarray(np.clip(texture+value[:, :, None], 0, 255).astype("uint8"))
