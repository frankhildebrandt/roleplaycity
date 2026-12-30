"""Three strap harnesses: a cathedral window, a spider web and a rib cage."""

import numpy as np

from harness.gothic_shapes import band, disc, rivets, rosette, spider, throat

BOTH = (-1, 1)


def lancet(pin, half, foot, spring, apex):
    """Return the spots of one side of a pointed arch, from its foot to just below the apex."""
    rise = np.linspace(0, 1, 5)[:-1]
    return [pin(half, foot), *(pin(half * (1 - s**2), spring + s * (apex - spring)) for s in rise)]


def cathedral(h):
    """A tall traceried window on the back and a slim lancet over the sternum, standing on one studded belt."""
    crown, rose = h.ring(h.back(0, -20), 12), rosette(h, h.back(0, -92), 22)
    apex, foot = h.ring(h.front(0, -34), 12), -205
    for side in BOTH:
        for half in (39, -39):
            pin = lambda x, y: h.back(side * (41 + x), y)
            h.strap(*lancet(pin, half, -204, -184, -124), pin(0, -124), width=9)
        disc(h, h.back(side * 41, -125), 6)
        h.strap(*lancet(h.back, side * 82, -222, -120, -20)[:-1], crown, width=15)
        h.strap(*lancet(h.front, side * 42, foot, -132, -34)[:-1], apex, width=15)
        h.strap(apex, h.top(side * 82), crown, width=18)
    h.strap(crown, rose, width=12)
    h.strap(rose, h.back(0, -222), width=12)
    belt = h.strap(*(h.side(a, -205 - 8 * (1 - np.cos(np.radians(a)))) for a in range(-180, 180, 30)), width=26, closed=True)
    rivets(h, belt, 20)


def arachne(h):
    """Threads span a web between eight spokes on the back, and a spider sits in it."""
    hub = h.back(0, -142)
    front = h.ring(h.front(0, -58), 12)
    level = lambda a: -232 + 10 * np.cos(np.radians(a))
    spokes = [h.strap(hub, throat(h, 180, -4), width=11)]
    ways = lambda s: ((h.back(s * 66, -74), h.top(s * 98), front), (h.side(s * 120, -166), h.side(s * 84, level(84))),
                      (h.side(s * 142, level(142)),))
    right, left = ([h.strap(hub, *way, width=11) for way in ways(side)] for side in BOTH[::-1])
    spokes += [*right, h.strap(hub, h.back(0, level(180)), width=11), *left[::-1]]
    for reach in (0.032, 0.054, 0.078):
        for a, b in zip(spokes, spokes[1:] + spokes[:1]):
            thread(h, a, b, reach)
    belt = h.strap(*(h.side(a, level(a)) for a in range(-180, 180, 30)), width=20, closed=True)
    h.buckle(belt, 0.68)
    h.strap(front, h.front(0, level(0)), width=16)
    h.strap(throat(h, 0, -4), front, width=14)
    band(h, 18)
    disc(h, hub, 13)
    spider(h, hub, size=1.5)


def thread(h, a, b, reach):
    """Hang a narrow strap between two spokes, sagging towards the hub."""
    start, end = (path.at(min(1, reach / path.length))[0] for path in (a, b))
    hub = 0.5 * (a.points[0] + b.points[0])
    middle = 0.5 * (start + end)
    middle = h.surface.settle((middle + 0.18 * (hub - middle))[None])[0][0]
    h.strap(start, middle, end, width=5, stitch=False, thick=1.6)


def ribcage(h):
    """Five pairs of ribs bend from a sternum strap to a spine of short vertebrae."""
    sternum, nape = h.ring(h.front(0, -52), 13), h.ring(h.back(0, -48), 13)
    for i in range(5):
        y = -184 - 25 * i
        for side in BOTH:
            h.strap(h.front(0, y), h.side(side * 38, y - 24), h.side(side * 90, y - 20), h.side(side * 140, y + 8),
                    h.back(0, y + 28), width=15, thick=2.8)
    for side in BOTH:
        h.strap(sternum, h.top(side * 98), nape, width=17)
    chest = h.strap(sternum, h.front(0, -297), width=22)
    spine = h.strap(nape, h.back(0, -270), width=20)
    for share in np.linspace(0.05, 0.95, 13):
        h.keeper(spine, share, length=9, lift=3)
    h.studs(chest, 29, radius=4)
