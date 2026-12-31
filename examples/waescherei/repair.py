"""Small repairs on the customer counter and the steel wash bench."""

from functools import cache

import greenware as gw
import numpy as np
from PIL import Image, ImageDraw

from examples.restaurant.model import take_face
from paint import BRASS, GOLD, INK, STEEL, TIN


@cache
def brushed():
    """Keep the sanding marks parallel to the strip and scuff the metal around both fasteners."""
    rng = np.random.default_rng(42)
    grain = rng.integers(-9, 10, (32, 1)) + rng.integers(-3, 4, (32, 240))
    image = Image.fromarray(([120, 144, 151] + grain[..., None]).astype("uint8"))
    d = ImageDraw.Draw(image)
    for x in (23, 214):
        d.circle((x, 16), 8, "#61787f")
        d.arc((x-12, 4, x+12, 28), 125, 244, TIN)
    for x, y, w in ((36, 11, 17), (145, 24, 11), (96, 7, 39), (168, 14, 6)):
        d.line((x, y, x+w, y-2), TIN)
    return image


def screw(m, x, y, z, angle, metal):
    """Turn each slot separately on a shallow, rounded head."""
    profile = [(.0055, 0), (.0055, .0011), (.0044, .002)]
    head = m.put(metal, gw.revolve(profile, sides=10, axis="-y", at=(x, y, z)))
    slot = m.box(INK, (x, y-.00225, z), (.0075, .0005, .0012), turn=(0, angle, 0))
    take_face(head, 1, 1)
    take_face(slot, 1, 1)


def patch(m):
    """Fold a brass sheet over the 32 mm chamfer without raising the work surface."""
    if not m.near:
        return
    path = [(0, -.012), (-.003, -.012)]
    if m.fine:
        path.extend([(-.003, .017), (.023, .043), (.026, .042), (0, .016)])
    else:
        path.extend([(-.003, .042), (0, .042)])
    m.put(BRASS, gw.loft([path[::-1]], .216, axis="+x", at=(.2, -.459, .992)))
    if m.fine:
        for x, angle in ((.22, -32), (.392, 16)):
            screw(m, x, -.462, .994, angle, GOLD)


def plate(m):
    """A replaceable steel strip. The pivot sits against the cabinet at the lower edge."""
    corners = [(-.092, 0), (.092, 0), (.1, .006), (.1, .021), (.092, .027),
               (-.092, .027), (-.1, .021), (-.1, .006)]
    if m.near:
        sheet = gw.loft([corners], .003, axis="-y")
        strip = m.put(brushed, gw.bevel(sheet, .001, edges="top", segments=2) if m.fine else sheet)
        x, _, z = strip.positions.T
        strip.uv0[:, 0], strip.uv0[:, 1] = .5+x/.2, 1-z/.027
    else:
        strip = m.box(STEEL, (0, -.0015, .0135), (.2, .003, .027))
    take_face(strip, 1, 1)
    if m.fine:
        for x, angle in ((-.081, -8), (.078, 41)):
            screw(m, x, -.003, .0135, angle, TIN)
