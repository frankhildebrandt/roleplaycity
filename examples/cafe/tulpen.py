"""Five cut tulips. Distances below are millimetres, relative to the floor of the vase."""

from math import cos, pi, radians, sin, tau

import greenware as gw
import numpy as np

from blueten import CENTRES, SIZE, flower_maps


def skin(rows, width, second_root=None):
    """Fan out from a root, mirroring diagonals across the midrib to avoid folding the lip."""
    mid = 1 + width // 2
    n = len(rows)
    points, uv = zip(*(rows + [second_root] if second_root else rows))
    faces = [(n if second_root and i >= mid else 0, i+1, i) for i in range(1, width)]
    if second_root:
        faces.append((0, n, mid))
    for i in range(1, n - width - 1):
        j = i + width
        if i % width > width // 2:
            faces.extend(((i, i+1, j+1), (i, j+1, j)))
        elif i % width:
            faces.extend(((i, i+1, j), (i+1, j+1, j)))
    if (n - 1) % width:
        faces.extend((i, i+1, n-1) for i in range(n-width-1, n-2))
    return gw.mesh(np.array(points)/1000, faces, uv0=np.array(uv)/SIZE, two_sided=True, crease_deg=74)


def leaf(base, angle, reach, rise, group):
    """Open a narrow sheath into a folded blade that arches and turns at the tip."""
    width, steps = {"fine": (5, 6), "middle": (3, 4), "distant": (3, 2)}[group]
    root = np.array([base + 4*cos(angle), 4*sin(angle), 127])
    rows = [(root, (336, 136))]
    for j in range(1, steps + 1):
        t = j / steps
        a = angle * (1 - 0.8*t*(2-t))
        w = sin(pi*t)**1.2
        for u in ([0] if j == steps else np.linspace(-1, 1, width)):
            across = 17 * w * u
            radial = reach*t**1.44 - 4.6*u*u*w
            z = rise*(2.88*t - 2.03*t*t) + across*(t - 0.5)
            p = root + (radial*cos(a) - across*sin(a), radial*sin(a) + across*cos(a), z)
            rows.append((p, (336 + 40*u, 136 - 128*t)))
    return skin(rows, width)


def petal(point, colour, length, mouth, j, group):
    """Alternate outer guards and narrower inner petals, each with a different curled lip."""
    phase = j * tau / 6
    inner = j % 2
    twist = sin(j*2.7 + length)
    centre = CENTRES[colour] + 3*twist
    spread = -37 if inner else 37
    rows = [(point(10, phase - pi/6, 6), (centre - spread/2, 136))]
    right = (point(10, phase + pi/6, 6), (centre + spread/2, 136))
    ribs = [(0.11, 21, 39), (0.34, 34, 46), (0.64, 36, 48),
            (0.86, 34 + 0.5*mouth, 42), (1, 31 + mouth, 24)]
    width = 5 if group == "fine" else 3
    if group == "middle":
        ribs = [ribs[i] for i in (0, 1, 2, 4)]
    elif inner:
        ribs = [ribs[i] for i in (0, 2, 3, 4)]
    for t, r, span in ribs:
        for u in np.linspace(-1, 1, width):
            a = phase + radians(span)*u + t*(0.09 + 0.075*twist)
            h = 6 + (length - 6 + twist*3 + inner*2)*t - (10*u*u + 3*u*twist)*t**5
            radius = r - inner*(5 + 2*t) + (u*u*3 + 1.7*twist)*t**3
            pigment = (centre + u*spread, 136 - 128*t**(0.9 if inner else 1.05))
            rows.append((point(radius, a, h), pigment))
    return skin(rows, width, right)


def corolla(point, colour, length, mouth):
    """At distance keep the tilted open crown and its scalloped outline."""
    centre = CENTRES[colour]
    rows = [(point(0, 0, 0), (centre, 136))]
    for t, r in ((0.43, 35), (1, 31 + mouth)):
        for j in range(7):
            h = length*t - 8*(j % 2)*t
            rows.append((point(r, j*tau/6, h), (centre + 37*(j % 2 * 2 - 1), 136 - 128*t)))
    return skin(rows, 7)


