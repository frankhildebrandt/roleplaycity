"""Check the four shipped Kaizeug files without retaining another copy of a rig."""

import numpy as np

from armwear_fit import FINGERS, fingers
from tattoo_layers import Part
from wardrobe_assets import ASSETS, Library
from dresses.shell import loops


HANDS = (("driver", 6), ("valet", 4), ("punk", 6), ("guard", 3), ("workshop", 16), ("diver", 3))


def panels(lib, name):
    """Keep dyed fabric and fixed fittings on separate triangles."""
    part = Part(lib, name)
    attrs = lib.meshes[name]["primitives"][0]["attributes"]
    roles = lib.read(attrs["TEXCOORD_1"]).reshape(-1, 2)[:, 0]
    assert np.all(np.ptp(roles[part.faces], axis=1) == 0)
    assert np.allclose(np.linalg.norm(lib.read(attrs["NORMAL"]).reshape(-1, 3), axis=1), 1)
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert part.texture == "fabrics.png"
    return part, roles


def hands(lib, side, sign):
    """Check turned openings after welding on position, pose weights and shape displacements."""
    def pivot(bone):
        return -lib.bind[lib.joints.index(bone + "_" + side.lower()), 12:15]

    wrist, elbow = pivot("hand"), pivot("lowerarm")
    axis = (wrist - elbow) / np.linalg.norm(wrist - elbow)
    shapes = set()

    def garment(name):
        part, roles = panels(lib, name + side)
        assert np.all(sign * part.points[:, 0] > 0) and np.all(part.keys[:, 7:11] >= 0)
        assert set(roles) <= {0, 1, 2, 4, 12, 13}
        keys, weld = np.unique(part.keys, axis=0, return_inverse=True)
        rims = list(loops(weld.ravel()[part.faces]))
        shapes.add(part.points.tobytes())
        part.check_shapes()
        return part, rims, keys

    for cut, (design, base) in enumerate(HANDS, 35):
        cuff, edges, _ = garment(f"armwear{cut}")
        assert len(edges) >= 2
        end = ((cuff.points - wrist) @ axis).max()
        for ending in ("Glove", "Open"):
            part, rims, keys = garment(design + ending)
            start = ((part.points - wrist) @ axis).min()
            assert start + 0.015 < end < -0.010, (design, start, end)
            bones = {lib.joints[int(keys[ring[0], 3])].split("_")[0] for ring in rims}
            assert "lowerarm" in bones
            if ending == "Glove":
                assert len(rims) == base
                fingers(lib, part, side.lower())
            else:
                assert len(rims) == base + 5 and set(FINGERS) <= bones
    assert len(shapes) == 3*len(HANDS)


def holster(lib):
    """Keep the scissors, comb and binding rigid across rises and body shapes."""
    for name in ("belt32", "beltClassic32"):
        part, roles = panels(lib, name)
        tools = np.isin(roles, [4, 6])
        assert tools.any() and not np.ptp(part.keys[tools, 3:], axis=0).any()
        offsets = lib.garment(name)[2]
        for delta in offsets.values():
            assert not np.ptp(delta[tools], axis=0).any()
        assert np.allclose(np.linalg.norm(offsets["stowTools"][tools], axis=1), 0.068)
        assert not offsets["stowTools"][:4 * 48].any()
        assert np.ptp(part.points[roles == 4, 1]) > 0.095


def check(body):
    arms = Library("armwear-kaizeug-" + body)
    belts = Library("belts-kaizeug-" + body)
    assert len(arms.meshes) == 36 and len(belts.meshes) == 4
    assert arms.joints == belts.joints and np.array_equal(arms.bind, belts.bind)
    for side, sign in (("L", -1), ("R", 1)):
        hands(arms, side, sign)
    holster(belts)


if __name__ == "__main__":
    size = 0
    for rig in ("male", "female"):
        check(rig)
        size += sum((ASSETS / f"{pack}-kaizeug-{rig}.glb").stat().st_size for pack in ("armwear", "belts"))
    assert size < 11 * 2**20, size
    print(f"PASS Kaizeug | 72 arm parts x 63 shapes, 360 finger joints, rigid tools, {size} bytes")
