"""Check the shipped shafts against both bent legs, sprint shorts and leggings."""

import numpy as np

from stockings_fit import shape
from underwear_assets import SHAPES
from underwear_waist import outside, section
from wardrobe_assets import ASSETS, Library


CUTS = (*range(58, 68), 148)
SIZES = ((0, 0), (-1, -1), (-1, 1), (1, -1), (1, 1))


def normals(triangles):
    a, b, c = triangles.transpose(1, 0, 2)
    return np.cross(b - a, c - a)


class Leg:
    """Keep the original weights for each side, including the seam below the kneecap."""

    def __init__(self, library, name, side):
        self.name = name
        primitive, = library.meshes[name]["primitives"]
        attributes = primitive["attributes"]
        weights = library.read(attributes["WEIGHTS_0"]).reshape(-1, 4)
        bones = library.read(attributes["JOINTS_0"]).reshape(-1, 4)
        index = library.joints.index("thigh_" + side)
        self.thigh = (weights * (bones == index)).sum(axis=1)
        self.knee = -library.bind[library.joints.index("calf_" + side), 12:15]
        self.mesh = library.garment(name)
        points, faces, _ = self.mesh
        self.faces = faces[(points[faces, 0] * self.knee[0] > 0).all(axis=1)]

    def sections(self, size, angle, tucked=False):
        """Split the flexion across the two bones and slice normal to their bisector."""
        xyz = shape(self.mesh, *size) - self.knee
        if tucked:
            xyz += self.mesh[2]["tucked"]
        c = np.cos(np.radians(angle) / 2)
        s = np.sin(np.radians(angle) / 2) * (2 * self.thigh - 1)
        x, y, z = xyz.T
        triangles = np.c_[x, c * y - s * z, c * z + s * y][self.faces]
        if angle and self.name.startswith("shoe"):
            lateral, up, depth = normals(xyz[self.faces]).T
            bend = s[self.faces].mean(axis=1)
            rotated = np.c_[lateral, c * up - bend * depth, c * depth + bend * up]
            dot = (rotated * normals(triangles)).sum(axis=1)
            assert (dot > 0).all(), (self.name, size, angle, tucked, "inverted shaft")
        levels = (-0.024, -0.012, 0, 0.012) if angle else (-0.055, -0.03, 0, 0.03, 0.05)
        heights = triangles[:, :, 1]
        band = triangles[(heights.min(axis=1) <= levels[-1]) & (heights.max(axis=1) > levels[0])]
        return np.array([outside(section(band, height)) for height in levels])


def check(body, directory=ASSETS):
    """Verify both knee clearances and keep each cuff below the hem of the shorts."""
    shoes = Library(directory.resolve() / f"footwear-overknees-{body}")
    trousers = Library("bottoms-" + body)
    shorts = trousers.garment("bottom2")
    hem = [shape(shorts, *size)[:, 1].min() for size in SHAPES]
    for cut in CUTS:
        boot = shoes.garment(f"shoe{cut}")
        for size, limit in zip(SHAPES, hem, strict=True):
            assert shape(boot, *size)[:, 1].max() < limit, (body, cut, size, "shorts")

    for side in "lr":
        bare = Leg(trousers, "bottomLegs2", side)
        pants = Leg(trousers, "bottom5", side)
        pairs = {cut: Leg(shoes, f"shoe{cut}", side) for cut in CUTS}
        for angle in (0, 50, 90):
            for size in SIZES:
                skin = bare.sections(size, angle)
                cloth = pants.sections(size, angle)
                for cut, boot in pairs.items():
                    case = body, side, cut, angle, size
                    assert (skin < boot.sections(size, angle)).all(), (case, "exposed knee")
                    assert (boot.sections(size, angle, tucked=True) < cloth).all(), (case, "leggings")
    print(f"PASS {body} | {len(CUTS)} overknees, {len(SHAPES)} short hems, two knees, 0/50/90 degrees and leggings")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
