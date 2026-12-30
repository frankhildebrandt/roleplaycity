"""Club pieces for neck, shoulders, chest and back."""

import numpy as np

from harness.club_fittings import belt, collar, frame, meet, plug, rim

SIDES = (-1, 1)


def strobe(h):
    """A spiked collar, one line down the sternum and one narrow belt under the chest."""
    neck = collar(h, 18)
    h.studs(neck, 20, point=True, height=8)
    ring = h.ring(h.front(0, -40), 13)
    low = h.ring(h.front(0, -196), 13)
    rear = h.ring(h.back(0, -205), 13)
    h.strap(neck.points[len(neck.points) // 2], ring, width=14)
    h.strap(ring, low, width=14)
    for side in SIDES:
        h.strap(ring, h.top(side * 104), rear, width=14)
        strap = h.strap(low, h.side(side * 90, -205), rear, width=14)
        h.buckle(strap, 0.35)


def cage(h):
    """A plain neckline in front and a cage of level bars over the whole back."""
    front = frame(h, h.front(0, -58), 25, corners=4, turn=45)
    rails = [h.path(front[3] + [side * 0.009, 0, 0], h.top(side * 96), h.back(side * 78, -110), h.back(side * 70, -290))
             for side in SIDES]
    bars = np.linspace(0.47, 0.92, 7)
    for share in bars:
        left, right = (rail.at(share)[0] for rail in rails)
        h.strap(left, h.back(0, 500 * (left + right)[1] - 1000 * h.surface.shoulder), right, width=11)
    for side, edge, rail in zip(SIDES, (2, 0), rails):
        h.strap(front[edge], h.side(side * 88, -118), rail.at(bars[2])[0], width=16)
        h.strap(rail, width=16)
        for share in bars:
            h.stud(rail, share)
    plug(h, belt(h, -290, 20), 0.5)


def slash(h):
    """Three parallel straps run from one shoulder across to the opposite side of the waist."""
    for i in range(3):
        strap = h.strap(h.side(92 - 15 * i, -296), h.front(9 - 18 * i, -94 - 18 * i), h.top(-70 - 23 * i),
                        h.back(9 - 18 * i, -94 - 18 * i), h.side(106 + 15 * i, -296), width=13)
        plug(h, strap, 0.17 + 0.012 * i)
    plug(h, belt(h, -300, 26), 0.6)


def cascade(h):
    """Shoulder straps carry three chains across the chest and two across the back."""
    front = [h.ring(h.front(side * 84, -34), 12) for side in SIDES]
    rear = [h.ring(h.back(side * 84, -52), 12) for side in SIDES]
    for side, a, b in zip(SIDES, front, rear):
        h.studs(h.strap(a, h.top(side * 98), b, width=24), 15, start=0.12, stop=0.88)
        h.strap(a, h.side(side * 88, -112), b, width=12)
    for rings, falls in ((front, ((1, 0.3, 14), (0.7, -0.7, 52), (0.2, -1, 108))), (rear, ((1, 0, 22), (0.4, -1, 84)))):
        for right, up, sag in falls:
            h.chain(*(rim(h, ring, -side * right, up) for side, ring in zip(SIDES, rings)), sag=sag)


def rampart(h):
    """Stacked shoulder clasps with spikes, held by one level strap above the chest."""
    front = frame(h, h.front(0, -62), 22, corners=4, turn=45)
    rear = frame(h, h.back(0, -92), 22, corners=4, turn=45)
    for side, edge in ((1, 0), (-1, 2)):
        band = h.path(front[edge], h.front(side * 90, -66), h.side(side * 90, -98), h.back(side * 90, -92), rear[edge])
        ends = (h.path(front[edge], h.front(side * 90, -66), h.side(side * 90, -98)),
                h.path(h.side(side * 90, -98), h.back(side * 90, -92), rear[edge]))
        for x in (118, 98, 78):
            low, high = (meet(end, 0.001 * side * x * h.surface.scale) for end in ends)
            clasp = h.strap(low, h.top(side * x), high, width=24)
            h.studs(clasp, 22, start=0.3, stop=0.7, point=True, height=10, radius=4)
        plug(h, h.strap(band, width=24), 0.5)


def arrowhead(h):
    """Three nested points in front and behind hang from a spiked collar."""
    neck = collar(h, 24)
    h.studs(neck, 17, point=True, height=8)
    for x, front, back in ((114, -140, -136), (88, -96, -92), (62, -52, -48)):
        for side in SIDES:
            h.strap(h.front(0, front), h.top(side * x), h.back(0, back), width=12)
    for side, low, start in ((h.front, -156, 0.5), (h.back, -152, 0)):
        bar = h.strap(neck.at(start)[0], h.ring(side(0, low), 14), width=15)
        h.studs(bar, 16, start=0.14)


def delta(h):
    """Two large metal triangles, wide shoulder straps and a pair of parallel waist belts."""
    front = frame(h, h.front(0, -88), 46, turn=0, thick=5)
    rear = frame(h, h.back(0, -106), 46, turn=0, thick=5)
    for side, edge in ((1, 0), (-1, 2)):
        h.strap(front[edge], h.top(side * 92), rear[edge], width=30)
    for spot, end in ((front[1], h.front(0, -326)), (rear[1], h.back(0, -326))):
        h.strap(spot, end, width=30)
    for level in (-292, -322):
        strap = belt(h, level, 16)
        for share in (0.36, 0.64):
            plug(h, strap, share)
