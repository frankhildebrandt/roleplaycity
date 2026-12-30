"""Simulate paper grain, halation and split-tone printing on single-channel negatives."""

import numpy as np
from PIL import Image, ImageColor, ImageFilter

INK = "101822 284457 718a95 d3c8ae f8e5be"
COPPER = "16161a 56392f a96143 e0b383 f7e9c9"
FOG = "171f21 425257 879a9a c5c9bc f6f0dc"
NIGHT = "080f1c 1a3450 665472 d68665 ffdf9d fff7db"
CLOUD = "181d23 3a444c 707a81 afb1af f6eee0"


def negative(data):
    return Image.fromarray(data.clip(0, 255).astype('uint8'))


def noise(rng, size, scale, stretch=1):
    """Vary the correlation length independently along the two axes."""
    w, h = size
    field = rng.standard_normal((max(2, round(h/scale)), max(2, round(w/scale/stretch))))
    return np.asarray(Image.fromarray(field.astype('f')).resize(size, Image.Resampling.BICUBIC))


def develop(image, size, rng, tones):
    image = image.resize(size, Image.Resampling.LANCZOS)
    flare = image.point(lambda v: max(0, v-155)).filter(ImageFilter.GaussianBlur(5))
    air = np.asarray(image, float) + .36*np.asarray(flare)
    w, h = size
    y, x = np.indices((h, w))
    air *= 1-.48*((x/w-.5)**2+(y/h-.5)**2)
    air += rng.normal(0, 3.2, air.shape)
    dyes = [ImageColor.getrgb('#'+c) for c in tones.split()]
    curve = np.linspace(0, 255, len(dyes))
    lut = np.column_stack([np.interp(np.arange(256), curve, channel) for channel in zip(*dyes)])
    return Image.fromarray(lut[air.clip(0, 255).astype('uint8')].astype('uint8'))
