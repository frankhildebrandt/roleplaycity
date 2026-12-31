"""Portable studio fittings, modelled around their wall or ceiling mounting planes."""

import numpy as np

from examples.glow import lamp
from examples.speicher.fittings import corners, edge, mesh, quad
from examples.speicher.projector import projector
from examples.speicher.rig import bridge, suspension
from examples.speicher.timber import depth, section
from finishes import FELT, IRON, IVORY, OAK, SLATE, STEEL

BACK = ("#49352b", .82, 0)
FELT_PAD = ("#372f29", .94, 0)


def screw(m, x, y, z):
    """Press a slotted brass head into the rail without a second face under the rim."""
    angle = np.arange(8)*np.pi/4
    d = np.column_stack((np.cos(angle), np.sin(angle)))
    ring = np.column_stack((d*.005+(x, y), np.full(8, z)))
    points = np.vstack((ring, (x, y, z+.0014)))
    uv = np.vstack((d*(9, -9), (0, 0)))+(244, 132)
    mesh(m, points, [(i, (i+1) % 8, 8) for i in range(8)], uv)


def frame(m, w, h, opening, lip, base):
    """Mitre the four oak rails around the opening and return the actual rebate."""
    width, height = opening
    profile = [(w, h, 0), (w, h, lip)]
    if m.fine:
        profile = [(w, h, 0), (w, h, lip-.003), (w-.006, h-.006, lip),
                   (width+.006, height+.006, lip), (width, height, lip-.003)]
        for x in (-(w+width)/4, (w+width)/4):
            for y in (.072, h-.072):
                screw(m, x, y, lip)
    else:
        profile.append((width, height, lip))
    if base < lip:
        profile.append((width, height, base))
    rings = [corners(a, b, z, 0, h/2) for a, b, z in profile]
    quad(m, rings[0][::-1], paint=BACK)
    for k, (back, front) in enumerate(zip(rings, rings[1:])):
        for i in range(4):
            face = edge(back, front, i)
            run = face[:, i % 2]
            span = np.hypot(*(face[3]-face[0])[[1-i % 2, 2]])
            u = 167+(k*13 % 34 if span < .05 else 0)
            quad(m, face, np.column_stack(([u, u, u+span*410, u+span*410], 512*run+74*i)))
    return rings[-1]


def distant(m, rim, z, count, uv):
    """Replace the subpixel cuts with the same pattern baked onto a closed silhouette."""
    width, height = np.ptp(rim[:, :2], axis=0)
    front = corners(width, height, z, 0, rim[:, 1].mean())
    for i in range(4):
        quad(m, edge(rim, front, i), paint=BACK)
    for i in range(count):
        x = (i+.5-count/2)*width/count
        quad(m, corners(width/count, height, z, x, front[:, 1].mean()), uv)


def absorber(m):
    """Stretch linen over the rebate, then fit thirteen alternating oak fins."""
    rim = frame(m, 1.22, 2.12, (1.14, 2.024), .137, .114 if m.near else .137)
    if not m.near:
        distant(m, rim, .171, 13, corners(44, -448, 0, 134, 284)[:, :2])
        return
    step, width = 1.13/13, .59/13
    for i in range(13):
        x = (i-6)*step
        a = -.57 if i == 0 else x-step/2
        b = .57 if i == 12 else x+step/2
        cloth = corners(b-a, 2.024, .114, (a+b)/2, 1.06)
        uv = (cloth[:, :2]-(x, 0))*(56/step, -56/step)+(300+56*(i % 4), 0)
        quad(m, cloth, uv)
        fin(m, x, width, .142 if i % 2 else .171, i)


def fin(m, x, width, z, i):
    """Wrap the side grain around the eased edges and use crosscuts on both ends."""
    base = corners(width, 1.989, .114, x, 1.06)
    cut = .003 if m.fine else 0
    shoulder = corners(width, 1.989, z-cut, x, 1.06)
    cap = corners(width-2*cut, 1.989-2*cut, z, x, 1.06)
    u = 55+7.5*np.sin(3.71*i)

    def oak(points):
        along = points[:, 0]-x
        across = (z-points[:, 2])*np.sign(along)+along
        return np.column_stack((u+across*512, 157*i-points[:, 1]*512))

    strips = ((base, shoulder), (shoulder, cap)) if cut else ((base, cap),)
    for side in range(4):
        for back, front in strips:
            face = edge(back, front, side)
            ends = (face[:, [0, 2]]-(x, .1425))*512+(130+i % 9, 25+i % 7)
            quad(m, face, oak(face) if side % 2 else ends)
    quad(m, cap, oak(cap))


def diffuser(m):
    """Retain the quadratic sequence on both detailed levels, with one wall per shared step."""
    rim = frame(m, 2.47, 1.256, (2.4, 1.2), .112, .088 if m.fine else .112)
    if not m.near:
        distant(m, rim, .289, 1, corners(224, -112, 0, 384, 440)[:, :2])
        return
    if m.fine:
        quad(m, rim, paint=FELT_PAD)
    size, cut = (.139, .0035) if m.fine else (.15, 0)
    for i in range(16):
        for j in range(8):
            x, y = (i-7.5)*.15, .028+(j+.5)*.15
            z = depth(i, j)
            shoulder = corners(size, size, z-cut, x, y)
            front = corners(size-2*cut, size-2*cut, z, x, y)
            centre, turns = section(i, j)
            uv = np.roll((front[:, :2]-(x, y))*(528, -528), turns, axis=0)+centre
            quad(m, front, uv)
            for k, (a, b) in enumerate(((i, j-1), (i+1, j), (i, j+1), (i-1, j))):
                root = .088
                if not m.fine:
                    root = depth(a, b) if 0 <= a < 16 and 0 <= b < 8 else .112
                    if root >= z:
                        continue
                panel = edge(corners(size, size, root, x, y), shoulder, k)
                start = 46+(37*i+21*j+43*k) % 65
                run = panel[:, k % 2]-(y if k % 2 else x)
                quad(m, panel, np.column_stack((start+run*512, panel[:, 2]*512+71*i+117*j+83*k)))
                if cut:
                    outside = (uv-centre)*(size/(size-2*cut))+centre
                    quad(m, edge(shoulder, front, k), edge(outside, uv, k))


def cloud(m):
    """Twin diffusers underneath a cable-suspended felt cloud."""
    m.box(IRON, (0, 0, -.586), (2.08, .894, .122))
    m.box(FELT, (0, 0, -.659), (1.998, .814, .024))
    for sign in (-1, 1):
        m.box(lamp(IVORY), (0, .292*sign, -.686), (1.882, .089, .03))
        m.box(STEEL, (.866*sign, 0, -.2625), (.024, .024, .525))
        if m.near:
            m.box(OAK, (0, .454*sign, -.586), (2.1, .014, .124))
            if m.fine:
                for i in range(6):
                    m.box(SLATE, ((i+.5)*.164*sign, 0, -.682), (.044, .427, .022))


def truss(m):
    """Mount the four projectors at their original optical centres."""
    bridge(m)
    for i in range(4):
        x = (i-1.5)*1.427
        suspension(m, x)
        projector(m, x, i)
