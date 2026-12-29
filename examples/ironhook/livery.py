"""Common finishes of the Ironhook twin turboprop."""

from dataclasses import replace

import numpy as np
from PIL import Image

from examples.finish import Finish
from examples.glow import lamp

IVORY, NAVY, GOLD = "#C4C1B5", "#1D3548", "#BE8C3D"
STEEL, BLACK, RUBBER, ALLOY = "#606B71", "#21292D", "#232325", "#ACB5B8"
GLASS = "#243D51"
RED, GREEN = lamp("#DB3024"), lamp("#31BB84")
FINISHES = {NAVY: Finish(.34, .1), GOLD: Finish(.31, .45),
            STEEL: Finish(.38, .78), ALLOY: Finish(.29, .86), RUBBER: Finish(.69),
            BLACK: Finish(.42, .12), GLASS: Finish(.15, .26)}


def enamel():
    """Tile a slightly chalked off-white skin with fine dirt streaks in the slipstream."""
    rng = np.random.default_rng(1083)
    grain = rng.normal(size=(256, 256))
    streak = sum(np.roll(grain, i, 1) for i in range(34))/np.sqrt(34)
    marks = np.maximum(0, -streak-1.6)
    dust = np.zeros_like(grain)
    for n in (8, 24, 64):
        noise = rng.normal(size=(n, n))
        tile = Image.fromarray(np.tile(noise, (3, 3)).astype("float32"))
        dust += np.asarray(tile.resize((768, 768), Image.Resampling.BICUBIC))[256:512, 256:512]
    chips = np.maximum(0, -streak-2.79)
    tone = grain*1.2 + dust*1.64 + streak*1.5 - 8*marks - 39*chips
    return Image.fromarray(np.rint(tone[..., None] + (196, 193, 181)).astype("uint8"))


FINISHES[enamel] = Finish(.4, .09, depth=.08)


def paint(m):
    """Align the rolling grain on both the sides of the hull and the wing skins."""
    for i, (colour, part) in enumerate(m.parts):
        if colour == IVORY:
            x, y, z = part.positions.T
            uv = np.column_stack((y, x*.58+z)) / 2.45
            m.parts[i] = (enamel, replace(part, uv0=uv))
