"""Verify the shipped pairs, pressure points and rig seams without modelling data or a window."""

import numpy as np

from footwear_clearance import clearance
from footwear_pose import OPEN, OVERKNEES, PACKS, profiles, standing
from stockings_fit import seam, shape
from tattoo_layers import Part, at_origin, joined
from underwear_assets import SHAPES
from wardrobe_assets import ASSETS, Library


def cross(points, faces):
    a, b, c = points[faces].transpose(1, 0, 2)
    return np.cross(b - a, c - a)


def shapes(name, points, faces, offsets):
    """Compare every changing triangle with the original winding, including tucked cuffs."""
    rest = cross(points, faces)
    assert (np.linalg.norm(rest, axis=1) > 1e-12).all(), name
    for tucked in (0, 1):
        base = points + tucked * offsets.get("tucked", 0)
        if tucked:
            assert (np.sum(rest * cross(base, faces), axis=1) > 0).all(), (name, "tucked")
        moving = np.zeros(len(points), dtype=bool)
        for key, delta in offsets.items():
            if key != "tucked":
                moving |= np.any(delta != 0, axis=1)
        if not moving.any():
            continue
        affected = moving[faces].any(axis=1)
        for build, fitness in SHAPES:
            xyz = shape((base, faces, offsets), build, fitness)
            changed = cross(xyz, faces[affected])
            assert (np.sum(rest[affected] * changed, axis=1) > 0).all(), (name, build, fitness, tucked)


def flexion(lib, name, data, faces, offsets):
    """Compare skinned normals against the winding at full ankle and toe flexion."""
    points = data["POSITION"].astype(float)
    faces = faces[points[faces[:, 0], 0] > 0]
    joints, weights = data["JOINTS_0"], data["WEIGHTS_0"]
    foot, ball = (lib.joints.index(joint) for joint in ("foot_r", "ball_r"))
    for joint, angle in ((foot, -0.60), (foot, 0.42), (ball, 0.72)):
        pivot = -lib.bind[joint, 12:15]
        moving = (joints == joint) | (joints == ball)
        weight = (weights * moving).sum(axis=1, keepdims=True)
        mean = weight[faces].mean(axis=1)
        c, s = np.cos(angle), np.sin(angle)
        delta = np.array([[0, 0, 0], [0, c - 1, s], [0, -s, c - 1]])
        for build, fitness, tucked in ((0, 0, 0), (-1, 1, 1), (1, -1, 1)):
            xyz = shape((points, faces, offsets), build, fitness) + tucked * offsets.get("tucked", 0)
            rest = cross(xyz, faces)
            normal = rest + mean * (rest @ delta)
            posed = xyz + weight * ((xyz - pivot) @ delta)
            assert (np.sum(normal * cross(posed, faces), axis=1) > 0).all(), (name, angle, build)


def read(lib, name):
    """Validate joint indices, unit weights, material and every generated vertex stream."""
    mesh = lib.meshes[name]
    primitive, = mesh["primitives"]
    material = lib.doc["materials"][primitive["material"]]
    assert material["alphaMode"] == "OPAQUE"
    attrs = primitive["attributes"]
    count = lib.doc["accessors"][attrs["POSITION"]]["count"]
    data = {key: lib.read(i).reshape(count, -1) for key, i in attrs.items()}
    faces = lib.read(primitive["indices"]).reshape(-1, 3)
    assert faces.max() < count < 65536 and all(np.isfinite(v).all() for v in data.values())
    assert np.allclose(np.linalg.norm(data["NORMAL"], axis=1), 1)
    weights, joints = data["WEIGHTS_0"], data["JOINTS_0"]
    assert (weights >= 0).all() and np.allclose(weights.sum(axis=1), 1)
    assert joints.max() < len(lib.joints)
    points = data["POSITION"]
    bones = {"calf_", "foot_", "ball_"}
    if name in {f"shoe{i}" for i in OVERKNEES}:
        bones.add("thigh_")
    for sign, side in ((-1, "l"), (1, "r")):
        select = sign * points[:, 0] > 0
        used = set(joints[select][weights[select] > 0])
        assert {lib.joints[i] for i in used} <= {bone + side for bone in bones}
    targets = zip(mesh.get("extras", {}).get("targetNames", []), primitive.get("targets", []), strict=True)
    offsets = {key: lib.read(target["POSITION"]).reshape(-1, 3) for key, target in targets}
    shapes(name, points, faces, offsets)
    flexion(lib, name, data, faces, offsets)
    return data, faces, offsets


def heel_contact(shoe, skin, pivot, sign):
    """Ray-test the actual heel pad against the top triangles of the exported footbed."""
    x, _, z = skin.T
    heel = skin[(abs(x * sign - pivot[0]) < 0.020) & (z > pivot[2] + 0.007) & (z < pivot[2] + 0.038)]
    point = heel[heel[:, 1].argmin()]
    hits, bary = at_origin(shoe[:, :, ::2] - point[::2])
    levels = (shoe[hits, :, 1] * bary).sum(axis=1)
    assert len(levels) and -0.0015 < point[1] - levels.max() < 0.0007, (point, levels)
    return point[1]


def toe_post(points, faces, roles):
    """The long vertical strip must meet the footbed and end inside the V strap."""
    assert set(roles) == {0, 1, 2}
    right = faces[points[faces[:, 0], 0] > 0]
    upper = right[roles[right[:, 0]] == 1]
    pin = np.unique(upper[np.ptp(points[upper, 1], axis=1) > 0.025])
    assert len(pin) > 0
    strap = upper[~np.isin(upper, pin).any(axis=1)]
    bed = right[roles[right[:, 0]] == 0]
    center = points[pin, 1].mean()
    for surface, end in ((bed, pin[points[pin, 1] < center]), (strap, pin[points[pin, 1] > center])):
        x, y, z = points[end].mean(axis=0)
        mesh = points[surface]
        hits, weights = at_origin(mesh[:, :, ::2] - [x, z])
        heights = (mesh[hits, :, 1] * weights).sum(axis=1)
        assert len(heights) and y < heights.max()
        if surface is strap:
            assert heights.min() < y


