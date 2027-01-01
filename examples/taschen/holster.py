"""A belt holster of Thornvane for the pistol. The origin is the middle of the belt loop, the muzzle points down."""

from math import cos, pi, sin

import greenware as gw

from examples.taschen.materials import SADDLE, STEEL, crossed


def holster(m):
    """A moulded pouch without lid. The mouth follows the slide, the trigger guard is covered."""
    def shell(half, front, rear):
        return [(-half, front), (half, front), (half, rear), (-half, rear)]
    rows = [shell(.0165, -.018, .020), shell(.0195, -.021, .024), shell(.0195, -.022, .058), shell(.0200, -.024, .064),
            shell(.0195, -.024, .060)]
    path = [(0, 0, -.178), (0, 0, -.160), (0, 0, -.100), (0, 0, -.045), (0, 0, .004)]
    m.put(SADDLE, gw.loft(rows, path=path, up=(0, 1, 0), crease_deg=30), 2)
    m.box("#3b2712", (0, .016, .0035), (.031, .068, .002), last=1)
    m.box(SADDLE, (.022, .012, -.012), (.006, .084, .064), .0025, 1)
    for y in (-.022, .046):
        m.disk(STEEL, (.0265, y, -.012), .0045, .003, "x", 10, 0)
    m.print(crossed, (-.0206, .012, -.09), .036, .018, (0, 0, -90), 1)


def guertel(m):
    """The rolled belt beside a holster that lies on its inner side. Its coil stands on the same plane."""
    at = (.009, .088, -.085)
    path = [(0, (.030 + .00053 * i) * cos(i * pi / 8), (.030 + .00053 * i) * sin(i * pi / 8)) for i in range(48)]
    m.put(SADDLE, gw.sweep((.0035, .036), path, up=(1, 0, 0), crease_deg=60, at=at), 0)
    m.put(SADDLE, gw.cylinder(.055, .036, axis="+x", at=(at[0] - .018, *at[1:]), sides=10), 2, 1)
    m.box(STEEL, (at[0], at[1] + .060, at[2]), (.042, .006, .044), .002, 1)
