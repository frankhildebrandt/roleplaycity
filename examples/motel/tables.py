"""Birch tables with splayed feet and level bearing faces, in metres."""

from math import cos, sin, tau

import greenware as gw
from greenware.geom import profile_circle

import finishes
import wrapping
from examples.finish import Finish
from palette import BRASS, BRONZE, CEDAR, GOLD, OAK, PETROL


def foot(m, base, shoulder, radius, cuff, *, flare=1, far=False):
    """Loft horizontal rings so the timber sits flush on the ferrule even on a sloping leg."""
    x, y = base
    u, v, height = shoulder
    m.lathe(BRASS, (x, y, 0), [(radius, 0), (radius+.004, .004), (radius+.004, cuff)],
            sides=10, last=0)
    for level, sides in enumerate((10, 5, 3) if far else (10, 5)):
        start = 0 if level else cuff
        lower = profile_circle(radius, sides=sides)
        upper = [(a*flare+u-x, b*flare+v-y) for a, b in lower]
        leg = gw.loft([lower, upper], height-start, at=(x, y, start), crease_deg=55)
        m.put(CEDAR, leg, first=level, last=level)


def nightstand(m):
    """Keep the drawer between its cheeks, with the turned pull seated on the escutcheon."""
    m.finishes = {finishes.BIRCH: Finish(.48), finishes.JOINERY: Finish(.56), CEDAR: Finish(.53),
                  PETROL: Finish(.35), BRASS: Finish(.31, .82), BRONZE: Finish(.39, .74)}
    for x in (-.22, .22):
        for y in (-.171, .171):
            foot(m, (x, y), (x*.84, y*.86, .135), .028, .036)
        m.box(finishes.JOINERY, (x, 0, .3485), (.04, .42, .343), .008, last=1)
    m.box(finishes.BIRCH, (0, 0, .545), (.532, .465, .05), .01)
    m.box(finishes.BIRCH, (0, 0, .156), (.48, .42, .042), .006, last=1)
    m.box(OAK, (0, .016, .438), (.4, .38, .164), last=1)
    m.box(PETROL, (0, -.192, .438), (.396, .036, .144), .012, last=1)
    m.lathe(BRONZE, (0, -.21, .438), [(.035, 0), (.035, .006), (.03, .01)], 14, 0, axis="-y")
    m.lathe(BRASS, (0, -.22, .438), [(.018, 0), (.012, .007), (.012, .021), (.024, .027),
            (.028, .034), (.026, .044), (.019, .05), (.009, .053)], 14, 0, axis="-y")
    m.box(OAK, (0, 0, .26), (.49, .425, .52), first=2)
    m.solid("schrank", (0, 0, .285), (.52, .45, .57))


def veneer(m, profile, level, top):
    """Repeat the veneer only at radial seams and keep its cross grain at true profile length."""
    sides = (28, 12, 6)[level]
    rim = gw.revolve(profile, sides=sides, crease_deg=44)
    wrapping.band(m, rim, finishes.rim, top, finishes.rim, level, 4 if level < 2 else 2)


def side_table(m):
    """Turn the brass band between two wooden rims. Keep the 557 mm inlay and tripod at all LODs."""
    m.finishes = {finishes.rim: Finish(.54), finishes.tabletop: Finish(.42), CEDAR: Finish(.58),
                  GOLD: Finish(.28, .85), BRASS: Finish(.32, .78)}
    lower = [(.311, .478), (.325, .481), (.332, .489), (.333, .499), (.333, .524)]
    upper = [(.333, .532), (.33, .546), (.324, .553), (.315, .557)]
    band = [lower[-1], (.336, .526), (.336, .53), upper[0]]
    veneer(m, lower, 0, finishes.rim)
    m.lathe(GOLD, (0, 0, 0), band, 28, last=0)
    for level, rings in enumerate((upper, [lower[0], lower[2], upper[0], upper[-1]], [lower[0], upper[-1]])):
        veneer(m, rings, level, finishes.tabletop)
    for i in range(3):
        c, s = cos(tau*i/3), sin(tau*i/3)
        foot(m, (.244*c, .244*s), (.147*c, .147*s, .478), .031, .048, flare=1.32, far=True)
    m.solid("tisch", (0, 0, .2785), (.604, .604, .557))