def check_pack(lib, cuts, base, layers, body):
    """Keep the original shared ankles and check every individually fitted replacement."""
    assert lib.joints == base.joints and np.array_equal(lib.bind, base.bind)
    skin_names = [f"shoeFeet{i}" for i in cuts if i >= 21]
    if 2 in cuts:
        skin_names.extend(("shoeAnkles", "shoeShins"))
    assert set(lib.meshes) == {f"shoe{i}" for i in cuts} | {name + end for name in skin_names for end in ("", "Sock")}
    legs, feet = Part(layers, "legs"), Part(layers, "feet")
    exposed = {f"shoeFeet{i}" for i in OPEN}
    for name in skin_names:
        seam(layers, "legs", lib, name)
        assert joined(legs, Part(lib, name)) == 42
        skin = read(lib, name)[0]
        sock = read(lib, name + "Sock")[0]
        assert not skin["_DETAIL"].any() and not skin["TEXCOORD_1"].any()
        assert (sock["TEXCOORD_0"][:, 1] > 0).any()
        if name in exposed:
            assert np.array_equal(skin["TEXCOORD_0"], feet.uv)

    sizes = profiles(body)
    drop = lib.bind[lib.joints.index("ball_r"), 13] - lib.bind[lib.joints.index("foot_r"), 13]
    span = 0.146 * (1.04 if body == "male" else 0.89)
    shapes_seen, pairs = set(), {}
    for cut in cuts:
        name = f"shoe{cut}"
        data, faces, offsets = read(lib, name)
        points = data["POSITION"]
        pairs[cut] = points, faces, offsets
        roles, constant = data["TEXCOORD_1"].T
        assert {0, 1} <= set(roles) <= set(range(10)) and (constant == 1).all(), name
        assert (np.ptp(roles[faces], axis=1) == 0).all()
        assert np.allclose(points[:len(points)//2] * [-1, 1, 1], points[len(points)//2:])
        points, pivot, ball = standing(lib, name, sizes[cut])
        if cut == 257:
            toe_post(points, faces, roles)
        contact = points[:, 1] < 1e-6
        ground = points[contact]
        assert abs(points[:, 1].min()) < 1e-6 and ("tucked" not in offsets or not offsets["tucked"][contact].any())
        assert ground[:, 2].max() > pivot[2] and ground[:, 2].min() < ball[2] + 0.012, name
        assert (data["POSITION"] + offsets.get("tucked", 0))[:, 1].max() <= (0.90 if cut in OVERKNEES else 0.191), name
        shapes_seen.add((len(faces), *np.round(points.max(axis=0), 4)))
        if cut not in OPEN:
            continue
        _, _, _, thickness, pitch, _ = sizes[cut][:6]
        pivot[2] += drop * np.sin(pitch)
        for end in ("", "Sock"):
            skin, _, _ = standing(lib, f"shoeFeet{cut}" + end, sizes[cut])
            for sign in (-1, 1):
                rear = heel_contact(points[faces], skin, pivot, sign)
                front = skin[(skin[:, 0] * sign > 0) & (skin[:, 2] < ball[2] + 0.01), 1].min()
                assert abs(front - thickness) < 0.001
                assert abs(rear - thickness - span * np.sin(pitch)) < 0.001
                if cut == 22:
                    assert abs(rear - front) < 0.003
                if cut in (27, 28, 29, 30, 31, 34, 162, 164, 257) or 42 <= cut <= 47:
                    assert rear > front + (0.070 if cut in (29, 42, 43) else 0.026), (name, rear, front)
    clearance(lib, body, pairs)
    return shapes_seen, len(skin_names)


def classic(base, layers, profile):
    """The same low block heel and leather must survive switching sock layers."""
    combined, _, _ = read(base, "shoes03")
    separate, _, _ = read(layers, "footwear")
    leather = combined["TEXCOORD_0"][:, 1] > 0.198
    for key in ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"):
        assert np.array_equal(combined[key][leather], separate[key]), key
    points, ankle, ball = standing(layers, "footwear", profile)
    floor = points[points[:, 1] < 1e-6]
    assert floor[:, 2].max() > ankle[2] and floor[:, 2].min() < ball[2]
    assert 0.019 < profile[3] < 0.025 and 0.030 < profile[5] < 0.036


def check(body, directory=ASSETS):
    base, layers = Library(body), Library("layers-" + body)
    classic(base, layers, profiles(body)[1])
    knit, _, _ = read(Library("underwear-service-" + body), "stockingFeet27")
    assert knit["POSITION"][:, 1].min() == 0
    seen, seams = set(), 0
    for pack, cuts in PACKS.items():
        lib = Library(directory.resolve() / f"{pack}-{body}")
        pairs, count = check_pack(lib, cuts, base, layers, body)
        seen.update(pairs)
        seams += count
    assert len(seen) == sum(map(len, PACKS.values()))
    print(f"PASS {body} | classic and {len(seen)} pairs, {len(SHAPES)} shapes, cuff and hem clearance, "
          f"ankle and toe flexion, {seams} seams and {4 * len(OPEN)} heel contacts")


if __name__ == "__main__":
    assert sum((ASSETS / f"footwear-extra-{body}.glb").stat().st_size for body in ("male", "female")) <= 16 * 2**20
    for rig in ("male", "female"):
        check(rig)
