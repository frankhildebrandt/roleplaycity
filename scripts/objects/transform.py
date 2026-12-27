"""glTF affine transforms in metres, with +Y up and +Z south."""

import math
from dataclasses import dataclass

from .glb import require, vector


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def scale(v, s):
    return tuple(n * s for n in v)


def unit(v):
    length = math.hypot(*v)
    require(length > 0 and math.isfinite(length), "Zero or non-finite normal or scale")
    return scale(v, 1 / length)


@dataclass(frozen=True)
class Transform:
    """Three basis columns followed by the translation column."""

    x: tuple = (1, 0, 0)
    y: tuple = (0, 1, 0)
    z: tuple = (0, 0, 1)
    origin: tuple = (0, 0, 0)

    @classmethod
    def from_node(cls, node):
        if "matrix" in node:
            require(not {"translation", "rotation", "scale"}.intersection(node),
                    "Use a matrix or TRS, not both")
            m = vector(node["matrix"], 16, "matrix")
            require(m[3::4] == (0, 0, 0, 1), "Expected an affine transform")
            return cls(m[:3], m[4:7], m[8:11], m[12:15])
        position = vector(node.get("translation", [0, 0, 0]), 3, "translation")
        sx, sy, sz = vector(node.get("scale", [1, 1, 1]), 3, "scale")
        q = vector(node.get("rotation", [0, 0, 0, 1]), 4, "rotation")
        require(abs(math.hypot(*q) - 1) < 1e-4, "Expected a unit rotation quaternion")
        x, y, z, w = unit(q)
        return cls(
            scale((1 - 2*(y*y + z*z), 2*(x*y + z*w), 2*(x*z - y*w)), sx),
            scale((2*(x*y - z*w), 1 - 2*(x*x + z*z), 2*(y*z + x*w)), sy),
            scale((2*(x*z + y*w), 2*(y*z - x*w), 1 - 2*(x*x + y*y)), sz),
            position,
        )

    def direction(self, v):
        x, y, z = v
        return tuple(self.x[i] * x + self.y[i] * y + self.z[i] * z for i in range(3))

    def point(self, v):
        return tuple(a + b for a, b in zip(self.direction(v), self.origin))

    def compose(self, child):
        return Transform(self.direction(child.x), self.direction(child.y),
                         self.direction(child.z), self.point(child.origin))

    def normals(self):
        """Cofactors give the inverse transpose up to scale. A reflection also reverses winding."""
        columns = cross(self.y, self.z), cross(self.z, self.x), cross(self.x, self.y)
        det = dot(self.x, columns[0])
        require(math.isfinite(det) and det != 0, "Singular transform, check object scale")
        return Transform(*(scale(axis, 1 / det) for axis in columns)), det < 0


def instances(source):
    """Walk the active scene, allowing mesh instances but no multiple parents or cycles."""
    scene = source.element("scenes", source.doc.get("scene", 0))
    roots = scene.get("nodes")
    require(isinstance(roots, list) and roots, "The active scene has no nodes")
    pending = [(index, Transform()) for index in reversed(roots)]
    seen = set()
    while pending:
        index, parent = pending.pop()
        node = source.element("nodes", index)
        require(index not in seen, f"Repeated node or cycle at nodes[{index}]")
        seen.add(index)
        require("skin" not in node and "weights" not in node, "Skins and shape keys are not supported")
        transform = parent.compose(Transform.from_node(node))
        children = node.get("children", [])
        require(isinstance(children, list), "Expected an array of child nodes")
        pending.extend((child, transform) for child in reversed(children))
        if "mesh" not in node:
            require(not str(node.get("name", "")).startswith("COL_"), "COL_ must name a box mesh, not an empty")
        else:
            mesh = source.element("meshes", node["mesh"])
            name = node.get("name", mesh.get("name", f"node {index}"))
            require(isinstance(name, str), "Invalid object name")
            yield name, mesh, transform
