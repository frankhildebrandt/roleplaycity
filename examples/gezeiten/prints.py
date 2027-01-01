"""Colours and prints of Tidebound."""

from functools import cache

import numpy as np
from PIL import Image

from examples.glow import lamp

IVORY, BLUSH, APRICOT, RUST, WINE = "#F4ECDD", "#E9C3B6", "#E3A27C", "#B4603F", "#70303C"
SAGE, EUCALYPTUS, OLIVE, STEM = "#93A58D", "#6E8A75", "#536448", "#5E6545"
PAMPAS, STRAW = "#DDC9A6", "#B79E72"
LINEN, CREAM, PAPER = "#E6DCC8", "#F6F0E4", "#F1EADB"
STONE, SHADOW = "#CDC5B6", "#4A443C"
BRASS, INK, GLAZE, CHAMPAGNE = "#B8925A", "#1F3B45", "#EFEAE0", "#E7C573"
FLAME = lamp("#FFD08A")


@cache
def ash():
    """Pale oiled ash. The grain runs along U and repeats every metre."""
    rng = np.random.default_rng(41)
    y, x = np.indices((128, 256))
    along = 2*np.pi*x/256
    grain = y + 2.2*np.sin(along+y*.05) + .9*np.sin(2*along-y*.11)
    shade = 7*np.sin(grain*2*np.pi/16) + 4*np.sin(grain*2*np.pi/5.3) + rng.normal(0, 2.4, x.shape)
    return Image.fromarray(np.clip([204, 172, 128] + shade[..., None]*[1, .9, .7], 0, 255).astype("uint8"))
