"""Half-bay timber walks meet at right angles around the courtyard."""

from math import atan, degrees, hypot

import greenware as gw

import building
import paint
import surfaces
from palette import (BRASS, CORAL, GLASS, HONEY, INK, NAVY, PEACH, PETROL, SEA, SHELL,
                     WALNUT, WHITE)

BAY = 5.25
SPAN = BAY / 2
PITCH = 3.84


def eaves(m):
    building.roof(m, width=BAY)
    m.solid("first", (0, 3.55, 3.544), (BAY, 4.12, .832))


def cornice(m, width=BAY):
    """Cover the gap between the room ceiling and the floor of the next storey."""
    m.box(PETROL, (0, 3.55, 3.465), (width, 7.334, .69))
    m.box(SEA, (0, 3.55, 3.471), (width+.037, 7.403, .478), last=1)
    for h in (3.176, 3.755):
        m.box(SHELL, (0, 3.55, h), (width+.058, 7.459, .098), last=1)
    for h in (3.288, 3.632):
        m.box(HONEY, (0, 3.55, h), (width+.053, 7.425, .034), last=0)
    m.solid("gesims", (0, 3.55, 3.483), (width, 7.338, .635))


def tower(m):
    """Closed gable lantern above the lobby. The balcony in front remains public."""
    building.roof(m, True)
    m.box(SEA, (0, 3.541, 1.559), (6, 7.275, 3.118))
    m.solid("turm", (0, 3.54, 1.762), (6, 7.29, 3.524))
    for side in (-1, 1):
        m.print(surfaces.siding, (3.009*side, 3.55, 1.535), 7.25, 3.07, (0, 0, side*90))
        m.box(SHELL, (2.887*side, -.105, 1.537), (.184, .137, 3.074))
        m.box(SHELL, (2.887*side, 7.182, 1.537), (.184, .137, 3.074), last=1)
    m.print(surfaces.siding, (0, 7.192, 1.535), 5.88, 3.07, (0, 0, 180))
    m.box(PETROL, (0, -.111, 1.522), (5.76, .11, 3.035))
    for x in (-1.977, 0, 1.977):
        width = 1.54 if x else 1.958
        m.box(SHELL, (x, -.181, 1.63), (width, .142, 1.879))
        m.box(INK, (x, -.237, 1.63), (width-.128, .091, 1.749), last=1)
        m.box(GLASS, (x, -.291, 1.63), (width-.189, .035, 1.685))
        for side in (-1, 1):
            m.box(WHITE, (x+side*width*.181, -.316, 1.63), (.044, .044, 1.713), last=1)
        for h in (1.161, 2.075):
            m.box(WHITE, (x, -.316, h), (width-.139, .041, .047), last=1)
        m.box(HONEY, (x, -.217, .665), (width+.078, .386, .084), .009, 1)
    for i in range(-13, 14):
        m.box(SEA, (i*.208, -.179, .291), (.043, .051, .579), last=0)


def walk(m, width=SPAN):
    """Stack both exterior deck surfaces with a flat striped canopy and balcony beam."""
    half = SPAN/2
    for level in (0, PITCH):
        slab = gw.box(width, SPAN, .064, at=(0, -half, level-.022))
        paint.faces(m, slab, WALNUT, surfaces.deck, axis=2, sign=1)
        m.box(HONEY, (0, -SPAN+.04, level+.004), (width, .079, .02), last=1)
    for h, thickness in ((3.622, .335), (6.697, .175)):
        m.box(SHELL, (0, -half, h), (width, SPAN, thickness))
        m.solid("balkon" if h < PITCH else "dach", (0, -half, h), (width, SPAN, thickness))
        m.box(NAVY, (0, -SPAN+.008, h+.099), (width, .131, .148))
        m.box(CORAL, (0, -SPAN-.012, h-.093), (width, .163, .261))
        m.box(WHITE, (0, -SPAN-.026, h-.231), (width, .175, .058), last=1)
        for i in range(round(width/.378)):
            n = round(width/.378)
            x = ((i+.5)/n-.5)*width
            m.box(PEACH, (x, -SPAN-.098, h-.092), (width/(2*n), .012, .194), last=0)
        for i in range(round(width/.65)):
            n = round(width/.65)
            x = ((i+.5)/n-.5)*width
            m.box(HONEY, (x, -half, h-thickness/2-.055), (.088, SPAN-.069, .11), last=1)
    m.box(PETROL, (0, -half, 6.813), (width, SPAN+.03, .061))
    for i in range(round(width/.35)):
        n = round(width/.35)
        x = ((i+.5)/n-.5)*width
        m.box(SEA, (x, -half, 6.856), (.032, SPAN, .04), last=0)


def post(m):
    """One column carries the upper deck and its sunshade."""
    for base, height in ((0, 3.452), (PITCH, 2.788)):
        m.box(SHELL, (0, 0, base+height/2), (.164, .164, height))
        for dz, w, h, color in ((.215, .222, .43, PETROL), (.069, .26, .138, NAVY),
                                (.448, .238, .066, BRASS), (height-.174, .267, .309, SEA)):
            m.box(color, (0, 0, base+dz), (w, w, h), .009, 1)
        for side in (-1, 1):
            m.box(WHITE, (.346*side, 0, base+height-.348), (.946, .114, .128),
                  last=1, turn=(0, -side*45, 0))
            m.disk(BRASS, (0, .082*side, base+height-.624), .031, .031, "y", 8, 0)
    m.solid("pfosten", (0, 0, 3.32), (.212, .212, 6.64))


def rail(m, width=SPAN):
    """Two white St Andrew's crosses, each with a brass boss and an oiled handrail."""
    m.solid("bruestung", (0, 0, .568), (width, .119, 1.136))
    for h in (.197, .969):
        m.box(SHELL, (0, 0, h), (width, .099, .107))
    m.box(PETROL, (0, 0, 1.046), (width, .125, .059))
    m.box(HONEY, (0, 0, 1.098), (width, .156, .062), .01, 1)
    run, rise = width/2-.083, .688
    pitch = degrees(atan(rise/run))
    for x in (-width/4, width/4):
        for s in (-1, 1):
            m.box(WHITE, (x, s*.026, .582), (hypot(run, rise), .049, .082),
                  last=1, turn=(0, s*pitch, 0))
            m.disk(BRASS, (x, s*.053, .582), .054, .023, "y", 10, 0)
    for x in (-width/2+.039, 0, width/2-.039):
        m.box(SHELL, (x, 0, .53), (.078, .111, 1.06))
        m.box(PETROL, (x, 0, .082), (.11, .13, .157), last=1)
