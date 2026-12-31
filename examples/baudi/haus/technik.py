"""Roof-mounted air handlers and wall-mounted safety fittings."""

from math import cos, radians, sin, tau

import greenware as gw
import numpy as np
from greenware.geom import profile_circle

import loeschlack as paint
from frachtform import Patches, block


def luefter(m):
    """Two axial fans, a service hatch and an intake grille on a sprung plinth."""
    m.box("slate", (0, 0, .11), (3.27, 1.607, .22))
    m.box("silver", (0, 0, .574), (3.46, 1.756, .786), .038)
    m.box("steel", (0, 0, .959), (3.556, 1.837, .093))
    for x in (-.834, .834):
        m.disc("navy", (x, 0, 1.018), .682, .054, sides=28)
        if m.lod == 2:
            continue
        m.disc("slate", (x, 0, 1.046), .545, .035, sides=20)
        m.ring("silver", (x, 0, 1.074), .638, .594, sides=24)
        for i in range(6):
            a = radians(i*60)
            m.box("graphite", (x+.301*cos(a), .301*sin(a), 1.086), (.488, .133, .036),
                  turn=(0, 0, i*60+17))
        m.disc("silver", (x, 0, 1.115), .137, .083, sides=16)
        if m.lod == 0:
            for r in (.273, .416, .553):
                m.ring("steel", (x, 0, 1.154), r, r-.023, sides=24)
            for i in range(3):
                m.box("steel", (x, 0, 1.139), (1.317, .031, .021), turn=(0, 0, i*60))
    if m.lod < 2:
        for s in (-1, 1):
            m.box("slate", (-.428, s*.883, .57), (2.31, .035, .572))
            m.box("cream", (1.184, s*.883, .57), (.814, .041, .629))
            if m.lod == 0:
                for i in range(6):
                    m.box("steel", (-.438, s*.906, .346+i*.09), (2.29, .046, .044))
                m.box("gold", (1.102, s*.914, .645), (.261, .035, .148))


def bottle(p, lod):
    """Turn a rolled foot and a domed shoulder, keeping the UV seam against the wall."""
    profile = ((.105, 0, -60), (.121, .012, -14), (.121, .038, 9), (.117, .055, 0),
               (.117, .443, 0), (.107, .49, 26), (.079, .527, 57), (.036, .548, 78))
    if lod == 1:
        profile = [profile[i] for i in (0, 1, 3, 4, 5, 7)]
    if lod == 2:
        profile = ((.121, 0, 0), (.117, .458, 12), (.04, .611, 57))
    turn = np.linspace(-.5, .5, (16, 8, 6)[lod]+1)
    radial = np.column_stack((np.sin(tau*turn), -np.cos(tau*turn), np.zeros_like(turn)))
    rings, normals = [], []
    for r, h, slope in profile:
        rings.append((0, -.174, h)+r*radial)
        normals.append(cos(radians(slope))*radial+(0, 0, sin(radians(slope))))
    p.grid(rings, normals, turn+.5, [[1-h/profile[-1][1]] for _, h, _ in profile], paint.BODY)
    for ring, sign, region in ((rings[0], -1, paint.GRIP), (rings[-1], 1, paint.RED)):
        x, y, _ = radial[:-1][::sign].T
        p.fan(ring[:-1][::sign], (0, 0, sign), .5+.48*x, .5+.48*y, region)


def gauge(p, lod):
    """Fit the dial to the front of the brass bezel, with its needle pointing into the green sector."""
    angle = np.linspace(0, tau, (12, 6)[lod]+1)
    x, z = np.cos(angle), np.sin(angle)
    radial = np.column_stack((x, np.zeros_like(x), z))
    front = (0, -.261, .577)+.04*radial
    rear = front+(0, .058, 0)
    p.grid([rear, front], radial, angle/tau, [[1], [0]], paint.BRASS)
    p.fan(front[:-1], (0, -1, 0), .5+.5*x[:-1], .5-.5*z[:-1], paint.DIAL)
    p.fan(rear[-1:0:-1], (0, 1, 0), .5+.48*x[-1:0:-1], .5-.48*z[-1:0:-1], paint.BRASS)


def remap(m, region, cap=None):
    """Keep the pivot on the ends of the lever, away from the narrow edges of the pressing."""
    _, _, _, normals, uv = m.parts[-1]
    u, v = uv.copy().T
    uv[:, 0], uv[:, 1] = region.uv(u, v)
    if cap is not None:
        ends = abs(normals[:, 1]) > .99
        uv[ends] = np.column_stack(cap.uv(u[ends], v[ends]))


def controls(m):
    """Seat the stationary grip and the pivot of the release lever in the valve block."""
    m.disc("extinguisher", (0, -.174, .582), .037, .081, sides=8)
    remap(m, paint.BRASS)
    lower = [(-.138, .565), (-.033, .586), (.027, .604), (.027, .626),
             (-.052, .615), (-.145, .586), (-.145, .572)]
    upper = [(-.139, .643), (-.049, .638), (.04, .608), (.042, .633),
             (-.048, .662), (-.132, .671), (-.139, .665)]
    for outline, width, region, cap in ((lower, .042, paint.GRIP, None), (upper, .052, paint.RED, paint.LEVER)):
        if m.lod:
            outline = [outline[i] for i in (0, 2, 3, 5)]
        m.add("extinguisher", gw.loft([outline], width), (0, -.174+width/2, 0), (90, 0, 0))
        remap(m, region, cap)


def hose(m):
    """Ease the bend from the valve, then thicken the rubber just past the retaining clip."""
    path = [(.023, .587, .019), (.093, .587, .016), (.143, .577, .014), (.177, .543, .014),
            (.187, .495, .014), (.167, .351, .014), (.148, .242, .016), (.147, .16, .02)]
    if m.lod:
        path = [path[i] for i in (0, 2, 4, 7)]
    sections = [profile_circle(r, sides=4 if m.lod else 5) for _, _, r in path]
    centres = [(x, -.174, h) for x, h, _ in path]
    m.add("extinguisher", gw.loft(sections, path=centres, crease_deg=85))
    remap(m, paint.HOSE)
    if not m.lod:
        m.box("extinguisher", (.141, -.174, .236), (.067, .039, .017))
        remap(m, paint.CLIP)


def loescher(m):
    """Keep the original projection and bridge the different wall recesses with steel brackets."""
    image, maps = paint.atlas()
    m.images["extinguisher"] = image
    m.maps["extinguisher"] = maps
    m.solid("bottle", (.028, -.174, .3355), (.346, .242, .671))
    p = Patches()
    bottle(p, m.lod)
    block(p, (-.2035, -.048, 1.032), (.2035, 0, 1.44), [(paint.SIGN,)]+[(paint.RED,)]*3,
          (paint.RED,), (paint.RED,))
    if m.lod < 2:
        mounts = [(.388, .44, .078), (1.17, 1.30, .02)]
        if not m.lod:
            mounts.append((.109, .161, .078))
        for lo, hi, depth in mounts:
            block(p, (-.041, -depth, lo), (.041, .109, hi), [None, (paint.CLIP,), None, (paint.CLIP,)],
                  (paint.CLIP,), (paint.CLIP,))
        gauge(p, m.lod)
        controls(m)
        hose(m)
    else:
        grip = [(-.145, .607), (.04, .588), (.04, .638), (-.145, .671)]
        m.add("extinguisher", gw.loft([grip], .052), (0, -.148, 0), (90, 0, 0))
        remap(m, paint.GRIP)
    m.add("extinguisher", p.shape())
