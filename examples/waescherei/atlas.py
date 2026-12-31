"""Pack one print and its hardware into one material, retaining a separate repeating weave."""

from dataclasses import replace

import numpy as np
from PIL import Image

from examples.finish import MATTE, Finish, packed
from examples.restaurant.export import source
from paint import FINISHES, GOLD, OAK, SEA, WALNUT


def padded(image):
    """Leave a guard band above and below the print for linear filtering."""
    pixels = np.pad(np.asarray(image), ((4, 28), (4, 4), (0, 0)), mode="edge")
    return Image.fromarray(pixels)


def printed(levels, label, finish, finishes):
    """Store colour and the matching roughness and metal swatches at identical UVs."""
    paper = label()
    image = padded(paper)
    orm = padded(packed(paper, finish) if finish else Image.new("RGB", paper.size, MATTE))
    colours = dict.fromkeys(p for level in levels for p, _ in level.parts if isinstance(p, str))
    palette = {**FINISHES, SEA: Finish(.46), OAK: Finish(.62), WALNUT: Finish(.55), GOLD: Finish(.31, .7)}
    width = image.width // len(colours)
    for i, colour in enumerate(colours):
        rect = (i*width, image.height-24, (i+1)*width, image.height)
        image.paste(colour, rect)
        orm.paste(palette[colour].packed if colour in palette else MATTE, rect)
        colours[colour] = ((i+.5)*width/image.width, 1-12/image.height)

    def atlas():
        return image

    for level in levels:
        for i, (paint, part) in enumerate(level.parts):
            if paint == label:
                uv = (4.5 + part.uv0 * (np.array(paper.size)-1)) / image.size
            elif paint in colours:
                uv = np.broadcast_to(colours[paint], part.uv0.shape)
            else:
                continue
            level.parts[i] = atlas, replace(part, uv0=uv)
    return source(levels, {**finishes, atlas: orm})
