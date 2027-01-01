"""Straps that hold a bag on the body: the shoulder straps of a day pack and the belt of a holster."""

from harness.kit import DARK

SIDES = (-1, 1)


def pack(h):
    """Padded straps run from the back panel over the shoulders and turn into webbing below the chest."""
    for s in SIDES:
        webbing = h.strap(h.front(s * 112, -150), h.side(s * 84, -236), h.back(s * 62, -335), width=22, role=DARK, stitch=False,
                          thick=1.8)
        pad = h.strap(h.back(s * 60, -88), h.top(s * 86), h.front(s * 98, -62), h.front(s * 112, -158), width=52, thick=7)
        h.buckle(webbing, 0.10, holes=0)
        h.keeper(pad, 0.93, length=9)


def belt(h):
    """A plain leather belt on the hips, just below the waist."""
    h.buckle(h.strap(*(h.side(angle, -452) for angle in range(0, 360, 30)), width=36, closed=True, thick=3), 0.0)


DESIGNS = {"strapsPack": pack, "strapsBelt": belt}
