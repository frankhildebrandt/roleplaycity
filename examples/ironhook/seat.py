"""One waiting seat's two covers. The metal frame, collision and seat belong to the bench."""

from functools import partial

import greenware as gw
from greenware.geom import profile_rounded_rect

from examples.ironhook.armchair import BLUE
from examples.ironhook.upholstery import leather, mesh, pad

TEAL = partial(leather, (0x39, 0x49, 0x46))
CHANNEL = (.3515 - .072) / 2
GROOVES = (-CHANNEL, 0, CHANNEL)
SEAT = ((.3795, .033), (.406, 0), (.427, .002), (.458, .003), (.463, .002),
        (.468, 0), (.479, .001), (.491, .008), (.501, .023), (.5085, .055))
BACK = ((0, .029), (.025, 0), (.055, .002), (.091, .003), (.096, .002),
        (.101, 0), (.112, .001), (.122, .007), (.131, .025), (.140, .055))


def stitching(m, thread, channels=False):
    """Follow the return of the rounded leather just inside the edges of both pads."""
    points, faces = [], []

    def stitch(at):
        n = len(points)
        for u, v in ((-1, 1), (1, 1), (1, -1), (-1, -1)):
            points.append(at(u, v))
        faces.extend(((n, n+1, n+2), (n, n+2, n+3)))

    for i in range(-13, 14):
        stitch(lambda u, v: (.020*i + .0055*u, .5042 + .0003*v, -.288 + .0013*v))
    for side in (-1, 1):
        for i in range(-8, 9):
            stitch(lambda u, v: (side*.3065 + .0013*u, .732 + .020*i + .0055*v, .222 + .00039*side*u))
    if channels:
        for x in GROOVES:
            for i in range(-8, 9):
                stitch(lambda u, v: (x + .0012*u, .732 + .020*i + .0055*v, .2305))
    m.put(thread, mesh(points, faces))


def distant(m):
    """Keep the original contact planes and clipped corners with two eight-sided shells."""
    for depth, height, at, axis in ((.64, .129, (0, 0, .3795), "+z"),
                                    (.51, .14, (0, -.36, .732), "+y")):
        outline = profile_rounded_rect(.703, depth, .072, corner_steps=1)
        m.put(TEAL, gw.loft([outline], height, at=at, axis=axis))


def backrest(x, depth, z):
    """Draw three shallow channels into the face without moving the piping or back rail."""
    if depth == BACK[-1][0] and any(abs(x - center) < .001 for center in GROOVES):
        depth -= .012
    return x, .732 + z, .360 - depth


def pair(m, textile=BLUE):
    if textile is TEAL and not m.near:
        return distant(m)
    welt, thread = ("#243331", "#7c9088") if textile is TEAL else ("#102744", "#58738c")
    pad(m, textile, SEAT, .3515, .320, .072, lambda x, y, z: (x, y, z), trim=(4, welt))
    if m.fine and textile is TEAL:
        pad(m, textile, BACK, .3515, .255, .072, backrest, spans=8, trim=(4, welt))
    else:
        pad(m, textile, BACK, .3515, .255, .072, lambda x, y, z: (x, .732 + z, .360 - y), trim=(4, welt))
    if m.fine:
        stitching(m, thread, channels=textile is TEAL)
