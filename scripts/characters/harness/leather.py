"""Classic leather: plain straps, round rings and honest buckles."""

import numpy as np

from harness.leather_parts import belt, close, joint, plate, pouch

SIDES = (-1, 1)


def bulldog(h):
    """Two shoulder straps, joined by a high chest strap in front and a ring behind."""
    rings = [joint(h.front(s * 64, -66), 17) for s in SIDES]
    rear = joint(h.back(0, -120), 19)
    for s, ring in zip(SIDES, rings):
        h.buckle(h.strap(ring, h.top(s * 96), rear, width=30), 0.52)
        h.strap(ring, h.side(s * 88, -165), rear, width=24)
    chest = h.strap(*rings, width=30)
    h.studs(chest, 18, start=0.2, stop=0.8)
    close(h, *rings, rear)


def ladder(h):
    """An H of two long braces and a bar below the chest, carried by a waist belt."""
    for place in (h.front, h.back):
        h.strap(place(-74, -205), place(74, -205), width=28)
    for s in SIDES:
        h.strap(h.front(s * 74, -305), h.front(s * 76, -120), h.top(s * 88), h.back(s * 76, -120),
                h.back(s * 74, -305), width=28)
        for place in (h.front, h.back):
            h.ring(place(s * 74, -205), 19, thick=4)
    h.buckle(belt(h, -305, 36), 0.0)


def braces(h):
    """A Y in front and behind: two shoulder straps run into one wide middle strap."""
    front, rear = joint(h.front(0, -88), 20), joint(h.back(0, -110), 20)
    for s in SIDES:
        h.strap(front, h.top(s * 84), rear, width=24)
    for ring, place in ((front, h.front), (rear, h.back)):
        middle = h.strap(ring, place(0, -315), width=40)
        for offset in (-11, 11):
            h.studs(middle, 22, start=0.12, stop=0.8, offset=offset)
    close(h, front, rear)
    h.buckle(belt(h, -315, 30), 0.12)


def officer(h):
    """A broad officer's belt and one slanting shoulder strap that hangs from two rings."""
    front, rear = joint(h.front(-84, -246), 17), joint(h.back(-84, -246), 17)
    for ring, place in ((front, h.front), (rear, h.back)):
        h.strap(ring, place(-84, -304), width=24)
    h.buckle(h.strap(front, h.front(0, -130), h.top(90), h.back(0, -130), rear, width=32), 0.27)
    close(h, front, rear)
    h.buckle(belt(h, -300, 46), 0.0, holes=5)


def holster(h):
    """A shoulder holster: a loop around each shoulder, a ring behind and a pouch below each arm."""
    rear = joint(h.back(0, -105), 18)
    for s in SIDES:
        h.strap(h.side(s * 84, -165), h.side(s * 84, -235), width=24)
        front = h.strap(rear, h.top(s * 100), h.front(s * 110, -70), h.front(s * 114, -108), h.side(s * 84, -165),
                        h.side(s * 125, -165), rear, width=28)
        h.buckle(front, 0.33)
        pouch(h, h.side(s * 84, -238))
    close(h, rear)


def girdle(h):
    """A broad waist belt, closed by two narrower belts with buckles and set with rivets."""
    h.wrap(lambda a: -248, lambda a: -362, thick=2.6)
    for y in (-251, -359):
        belt(h, y, 9, stitch=False)
    for y in (-276, -326):
        h.buckle(belt(h, y, 26), 0.0)
    row = h.path(*(h.side(a, -301) for a in range(0, 360, 30)), closed=True)
    row.height = np.full(len(row.points), 0.0026)
    h.studs(row, 26, start=0, stop=0.965, radius=4)


def bodice(h):
    """A waist corset with a curved rim and three buckled straps in front."""
    top = lambda a: -205 - 12 * np.cos(np.radians(a)) ** 2 + 10 * np.cos(np.radians(a))
    low = lambda a: -372 - 16 * np.cos(np.radians(2 * a))
    h.wrap(top, low, thick=4)
    for y in (-235, -290, -345):
        h.buckle(h.strap(h.side(-34, y), h.side(34, y), width=24), 0.5, holes=2)
    for a in (34, 62, 92, 122, 152):
        for s in SIDES:
            bone = h.bone(s * a, top(a) - 3, low(a) + 3, width=14 if a == 34 else 8)
            if a == 34:
                h.studs(bone, 27, start=0.06, stop=0.94)
    for edge in (top, low):
        h.strap(*(h.side(a, edge(a)) for a in range(-180, 180, 30)), width=9, closed=True, stitch=False, thick=1.4)


def pauldrons(h):
    """Three overlapping plates on each shoulder, tied by a strap on the chest and one behind."""
    for place in (h.front, h.back):
        strap = h.strap(place(-86, -64), place(86, -64), width=26)
        if place == h.front:
            h.buckle(strap, 0.5)
    for s in SIDES:
        for x, y in ((132, -62), (110, -72), (88, -82)):
            lame = h.strap(h.front(s * x, y), h.top(s * x), h.back(s * x, y), width=42, thick=3)
            for share in (0.05, 0.95):
                h.stud(lame, share, radius=4)


def medallion(h):
    """Two large round leather plates on breastbone and back, joined over the shoulders and around the ribs."""
    for s in SIDES:
        h.strap(h.front(s * 14, -52), h.top(s * 90), h.back(s * 14, -92), width=22)
        rib = h.strap(h.front(s * 14, -68), h.side(s * 88, -160), h.back(s * 14, -108), width=22)
        h.buckle(rib, 0.28)
    plate(h, h.front(0, -60), 46)
    plate(h, h.back(0, -100), 46)


def collar(h):
    """A tall riveted collar with a bar to a ring and a wide yoke along the collarbones."""
    front, rear = joint(h.front(0, -40), 21), joint(h.back(0, -58), 21)
    h.strap(h.neck(0, 0.16), front, width=22)
    for s in SIDES:
        h.strap(front, h.top(s * 122), rear, width=24)
    close(h, front, rear)
    band = h.strap(*(h.neck(a, 0.2 - 0.06 * np.cos(np.radians(a))) for a in range(180, -180, -30)), width=36,
                   closed=True)
    h.buckle(band, 0.0)
    h.studs(band, 24, start=0.16, stop=0.93)


DESIGNS = {2: bulldog, 3: ladder, 4: braces, 5: officer, 6: holster, 7: girdle, 8: bodice, 9: pauldrons,
           10: medallion, 11: collar}
