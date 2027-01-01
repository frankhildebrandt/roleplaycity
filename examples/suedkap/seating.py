"""Everything to sit on. Seat heights stay between 44 and 47 cm, the anchors are registered in Lua."""

from functools import partial
from math import cos, pi, radians, sin

import greenware as gw
import numpy as np

from colours import ALU, ANTHRACITE, CHARCOAL, CREAM, SOOT, TEAK, TEAKLIGHT
from prints import BLACK_CANE, BROWN_CANE, cushion


def wrap(part, scale):
    """Lay a repeating print over the two broad axes of each face."""
    n = np.abs(part.normals)
    x, y, z = part.positions.T
    flat, side = n[:, 2] > .7, n[:, 0] > .6
    part.uv0[:, 0] = np.where(side, y, x)*scale
    part.uv0[:, 1] = np.where(flat, y, -z)*scale
    return part


def shell(m, paint, outline, at, width, scale=5.5):
    """A slab with its outline in Y and Z, drawn across X."""
    part = m.put(paint, gw.loft([[(y, z) for y, z in outline]], width, axis="+x",
                                at=(at[0]-width/2, at[1], at[2]), crease_deg=32))
    return wrap(part, scale)


def rattan(m, paint=BLACK_CANE, edge="#1E2123"):
    """A high-backed recliner of synthetic cane with round arms and the footrest folded in."""
    n = (12, 6, 3)[m.lod]
    arm = [(.4, .03), (.4, .47)] + [(.4-.72*i/n, .47+.155*sin(pi*(.12+.68*i/n))) for i in range(1, n+1)] + [(-.42, .36), (-.43, .03)]
    for side in (-1, 1):
        shell(m, paint, arm, (side*.315, 0, 0), .11)
    wrap(m.box(paint, (0, -.03, .33), (.53, .7, .2), .03), 5.5)
    wrap(m.box(paint, (0, -.4, .25), (.52, .05, .36), .014, (6, 0, 0)), 5.5)
    back = m.box(paint, (0, .33, .8), (.56, .075, .86), .03, (-17, 0, 0))
    wrap(back, 5.5)
    if m.fine:
        for side in (-1, 1):
            m.rail(edge, [(side*.283, .21, .42), (side*.283, .462, 1.21)], .017, .02, 8)
            m.disc(edge, (side*.376, -.02, .36), .032, .012, "+x", 14)
            for y in (-.38, .35):
                m.box(edge, (side*.315, y, .016), (.09, .05, .032))
        m.rail(edge, [(-.283, .462, 1.21), (.283, .462, 1.21)], .017, sides=8)
    m.solid("chair", (0, -.01, .47), (.74, .86, .94))


def recliner(m):
    """A folding chair of brushed aluminium with black mesh in seat and back."""
    bar = partial(m.rail, ALU, sides=8)
    for side in (-1, 1):
        x = side*.285
        bar([(x, -.34, .02), (x, .2, .62)], .016)
        bar([(x-.0, .36, .02), (x, -.2, .6)], .016)
        bar([(x*.9, .16, .4), (x*.9, .44, 1.14)], .015)
        bar([(x*.9, -.27, .45), (x*.9, .2, .41)], .014)
        m.box(CHARCOAL, (x, -.06, .635), (.05, .5, .025), .009, (-4, 0, 0))
        if m.near:
            m.disc(SOOT, (x+side*.02, .06, .46), .034, .02, "+x", 14)
        if m.fine:
            for y in (-.34, .36):
                m.box(SOOT, (x, y, .014), (.036, .045, .028), .006)
    for y, z in ((-.3, .1), (.32, .1)):
        bar([(-.285, y, z), (.285, y, z)], .012)
    m.box(SOOT, (0, -.035, .437), (.5, .48, .014), turn=(-5, 0, 0))
    m.box(SOOT, (0, .3, .78), (.5, .014, .72), turn=(-20.7, 0, 0))
    m.solid("chair", (0, .02, .5), (.62, .82, 1))


