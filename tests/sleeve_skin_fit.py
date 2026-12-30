"""Check offline that covered skin bends with the cloth above it, at short sleeves and trouser waists."""

import numpy as np

from wardrobe_assets import Library

SHIRTS = (4, 7)
CROPPED = {"tops": (*range(2, 10), 11, 14, 16), "tops-mode": (30, 37, 42), "tops-night": (50,),
           "tops-corsets": range(113, 118)}


def mesh(library, name, bones):
    """Return the points in use and the summed influence of the chosen bones."""
    primitive = library.meshes[name]["primitives"][0]
    used = np.unique(library.read(primitive["indices"]))
    points, joints, weights = (library.read(primitive["attributes"][key]).reshape(-1, width)[used]
                               for key, width in (("POSITION", 3), ("JOINTS_0", 4), ("WEIGHTS_0", 4)))
    chosen = np.isin(joints, [library.joints.index(bone) for bone in bones])
    return points, (weights * chosen).sum(axis=1)


def spread(skin, cloth, reach):
    """Compare every skin point with the nearest cloth point within reach."""
    (points, bare), (shell, worn) = skin, cloth
    distance = np.linalg.norm(points[:, None] - shell[None], axis=2)
    near = distance.argmin(axis=1)
    close = distance.min(axis=1) < reach
    assert close.sum() > 20
    return abs(bare - worn[near])[close].max()


def check(body):
    base, trousers = Library(body), Library(f"bottoms-{body}")
    for number in SHIRTS:
        gap = spread(*(mesh(base, f"{part}{number}", ("upperarm_r", "lowerarm_r")) for part in ("trim", "upper")), 0.012)
        assert gap < 0.08, (body, number, gap)
    hip = -base.bind[base.joints.index("pelvis"), 13]
    legs = ("thigh_l", "thigh_r")
    points, weights = mesh(trousers, "bottom22", legs)
    rows = abs(points[:, 1] - hip - 0.03) < 0.06
    for pack, cuts in CROPPED.items():
        library = Library(f"{pack}-{body}")
        for cut in cuts:
            skin, thigh = mesh(library, f"topTrim{cut}", legs)
            band = abs(skin[:, 1] - hip - 0.03) < 0.03
            gap = spread((skin[band], thigh[band]), (points[rows], weights[rows]), 0.012)
            assert gap < 0.03, (body, cut, gap)
    print(f"PASS {body} | short sleeves and bare waists share the weights of the cloth above them")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
