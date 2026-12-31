"""Roughness, metal and relief for selected finishes. Everything without an entry stays matte."""

from dataclasses import dataclass
from io import BytesIO

import numpy as np
from PIL import Image

MATTE = 0xFF, 0xFF, 0x00


@dataclass(frozen=True)
class ThinGlass:
    """Linear RGBA and roughness shared by all one-sided walls in the same batch."""
    rgba: tuple[float, float, float, float]
    roughness: float


@dataclass(frozen=True)
class Finish:
    """The depth spans from the darkest to the brightest tone of a print, counted in pixels."""
    roughness: float
    metal: float = 0
    depth: float = 0

    @property
    def packed(self):
        """Occlusion, roughness and metal as one glTF texel."""
        return 0xFF, round(255 * self.roughness), round(255 * self.metal)


def _height(image):
    """Dark joints and grain lie deep. A soft blur keeps the noise of the print out of the relief."""
    tone = np.asarray(image.convert("L"), float) / 255
    for axis in (0, 1):
        tone = (np.roll(tone, 1, axis) + 2 * tone + np.roll(tone, -1, axis)) / 4
    return (tone - tone.min()) / max(np.ptp(tone), 1e-6)


def normals(image, finish):
    """Slopes of a repeating print. Green points up the image."""
    height = _height(image) * finish.depth
    x = (np.roll(height, 1, 1) - np.roll(height, -1, 1)) / 2
    y = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) / 2
    normal = np.dstack((x, y, np.ones_like(x)))
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    return Image.fromarray(np.rint(127.5 + 127.5 * normal).astype("uint8"))


def packed(image, finish):
    """Deep joints collect dirt and shade. They are rougher and darker than the surface."""
    deep = 1 - np.clip(_height(image) * 2, 0, 1)
    occlusion = 1 - 0.5 * deep
    roughness = finish.roughness + (1 - finish.roughness) * 0.6 * deep
    maps = np.dstack((occlusion, roughness, np.full_like(deep, finish.metal)))
    return Image.fromarray(np.rint(255 * maps).astype("uint8"))


def png(image):
    data = BytesIO()
    image.save(data, format="PNG", optimize=True)
    return data.getvalue()


def dress(out, material, finish_map, normal_map=None):
    """Add the maps to a glTF material. Return the same material."""
    def texture(image):
        source = out.add("images", {"bufferView": out.view(png(image)), "mimeType": "image/png"})
        return {"index": out.add("textures", {"source": source})}
    pbr = material["pbrMetallicRoughness"]
    pbr["metallicRoughnessTexture"] = texture(finish_map)
    pbr["metallicFactor"] = 1
    if normal_map is not None:
        material["occlusionTexture"] = pbr["metallicRoughnessTexture"]
        material["normalTexture"] = texture(normal_map)
    return material
