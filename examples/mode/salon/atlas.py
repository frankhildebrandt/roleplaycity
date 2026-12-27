"""Fold all solid finishes and printed fabric into one draw call per detail level."""

import numpy as np
from PIL import Image

from examples.restaurant.export import source


def key(paint):
    return paint if isinstance(paint, str) else id(paint)


def layout(ordered, width):
    """Measure rows before baking to avoid unused space beside large textile prints."""
    positions = {}
    x = y = height = 0
    for name, patch in ordered:
        if x + patch.width > width:
            x, y = 0, height
        positions[name] = x, y
        x += patch.width
        height = max(height, y + patch.height)
    return width*height, width, height, positions


def atlas(levels):
    """Provide edge padding for linear filtering and sample solid swatches at their centres."""
    tiles = {key(p): Image.new("RGB", (4, 4), p) if isinstance(p, str) else p
             for level in levels for p, _ in level.parts}
    pad = 6
    edges = ((pad, pad), (pad, pad), (0, 0))
    patches = {name: Image.fromarray(np.pad(np.array(tile), edges, mode="edge")) for name, tile in tiles.items()}
    ordered = sorted(patches.items(), key=lambda pair: -pair[1].height)
    minimum = max(p.width for p in patches.values())
    _, width, height, positions = min(layout(ordered, w) for w in range(minimum, 1025, 16))
    sheet = Image.new("RGB", (width, height))
    for name, patch in patches.items():
        sheet.paste(patch, positions[name])

    def texture():
        return sheet

    for level in levels:
        for i, (paint, part) in enumerate(level.parts):
            name = key(paint)
            uv = .5 if isinstance(paint, str) else part.uv0
            origin = np.array(positions[name]) + pad + .5
            part.uv0[:] = (origin + uv * (np.array(tiles[name].size) - 1)) / sheet.size
            level.parts[i] = texture, part
    return source(levels)
