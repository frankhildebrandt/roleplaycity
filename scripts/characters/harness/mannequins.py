"""Dress shop figures in Thornbuckle harnesses: python -m harness.mannequins [name...] from scripts/characters."""

import sys
from collections import namedtuple

import numpy as np

from corvane.mannequins import Figure as Wear, Library, dress, form, garments, sawn, weld

Figure = namedtuple("Figure", "body series cut leather metal form")
# Straps are thin. A finer grid and a little air keep them above the cloth and the coarse levels of the form.
DETAIL, AIR = 0.2, 0.006
HIP = 0.90
BODICE = Wear("female", ("bodies-1",), ("bra288", "briefs288"), 0x24232B, 0x24232B)

FIGURES = {
    "koppel": Figure("male", "leather", 10, 0xB4753A, 0xCFD6DD, 0x6F6B75),
    "regen": Figure("female", "club", 27, 0xB40A32, 0xCFD6DD, 0x6F6B75),
    "schwalbe": Figure("female", "gothic", 19, 0x941B25, 0xCFD6DD, 0x6F6B75),
    "gitter": Figure("male", "club", 29, 0xFF3D68, 0xCFD6DD, 0x6F6B75),
}


def outward(points):
    """Point away from the upright axis of the trunk and lift the straps on the shoulders."""
    around = points * (1, 0, 1)
    around /= np.maximum(np.linalg.norm(around, axis=1, keepdims=True), 1e-6)
    return around + np.array((0, 0.6, 0))


def straps(figure):
    """Split the harness into leather and metal."""
    library = Library(f"harness-{figure.series}-{figure.body}")
    name = f"harness{figure.cut}"
    points, faces, _ = library.garment(name)
    points = points + AIR * outward(points)
    part, = library.meshes[name]["primitives"]
    roles = library.read(part["attributes"]["TEXCOORD_1"]).reshape(-1, 2)[faces[:, 0], 0].round()
    for metal, color in enumerate((figure.leather, figure.metal)):
        yield (color, metal), [weld(points, faces[(roles == 1) == metal].astype(int))], DETAIL


if __name__ == "__main__":
    for title in sys.argv[1:] or FIGURES:
        figure = FIGURES[title]
        layers = [((figure.form, 0), [form(figure.body, HIP)], 1)]
        if figure.body == "female":
            layers += [((color, 0), [sawn(*mesh, HIP)], 1) for color, *mesh in garments(BODICE)]
        dress(f"thornbuckle_figur_{title}", [*layers, *straps(figure)], HIP)
