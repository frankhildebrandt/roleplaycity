"""One waiting seat's two covers. The metal frame, collision and seat belong to the bench."""

from functools import partial

from examples.ironhook.armchair import BLUE
from examples.ironhook.upholstery import leather, mesh, pad

TEAL = partial(leather, (0x39, 0x49, 0x46))
SEAT = ((.3795, .033), (.406, 0), (.427, .002), (.458, .003), (.463, .002),
        (.468, 0), (.479, .001), (.491, .008), (.501, .023), (.5085, .055))
BACK = ((0, .029), (.025, 0), (.055, .002), (.091, .003), (.096, .002),
        (.101, 0), (.112, .001), (.122, .007), (.131, .025), (.140, .055))


def stitching(m, thread):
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
    m.put(thread, mesh(points, faces))


def pair(m, textile=BLUE):
    welt, thread = ("#243331", "#7c9088") if textile is TEAL else ("#102744", "#58738c")
    pad(m, textile, SEAT, .3515, .320, .072, lambda x, y, z: (x, y, z), trim=(4, welt))
    pad(m, textile, BACK, .3515, .255, .072, lambda x, y, z: (x, .732 + z, .360 - y), trim=(4, welt))
    if m.fine:
        stitching(m, thread)
