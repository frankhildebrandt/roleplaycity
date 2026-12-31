"""Narcissus stems, curved strap leaves and a narrow-necked glazed vase."""

from math import cos, sin, tau

from mathutils import Vector

from lathe import patch, revolve

HEADS = (
    ((-.093, -.018, .306), (-.38, -1, .27), .048),
    ((-.012, -.041, .384), (.06, -1, .24), .051),
    ((.089, -.046, .278), (.55, -.89, .32), .044),
    ((.081, .029, .355), (.92, .27, .38), .046),
    ((-.062, .068, .353), (-.71, .78, .28), .043),
)


def petal(m, origin, normal, direction, length, index, pale):
    """Cup the sides of each tepal, then turn its tip back a little."""
    lateral = normal.cross(direction)
    curl = .14 + .12 * cos(index * 2.4)
    shape = [(.066, 0, -.012), (.47, -.248, .16), (.51, 0, .07), (.43, .23, .19),
             (.83, -.181, .12), (.85, .198, .18), (1, .06 * sin(index), .14 - curl)]
    points = [origin + length * (r * direction + w * lateral + h * normal) for r, w, h in shape]
    pixels = [((51 if pale else 83) + w * 54, 121 - 52 * r) for r, w, _ in shape]
    faces = [(0, 1, 2), (0, 2, 3), (1, 4, 2), (2, 4, 5), (2, 5, 3), (4, 6, 5)]
    patch(m, "strauss", points, faces, pixels)


def trumpet(m, centre, axis, radial, size):
    """Build an open corona with a deep throat and six flutes around a wavy lip."""
    base = [centre + size * .116 * radial(i / 6) for i in range(6)]
    neck = [centre + size * (.36 * axis + .203 * radial(i / 6)) for i in range(6)]
    rim = [centre + size * ((.53 - .06 * (i % 2)) * axis + (.339 - .037 * (i % 2)) * radial(i / 12))
           for i in range(12)]
    faces = []
    for i in range(6):
        j, a, b = (i + 1) % 6, 12 + i * 2, 12 + (i * 2 + 2) % 12
        faces.extend([(i, j, j + 6, i + 6), (i + 6, j + 6, a + 1), (i + 6, a + 1, a), (j + 6, b, a + 1)])
    pixels = [(114, 102)] * 6 + [(114, 83)] * 6 + [(114, 68 + i % 2 * 4) for i in range(12)]
    patch(m, "strauss", base + neck + rim, faces, pixels)
    patch(m, "strauss", base, [range(6)], [(114, 106)] * 6, False)


def stalk(m, centre, axis):
    """Bend the scape just below each flower, keeping its cut end inside the vase."""
    start = Vector((centre.x * .11, centre.y * .11, .126))
    bend = centre - axis * .032 - Vector((0, 0, .022))
    if m.lod:
        path = ((start, centre - start), (centre, centre - start))
    else:
        path = ((start, bend - start), (bend, centre - start), (centre, axis))
    side = Vector((-axis.y, axis.x, 0)).normalized()
    points = []
    for p, direction in path:
        tangent = direction.normalized()
        across = tangent.cross(side).normalized()
        right = across.cross(tangent)
        for j in range(3):
            angle = j * tau / 3
            points.append(p + .0029 * (right * cos(angle) + across * sin(angle)))
    faces = []
    for k in range(0, len(points) - 3, 3):
        for i in range(3):
            a, b = k + i, k + (i + 1) % 3
            faces.append((a, b, b + 3, a + 3))
    patch(m, "strauss", points, faces, [(114, 124 - 4 * (i % 3)) for i in range(len(points))])


def flower(m, i, position, tilt, radius):
    centre, axis = Vector(position), Vector(tilt).normalized()
    right = Vector((-axis.y, axis.x, 0)).normalized()
    up = axis.cross(right)

    def radial(t):
        angle = tau * t + 2.39 * i
        return right * cos(angle) + up * sin(angle)

    pale = i in (0, 2, 4)
    if m.lod == 2:
        start = Vector((0, 0, .139))
        points = [centre + .04 * up, centre - .044 * right, centre + .044 * right, centre - .035 * up]
        patch(m, "strauss", [start - .012 * right, start + .012 * right, centre],
              [(0, 1, 2)], [(18, 106)] * 3, False)
        patch(m, "strauss", points, [(0, 1, 3), (0, 3, 2)], [(51 if pale else 83, 89)] * 4, False)
        return
    stalk(m, centre, axis)
    if m.lod:
        points = [centre + axis * .001] + [centre + radius * radial(j / 6) - axis * .015 for j in range(6)]
        faces = [(0, j + 1, (j + 1) % 6 + 1) for j in range(6)]
        patch(m, "strauss", points, faces, [(51 if pale else 83, 120)] + [(51 if pale else 83, 72)] * 6)
        return
    for j in range(6):
        reach = radius * (.947 + .053 * sin(11 * i + 7 * j))
        petal(m, centre, axis, radial(j / 6), reach, i * 6 + j, pale)
    trumpet(m, centre, axis, radial, radius)


def blade(m, i, reach, height):
    """Fold a long ribbed leaf along its centre and arch its tip away from the stems."""
    angle = i * tau / 7 + .28
    along = Vector((cos(angle), sin(angle), 0))
    across = Vector((-sin(angle), cos(angle), 0))
    root = .012 * along + Vector((0, 0, .126))
    tip = reach * along + Vector((0, 0, height)) + .019 * sin(2 * i) * across
    if m.lod:
        mid = root.lerp(tip, .56)
        patch(m, "strauss", [root, mid - .019 * across, mid + .019 * across, tip],
              [(0, 1, 2), (1, 3, 2)], [(18, 120), (5, 92), (30, 92), (18, 68)])
        return
    points, pixels = [root], [(18, 123)]
    crest = .08 + .08 * sin(i * 3.9)
    for t, lift, width in ((.12, .43, .011), (.38, .82 + crest, .013), (.7, .99 + crest, .009)):
        for s in (-1, 0, 1):
            z = root.z + lift * (height - root.z)
            points.append((.012 + t * (reach - .012) + .004 * abs(s)) * along
                          + (s * width + .019 * t * sin(2 * i)) * across + Vector((0, 0, z)))
            pixels.append((18 + 13 * s, 119 - t * 57))
    faces = [(0, 1, 2), (0, 2, 3), (1, 4, 5, 2), (2, 5, 6, 3),
             (4, 7, 8, 5), (5, 8, 9, 6), (7, 10, 8), (8, 10, 9)]
    patch(m, "strauss", points + [tip], faces, pixels + [(18, 68)])


def blumen(m):
    """Use one sheet for the glaze, foliage, petals and pollen at every distance."""
    m.finishes = {"strauss": "glasur"}
    if m.lod == 2:
        revolve(m, "strauss", [(0, 51, 54), (142, 40, 14)], 5)
    elif m.lod:
        revolve(m, "strauss", [(0, 43, 58), (44, 68, 43), (126, 34, 15), (146, 37, 8)], 6)
    else:
        revolve(m, "strauss", [(0, 43, 58), (21, 61, 53), (43, 68, 46), (65, 66, 39),
                               (108, 39, 24), (130, 32, 16), (145, 38, 9), (147, 32, 6), (127, 27, 2)], 16)
    for i, head in enumerate(HEADS):
        flower(m, i, *head)
    if m.lod < 2:
        for i, dimensions in enumerate(((.157, .241), (.128, .289), (.118, .249), (.143, .256),
                                        (.138, .225), (.097, .308), (.133, .232))):
            blade(m, i, *dimensions)
