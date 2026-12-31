"""Suspended walnut deck and parked S arm. All dimensions in metres, front at -Y."""

from itertools import pairwise
from math import tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle, rounded_path

from examples.moewenhof.pressing import TRACKS
from examples.restaurant.model import take_face
from examples.studio_props import BLACK, BRASS, IRON, NICKEL, RUBBER, Shell, strip

SPINDLE = -.044
RADIUS = .157
LABEL = RADIUS * 40/128
TOP = .136
TEAL = ("#22555a", .35, .14)
CORAL = ("#c56756", .47, 0)
ALLOY = ("#828d90", .43, .76)


def mounted(part):
    """The mounting surface already closes the underside."""
    take_face(part, 2, -1)


def veneer(side, run):
    """Wrap the grain around the radiused corners. The sockets face the rear wall."""
    u = 192 + (run-run[-1]/2)*740
    y = 360 if side == 0 else 308
    return np.array([(x, v) for v in (y+42, y) for x in u])


def chassis(m):
    """Keep all four pads inside the shallowest shelf, 150 mm from the origin."""
    foot = [(.024, 0), (.027, .003), (.027, .018)] if m.fine else [(.026, 0), (.026, .018)]
    for x in (-.193, .193):
        for y in (-.118, .118):
            pad = m.put(RUBBER, gw.revolve(foot, at=(x, y, 0), sides=(12, 6, 4)[m.lod]))
            mounted(pad)
            take_face(pad, 2, 1)
    body = Shell(m, (.507, .393), .019)
    if m.fine:
        profile = [(.018, .014, None), (.026, .0075, IRON), (.073, .0075, veneer),
                   (.076, .006, BLACK), (.079, 0, NICKEL), (.089, 0, IRON), (.092, .0035, ALLOY)]
    elif m.near:
        profile = [(.018, .0075, None), (.076, .0075, veneer), (.092, 0, IRON)]
    else:
        profile = [(.018, 0, None), (.092, 0, veneer)]
    body.walls(profile)
    body.cap(.018, profile[0][1], BLACK, bottom=True)
    body.cap(.092, profile[-1][1], lambda xy: (192, 150) + xy*(752, -752))


def platter(m):
    """One continuous stepped profile. The groove strip unwraps radially around the paper."""
    n = (64, 20, 12)[m.lod]
    angles = np.arange(n+1)*tau/n
    radial = np.column_stack((np.cos(angles), np.sin(angles)))
    radial[-1] = radial[0]

    def ring(r, z):
        return np.column_stack((radial*r, np.full(n+1, z)))

    if m.fine:
        profile = [(.163, .092), (.168, .098), (.168, .122), (.162, .127),
                   (.162, .132), (RADIUS, .1338), (RADIUS, TOP)]
    elif m.near:
        profile = [(.168, .092), (.168, .125), (RADIUS, TOP)]
    else:
        profile = [(.168, .092), (RADIUS, TOP)]
    # Four UV seams let one short strip carry the grip all the way around.
    quarter = n//4
    for (r, z), (s, h) in pairwise(profile):
        low, high = ring(r, z), ring(s, h)
        normal = np.column_stack((radial*(h-z), np.full(n+1, r-s)))
        normal /= np.linalg.norm(normal, axis=1)[:, None]
        uv = [(u, 412+(TOP-v)*1500) for v in (z, h) for u in np.linspace(8, 376, quarter+1)]
        for i in range(0, n, quarter):
            arc = slice(i, i+quarter+1)
            m.put(None, gw.mesh(np.vstack((low[arc], high[arc])), strip(quarter),
                                normals=np.tile(normal[arc], (2, 1)), uv0=uv, at=(SPINDLE, 0, 0)))

    paper = ring(LABEL, TOP)
    left, top, right, bottom = TRACKS
    uv = [(u, v) for v in (bottom, top) for u in np.linspace(left, right, n+1)]
    m.put(None, gw.mesh(np.vstack((ring(RADIUS, TOP), paper)), strip(n), uv0=uv, at=(SPINDLE, 0, 0)))
    m.put(None, gw.mesh(paper[:-1], [(0, i, i+1) for i in range(1, n-1)],
                        uv0=(448, 448)+radial[:-1]*(58, -58), at=(SPINDLE, 0, 0)))