def stamens(point):
    """Six tapered filaments share the yellow throat and end in dark anthers."""
    rows = []
    for i in range(6):
        a = i*tau/6 - pi/6
        h = 32 + 3*(i % 2)
        rows.extend([point(10, a, 6), point(11, a+0.14, h), point(11, a-0.14, h)])
    uv = [(432, 40), (448, 17), (416, 17)] * 6
    return gw.mesh(np.array(rows)/1000, np.arange(18).reshape(-1, 3), uv0=np.array(uv)/SIZE, two_sided=True)


def stalk(base, distance, height, point, group):
    """Bend above the neck, widen at the receptacle and continue into the stigma."""
    sides = 3 if group == "distant" else 6
    angles = [i*tau/sides for i in range(sides+1)]

    def stem(x, y, z):
        return [(x + 4*cos(a), y + 4*sin(a), z) for a in angles]

    def centre(radius, h):
        return [point(radius, a - pi/6, h) for a in angles]

    rings = [(stem(base, 0, 0), 133), (stem(base, 0, 127), 87)]
    if group == "fine":
        bend = base + 0.6*(distance-base) - 3
        rings.append((stem(bend, 3, (127 + height)/2), 72))
    rings.append((centre(4, 0), 57))
    if group != "distant":
        rings.append((centre(10, 6), 43))
    if group == "fine":
        rings.extend([(centre(3, 11), 33), (centre(2, 34), 21), (centre(4, 40), 10)])
    points = [p for ring, v in rings for p in ring]
    uv = [(395 + 74*i/sides, v) for ring, v in rings for i in range(sides+1)]
    faces = []
    for i in range(len(points) - sides - 1):
        if (i+1) % (sides+1):
            j = i + sides + 1
            faces.extend(((i, i+1, j), (j, i+1, j+1)))
    for bottom, (ring, v) in ((True, rings[0]), (False, rings[-1])):
        start = len(points)
        points.extend(reversed(ring[:-1]) if bottom else ring[:-1])
        uv.extend((432 + 20*cos(a), v + 3*sin(a)) for a in angles[:-1])
        if group == "distant" and not bottom:
            points.append(point(0, 0, 0))
            uv.append((432, v))
            faces.extend((start+sides, start+i, start+(i+1)%sides) for i in range(sides))
        else:
            faces.extend((start, start+i, start+i+1) for i in range(1, sides-1))
    return gw.mesh(np.array(points)/1000, faces, uv0=np.array(uv)/SIZE, two_sided=True, crease_deg=77)


def shoot(k, yaw, root, lean, colour, bloom, blade):
    """Tilt the whole flower around the visible junction with its stem."""
    distance, height = root
    length, mouth = bloom
    reach, rise = blade
    c, s = cos(radians(lean)), sin(radians(lean))
    base = 14 if distance else 0

    def point(r, a, h):
        x = r*cos(a)
        return distance + c*x + s*h, r*sin(a), height - s*x + c*h

    for group in ("fine", "middle", "distant"):
        def put(part):
            k.put("bluete", part, (0, 0, 0), group, (0, 0, yaw))

        put(stalk(base, distance, height, point, group))
        put(leaf(base, 2*pi/3 if base else 0, reach, rise, group))
        if group == "fine":
            put(stamens(point))
        if group == "distant":
            put(corolla(point, colour, length, mouth))
        else:
            for j in range(6):
                put(petal(point, colour, length, mouth, j, group))


def tulpen(k):
    image, orm, normal = flower_maps()
    k.texture("bluete", image, finish=orm, normal=normal)
    shoot(k, 8, (59, 227), 11, "rosa", (103, 2), (86, 81))
    shoot(k, 75, (70, 190), 17, "rot", (97, 5), (78, 77))
    shoot(k, 177, (54, 193), 17, "orange", (96, 1), (85, 75))
    shoot(k, 248, (59, 244), 7, "rosa", (101, -4), (78, 105))
    shoot(k, 342, (0, 294), 4, "rot", (102, -7), (100, 92))
