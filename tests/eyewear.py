"""Check the packed eyewear and its shader atlas without starting a graphics backend."""

import numpy as np
from PIL import Image

from wardrobe_assets import ASSETS, Library


def inspect(rig, name):
    """Check the shared head joint and read back all five fittings from the shipped file."""
    mesh = rig.meshes[name]
    part, = mesh["primitives"]

    def attribute(key, width):
        return rig.read(part["attributes"][key]).reshape(-1, width)

    joints, weights = attribute("JOINTS_0", 4), attribute("WEIGHTS_0", 4)
    assert np.all(weights[:, 0] == 1) and not weights[:, 1:].any()
    assert np.all(joints[:, 0] == rig.joints.index("head"))
    assert np.allclose(np.linalg.norm(attribute("NORMAL", 3), axis=1), 1)
    points, uv = attribute("POSITION", 3), attribute("TEXCOORD_0", 2)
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
    return points, uv, faces, targets


def frame(rig, number):
    """Each frame has two arms reaching back behind the ears, including rimless pairs."""
    points, uv, _, targets = inspect(rig, f"eyewearFrame{number}")
    assert np.all((uv[:, 0] < .5) & (uv[:, 1] > .5))
    for shape in (points, points + targets["eyewearShort"] + targets["eyewearWide"]):
        arms = shape[shape[:, 2] > -.075, 0]
        assert arms.min() < -.07 and arms.max() > .07
        assert shape[:, 2].min() < -.145


def lens(rig, number):
    """Check lens winding, the centre seam on visors and each independent tint slot."""
    points, uv, faces, targets = inspect(rig, f"eyewearLens{number}")
    glass = (uv[:, 0] > .5) | (uv[:, 1] < .5)
    assert glass.any() and not glass.all()
    assert np.all(0 == np.ptp(glass[faces].astype(int), axis=1))
    pane = faces[glass[faces[:, 0]]]
    for base in (points, points + targets["eyewearShort"] + targets["eyewearInset"]):
        a, b, c = base[pane].transpose(1, 0, 2)
        assert np.all(np.cross(b-a, c-a)[:, 2] < 0)
    x = points[glass, 0]
    assert x.min() < -.05 and x.max() > .05
    assert (x == 0).any() == (number in (26, 27, 29, 35))
    if number < 18 or number in (34, 35, 38, 39):
        assert (uv[glass] > .5).all()
    else:
        tint = {36: 20, 37: 19, 40: 24, 41: 18}.get(number, number)
        row, col = divmod(tint-18, 4)
        assert (np.floor(uv[glass] * [4, 8]) == [col, row]).all()
    return points[glass].tobytes()


def check():
    size = (ASSETS / "eyewear-catalog.glb").stat().st_size
    assert size < 8 * 2**20
    rig = Library("eyewear-catalog")
    assert len(rig.meshes) == 80
    for body in ("male", "female"):
        assert rig.joints == Library(body).joints
    atlas = np.asarray(Image.open(ASSETS / "eyewear-finishes.png"))
    assert atlas.shape == (768, 768, 4)
    assert ((atlas[:384, :, 3] > 0) & (atlas[:384, :, 3] < 255)).all()
    shapes = set()
    for number in range(2, 42):
        frame(rig, number)
        shapes.add(lens(rig, number))
    assert len(shapes) == 40
    print(f"PASS eyewear | 40 distinct fronts, temples, head weights, UVs and tints, {size/2**20:.2f} MiB")


if __name__ == "__main__":
    check()
