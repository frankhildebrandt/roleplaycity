"""Stack layers of short hair. Each rests on the hair below it, so its tips thin out there instead of sinking in."""

import numpy as np
from scipy.ndimage import map_coordinates

from groom import unit
from .comb import fan, settled
from .drape import EAR, settle
from .geometry import farther, ramp
from .mesh import Sheet, shade

COLUMNS = 65
STEPS = 50
# Space between two layers. Uneven strands and the flat faces between them use up most of it.
GAP = 2.8
# Shares of the way from the whorl to the hairline. Long fringes run past it.
WAY = np.arange(1.6 * STEPS + 1)[:, None] / STEPS


class Layers:
    """Comb layers from the whorl in all directions and keep how high the hair lies between whorl and hairline."""

    def __init__(self, skull, lift, combed):
        """Begin on short hair, whose lift depends on the place on the scalp."""
        self.skull = skull
        self.turn = np.linspace(-1, 1, COLUMNS)
        rays = fan(skull, self.turn, WAY, sideburn=0.)
        self.height = settled(lift(skull.surface(rays)), WAY, combed)

    def lay(self, reach, lift, *, front=0., over=0., rows=24):
        """Return the next layer and how far it reaches in every column, where one is the hairline.

        Its front may grow over the forehead and its sides over the ears."""
        a = abs(self.turn)
        share = reach + (1 + front - reach) * ramp(.23, .12, a) if front else np.full(COLUMNS, reach)
        ears = ramp(.36, .47, a) * ramp(.72, .56, a)
        share = share + over * ears
        t = WAY / share
        height = farther(lift * (.72 + .28 * ramp(0, .5, t) - .45 * ramp(.6, 1, t)), self.height + GAP, 1.5)
        self.height = np.where(t <= 1, height, self.height)
        t = np.linspace(0, 1, rows)[:, None]
        way = t * share
        height = map_coordinates(height, (way * STEPS, np.broadcast_to(np.arange(COLUMNS), way.shape)), order=1, mode="nearest")
        rays = fan(self.skull, self.turn, way, sideburn=0.)
        paths = self.skull.surface(rays, height)
        if over:
            for side in (1, -1):
                hung = paths * [side, 1, 1]
                settle(hung, self.skull.ears + EAR + 2.)
                paths += (hung * [side, 1, 1] - paths) * (ears * (self.turn * side > 0))[:, None]
        grown = ramp(0, .2, t)[..., None]
        return Sheet(paths, normals=unit(shade(paths, closed=True) * grown + self.skull.normal(rays) * (1.02 - grown))), share


def layered(g, lift, layers, *, combed=True, front=0., over=0., ragged=.10, strength=.3, tip=14., locks=26, size=(12., 24.),
            drift=3., slant=0.):
    """Lay layers given as (reach, lift) over short hair, from the lowest to the uppermost, and break them up with locks.

    The less of a layer the next one leaves uncovered, the finer are its locks."""
    hair = Layers(g.skull, lift, combed)
    sheets, shares = zip(*[hair.lay(reach, high, front=front * (i + 2) / (len(layers) + 1), over=over * (1 - i / len(layers)))
                           for i, (reach, high) in enumerate(layers)])
    for sheet, share, above in zip(sheets, shares, (*shares[1:], 0 * shares[0])):
        hidden = above / share
        scale = 1 - .6 * hidden.mean()
        g.cover(sheet, 13, 49, panels=8, tip=tip, ragged=ragged, strength=strength)
        g.locks(sheet, round(locks / scale), columns=4, size=np.multiply(size, scale), depth=1.4, lift=(.4, 2.4), tip=tip * 1.3,
                drift=drift * scale, slant=slant, start=(.05, .4), reach=(.9 - ragged, 1.03), hidden=hidden)
