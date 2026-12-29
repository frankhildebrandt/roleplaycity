"""Chain links, a toothed zip and individual eyelets below the belt line."""

import numpy as np

from bottoms.hardware import Mount
from bottoms.street import chain
from dresses.couture import eyelet, lacing
from underwear.panels import BAND, BUTTON, STITCH


def club(front, hip):
    """Draw three fine straps onto a tilted ring at one hip."""
    at = np.array([0.088, hip - 0.096])
    for i, end in enumerate(([-0.132, hip - 0.038], [-0.134, hip - 0.090], [0.134, hip - 0.039])):
        arc = np.linspace(at, end, 16)
        arc[:, 1] -= (0.008 + i * 0.005) * np.sin(np.linspace(0, np.pi, len(arc)))
        front.tape(arc[1:], 0.010 if i == 1 else 0.016, BAND, 0.006)
    Mount(front, at, 0.011).ring([1, 0.32], 20, 17, 3.2)
    for x in (-0.117, 0.122):
        front.button(x, hip - 0.048, 0.005, 0.011)


def kilt(front, hip):
    """Hold the wallet chain with two small tabs above the knife pleats."""
    a, b = np.array([-0.032, hip - 0.059]), np.array([0.134, hip - 0.044])
    for x, y in (a, b):
        front.tape(np.linspace([x - 0.005, y + 0.027], [x, y - 0.013], 5), 0.021, BAND)
    chain(front, a, b)
    for drop in (0.063, 0.101):
        flap = np.linspace([-0.139, hip - drop], [-0.073, hip - drop - 0.014], 7)
        front.tape(flap, 0.021, BAND, 0.007)
        front.button(*flap[-2], 0.007, 0.011)


def zip_mini(front, hip, bottom):
    """Set staggered teeth into the welt, with a round pull hanging from the slider."""
    zipline = np.linspace([0.074, hip - 0.024], [-0.032, bottom + 0.011], 26)
    front.tape(zipline, 0.033, BAND)
    front.tape(zipline, 0.017, STITCH, 0.007)
    for i, (x, y) in enumerate(zipline[1:-1]):
        d = 0.003 * (-1)**i
        tooth = np.array([[x - 0.006 + d, y - 0.002], [x + 0.006 + d, y + 0.002]])
        front.tape(tooth, 0.0045, BUTTON, 0.009)
    front.button(*zipline[2], 0.010, 0.012)
    Mount(front, zipline[2] + [0.001, -0.020], 0.018).ring([0.10, 1], 18, 12, 3)
    for side in (-1, 1):
        trace = np.linspace([side * 0.117, hip - 0.030], [side * 0.138, bottom + 0.023], 16)
        trace[:, 0] -= side * 0.018 * np.sin(np.linspace(0, np.pi, len(trace)))
        front.tape(trace, 0.0035, STITCH)


def corset(front, hip):
    """Tie both stays together and carry their lines into a pointed front panel."""
    end = hip - 0.177
    lacing(front, hip - 0.030, end, 0.046, 6)
    for sign in (-1, 1):
        tip = np.linspace([0.034 * sign, end], [0, end - 0.041], 5)
        front.tape(tip, 0.015, BAND, 0.002)
    eyelet(front, 0, end - 0.041, 0.008)
