"""Verify the shipped swimwear on both adult rigs without a display or the modelling inputs."""

import numpy as np

from bottoms_legs import folded, free_legs
from costumes_fit import envelope, layouts, poses
from stockings_fit import seam
from tattoo_layers import Part, joined
from underwear_assets import SHAPES, border
from wardrobe_assets import ASSETS, Library, section


CUTS = range(2, 21)
SHORTS = (13, 14, 15, 26, 27, 28, 29)


def swim_border(rig, prefix, cut, parts, shorts=SHORTS):
    """Verify both motion channels at contrast seams and leave only the original body outlines."""
    outline = border(*parts)
    if cut not in shorts:
        return outline
    cloth, trim, _, legs = parts
    keys = np.vstack((cloth.keys, trim.keys))
    faces = np.vstack((cloth.faces, trim.faces + len(cloth.keys)))
    names = (f"{prefix}{cut}", f"{prefix}Edge{cut}")
    attrs = [rig.meshes[name]["primitives"][0]["attributes"] for name in names]
    role = np.vstack([rig.read(a["TEXCOORD_1"]).reshape(-1, 2) for a in attrs])[faces[:, 0], 0]
    travel = np.vstack([rig.read(a["_DRAPE"]) for a in attrs])
    _, first, mapping = np.unique(keys, axis=0, return_index=True, return_inverse=True)
    assert np.array_equal(travel, travel[first][mapping])
    trace = folded(names[0], keys, faces, role)
    rim = trace[0]
    assert (travel[rim, 1] > 0).all() and (travel[rim][:, [0, 2]] == 128).all()
    return free_legs(names[0], keys, trace, outline, travel, legs)


def read(rig, body, prefix, cut):
    """Check all four targets, skin UVs, constant panel roles and the opaque lace gradient."""
    name = f"swim{prefix}{cut}"
    part = Part(rig, name)
    attrs = rig.meshes[name]["primitives"][0]["attributes"]
    assert np.isfinite(part.keys).all() and np.isfinite(part.uv).all()
    assert rig.read(attrs["WEIGHTS_0"]).min() >= 0
    normals = rig.read(attrs["NORMAL"]).reshape(-1, 3)
    assert np.allclose(np.linalg.norm(normals, axis=1), 1)
    part.check_shapes()
    role, across = rig.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    if prefix in ("Trim", "Legs"):
        assert part.texture == f"layers-{body}11.jpg"
        assert not role.any() and not across.any() and not rig.read(attrs["_DETAIL"]).any()
        part.check_atlas()
    else:
        assert part.texture == "fabrics.png" and 0 in role
        if cut == 11:
            assert set(role) <= {0, 1, 2, 3, 4, 6, 7}
            assert np.array_equal(part.uv[:, 0] < -0.75, role != 6)
        else:
            allowed = {0, 1, 2, 3, 4, 6} if cut in SHORTS else set(range(5))
            assert np.ptp(part.uv, axis=0).min() > 0.02 and set(role) <= allowed
        assert np.ptp(role[part.faces], axis=1).max() == 0
        assert not across[role != 3].any() and np.all((across >= 0) & (across <= 1))
        if prefix == "Edge":
            assert not role.any()
        elif cut == 7:
            lace = across[role == 3]
            assert lace.min() < 0.04 and lace.max() > 0.96
    return part


def arms(rig, vertices, hip):
    """Prevent any weight from the waistband reaching the lowered forearms or the opposite hand."""
    for sign, side in ((-1, "l"), (1, "r")):
        bones = [rig.joints.index(j + "_" + side) for j in ("upperarm", "lowerarm", "hand")]
        forearm = vertices[(vertices[:, 0] * sign > 0.28) & (vertices[:, 1] < hip + 0.18)]
        shares = np.isin(forearm[:, 3:7], bones) * forearm[:, 7:11]
        assert len(forearm) and np.allclose(shares.sum(axis=1), 1), side


def panels(cloth, binding, shoulder, hip):
    """Probe the opaque cloth alone across the chest and both sides of the seat on every shape."""
    upper = np.pi + np.array([-0.56, -0.44, 0.44, 0.56])
    lower = np.array([0.075, -0.075, 0.20, -0.20, 3.04, 3.24, 2.95, 3.33])
    bands = [(shoulder - d, upper) for d in (0.123, 0.133, 0.145, 0.158, 0.17)]
    bands.extend((hip + h, lower) for h in (0.015, 0.002, -0.021, -0.054, -0.075))
    values = np.vstack([part.keys[part.faces] for part in (cloth, binding)]).astype(float)
    for build, fitness in SHAPES:
        points = values[:, :, :3] - [0, 0, -0.036]
        points += abs(build) * (values[:, :, 11:14] if build < 0 else values[:, :, 14:17])
        points += abs(fitness) * (values[:, :, 17:20] if fitness < 0 else values[:, :, 20:23])
        low, high = points[:, :, 1].min(axis=1), points[:, :, 1].max(axis=1)
        for height, angles in bands:
            ring = points[(low <= height) & (high > height)]
            assert section(ring, height, angles).all(), (build, fitness, height)


def area(part):
    """Measure exposed area independent of vertex count, material splits and applied trim."""
    a, b, c = part.points[part.faces].transpose(1, 0, 2)
    return np.linalg.norm(np.cross(b - a, c - a), axis=1).sum() / 2


def check(body):
    base, layers, rig = map(Library, (body, "layers-" + body, "swimwear-" + body))
    assert base.joints == rig.joints and np.array_equal(base.bind, rig.bind)
    assert len(rig.meshes) == 4 * len(CUTS)
    layouts(rig)
    head, sport = Part(base, "skin"), Part(layers, "sportSkin")
    feet = {name: Part(layers, name) for name in ("ankles", "feet")}
    expected = border(sport, Part(layers, "sport"))
    shoulder = -rig.bind[rig.joints.index("upperarm_r"), 13]
    hip = -rig.bind[rig.joints.index("pelvis"), 13]
    areas = {}
    for cut in CUTS:
        parts = [read(rig, body, prefix, cut) for prefix in ("", "Edge", "Trim", "Legs")]
        cloth, binding, trim, legs = parts
        edges = swim_border(rig, "swim", cut, parts)
        assert expected <= edges and len(edges - expected) == (150 if cut == 11 else 0), (body, cut)
        assert joined(trim, head) == 85 and joined(trim, sport) > 200
        x, y, _ = legs.points.T
        assert not ((abs(x) < 0.047) & (y > hip - 0.095)).any(), (body, cut)
        for name, foot in feet.items():
            assert joined(legs, foot) == 42
            seam(rig, f"swimLegs{cut}", layers, name)
        vertices, faces, rim = envelope(parts)
        if cut == 11:
            assert len(rim) == 142 and (rim[:, 1] < hip).sum() == 60
            faces = np.vstack((faces, cloth.faces + len(vertices)))
            vertices = np.vstack((vertices, cloth.keys))
        elif cut in SHORTS:
            assert len(rim) == len(border(*parts)) - len(border(legs))
        else:
            assert len(rim) == 122 and (rim[:, 1] < 0.22).sum() == 40
        arms(rig, vertices, hip)
        poses(rig, vertices.astype(float), faces)
        panels(cloth, binding, shoulder, hip)
        areas[cut] = np.array([area(trim), area(legs)])
    for regular, narrow in ((5, 19), (6, 20), (18, 19)):
        assert (areas[narrow] > areas[regular] + 0.02).all()
    print(f"PASS {body} | 19 cuts, 63 shapes, arm weights, welded seams, opaque panels and seated waist")


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
