"""Pack all prints and solid swatches for the three levels into one padded RGB atlas."""

from io import BytesIO
from math import ceil, sqrt

import numpy as np
from PIL import Image


def key(paint):
    return paint if isinstance(paint, str) else id(paint)


def swatch(paint):
    """Transpose tall posters so they share rows with the horizontal shelf labels."""
    if isinstance(paint, str):
        return Image.new("RGB", (4, 4), paint)
    return paint.transpose(Image.Transpose.TRANSPOSE) if paint.height > paint.width else paint


class Atlas:
    border = 6

    def __init__(self, models):
        prints = {key(p): p for m in models for p, *_ in m.faces}
        tiles = {name: swatch(paint) for name, paint in prints.items()}
        pad = 2 * self.border
        area = sum((image.width + pad) * (image.height + pad) for image in tiles.values())
        width = max(max(i.width for i in tiles.values()) + pad, ceil(sqrt(area)))
        width = ceil(width / 16) * 16
        self.regions = {}
        rows, height = [], 0
        for name, tile in sorted(tiles.items(), key=lambda item: -item[1].height):
            row = next((r for r in rows if r[0] + tile.width + pad <= width), None)
            if row is None:
                row = [0, height]
                rows.append(row)
                height += tile.height + pad
            self.regions[name] = row[0] + self.border, row[1] + self.border, tile.width, tile.height
            row[0] += tile.width + pad
        self.image = Image.new("RGB", (width, ceil(height / 16) * 16), "#384d4b")
        for name, tile in tiles.items():
            x, y, _, _ = self.regions[name]
            b = self.border
            patch = np.pad(np.asarray(tile), ((b, b), (b, b), (0, 0)), mode="edge")
            self.image.paste(Image.fromarray(patch), (x - b, y - b))

    def uv(self, paint, uv):
        x, y, w, h = self.regions[key(paint)]
        if isinstance(paint, str):
            u, v = .5, .5
        else:
            u, v = uv[::-1] if paint.height > paint.width else uv
        return (x + .5 + u * (w - 1)) / self.image.width, (y + .5 + v * (h - 1)) / self.image.height

    def material(self, out):
        data = BytesIO()
        self.image.save(data, format="PNG")
        source = out.add("images", {"bufferView": out.view(data.getvalue()), "mimeType": "image/png"})
        index = out.add("textures", {"source": source})
        return out.add("materials", {"pbrMetallicRoughness": {
            "baseColorTexture": {"index": index}, "metallicFactor": 0}})
