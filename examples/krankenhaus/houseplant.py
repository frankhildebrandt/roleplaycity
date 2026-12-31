"""A cane plant in a glazed cachepot. All levels share its canes, leaves and one texture sheet."""

from functools import partial
from math import cos, radians, sin, tau
from random import Random

from mathutils import Vector

from houseplant_sheet import (
    CANE, NAME, POT, POT_TOP, SOIL, TEAR, TOPS, UNDERSIDES, half_width, spot)

UP = Vector((0, 0, 1))
# Height and radius: standing ring, wall, raised band and the rolled rim down to the earth.
PROFILE = [(0, .195), (.016, .209), (.420, .267), (.443, .2845), (.553, .2855), (.578, .272), (.556, .256)]
PROFILE_FAR = [(0, .200), (.420, .267), (.553, .2855), (.560, .256)]
SECTIONS = .17, .34, .52, .70, .87
# Leaf tips stay inside the footprint that rooms have reserved for the plant.
REACH = .425


def room(start, axis):
    """Measure how far a leaf can grow before it leaves the reserved square."""
    return min((REACH - (p if d > 0 else -p)) / max(abs(d), 1e-6) for p, d in zip(start[:2], axis[:2]))


class Leaf:
    """A curved midrib with a slightly twisted blade across it."""

    def __init__(self, start, angle, reach, height, width, age, rng):
        self.age, self.width = age, width
        self.axis = Vector((cos(angle), sin(angle), 0))
        reach = min(reach, room(start, self.axis))
        self.roll = radians(rng.uniform(-15, 15))
        self.twist = radians(rng.uniform(-20, 20))
        self.mirrored = rng.random() < .5
        lift, sag = rng.uniform(.96, 1.10), rng.uniform(.48, .66) - .07 * age
        self.wave = rng.uniform(.03, .05) * (1 + age)
        self.curve = [start, start + self.axis * .22 * reach + UP * .66 * height,
                      start + self.axis * .66 * reach + UP * lift * height,
                      start + self.axis * reach + UP * sag * height]

    def at(self, s):
        """Return the place on the midrib with the directions across the blade and out of its upper side."""
        a, b, c, d = self.curve
        t = 1 - s
        place = a * t**3 + b * 3 * t * t * s + c * 3 * t * s * s + d * s**3
        along = ((b - a) * t * t + (c - b) * 2 * t * s + (d - c) * s * s).normalized()
        side = UP.cross(self.axis)
        out = along.cross(side).normalized()
        turn = self.roll + self.twist * s
        return place, side * cos(turn) + out * sin(turn), out * cos(turn) - side * sin(turn)

    def margin(self, s, side):
        """Old leaves miss a piece of one margin, where the sheet shows a dry edge."""
        width = half_width(s)
        torn = self.age == 2 and side == (-1 if self.mirrored else 1) and abs(s - TEAR[1]) < .05
        return width * (.72 if torn else 1)


def grow():
    """Three canes lean apart. Nine leaves spiral down from the tip of each."""
    rng = Random(47)
    canes, leaves = [], []
    for i, height in enumerate((1.06, 1.5983, 1.29)):
        a = i * 2.09
        out, across = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        root, top = out * .055 + UP * .50, out * .133 + UP * height
        bow = (root + top) / 2 + (out * .030 + across * (.042, -.050, .036)[i])

        def path(t, root=root, bow=bow, top=top):
            return root * (1 - t)**2 + bow * 2 * t * (1 - t) + top * t * t
        canes.append(path)
        for j in range(9):
            t = j / 8
            low = 1 - .31 * t / (height - .50)
            size = rng.uniform(.93, 1.05)
            leaves.append(Leaf(path(low), j * 2.393 + i * 2.11 + rng.uniform(-.16, .16) * (j > 0),
                               (.22 + t * .17) * size, .43 - .225 * t, (.080 + .034 * t) * size,
                               0 if j < 3 else 2 if j > 6 else 1, rng))
    return canes, leaves


def sheet(m, region, points, faces, uv):
    """Add one smooth piece that is mapped to a region of the shared sheet."""
    for index, face in enumerate(faces, len(m.faces)):
        m.prints[index] = [spot(region, *uv[i]) for i in face]
        m.smooth_faces.add(index)
    m.part(NAME, points, faces)


def lathe(m, region, rings, heights, turns=1):
    """Join rings of points. The region repeats this many times around them."""
    n = len(rings[0])
    faces, uv = [], []
    for j in range(len(rings) - 1):
        for i in range(n):
            k, left = (i + 1) % n, i * turns % n / n
            right = left + turns / n
            faces.append((j * n + i, j * n + k, (j + 1) * n + k, (j + 1) * n + i))
            low, high = heights[j:j + 2]
            uv.append([(left, low), (right, low), (right, high), (left, high)])
    for index, corners in enumerate(uv, len(m.faces)):
        m.prints[index] = [spot(region, *corner) for corner in corners]
        m.smooth_faces.add(index)
    m.part(NAME, [p for ring in rings for p in ring], faces)


def circle(centre, radius, n, first=(1, 0, 0), second=(0, 1, 0)):
    first, second = Vector(first), Vector(second)
    return [centre + (first * cos(i * tau / n) + second * sin(i * tau / n)) * radius for i in range(n)]


