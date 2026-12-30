"""Check cuff coverage and both sides of the ankle on the shipped, fully morphed rigs."""

import itertools
import re
from pathlib import Path

import numpy as np

from wardrobe_assets import ASSETS, Library, section


def welts():
    """Keep the original height order and sample the edges of every selectable band."""
    root = Path(__file__).resolve().parents[1]
    source = (root / "shaders/stocking_cuffs.glsl").read_text()
    catalogue = (root / "games/linden/character/stockings.lua").read_text()

    def table(name):
        values = source.split(name + "[", 1)[1].split(";", 1)[0].split("(", 1)[1]
        return np.array(re.findall(r"\d+\.\d+", values), dtype=float)

    tops, widths = table("stockingTops"), table("stockingWidths")
    order = catalogue.split("Stockings.order = {", 1)[1].split("}", 1)[0]
    slots = [int(x) for x in re.findall(r"\d+", order)]
    assert len(tops) == 36 and len(widths) == 16 and sorted(slots) == list(range(1, 38))
    assert slots[0] == 1 and (np.diff(tops[np.array(slots[1:21]) - 2]) >= 0.02).all()
    assert slots[21:] == list(range(22, 38)) and (tops[20:22] == 1.080).all()
    hosiery = (root / "shaders/stockings.glsl").read_text()
    assert "(cut == 22 || cut == 23) ? 16" in hosiery
    tops = np.delete(tops, [20, 21])
    assert np.unique(tops).size == 34 and tops.max() <= 0.790
    assert np.count_nonzero(widths > 0) == 15 and widths[-1] == 0
    depth = np.minimum(widths, 0.028 + np.maximum(tops[:, None] - 0.142, 0) * 0.55)
    depth[20:, 0] = 0.010
    depth[-1, 0] = 0.036
    lower = tops[:, None] - depth
    lower[0] -= 0.012
    return np.unique(np.concatenate((lower.ravel(), tops, [tops[-2] + 0.027])))


def seam(library, legs, layers, foot):
    """Match both copies of each UV seam and check that all joint influences agree."""
    def attributes(lib, name):
        primitive, = lib.meshes[name]["primitives"]
        keys = primitive["attributes"]
        count = lib.doc["accessors"][keys["POSITION"]]["count"]
        return {key: lib.read(i).reshape(count, -1) for key, i in keys.items()}

    def vertices(data):
        return {tuple(row): i for i, row in enumerate(np.c_[data["POSITION"], data["TEXCOORD_0"]])}

    a, b = attributes(library, legs), attributes(layers, foot)
    left, right = vertices(a), vertices(b)
    common = left.keys() & right.keys()
    first, second = [left[p] for p in common], [right[p] for p in common]
    ring = np.unique(a["POSITION"][first], axis=0)
    assert len(common) == 42 and len(ring) == 40 and (ring[:, 0] > 0).sum() == 20
    assert np.allclose(a["NORMAL"][first], b["NORMAL"][second], atol=0.01)
    for key in ("JOINTS_0", "WEIGHTS_0", "TEXCOORD_1", "_DETAIL"):
        assert np.array_equal(a[key][first], b[key][second]), (foot, key)
    return first, second


def alternate_legs(layers, library, prefix):
    """Equal deltas at the seam imply equal positions under every blend of the morphs."""
    assert np.array_equal(layers.bind, library.bind)
    foot = layers.garment("feet")[2]
    names = [name for name in library.meshes if name.startswith(prefix)]
    assert names, prefix
    for name in names:
        a, b = seam(library, name, layers, "feet")
        offsets = library.garment(name)[2]
        for key in (offsets.keys() | foot.keys()) - {"tucked"}:
            left = offsets[key][a] if key in offsets else 0
            right = foot[key][b] if key in foot else 0
            assert np.all(left == right), (name, key)
    return len(names)


def shape(garment, build, fitness):
    """The feet omit all-zero targets. The ankle stays untucked when the leg is visible."""
    points, _, offsets = garment
    result = points.copy()
    for key, weight in (("build", build), ("fitness", fitness)):
        target = key + ("-incr" if weight > 0 else "-decr")
        result += abs(weight) * offsets.get(target, 0)
    return result


def circles(triangles, heights):
    """Cast horizontal rays from inside each limb at both edges of every welt."""
    for side in (-1, 1):
        limb = triangles[triangles[:, 0, 0] * side > 0]
        low, high = limb[:, :, 1].min(axis=1), limb[:, :, 1].max(axis=1)
        for height in heights:
            band = limb[(low < height) & (high >= height)]
            assert len(band), (side, height)
            center = band.mean(axis=(0, 1))
            center[1] = 0
            assert section(band - center, height).all(), (side, height)


def check(body, scale):
    library = Library("layers-" + body)
    heights = welts() * scale
    knee = -library.bind[library.joints.index("calf_r"), 13]
    assert heights.min() < knee < heights.max()
    legs = library.garment("legs")
    underwear = Library("underwear-" + body)
    high = underwear.garment("legs6")
    total = alternate_legs(library, underwear, "legs")
    total += alternate_legs(library, Library("underwear-shifts-" + body), "legs")
    service = Library("underwear-service-" + body)
    total += alternate_legs(library, service, "legs")
    total += alternate_legs(library, Library("underwear-backbord-" + body), "legs")
    total += alternate_legs(library, Library("coveralls-backbord-" + body), "costumeLegs")
    total += alternate_legs(library, Library("bottoms-service-" + body), "overShortsLegs")
    total += alternate_legs(library, Library("separates-" + body), "tightsLegs")
    if (ASSETS / f"dresses-{body}.glb").is_file():
        total += alternate_legs(library, Library("dresses-" + body), "dressLegs")
    feet = [(library.garment(name), *seam(library, "legs", library, name)) for name in ("ankles", "feet")]
    feet.append((service.garment("stockingFeet27"), *seam(library, "legs", service, "stockingFeet27")))
    for build, fitness in itertools.product(np.linspace(-1, 1, 9), np.linspace(-1, 1, 7)):
        points = shape(legs, build, fitness)
        assert points[:, 1].max() < heights[-1]
        circles(shape(high, build, fitness)[high[1]], heights[heights > knee])
        circles(points[legs[1]], heights[(heights >= 0.24 * scale) & (heights <= knee)])
        for foot, a, b in feet:
            lower = shape(foot, build, fitness)
            assert np.array_equal(points[a], lower[b]), (body, build, fitness)
            circles(np.vstack((lower[foot[1]], points[legs[1]])), heights[heights < 0.24 * scale])
    print(f"PASS {body} | 63 shapes, 544 lengths and finishes, three foot meshes and {total} alternate leg meshes")


if __name__ == "__main__":
    check("male", 1.0)
    check("female", 0.903)
