"""Bake a reusable diffuse and coverage atlas for the scalp, fine cards and braided sections."""

import struct
import zlib

import numpy as np

from .geometry import ramp


def chunk(key, data):
    return struct.pack(">I", len(data)) + key + data + struct.pack(">I", zlib.crc32(key + data))


def atlas(path, width=1024, height=512):
    rng = np.random.default_rng(4307)
    v, u = np.indices((height, width))
    t, x = v / (height - 1), u / (width - 1)
    wobble = 1.5 * np.sin(t * 11 + u*.028) + .36 * np.cos(t * 24)
    fiber = np.clip(np.round(u+wobble), 0, width-1).astype(int)
    noise = rng.normal(size=width)[fiber]
    coarse = rng.normal(size=width)[fiber//11]
    micro = rng.normal(size=x.shape)
    light = 91 + 18*noise + 11*coarse + 7*micro + 11*np.sin(t * 12 - x * 25)
    card = (x - .392) / .342
    edge = np.minimum(card, 1-card)
    split = .94 + .067 * noise + .035 * coarse + .032 * micro
    alpha = ramp(-.02, .115, edge + .032*noise) * ramp(split, split-.16, t)
    alpha *= ramp(-.09, .1, t)
    fade = ramp(1., .69, t + .05*micro + .025*noise)
    alpha = np.where(x < .38, fade, np.where(x > .75, 1., alpha))
    light = np.where(x < .38, light * (.72 + .26*t) + 10*micro, light)
    light = np.where(x > .75, light * (.78 + .23 * np.sin((x-.765)*14.4)), light)
    data = np.stack((light*1.03, light, light*.94, 255*alpha), -1).clip(0,255).astype("u1")
    rows = b"".join(b"\0" + row.tobytes() for row in data)
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
                     + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))