def pot(m, profile, sides):
    """Keep the foot, the wall and the raised band as separate smooth surfaces."""
    crisp = [0, len(profile) - 1] if m.lod else [0, 1, 2, len(profile) - 1]
    for a, b in zip(crisp, crisp[1:]):
        rows = profile[a:b + 1]
        # The rim turns inwards again but stays cream.
        heights = [max(h, .568) if r == profile[-1][1] else h for h, r in rows]
        rings = [circle(UP * h, r, sides) for h, r in rows]
        lathe(m, POT, rings, [h / POT_TOP for h in heights], 1 if sides % 2 else 2)


def earth(m, edge, sides):
    """The soil rises a little towards the canes and meets the inside of the rim."""
    height, radius = edge
    points = [UP * (height + .016), *circle(UP * height, radius, sides)]
    uv = [(.5, .5), *((.5 + .5 * cos(i * tau / sides), .5 + .5 * sin(i * tau / sides)) for i in range(sides))]
    sheet(m, SOIL, points, [(0, i + 1, (i + 1) % sides + 1) for i in range(sides)], uv)


def cane(m, path, segments, sides):
    rings, heights = [], [j / segments for j in range(segments + 1)]
    for t in heights:
        along = (path(min(1, t + .01)) - path(max(0, t - .01))).normalized()
        first = along.cross(Vector((0, 1, 0))).normalized()
        rings.append(circle(path(t), .0205 - .0125 * t, sides, first, along.cross(first)))
    lathe(m, CANE, rings, heights)


def blade(m, leaf, normals):
    """Lay both sides back to back. Tilted normals round the blade off across its midrib."""
    points, uv, shades = [leaf.at(0)[0]], [(.5, 0)], [leaf.at(0)[2]]
    for i, s in enumerate(SECTIONS):
        place, side, out = leaf.at(s)
        for sign in (-1, 1):
            reach = sign * leaf.margin(s, -sign)
            ripple = out * leaf.wave * (sign if i % 2 else -sign) * abs(reach)
            points.append(place + (side * reach + ripple) * leaf.width)
            uv.append((.5 - reach / 2 * (-1 if leaf.mirrored else 1), s))
            shades.append((out + side * sign * .46).normalized())
    points.append(leaf.at(1)[0])
    uv.append((.5, 1))
    shades.append(leaf.at(1)[2])
    last = len(points) - 1
    faces = [(0, 1, 2), (last - 2, last, last - 1)]
    for a in range(1, last - 2, 2):
        # Both sides must share the diagonal of a twisted section.
        faces += [(a, a + 2, a + 3), (a, a + 3, a + 1)]
    for region, sheet_faces, facing in ((TOPS[leaf.age], faces, 1),
                                        (UNDERSIDES[leaf.age > 0], [face[::-1] for face in faces], -1)):
        for index, face in enumerate(sheet_faces, len(m.faces)):
            normals[index] = [shades[i] * facing for i in face]
        sheet(m, region, points, sheet_faces, uv)


def polish(normals, mesh):
    """Every near surface is closed, so its back can be skipped. Zero keeps the normal of the mesh."""
    for i, material in enumerate(mesh.materials):
        mesh.materials[i] = material.copy()
        mesh.materials[i].use_backface_culling = True
    mesh.normals_split_custom_set([n for face in mesh.polygons
                                   for n in normals.get(face.index, [(0, 0, 0)] * face.loop_total)])


def kite(m, leaf, spread, s=.50):
    """Two triangles follow the arch of a distant leaf."""
    place, side, _ = leaf.at(s)
    reach = side * leaf.width * spread
    sheet(m, TOPS[leaf.age], [leaf.at(0)[0], place - reach, place + reach, leaf.at(1)[0]],
          [(0, 1, 2), (1, 3, 2)], [(.5, 0), (.98, s), (.02, s), (.5, 1)])


def far(m, canes):
    """Six broad leaves on two slim triangles keep the outline across a hall."""
    ring = circle(UP * .55, PROFILE_FAR[2][1], 5)
    sheet(m, SOIL, ring, [(0, 1, 2), (0, 2, 3), (0, 3, 4)],
          [(.5 + p.x * 1.7, .5 + p.y * 1.7) for p in ring])
    for path in canes[1:]:
        sheet(m, CANE, [path(0) - Vector((.022, 0, 0)), path(0) + Vector((.022, 0, 0)), path(1)],
              [(0, 1, 2)], [(0, 0), (1, 0), (.5, 1)])
    rng = Random(8)
    for i, (cane_index, t, age) in enumerate(((1, .97, 0), (1, .80, 1), (1, .62, 1),
                                              (2, .90, 1), (2, .72, 2), (1, .46, 2))):
        kite(m, Leaf(canes[cane_index](t), 1 + i * 2.2, .42, .40 - .03 * i, .20, age, rng), 1)


def gruenpflanze(m):
    m.finishes = {NAME: NAME + "_glanz"}
    m.collision("Pot", (0, 0, .289), (.514, .514, .578))
    canes, leaves = grow()
    if m.lod == 2:
        pot(m, PROFILE_FAR[::2], 5)
        far(m, canes)
        return
    profile, sides = (PROFILE_FAR, 10) if m.lod else (PROFILE, 18)
    pot(m, profile, sides)
    earth(m, profile[-1], sides)
    for path in canes:
        cane(m, path, *((1, 3) if m.lod else (3, 5)))
    if m.lod:
        for leaf in leaves:
            kite(m, leaf, 1.12)
        return
    normals = {}
    for leaf in leaves:
        blade(m, leaf, normals)
    m.polish = partial(polish, normals)
