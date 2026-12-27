"""Cross sections of a small two-door tourer. The sill follows each wheel opening."""

from math import cos, pi, sin

import greenware as gw
import numpy as np
from greenware.geom import profile_rounded_rect
from PIL import Image, ImageDraw

AXLES = (-1.255, 1.235)
RADIUS = .342


def skin(rows, *, glass=False, crease=46):
    """Stitch counter-clockwise perimeter loops, with separate normals at the caps."""
    n = len(rows[0])
    faces = []
    for i in range(len(rows) - 1):
        for j in range(n):
            a, b = i*n+j, i*n+(j+1) % n
            faces += [(a, b, b+n), (a, b+n, a+n)]
    end = n * (len(rows)-1)
    for i in range(1, n-1):
        faces += [(0, i+1, i), (end, end+i, end+i+1)]
    uv = None
    if glass:
        uv = [(.5 + .39*x + .098*y, .98 - .96*i/(len(rows)-1))
              for i, row in enumerate(rows) for x, y, _ in row]
    return gw.mesh(np.vstack(rows), faces, crease_deg=crease, uv0=uv)


def contour(y, bottom, simple):
    ends = [-2.04, -1.99, -1.84, -1.52, -.87, .46, 1.4, 1.84, 1.98, 2.035]
    w = np.interp(y, ends, [.678, .779, .876, .911, .885, .881, .92, .891, .804, .70])
    h = np.interp(y, ends, [.745, .784, .822, .852, .909, .923, .916, .896, .855, .796])
    edge = [(.93*w, bottom), (w, bottom+.60*(h-bottom)), (.972*w, h-.064), (.843*w, h-.006)]
    if not simple:
        edge.insert(1, (.978*w, bottom+.13*(h-bottom)))
    half = [(x, y, z) for x, z in edge]
    return [(-x, y, z) for x, _, z in half] + [(0, y, h+.019)] + half[::-1]


def body(m):
    if m.lod == 2:
        m.add("coral", skin([contour(y, .218, True) for y in (-2.03, -1.6, .2, 1.65, 2.03)]))
        return
    samples = [(-2.04, .308), (-1.99, .22), (-1.84, .185)]
    for axle in AXLES:
        steps = (12, 6)[m.lod]
        samples.append((axle-.406, .185))
        for i in range(steps+1):
            t = pi*i/steps
            samples.append((axle-.39*cos(t), RADIUS+.39*sin(t)))
        samples.append((axle+.406, .185))
    samples += [(1.84, .19), (1.98, .222), (2.035, .295)]
    m.add("coral", skin([contour(y, z, m.lod > 0) for y, z in samples]))
    m.box("rubber", (0, 0, .224), (1.55, 1.68, .128))
    if m.lod == 0:
        for side in (-1, 1):
            for axle in AXLES:
                path = [(side*(.895+.019*sin(i*pi/12)), axle-.391*cos(i*pi/12),
                         RADIUS+.397*sin(i*pi/12)) for i in range(13)]
                m.rail("poppy", path, .019, sides=4)


def reflection():
    """A low horizon, soft sky and two sail reflections baked into opaque glass."""
    image = Image.new("RGB", (512, 96))
    d = ImageDraw.Draw(image)
    stops = [0, 32, 54, 57, 78, 95]
    hues = [(98, 160, 183), (62, 115, 140), (52, 94, 122), (34, 69, 89), (28, 54, 69), (37, 64, 77)]
    for y in range(96):
        d.line((0, y, 511, y), fill=tuple(round(np.interp(y, stops, c)) for c in zip(*hues)))
    for x in (132, 323):
        d.polygon([(x+25, 0), (x+58, 0), (x+20, 54), (x-4, 54)], "#729db1")
        d.polygon([(x+64, 0), (x+72, 0), (x+32, 54), (x+26, 54)], "#88b4bf")
    return image


def cabin(m):
    def ring(z, front, rear, w, r):
        outline = profile_rounded_rect(w, rear-front, r, corner_steps=(5, 3, 1)[m.lod])
        return [(x, y+(front+rear)/2, z) for x, y in outline]

    base = ring(.852, -1.05, 1.792, 1.716, .32)
    sill = ring(.961, -.942, 1.733, 1.694, .298)
    crown = ring(1.412, -.345, 1.295, 1.394, .263)
    m.images["sky"] = reflection()
    m.add("sky", skin([base, sill, crown], glass=True))
    m.add("white", skin([ring(1.403, -.377, 1.39, 1.45, .298),
                         ring(1.453, -.32, 1.338, 1.427, .288),
                         ring(1.495, -.155, 1.19, 1.20, .239)]))
    if m.lod == 2:
        return
    m.add("chrome", skin([ring(.942, -.982, 1.758, 1.719, .31),
                          ring(.965, -.955, 1.747, 1.713, .309)]))
    for side in (-1, 1):
        for bottom, top, radius, paint in [(-.631, -.103, .041, "ink"), (.515, .532, .042, "ink"),
                                           (1.438, 1.025, .066, "white")]:
            m.rail(paint, [(side*.831, bottom, .958), (side*.678, top, 1.408)], radius)
        m.rail("silver", [(side*.695, -.108, 1.4), (side*.699, 1.045, 1.4)], .016)
        if not m.lod:
            m.rail("ink", [(side*.802, -.535, 1.025), (side*.98, -.61, 1.062)], .022)
            m.slab("white", (side*.991, -.621, 1.085), (.205, .139, .094), .066)
            m.box("glass", (side*.991, -.554, 1.084), (.142, .012, .063), .005)
