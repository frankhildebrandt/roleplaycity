"""Calculate the steps of every kind of shoe on every floor. Requires NumPy.

A step excites the modes of floor and sole. A small hard heel touches for a fraction of a millisecond and reaches
the high modes, a rubber sole for several milliseconds and leaves only a thud and the friction of the tread.
"""

import numpy as np

RATE = 24000
VARIANTS = 5

# Contact time in seconds, own modes as (hertz, decay, strength), weight of the thud and
# friction as (hertz, width, attack, decay, strength).
SHOES = {
    "pin": (0.00016, [(2450, 0.007, 1.9), (3900, 0.005, 1.7), (6100, 0.003, 1.1)], 0.05, (5200, 2200, 0.0005, 0.006, 0.18)),
    "block": (0.00024, [(820, 0.011, 0.8), (1480, 0.010, 1.4), (2700, 0.007, 1.0)], 0.16, (3400, 1500, 0.0008, 0.007, 0.14)),
    "leather": (0.00052, [(450, 0.010, 0.8), (930, 0.007, 0.6)], 0.24, (2100, 1100, 0.003, 0.028, 0.24)),
    "boot": (0.00110, [(210, 0.020, 1.0), (360, 0.015, 0.9)], 0.75, (1500, 900, 0.004, 0.034, 0.36)),
    "sneaker": (0.0038, [(150, 0.014, 0.4)], 0.20, (2700, 1500, 0.009, 0.036, 0.30)),
    "sandal": (0.0012, [(560, 0.007, 0.3)], 0.10, (1450, 750, 0.0008, 0.027, 0.95)),
    "soft": (0.0062, [(120, 0.018, 0.5)], 0.42, (720, 420, 0.004, 0.016, 0.32)),
}
# Modes, how much longer the contact lasts on it, share of the thud and of the friction.
FLOORS = {
    "asphalt": ([(360, 0.006, 0.5), (900, 0.004, 0.5), (2200, 0.0026, 0.45), (4300, 0.0016, 0.35)], 1.15, 0.8, 1.35),
    "paving": ([(430, 0.009, 0.5), (1020, 0.008, 0.6), (2300, 0.006, 0.55), (4600, 0.004, 0.45)], 1.0, 0.9, 1.0),
    "tile": ([(690, 0.020, 0.45), (1560, 0.019, 0.7), (2850, 0.015, 0.65), (4700, 0.011, 0.5), (7100, 0.007, 0.3)], 0.85, 0.7, 0.7),
    "wood": ([(124, 0.034, 0.42), (212, 0.030, 0.45), (345, 0.026, 0.45), (590, 0.018, 0.40), (980, 0.012, 0.35),
              (1640, 0.008, 0.30), (2600, 0.005, 0.22)], 1.3, 1.2, 0.8),
    "metal": ([(318, 0.045, 0.40), (537, 0.055, 0.50), (874, 0.050, 0.55), (1390, 0.042, 0.55), (2160, 0.034, 0.45),
               (3320, 0.024, 0.40), (4910, 0.015, 0.30)], 0.9, 1.0, 0.18),
}
# Grains, their pitch between two frequencies, decay and spread of strength, then the thud and the seconds they fall.
GROUNDS = {
    "grass": (240, 900, 5200, 0.0011, 1.0, 0.45, 0.20),
    "sand": (900, 1300, 6500, 0.0006, 0.5, 0.16, 0.22),
    "gravel": (64, 1700, 9000, 0.0026, 1.6, 0.40, 0.24),
    "snow": (420, 1500, 7600, 0.0009, 0.9, 0.35, 0.27),
}


def noise(count, middle, width, random):
    """Return noise of one band with an effective value of one."""
    bins = np.fft.rfftfreq(count, 1 / RATE)
    clip = np.fft.irfft(np.fft.rfft(random.standard_normal(count)) * np.exp(-((bins - middle) / width) ** 2), count)
    return clip / np.sqrt((clip * clip).mean())


def reach(pitch, touch):
    """Tell how strongly a half-sine push of this length excites a mode."""
    x = 2 * pitch * touch
    return 0.785 if abs(x - 1) < 1e-3 else abs(np.cos(np.pi * x / 2) / (1 - x * x))


def trim(clip):
    """End 46 dB below the peak, but not within the 40 ms that set the level."""
    last = np.nonzero(np.abs(clip) > np.max(np.abs(clip)) * 0.005)[0][-1]
    clip = clip[:max(round(0.045 * RATE), last + 1)].copy()
    clip[-120:] *= np.linspace(1, 0, 120)
    return clip


def contact(shoe, floor, random):
    """Set one sole down on a hard floor."""
    touch, own, weight, (middle, width, attack, decay, friction) = SHOES[shoe]
    modes, give, thud, rough = FLOORS[floor]
    after = np.arange(round(0.5 * RATE)) / RATE
    touch = touch * give * random.uniform(0.86, 1.16)
    clip = np.zeros(len(after))
    for pitch, ring, strength in modes + own:
        pitch *= random.uniform(0.965, 1.035)
        strength *= random.uniform(0.65, 1.35) * reach(pitch, touch)
        clip += strength * np.sin(2 * np.pi * pitch * after) * np.exp(-after / (ring * random.uniform(0.85, 1.15)))
    clip *= np.minimum(after / max(touch / 2, 1 / RATE), 1)
    clip += weight * thud * np.sin(2 * np.pi * random.uniform(76, 92) * after) * np.exp(-after / 0.022) * np.minimum(after / 0.003, 1)
    scrape = noise(len(after), middle, width, random) * np.minimum(after / attack, 1) * np.exp(-after / decay)
    return trim(clip + friction * rough * random.uniform(0.8, 1.2) * scrape)


def crush(ground, random):
    """Press loose ground together under the heel and then under the ball. Every grain rings on its own."""
    grains, low, high, ring, spread, weight, seconds = GROUNDS[ground]
    after = np.arange(round((seconds + 0.08) * RATE)) / RATE
    clip = np.zeros(len(after))
    for start, share in ((0.0, 0.55), (0.42 * seconds, 0.45)):
        for at in start + 0.55 * seconds * random.beta(1.4, 3.2, round(grains * share)):
            since = after[round(at * RATE):] - at
            pitch = low * (high / low) ** random.random()
            tone = np.sin(2 * np.pi * pitch * since) * np.exp(-since / (ring * random.uniform(0.6, 1.6)))
            clip[-len(since):] += np.exp(spread * random.standard_normal()) * tone * (since >= 0)
        since = np.maximum(after - start, 0)
        push = np.sin(2 * np.pi * random.uniform(68, 88) * since) * np.exp(-since / 0.03) * np.minimum(since / 0.006, 1)
        clip += weight * share * np.sqrt(grains) * push
    return trim(clip)


def clips():
    """Name every step with a function that calculates it. The seed only depends on the name."""
    named = {}
    for variant in range(1, VARIANTS + 1):
        for i, shoe in enumerate(SHOES):
            for j, floor in enumerate(FLOORS):
                seed = [variant, i, j]
                named[f"{shoe}{floor}{variant}"] = lambda s=shoe, f=floor, r=seed: contact(s, f, np.random.default_rng(r))
        for j, ground in enumerate(GROUNDS):
            named[f"{ground}{variant}"] = lambda g=ground, r=[variant, 90, j]: crush(g, np.random.default_rng(r))
    return named
