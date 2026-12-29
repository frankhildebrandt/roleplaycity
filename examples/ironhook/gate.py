"""Brushed stainless steel for the airside portal. Both sides of the leaf are finished."""

import numpy as np
from PIL import Image

from examples.finish import Finish
from examples.glow import lamp, screen
from examples.ironhook.guard import BOLT, CAST, CHROME, RUBBER

LINER, WINDOW, SILL = "#4B5458", "#263F48", "#909DA0"


def brushed():
    """Short rolling marks run along the grain of the folded steel sheet."""
    rng = np.random.default_rng(882)
    noise = rng.normal(size=(512, 256))
    lines = sum(np.roll(noise, i, 1) for i in range(32)) / np.sqrt(32)
    value = 5 * lines + 2.8 * noise + rng.normal(0, 2.4, (512, 1))
    return Image.fromarray(np.rint(value[..., None] + (167, 174, 177)).astype("uint8"))


FINISHES = {brushed: Finish(.34, .82, depth=.15), LINER: Finish(.4, .72),
            WINDOW: Finish(.18, .18), SILL: Finish(.47, .77)}


def leaf(m):
    """The grip is at +X. The opposite leaf is the same model turned by 180 degrees."""
    m.box(LINER, (0, 0, 1.41), (1.59, .086, 2.82), .009)
    for x in (-.731, .731):
        m.box(SILL, (x, 0, 1.41), (.113, .125, 2.814), .009)
    for side in (-1, 1):
        m.box(brushed, (0, side*.048, 1.115), (1.335, .024, 1.79), .006)
        m.box(RUBBER, (0, side*.047, 2.364), (1.337, .019, .653), .006)
        m.box(WINDOW, (0, side*.053, 2.364), (1.282, .014, .598), .005)
        m.box(SILL, (0, side*.049, .106), (1.337, .024, .176), .006)
        if not m.near:
            continue
        m.box(CHROME, (0, side*.061, 2.047), (1.348, .011, .021), .003)
        m.box(CAST, (.614, side*.067, 1.188), (.081, .016, .597), .006)
        for h in (.972, 1.404):
            m.disc(CHROME, (.614, side*.081, h), .032, .019, "+y", 16)
        m.rail(CHROME, [(.614, side*y, z) for y, z in
                        ((.083, .972), (.152, .972), (.152, 1.404), (.083, 1.404))], .022, .045, 16)
        if m.fine:
            for x in (-.627, 0, .627):
                for h in (.054, .16):
                    m.disc(BOLT, (x, side*.063, h), .009, .008, "+y", 8)
            for x in (-.73, .73):
                m.box(CHROME, (x, side*.063, 1.41), (.016, .006, 2.77))
            m.box(LINER, (0, side*.062, .397), (1.328, .005, .012))
            m.box(BOLT, (0, side*.062, .41), (1.328, .005, .009))


def portal(m):
    """Match the existing jamb solids and leave the full 3.2 m opening clear."""
    for side in (-1, 1):
        x = side*1.78
        m.box(CAST, (x, -.25, 1.517), (.28, .48, 2.974), .021)
        m.box(brushed, (x, -.49, 1.547), (.245, .045, 2.89), .008)
        m.box(LINER, (x, -.518, 1.78), (.112, .027, 2.37), .01)
        m.box(lamp("#D4D9C6"), (x, -.535, 1.78), (.061, .016, 2.31))
        if m.near:
            m.box(SILL, (x, -.254, .204), (.3, .512, .35), .009)
            m.box(CHROME, (x-side*.116, -.514, 1.662), (.014, .013, 2.55))
            for z in (.108, .288, .49, 2.962):
                m.disc(BOLT, (x, -.515, z), .015, .015, "+y", 8)
    m.box(LINER, (0, -.28, 3.15), (4.01, .56, .34), .02)
    m.box(brushed, (0, -.56, 3.15), (3.97, .04, .286), .009)
    m.box(RUBBER, (0, -.59, 3.131), (.52, .061, .15), .012)
    m.box(screen("#78C787"), (0, -.625, 3.12), (.34, .012, .05))
    if m.fine:
        for x in (-1.92, -1.7, 1.7, 1.92):
            for z in (3.06, 3.24):
                m.disc(BOLT, (x, -.58, z), .012, .012, "+y", 8)
