"""Recessed fireboxes and embers. Keep the two animation ranges in sync with hearth.glsl."""

from functools import cache

from math import cos, sin, tau

import greenware as gw
from PIL import Image

from examples.glow import lamp


@cache
def embers():
    """A coal bed for static GLB viewers. In game the UVs drive the burning material."""
    return Image.linear_gradient("L").resize((16, 32)).convert("RGB").point(
        [round(c * (x / 255)**4) + 10 for c in (206, 47, 7) for x in range(256)]
    )


def firebox(m, colour, at, size, opening, bevel=0, inset=.09):
    """Close the recess on all sides and put charred split wood in front of the fire."""
    w, h = opening
    x, y, z = at
    front = y - size[1]/2
    m.framed(colour, at, size, embers, opening, bevel)
    back = m.parts[-1][1]
    back.positions[:, 1] += inset
    back.uv0[:] = (back.uv0 - (.5, 0)) * (w/h, 1) - 64
    for side in (-1, 1):
        m.box("#261C1A", (x+side*(w+.01)/2, front+inset/2+.001, z), (.01, inset, h))
        m.box("#261C1A", (x, front+inset/2+.001, z+side*(h+.01)/2), (w, inset, .01))
    if m.near and inset > .06:
        count = max(2, round(w/.34))
        for i in range(count):
            u = x+w*((i+.5)/count-.5)
            angle = 6 if i % 2 else -8
            m.box("#38201B", (u, front+.045, z-h/2+.055), (.97*w/count, .069, .057),
                  .012, turn=(0, angle, 0))
            if m.fine:
                m.box("#181518", (u+.021, front+.023, z-h/2+.068),
                      (.68*w/count, .029, .028), .006, turn=(0, angle, 0))


def bonfire(m):
    """Give each plume a stable phase and a root-to-tip height for the vertex shader."""
    colour = "#FF8D23"
    m.uv_rects[colour] = ((-48, -64), (1, 1))
    for i in range(11):
        a = i*tau/11
        r = .119 if i % 2 else .289
        x, y = cos(a)*r, sin(a)*r
        points, uv, faces = [], [], []
        for j, radius in enumerate((.119, .151, .099, .072, .043, .003)):
            t = j/5
            for k in range(8):
                angle = k*tau/8
                points.append((x*(1-.45*t)+radius*cos(angle), y*(1-.45*t)+radius*sin(angle),
                               .24+t*(.57 if i % 2 else .45)))
                uv.append((i/11, t))
                if j:
                    u, v = (j-1)*8+k, (j-1)*8+(k+1)%8
                    faces.extend(((u, v, v+8), (u, v+8, u+8)))
        m.put(lamp(colour), gw.mesh(points, faces, uv0=uv, crease_deg=80), last=2 if i<7 else 0)
