"""Measurements in metres. The order matches Costumes.names on both adult rigs."""

from collections.abc import Callable
from dataclasses import dataclass

from . import ball, fantasy, festival


@dataclass(frozen=True)
class Cut:
    decorate: Callable
    neck: str
    sleeve: float   # from shoulder (0) through elbow (1) to wrist (2)
    hem: float      # fraction of hip height above the feet
    ease: float     # torso
    puff: float     # extra fullness above the sleeve cuff
    flare: float    # extra fullness above the trouser cuff

    @property
    def style(self):
        return self.decorate.__name__


CUTS = {
    2: Cut(festival.sailor, "vee", 0.58, 0.33, 0.018, 0.005, 0.035),
    3: Cut(festival.pirate, "shirt", 1.48, 0.46, 0.011, 0.031, 0.019),
    4: Cut(festival.jester, "high", 0.72, 0.61, 0.021, 0.035, 0.042),
    5: Cut(festival.pumpkin, "high", 1.78, 0.33, 0.009, 0, 0),
    6: Cut(festival.clock, "shirt", 0.83, 0.46, 0.015, 0.008, 0.026),
    7: Cut(ball.fjord, "round", 1.78, 0.33, 0.024, 0.014, 0.016),
    8: Cut(ball.raven, "high", 1.78, 0.33, 0.012, 0.008, 0.006),
    9: Cut(ball.forest, "boat", 0, 0.70, 0.005, 0, 0.011),
    10: Cut(fantasy.reef, "bias", 0, 0.33, 0.007, 0, 0.045),
    11: Cut(ball.stars, "vee", 1.48, 0.46, 0.022, 0.045, 0.032),
    12: Cut(ball.owl, "high", 1.78, 0.46, 0.015, 0.017, 0.021),
    13: Cut(ball.bloom, "square", 0.49, 0.70, 0.006, 0.033, 0.013),
    14: Cut(ball.aurora, "round", 1.78, 0.33, 0.016, 0.023, 0.042),
    15: Cut(fantasy.moth, "round", 0, 0.61, 0.004, 0, 0.008),
    16: Cut(fantasy.dragon, "high", 1.20, 0.33, 0.016, 0.009, 0.013),
}
