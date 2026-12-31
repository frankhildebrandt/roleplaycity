"""One padded colour, finish and normal atlas for the whole sofa at every distance."""

import numpy as np
from PIL import Image, ImageColor

from examples.finish import Finish, normals

WIDTH, PAD = 160, 8
WOOD_HEIGHT, PAD_HEIGHT, PILLOW_HEIGHT = 64, 128, 192
STITCH, WELT = .96, .987


def folds(u, v, side):
    """Short pinches pull in from the bound edge and die out before the crown."""
    def tuck(along, inward, angle):
        s = (along+angle*inward)/(.043+.08*inward)
        return (.36*np.exp(-.3*s*s)-np.exp(-s*s))*np.exp(-4*inward)

    return (tuck(v+.30+.055*side, 1-u, -.38) + tuck(v-.60, 1+u, .54)
            + tuck(u-.45, 1+v, .35) + tuck(u+.46+.09*side, 1-v, -.24))


def cloth(colour, linen, side):
    """Alternate raised linen yarns or brushed twill, with a channel just inside the welt."""
    height = PILLOW_HEIGHT if side else PAD_HEIGHT
    y, x = np.indices((height, WIDTH))
    if linen:
        yarn = np.where(x % 3 == 1, 1, -.5)
        weft = np.where(y % 3 == 1, 1, -.5)
        thread = np.where((x//3+y//3) % 2, yarn, weft)
        nap = .75*yarn + .55*weft
    else:
        thread = np.array([1., 0, -1, 0])[(x+y) % 4]
        nap = 2*np.sin(.18*x+.7*np.cos(y*.14)) + 1.8*np.sin(.11*y+.9*np.sin(x*.31))
    fibre = np.random.default_rng(128).normal(0, 1, (24, 24))[y % 24, x % 24]
    shade = (6 if linen else 3)*thread + 2*fibre + nap
    relief = thread + .4*fibre
    rough = (.90 if linen else .83) - .017*thread - .006*nap
    occlusion = np.ones_like(rough)
    if side:
        u = (2*x+1-WIDTH)/(WIDTH-2*PAD)
        v = (height-2*y-1)/(height-2*PAD)
        edge = np.maximum(abs(u), abs(v))
        stitch = np.exp(-((edge-STITCH)/.013)**2)
        welt = np.exp(-((edge-WELT)/.013)**2)
        pinch = folds(u, v, side)
        shade += 29*pinch + 9*welt - 24*stitch
        relief += 7*pinch + 1.3*welt - 2*stitch
        rough += .06*stitch - .04*welt
        occlusion -= .10*stitch
    rgb = ImageColor.getrgb(colour) + np.rint(shade[..., None])
    orm = np.dstack((occlusion, np.rint(rough*64)/64, np.zeros_like(rough)))
    heightmap = Image.fromarray(np.rint(128+19*relief).clip(0, 255).astype("uint8"))
    return (Image.fromarray(rgb.clip(0, 255).astype("uint8")),
            Image.fromarray(np.rint(orm*255).astype("uint8")),
            normals(heightmap, Finish(1, depth=1.4 if side else .57)))


def sofa_maps(models, woods, fabrics, linen):
    """Keep the sewn UVs on the covers and fit each box face into its own fabric strip."""
    strips = {}
    for colour, grain in woods.items():
        wood = grain.resize((WIDTH, WOOD_HEIGHT))
        finish = Finish(.53, depth=.32)
        strips[colour] = wood, Image.new("RGB", wood.size, finish.packed), normals(wood, finish)
    for colour, side in zip(fabrics, (0, 0, -1, 1), strict=True):
        strips[colour] = cloth(colour, linen, side)
    size = WIDTH, sum(c.height for c, _, _ in strips.values())
    maps = [Image.new("RGB", size) for _ in range(3)]
    y = 0
    patches = {}
    for colour, images in strips.items():
        for atlas, image in zip(maps, images):
            atlas.paste(image, (0, y))
        patches[colour] = (PAD, y+PAD), np.array(images[0].size)-2*PAD
        y += images[0].height

    def print_sofa():
        return maps[0]

    for model in models:
        for i, (colour, shape) in enumerate(model.parts):
            origin, span = patches[colour]
            shape.uv0[:] = (origin+shape.uv0*span)/size
            model.parts[i] = print_sofa, shape
    return print_sofa, (maps[1], maps[2])
