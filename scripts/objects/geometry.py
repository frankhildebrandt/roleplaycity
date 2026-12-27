"""Triangle validation and oriented box extraction."""

import math
from collections import defaultdict

from .glb import require
from .transform import Transform, dot, unit


def surface(source, primitive):
    require(isinstance(primitive, dict) and primitive.get("mode", 4) == 4, "Expected triangle primitives")
    require(not primitive.get("targets") and not primitive.get("extensions"),
            "Morph targets and compressed triangles are not supported")
    attributes = primitive.get("attributes")
    require(isinstance(attributes, dict) and "POSITION" in attributes, "Missing POSITION")
    points = source.read(attributes["POSITION"], "POSITION")
    indices = source.read(primitive["indices"], "indices") if "indices" in primitive else range(len(points))
    require(len(indices) % 3 == 0 and max(indices) < len(points), "Invalid triangle indices")
    return points, indices


def triangles(source, primitive, transform, textured):
    points, indices = surface(source, primitive)
    attrs = primitive["attributes"]
    require("NORMAL" in attrs, "Missing NORMAL. Enable Normals in Blender's glTF export settings")
    require(not any(k.startswith(("COLOR_", "JOINTS_", "WEIGHTS_")) for k in attrs),
            "Bake vertex colours into a base colour texture and remove skinning")
    normals = source.read(attrs["NORMAL"], "NORMAL")
    require(len(normals) == len(points), "NORMAL count does not match POSITION")
    uv = [()] * len(points)
    if textured:
        require("TEXCOORD_0" in attrs, "Base colour texture requires TEXCOORD_0")
        uv = source.read(attrs["TEXCOORD_0"], "TEXCOORD_0")
        require(len(uv) == len(points), "TEXCOORD_0 count does not match POSITION")
    basis, mirrored = transform.normals()
    vertices = [transform.point(p) + unit(basis.direction(n)) + t for p, n, t in zip(points, normals, uv)]
    for i in range(0, len(indices), 3):
        a, b, c = indices[i:i + 3]
        yield vertices[a], vertices[c if mirrored else b], vertices[b if mirrored else c]


def box(low, high):
    centre = [(a + b) / 2 for a, b in zip(low, high)]
    extent = [b - a for a, b in zip(low, high)]
    return dict(zip("xyzwhd", centre + extent))


def _corner(point, low, high):
    code = 0
    for axis, value in enumerate(point):
        a, b = low[axis], high[axis]
        require(b > a and min(abs(value - a), abs(value - b)) < (b - a) * 1e-5,
                "COL_ needs eight corners of an upright rectangular box")
        if value > (a + b) / 2:
            code |= 1 << axis
    return code


def _verify_faces(points, low, high):
    """UV and normal splits can duplicate a corner. Validate the six quads by corner ID."""
    corners = [_corner(p, low, high) for p in points]
    faces = defaultdict(list)
    for i in range(0, len(corners), 3):
        a, b, c = corners[i:i + 3]
        constant = 7 ^ ((a ^ b) | (a ^ c))
        require(len({a, b, c}) == 3 and constant in (1, 2, 4), "COL_ contains a non-box face")
        faces[constant, a & constant].append({a, b, c})
    require(len(faces) == 6, "COL_ is missing a box face")
    for (axis, _), pair in faces.items():
        require(len(pair) == 2 and len(pair[0] | pair[1]) == 4, "COL_ has overlapping or missing faces")
        a, b = pair[0] & pair[1]
        require(a ^ b == 7 ^ axis, "COL_ triangles must meet along each face diagonal")


def _box_frame(points):
    """Recover yaw after Blender's Apply Rotation from a horizontal edge of a vertical face."""
    for i in range(0, len(points), 3):
        a, b, c = sorted(points[i:i + 3], key=lambda p: p[1])
        if a[1] == c[1]:
            continue
        start, end = (a, b) if b[1] - a[1] < c[1] - b[1] else (b, c)
        dx, dz = end[0] - start[0], end[2] - start[2]
        if dx == 0 or dz == 0:
            return Transform()
        if abs(dz) > abs(dx):
            dx, dz = dz, -dx
        x = unit((1, 0, dz / dx))
        return Transform(x, (0, 1, 0), (-x[2], 0, x[0]))
    raise ValueError("COL_ has no vertical sides")


def collider(source, primitives, transform):
    points = []
    for primitive in primitives:
        vertices, indices = surface(source, primitive)
        points.extend(vertices[i] for i in indices)
    require(len(points) == 36, "COL_ must be a closed box with twelve triangles")
    frame = _box_frame(points)
    transform = transform.compose(frame)
    x, y, z = (unit(v) for v in (transform.x, transform.y, transform.z))
    require(max(abs(x[1]), abs(z[1]), abs(y[0]), abs(y[2]), abs(dot(x, z))) < 1e-5,
            "COL_ supports Y yaw only. Remove pitch, roll and shear")
    points = [(dot(frame.x, p), p[1], dot(frame.z, p)) for p in points]
    low, high = [min(v) for v in zip(*points)], [max(v) for v in zip(*points)]
    _verify_faces(points, low, high)
    shape = box(low, high)
    centre = transform.point([shape[k] for k in "xyz"])
    shape.update(zip("xyz", centre))
    for key, axis in zip("whd", (transform.x, transform.y, transform.z)):
        shape[key] *= math.hypot(*axis)
    return dict(shape, yaw=math.atan2(z[0], z[2]))
