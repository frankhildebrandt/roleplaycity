"""The lectern with the guest book, the stone bowls of flowers and pampas grass and the lanterns along the aisle."""

from math import cos, pi, sin

import greenware as gw

from flora import Bouquet
from prints import BRASS, CREAM, FLAME, INK, PAPER, STONE, ash
from seating import grained


def bowl(m):
    """A turned bowl of sandstone with tall grass above roses."""
    m.lathe(STONE, (0, 0, 0), [(0, 0), (.17, 0), (.2, .03), (.31, .24), (.33, .4), (.3, .4), (.27, .3), (0, .3)], 30)
    flowers = Bouquet(m, 17)
    flowers.posy((0, 0, .42), .33, 22, 64)
    for i in range(7):
        a = 2*pi*i/7+.3
        flowers.plume((.1*cos(a), .1*sin(a), .4), (.42*cos(a), .42*sin(a), 1.45+.18*sin(5*i)), .1)
    for i in range(round(26/(1, 2, 6)[m.lod])):
        a = i*2.39996
        flowers.leaf((.22*cos(a), .22*sin(a), .55+.012*i), (.7*cos(a), .7*sin(a), .8), .19)
    flowers.bind()
    m.solid("bowl", (0, 0, .35), (.56, .56, .7))


def lectern(m):
    """A fan of ribs carries the open guest book. Guests stand at -Y."""
    for i in range(-2, 3):
        grained(m.box(ash, (i*.075, .03, .5), (.03, .2-.03*abs(i), 1), .006, (0, i*3.2, 0)), 2)
    m.box(STONE, (0, .03, .025), (.5, .34, .05), .012)
    grained(m.box(ash, (0, 0, 1.04), (.62, .44, .028), .008, (16, 0, 0)), 0)
    for side in (-1, 1):
        m.box(PAPER, (side*.115, 0, 1.066), (.225, .3, .018), .004, (16, side*2.5, 0))
    m.box(INK, (0, .004, 1.054), (.48, .32, .008), 0, (16, 0, 0))
    if m.near:
        for i in range(6):
            m.box(INK, (-.115, .09-.035*i, 1.103-.0101*i), (.15-.02*(i % 3), .003, .002), 0, (16, 0, 0))
        m.rail(BRASS, [(.05, -.08, 1.06), (.19, -.02, 1.081)], .0045, sides=6)
    flowers = Bouquet(m, 9)
    flowers.posy((-.29, .2, 1.1), .11, 7, 22, (-.5, .1, .8))
    flowers.bind()
    m.solid("lectern", (0, .02, .55), (.6, .42, 1.1))


def lantern(m):
    """Three candles of different height between slender brass bars, open to the wind from the sea."""
    m.lathe(ash, (0, 0, 0), [(0, 0), (.115, 0), (.12, .008), (.12, .026), (.11, .032), (0, .032)], 24)
    for a, r, h in ((.4, .048, .2), (2.5, .05, .14), (4.5, .05, .1)):
        at = (r*cos(a), r*sin(a), .032)
        m.lathe(CREAM, at, [(0, 0), (.03, 0), (.03, h), (0, h-.004)], 12)
        m.lathe(FLAME, at, [(0, h), (.01, h+.014), (.006, h+.034), (0, h+.055)], 8)
    bars = 4 if m.lod == 2 else 8
    for i in range(bars):
        x, y = .108*cos(2*pi*i/bars), .108*sin(2*pi*i/bars)
        m.rail(BRASS, [(x, y, .03), (x, y, .34)], .0035, sides=6)
    hoop = [(.108*cos(pi*i/8), .108*sin(pi*i/8), .34) for i in range(17)]
    m.rail(BRASS, hoop, .0055, sides=6)
