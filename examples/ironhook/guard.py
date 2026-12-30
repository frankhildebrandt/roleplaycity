"""Static apron barrier. The terminal supplies a single collider for the whole rail."""

from math import cos, pi, sin

import numpy as np
from PIL import Image

from examples.finish import Finish

CHROME, CAST, BOLT = "#D2DADD", "#6F797D", "#B6BDC0"
RUBBER, AMBER = "#23272A", "#EBB119"


def galvanised():
    """Brushed zinc with uneven crystalline bloom and fine scoring along the tube."""
    rng = np.random.default_rng(710)
    noise = rng.normal(0, 1, (256, 256))
    brush = sum(np.roll(noise, shift, 1) for shift in range(13)) / np.sqrt(13)
    bloom = sum(np.roll(noise, (x, y), (0, 1)) for x in range(7) for y in range(7)) / 7
    value = 5 * brush + 3 * noise + 4 * np.round(bloom)
    return Image.fromarray(np.rint(value[..., None] + (157, 167, 171)).astype("uint8"))


FINISHES = {galvanised: Finish(.34, .84, depth=.22), CHROME: Finish(.225, .93),
            CAST: Finish(.48, .74), BOLT: Finish(.29, .89),
            RUBBER: Finish(.67), AMBER: Finish(.4)}


def sides(m):
    """Keep 24/8/6 segments after LOD scaling so both elbow joints line up at every distance."""
    return (24, 16, 24)[m.lod]


def tube(m, at, radius, length, axis="+z"):
    """Align the rolling grain with the rail axis and repeat it every 30 cm."""
    pipe = m.disc(galvanised, at, radius, length, axis, sides(m))
    pipe.uv0 = pipe.uv0[:, ::-1] * (length / .30, 1)


def flange(m, x):
    if not m.fine:
        m.disc(CAST, (x, 0, .0855), .167, .105, sides=24)
        return
    m.lathe(CAST, (x, 0, 0), [(.162, .033), (.167, .038), (.167, .063), (.160, .070),
                               (.105, .070), (.086, .088), (.086, .132), (.080, .138)], 24)
    for dx in (-.094, .094):
        for dy in (-.094, .094):
            m.disc(BOLT, (x+dx, dy, .072), .021, .006, sides=8)
            m.disc(CAST, (x+dx, dy, .084), .015, .019, sides=6)
    m.disc(BOLT, (x, 0, .122), .088, .008, sides=16)


def elbow(m, side):
    """Turn the handrail down into its end socket with a 120 mm centreline radius."""
    steps = (8, 4, 2)[m.lod]
    path = [(side*2.35, 0, .75)]
    for i in range(steps+1):
        a = i * pi / (2 * steps)
        path.append((side*(2.23 + .12*cos(a)), 0, .79 + .12*sin(a)))
    path.append((side*2.165, 0, .91))
    m.rail(CHROME, path, .053, sides=sides(m))


def guard(m):
    tube(m, (0, 0, .43), .041, 4.70, "+x")
    tube(m, (0, 0, .91), .053, 4.33, "+x")
    for x in (-2.35, 0, 2.35):
        flange(m, x)
        top = .786 if x else .89
        tube(m, (x, 0, (.133 + top) / 2), .069, top - .133)
        if m.near:
            m.disc(RUBBER, (x, 0, .725), .072, .130, sides=sides(m))
        m.disc(AMBER, (x, 0, .725), .073, .068, sides=sides(m))
        if m.fine:
            for side in (-1, 1):
                if x * side <= 0:
                    m.disc(BOLT, (x + side*.076, 0, .43), .047, .052, "+x", 16)
    for side in (-1, 1):
        elbow(m, side)
