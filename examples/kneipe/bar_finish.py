"""One colour atlas and one linear finish map per bar module, sharing the same UVs."""

from functools import lru_cache

import numpy as np
from PIL import Image

from oak import endgrain, heartwood
from surfaces import Atlas, TILES
from tap_finish import alloy, ceramic, medallion, tray

BAR = {"kneipe_" + key for key in ("tresen", "tresen_kurz", "tresenecke", "regal", "zapfanlage")}
HARDWARE = {"brass": (104, 221), "gold": (73, 240), "honey": (61, 242), "iron": (165, 48),
            "night": (137, 0), "ink": (187, 0), "teal": (114, 0), "badge": (69, 0), "walnut": (145, 0)}


@lru_cache(maxsize=None)
def tile(key):
    """Keep cut wood, wiped lacquer and metal wear in register in both maps."""
    if key in ("barwood", "shelfwood", "skirt", "lacquer"):
        return heartwood(key)
    if key == "endgrain":
        return endgrain()
    if key in ("tapgold", "chrome", "thread", "nickel", "spun"):
        return alloy(key)
    if key in ("satin", "perforated"):
        return tray(key)
    if key.endswith("_face"):
        return medallion(key[:-5])
    return ceramic(key)


def panelling(model):
    """Keep the upright grain at the same scale on a narrow slat and a wide cabinet door."""
    points = np.array(list(model.points))
    for i, (key, uv) in enumerate(model.paint):
        if key not in ("beam", "upright", "paint"):
            continue
        a, b, c, _ = points[model.faces[i]]
        w, h = np.linalg.norm(b-a), np.linalg.norm(c-b)
        if key != "beam":
            w, h, uv = h, w, [(v, u) for u, v in uv]
        color = "lacquer" if key == "paint" else "skirt"
        model.paint[i] = color, [(.5 + (u-.5)*w/1.8, .5 + (v-.5)*h) for u, v in uv]


def coated(models):
    """Register only the extra swatches requested by these meshes in the pub's atlas."""
    for model in models:
        panelling(model)
    keys = {key for model in models for key, _ in model.paint}
    for key in keys - HARDWARE.keys():
        TILES[key] = lambda name=key: tile(name)[0]
    atlas = Atlas(models)
    finish = Image.new("RGB", atlas.image.size, (255, 145, 0))
    for key, (x, y, w, h) in atlas.rects.items():
        if key in HARDWARE:
            finish.paste((255, *HARDWARE[key]), (x-4, y-4, x+w+4, y+h+4))
        else:
            values = np.asarray(tile(key)[1])
            padded = np.pad(values, ((4, 4), (4, 4), (0, 0)), "edge")
            finish.paste(Image.fromarray(padded), (x-4, y-4))
    atlas.image = atlas.image.quantize(256, method=Image.Quantize.MEDIANCUT)
    return atlas, finish.reduce(2)