def key(m, paint, xy, size, base, height, bevel):
    """Taper only the exposed edges, without tessellating the underside."""
    w, d = size
    shape = gw.loft([size, (w-2*bevel, d-2*bevel)], height, at=(*xy, base))
    mounted(m.put(paint, shape))


def controls(m):
    """Low start button, paired speed selectors and a ridged pitch fader."""
    mounted(m.lathe(NICKEL, (-.195, -.142, 0), [(.023, .092), (.020, .1)], 16))
    mounted(m.lathe(TEAL, (-.195, -.142, 0), [(.018, .1), (.017, .106)], 16))
    for x, metal in ((-.148, NICKEL), (-.12, IRON)):
        key(m, metal, (x, -.164), (.024, .015), .092, .006, .0015)
    key(m, BLACK, (.221, -.073), (.027, .016), .092, .012, .002)
    key(m, NICKEL, (.221, -.073), (.022, .003), .104, .002, .0005)


def bent(m, finish, path, radius, bend, sides=6):
    """Tangent arcs meet straight runs under one continuous chrome surface."""
    curve = rounded_path(path, bend, steps=2)
    m.put(finish, gw.sweep(profile_circle(radius, sides=sides), curve, crease_deg=80))


def tonearm(m):
    """The bearing carries the counterweight, cue lever and tube clear of the record."""
    pivot = .172, .114, 0
    if not m.fine:
        mounted(m.disc(IRON, (.172, .114, .1385), .031, .093, sides=18))
        if m.near:
            m.rail(NICKEL, [(.172, .114, .163), (.19, -.025, .163), (.148, -.123, .156)], .007)
            m.box(BLACK, (.148, -.123, .15), (.025, .043, .027), turn=(0, 0, -23))
        return
    mounted(m.lathe(IRON, pivot, [(.038, .092), (.038, .103), (.029, .129)], 16))
    mounted(m.lathe(BRASS, pivot, [(.028, .129), (.024, .136)], 12))
    mounted(m.lathe(BLACK, pivot, [(.021, .136), (.021, .165), (.016, .173)], 12))
    m.disc(ALLOY, (.172, .114, .163), .016, .053, "+x", 12)
    m.disc(BRASS, (.172, .114, .163), .008, .058, "+x", 8)
    m.disc(IRON, (.172, .165, .163), .0215, .042, "+y", 16)
    m.disc(NICKEL, (.172, .161, .163), .022, .005, "+y", 16)
    m.disc(BLACK, (.172, .186, .163), .014, .004, "+y", 10)
    # A bent chromed tube rests in a rubber-lined saddle outside the playing area.
    bent(m, NICKEL, [(.172, .154, .163), (.172, .072, .163), (.19, .018, .163),
                     (.19, -.045, .163), (.157, -.108, .16)], .0058, .055, sides=8)
    mounted(m.disc(IRON, (.19, -.03, .124), .0075, .064, sides=8))
    saddle = [(-.011, -.004), (.011, -.004), (.011, .009), (.007, .009), (.005, .004),
              (0, .002), (-.005, .004), (-.007, .009), (-.011, .009)]
    m.put(RUBBER, gw.loft([saddle], .01, axis="-y", at=(.19, -.025, .156)))
    bent(m, BRASS, [(.197, .098, .117), (.215, .081, .127), (.215, .055, .148)], .003, .009)
    m.disc(BLACK, (.215, .052, .148), .005, .017, "+y", 6)
    # Locking collar, angled headshell, finger lift and replaceable cartridge.
    m.put(IRON, gw.cylinder(.009, .021, axis="+y", at=(.155, -.112, .16), turn=(0, 0, -28), sides=8))
    tilt = (0, 0, -28)
    m.box(ALLOY, (.15, -.122, .16), (.023, .041, .011), .003, turn=tilt)
    bent(m, NICKEL, [(.155, -.128, .16), (.169, -.134, .161), (.18, -.139, .171)], .002, .005)
    m.put(BLACK, gw.loft([(.012, .018), (.018, .027)], .016, at=(.146, -.129, .139), turn=tilt))
    m.put(CORAL, gw.loft([(.009, .011), (.016, .016)], .006, at=(.143, -.135, .134), turn=tilt))
    m.rail(NICKEL, [(.143, -.135, .135), (.139, -.143, .129)], .001, sides=5)
