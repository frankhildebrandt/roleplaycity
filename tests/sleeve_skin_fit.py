"""Check offline that covered skin stays below the cloth and bends with it, at shoulders, sleeves and trouser waists."""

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


def above(points, triangles, spot):
    """Return the height of the cloth straight above one point, or nothing beside the cloth."""
    a, b, c = points[triangles].transpose(1, 0, 2)
    (ux, uz), (vx, vz), (px, pz) = ((p - a)[:, [0, 2]].T for p in (b, c, spot))
    area = ux * vz - uz * vx
    with np.errstate(divide="ignore", invalid="ignore"):
        u, v = (px * vz - pz * vx) / area, (ux * pz - uz * px) / area
        hit = (u >= 0) & (v >= 0) & (u + v <= 1)
        height = a[:, 1] + u * (b - a)[:, 1] + v * (c - a)[:, 1]
    return height[hit].max() - spot[1] if hit.any() else None


def shoulder(library, number):
    """Measure the room between the top of the shoulder and a classic shirt."""
    cloth = library.meshes[f"upper{number}"]["primitives"][0]
    points, faces = (library.read(key).reshape(-1, 3) for key in (cloth["attributes"]["POSITION"], cloth["indices"]))
    skin, _ = mesh(library, f"trim{number}", ("upperarm_r",))
    joint = -library.bind[library.joints.index("upperarm_r"), 13]
    top = skin[(abs(abs(skin[:, 0]) - 0.115) < 0.02) & (skin[:, 1] > joint + 0.04)]
    return min(gap for gap in (above(points, faces, spot) for spot in top) if gap is not None)


def backs(body):
    """Under a sleeveless coat the back of the arm may not leave a short sleeve."""
    library = Library(f"tops-klint-avantgarde-{body}")
    part = library.meshes["topTrim222"]
    primitive, names = part["primitives"][0], part["extras"]["targetNames"]
    points = library.read(primitive["attributes"]["POSITION"]).reshape(-1, 3)
    move = library.read(primitive["targets"][names.index("backEase")]["POSITION"]).reshape(-1, 3)
    behind = points[:, 2] > -0.010
    return move[behind, 2].max(), move[:, 2].max()


def check(body):
    base, trousers = Library(body), Library(f"bottoms-{body}")
    for number in (4, 6):
        room = shoulder(base, number)
        assert room > 0.005, (body, number, room)
    behind, front = backs(body)
    assert behind < 0.0005 and front > 0.02, (body, behind, front)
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
    print(f"PASS {body} | shoulders and arms stay below the cloth, sleeves and waists share its weights")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