def cushioned(m):
    """A stacking chair with wooden arms under a striped box cushion."""
    for side in (-1, 1):
        x = side*.28
        m.rail(CHARCOAL, [(x, -.27, 0), (x, -.25, .62)], .016, sides=8)
        m.rail(CHARCOAL, [(x, .29, 0), (x, .22, .45), (x, .36, 1.02)], .016, .03, 8)
        m.box(TEAK, (x, -.02, .64), (.055, .56, .024), .008)
        m.rail(CHARCOAL, [(x, -.26, .37), (x, .24, .37)], .013, sides=6)
    for at, size, turn in (((0, -.02, .425), (.5, .52, .085), None), ((0, .285, .73), (.5, .08, .6), (-14, 0, 0))):
        part = m.box(cushion, at, size, .028, turn)
        part.uv0[:, 0] = (part.positions[:, 0]+.25)/.5
        part.uv0[:, 1] = .5
    m.rail(CHARCOAL, [(-.28, .36, 1.02), (.28, .36, 1.02)], .014, sides=8)
    m.solid("chair", (0, .03, .5), (.62, .7, 1))


def bench(m):
    """Spruce bench of a beer table set on green folding legs, 2.2 metres long."""
    m.box(TEAKLIGHT, (0, 0, .458), (2.2, .25, .027), .005)
    for side in (-1, 1):
        x = side*.78
        for y in (-.095, .095):
            m.box("#25513A", (x, y, .222), (.03, .03, .445))
        m.box("#25513A", (x, 0, .05), (.03, .22, .025))
        if m.near:
            m.box("#25513A", (x, 0, .32), (.022, .2, .022))
            m.rail("#25513A", [(x, 0, .31), (x-side*.3, 0, .44)], .008, sides=6)
        m.box("#25513A", (x, 0, .437), (.05, .23, .014))
    m.solid("bench", (0, 0, .235), (2.2, .25, .47))


def armchair(m):
    """A low garden chair of wide anthracite boards with a bleached strip on both arms."""
    for side in (-1, 1):
        x = side*.36
        m.box(ANTHRACITE, (x, -.31, .29), (.05, .13, .58), .006)
        m.box(ANTHRACITE, (x, .3, .29), (.05, .13, .58), .006)
        m.box(ANTHRACITE, (x, 0, .595), (.15, .82, .035), .008)
        m.box("#B9A88F", (x, -.03, .616), (.1, .66, .012), .004)
        m.box(ANTHRACITE, (x-side*.045, .02, .33), (.035, .7, .12), .005, (8, 0, 0))
    for i in range(5 if m.near else 1):
        w = .125 if m.near else .66
        y = -.3+.135*i if m.near else -.03
        m.box(ANTHRACITE, (0, y, .43-.14*(y+.3)), (.66, w, .028), .006, (-8, 0, 0))
    for i in range(5 if m.near else 1):
        w = .128 if m.near else .66
        x = -.268+.134*i if m.near else 0
        m.box(ANTHRACITE, (x, .41, .72), (w, .028, .82), .006, (-19, 0, 0))
    m.box(ANTHRACITE, (0, .44, .74), (.68, .04, .08), .006, (-19, 0, 0))
    m.solid("chair", (0, .06, .5), (.87, 1, 1))


def lounger(m):
    """A teak sun lounger with a raised head, a cream mattress and a rolled towel."""
    for side in (-1, 1):
        m.box(TEAK, (side*.33, 0, .29), (.04, 1.96, .07), .006)
        for y in (-.84, .62):
            m.box(TEAK, (side*.33, y, .13), (.055, .055, .26), .006)
    for i in range(13 if m.fine else 1):
        m.box(TEAKLIGHT, (0, -.92+.108*i if m.fine else -.27, .335), (.68, .085 if m.fine else 1.35, .02), .004)
    m.box(CREAM, (0, -.27, .4), (.66, 1.4, .11), .04)
    rake = radians(34)
    m.box(CREAM, (0, .43+.3*cos(rake), .4+.3*sin(rake)), (.66, .68, .11), .04, (34, 0, 0))
    m.box(TEAK, (0, .42+.32*cos(rake), .33+.3*sin(rake)), (.64, .66, .02), 0, (34, 0, 0))
    m.rail("#4B8B93", [(-.26, .78, .74), (.26, .78, .74)], .065, sides=14)
    if m.near:
        for y in (-.62, .06):
            m.box("#D8CBB2", (0, y, .457), (.655, .012, .006))
    m.solid("lounger", (0, 0, .3), (.72, 2, .6))


brown = partial(rattan, paint=BROWN_CANE, edge="#4A3A30")
