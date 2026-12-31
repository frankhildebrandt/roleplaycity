"""Pack joinery, woven upholstery and flat trim in one padded atlas per furnishing."""

import numpy as np
from PIL import Image, ImageColor

from finishes import BERRY, BLUE, CHALK, FOG, GOLD, HONEY, INK, LINEN, OAK, SAGE, SAND, TIDE, WALNUT, WOOD
from upholstery import sofa_maps

GRAIN = {
    "ankleide": (WALNUT, WOOD), "buecherwand": (OAK, WOOD, WALNUT), "flechtstuhl": (WALNUT,),
    "duenenbeet": (OAK,), "kaminwand": (OAK, WALNUT), "kochinsel": (WALNUT, OAK), "kojenbett": (OAK,),
    "konsole": (WALNUT, OAK), "leinensofa": (OAK, WALNUT), "samtsofa": (WALNUT,),
    "schrank": (SAGE, FOG, OAK), "schreibtisch": (WALNUT, OAK), "tafel": (WALNUT, OAK),
    "waschtisch": (OAK, WALNUT), "wegleuchte": (OAK,),
}
WEAVE = {
    "flechtstuhl": (HONEY,), "kojenbett": (CHALK, LINEN), "leinensofa": (SAND, LINEN, TIDE, GOLD),
    "polsterbett": (CHALK, LINEN, TIDE), "samtsofa": (INK, BLUE, BERRY, GOLD), "store": ("#E4CCAA",),
}


def sample(colour, fabric):
    y, x = np.indices((64, 128))
    if colour == HONEY:
        warp = ((x//5 + y//3) % 2) == 0
        shade = np.where(warp, 16*np.sin(x%5*.78)-13, 14*np.sin(y%3*1.57)-8)
    elif fabric:
        shade = 8*((x+y) % 2 - .5) + 4*np.cos(y*2.7) + 3*np.sin(x*2.3)
    else:
        grain = y + 1.2*np.sin(x*.051+y*.13) + .62*np.sin(x*.094-y*.22)
        shade = 7*np.sin(grain*.51) + 4*np.sin(grain*2.15)
    shade += np.random.default_rng(42).integers(-3, 4, x.shape)
    pixels = ImageColor.getrgb(colour) + np.rint(shade[..., None])
    return Image.fromarray(pixels.clip(0, 255).astype("uint8"))


def finish(name, models, separate):
    """Retain separate artwork, glow and fire UVs. Share the same layout at every distance."""
    item = name.removeprefix("eigenheim_")
    woods, fabrics = GRAIN.get(item, ()), WEAVE.get(item, ())
    if item in ("leinensofa", "samtsofa"):
        grain = {colour: sample(colour, False) for colour in woods}
        paint, maps = sofa_maps(models, grain, fabrics, item == "leinensofa")
        separate[paint] = maps
        return
    if not woods and not fabrics:
        return
    colours = dict.fromkeys(p for m in models for p, _ in m.parts if isinstance(p, str) and p not in separate)
    surfaces = woods + fabrics
    flat = [p for p in colours if p not in surfaces]
    start = ((len(flat)+7)//8)*16
    atlas = Image.new("RGB", (128, start+64*len(surfaces)))
    for i, colour in enumerate(flat):
        x, y = 16*(i % 8), 16*(i//8)
        atlas.paste(colour, (x, y, x+16, y+16))
        colours[colour] = (x+8, y+8)
    for i, colour in enumerate(surfaces):
        y = start+64*i
        atlas.paste(sample(colour, colour in fabrics), (0, y))
        colours[colour] = (64, y+32)

    def image():
        return atlas

    for model in models:
        for i, (colour, shape) in enumerate(model.parts):
            if colour not in colours:
                continue
            if colour in surfaces:
                axes = np.argsort(np.ptp(shape.positions, axis=0))[::-1]
                x, y, z = shape.positions[:, axes].T
                uv = np.column_stack((x+.25*z, y+.33*z))
                span = np.maximum(np.ptp(uv, axis=0), (.42, .16))
                shape.uv0[:] = (uv-uv.min(0))/span*(112, 50) - (56, 25)
            else:
                shape.uv0[:] = 0
            shape.uv0[:] = (shape.uv0+colours[colour])/atlas.size
            model.parts[i] = (image, shape)
