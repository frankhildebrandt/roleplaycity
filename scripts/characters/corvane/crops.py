"""Ten cropped tops 270-279. Every hem closes below the bust and openings above it are backed with cloth."""

from copy import deepcopy

import numpy as np

from gltf import normals
from tops.cuts import Cut
from tops.waists import variants
from underwear import finish
from underwear.panels import SKIN, STITCH

from . import crops_details as details, crops_shapes as shapes
from .lounge_tops import Shirt, make

SLOTS = {"top": range(270, 280)}

# A hem above 300 mm is sewn to the skin, so raised arms cannot lift it. Longer ones hang freely.
# Style, length, neckline front and back, neck and shoulder width, sleeve, ease, neck binding, hem band.
CROPS = {
    270: Shirt(Cut("crew", 288, 26, 4, 88, 0, 1.86, 6, 11, 16), 18, 0, details.plain, shapes.ribs),
    271: Shirt(Cut("raglan", 278, 22, 4, 88, 0, 0.98, 8, 15, 11), 15, 0, details.plain, shapes.raglan),
    272: Shirt(Cut("tee", 296, 34, 8, 88, 0, 0.47, 9, 12, 10), 10, 0, details.pocket, shapes.stitched),
    273: Shirt(Cut("gothic", 318, 27, -8, 78, 0, 1.84, 6, 6, 11), 42, 0, details.blouse, shapes.stays, gather=9),
    274: Shirt(Cut("bandeau_shirt", 297, 96, -12, 80, 0, 1.84, 6, 0, 12), 42, 0, details.open_blouse,
               shapes.bandeau, gather=9),
    275: Shirt(Cut("torn", 322, 78, 66, 0, 0, 0.52, 10, 5, 5), 8, 0, details.torn, shapes.torn),
    276: Shirt(Cut("crochet", 290, 74, 60, 100, 140, 0, 6, 10, 9), 9, 0, details.crochet, shapes.cups),
    277: Shirt(Cut("ladder", 446, 56, 40, 92, 136, 0, 5, 10, 12), 10, 0, details.braids, shapes.ladder),
    278: Shirt(Cut("halter_v", 336, 88, 118, 60, 90, 0, 5, 9, 14), 7, 0, details.plain, shapes.mesh),
    279: Shirt(Cut("halter_high", 292, -46, 112, 57, 86, 0, 5, 26, 14), 7, 0, details.ringed, shapes.underbust),
}


def line(top, model, index):
    """Bake the lined cups of a mesh top as a part of their own, which no choice of cloth makes thinner."""
    piece = deepcopy(top)
    v = piece.values
    v["cups"] = np.minimum.reduce((v["y"] - shapes.UNDERBUST, 150 - abs(v["x"]), -16 - v["y"], 200 * (0.4 - v["back"])))
    piece.cut(piece.values["cups"], SKIN)
    piece.binding(piece.values["cups"], 4, STITCH)
    v = piece.values
    v["normal"] = normals(v["outer"], piece.faces)
    lift = v["normal"]
    if model.gender == "female":
        # At the sternum the opposing normals would fold the lining across itself.
        blend = np.clip(abs(v["x"]) / 16, 0, 1)[:, None]
        lift = blend * lift + (1 - blend) * [0, 0, -1]
    v["outer"] = v["outer"] + 0.0012 * lift
    v.pop("backEase")
    finish.garment(piece, model, f"topCups{index}")


def bake(room, slot, index):
    """Sew a top and fit the bare waist below a short one to every waistband."""
    shirt = CROPS[index]
    piece = make(room, index, shirt)
    if shirt.shape is shapes.mesh:
        line(piece, room.model, index)
    if shirt.cut.drop < 400:
        variants(piece, room.block, room.waists, index)
