"""Check the packed eyewear and its shader atlas without starting a graphics backend."""

from itertools import product

import numpy as np
from PIL import Image

from wardrobe_assets import ASSETS, Library


RIMS = (25, 31, 34, 20, 21, 31, 29, 35, 28, 19,
        21, 29, 24, 27, 30, 19, 19, 32, 25, 31, 23, 26,
        20, 28, 32, 30, 21, 38, 30, 37, 30, 30, 27, 34)
TINTS = {36: 20, 37: 19, 40: 24, 41: 18, 44: 26, 45: 29, 49: 18, 50: 22, 51: 31,
         56: 21, 57: 30, 58: 29, 59: 23, 60: 27, 63: 26, 64: 28, 68: 24,
         69: 18, 71: 25, 72: 22, 73: 33, 74: 20, 75: 32}


def clearance(number, points, faces, targets):
    """Keep the bent temples behind the visor and the bottom rim above the shaped mask seam."""
    for short, inset, wide, reach, ear in product((0, 1), repeat=5):
        shape = (points + short*targets["eyewearShort"] + inset*targets["eyewearInset"]
                 + wide*targets["eyewearWide"] + reach*targets["eyewearReach"] + ear*targets["eyewearEar"])
        a, b, c = shape[faces].transpose(1, 0, 2)
        assert np.all(np.linalg.norm(np.cross(b-a, c-a), axis=1) > 1e-10), number
        x, y, z = (shape*1000 - [0, 1700-112*short, 0]).T
        assert abs(x).max() < (85 if number >= 46 else 88) and abs(x[z < -140]).max() < 85, number
        assert y.max() < 29 and z.min() > -180, number
        rim = RIMS[number-42]
        if short:
            rim = np.ceil(rim/.95)
        drop = rim - (rim-20)*np.maximum(0, 1-(x/27)**2)
        assert np.all((y + drop*(.91 if short else 1))[z < -90] > 2.5), number


def inspect(rig, piece, number):
    """Check the shared head joint and read back all five fittings from the shipped file."""
    name = f"eyewear{piece}{number}"
    mesh = rig.meshes[name]
    part, = mesh["primitives"]

    def attribute(key, width):
        return rig.read(part["attributes"][key]).reshape(-1, width)

    joints, weights = attribute("JOINTS_0", 4), attribute("WEIGHTS_0", 4)
    assert np.all(weights[:, 0] == 1) and not weights[:, 1:].any()
    assert np.all(joints[:, 0] == rig.joints.index("head"))
    assert np.allclose(np.linalg.norm(attribute("NORMAL", 3), axis=1), 1)
    points, uv = attribute("POSITION", 3), attribute("TEXCOORD_0", 2)
    assert len(joints) == len(weights) == len(points)
    faces = rig.read(part["indices"]).reshape(-1, 3)
    assert ((uv > 0) & (uv < 1)).all()
    material = rig.doc["materials"][part["material"]]
    texture = material["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    assert rig.doc["images"][rig.doc["textures"][texture]["source"]]["uri"] == "eyewear-finishes.png"
    names = mesh["extras"]["targetNames"]
    targets = {k: rig.read(t["POSITION"]) for k, t in zip(names, part["targets"], strict=True)}
    assert set(targets) == {"eyewearShort", "eyewearInset", "eyewearWide", "eyewearReach", "eyewearEar"}
    assert all(np.isfinite(t).all() for t in targets.values())
    a, b, c = points[faces].transpose(1, 0, 2)
    assert np.all(np.linalg.norm(np.cross(b-a, c-a), axis=1) > 1e-10), name
    if number >= 42:
        clearance(number, points, faces, targets)
    return points, uv, faces, targets


def frame(rig, number):
    """Each frame has two arms reaching back behind the ears, including rimless pairs."""
    points, uv, _, targets = inspect(rig, "Frame", number)
    assert np.all((uv[:, 0] < .5) & (uv[:, 1] > .5))
    for shape in (points, points + targets["eyewearShort"] + targets["eyewearWide"]):
        arms = shape[shape[:, 2] > -.075, 0]
        assert arms.min() < -.07 and arms.max() > .07
        assert shape[:, 2].min() < -.145


def lens(rig, number):
    """Check lens winding, the centre seam on visors and each independent tint slot."""
    points, uv, faces, targets = inspect(rig, "Lens", number)
    glass = (uv[:, 0] > .5) | (uv[:, 1] < .5)
    assert glass.any() and not glass.all()
    assert np.all(0 == np.ptp(glass[faces].astype(int), axis=1))
    pane = faces[glass[faces[:, 0]]]
    for base in (points, points + targets["eyewearShort"] + targets["eyewearInset"]):
        a, b, c = base[pane].transpose(1, 0, 2)
        assert np.all(np.cross(b-a, c-a)[:, 2] < 0)
    x = points[glass, 0]
    assert x.min() < -.05 and x.max() > .05
    assert (x == 0).any() == (number in (26, 27, 29, 35, 45, 58, 63, 66, 75))
    if not (18 <= number <= 33 or number in TINTS):
        assert (uv[glass] > .5).all()
    else:
        tint = TINTS.get(number, number)
        row, col = divmod(tint-18, 4)
        assert (np.floor(uv[glass] * [4, 8]) == [col, row]).all()
    return points[glass].tobytes()


def check():
    size = (ASSETS / "eyewear-catalog.glb").stat().st_size
    assert size < 8 * 2**20
    size += (ASSETS / "eyewear-klint.glb").stat().st_size
    atlas = np.asarray(Image.open(ASSETS / "eyewear-finishes.png"))
    assert atlas.shape == (768, 768, 4)
    assert ((atlas[:384, :, 3] > 0) & (atlas[:384, :, 3] < 255)).all()
    shapes = set()
    for pack, cuts in (("catalog", range(2, 52)), ("klint", range(52, 76))):
        rig = Library(f"eyewear-{pack}")
        assert len(rig.meshes) == 2 * len(cuts)
        for body in ("male", "female"):
            assert rig.joints == Library(body).joints
        for number in cuts:
            frame(rig, number)
            shapes.add(lens(rig, number))
    assert len(shapes) == 74
    print(f"PASS eyewear | {len(shapes)} distinct fronts, temples, head weights, UVs and tints, {size/2**20:.2f} MiB")


if __name__ == "__main__":
    check()
