"""Verify detachable hoods and neck seams using the shipped rigs, including opposing turns."""

from collections import Counter
from itertools import product

import numpy as np

from tattoo_layers import Part, at_origin
from wardrobe_assets import ANGLES, section
from layers_mesh import boundary


SOLO = {"costumeHeadPlush18": 37, "costumeBodyPlush19": 21}
TURNS = ((0, 0), (0.35, 0.73), (-0.38, -0.64), (0.27, -0.67), (0, 1.02), (-0.49, 0.04))


def partition(rig, cut, tags):
    """Reassemble each original triangle exactly once, sharing geometry and all original targets."""
    joints = {rig.joints.index(joint) for joint in ("spine_03", "neck_01", "head")}
    for tag in tags:
        source = rig.meshes[f"costume{tag}{cut}"]["primitives"][0]
        original = rig.read(source["indices"]).reshape(-1, 3)
        together = []
        for slot in ("Head", "Body"):
            name = f"costume{slot}{tag}{cut}"
            if name not in rig.meshes:
                continue
            mesh = rig.meshes[name]
            part, = mesh["primitives"]
            assert part["attributes"] == source["attributes"] and part["material"] == source["material"]
            assert part["targets"][:len(source["targets"])] == source["targets"]
            assert len(part["targets"]) == len(source["targets"]) + (name in SOLO)
            piece = Part(rig, name)
            used = piece.keys[np.unique(piece.faces)]
            fixed = (used[:, 3] == rig.joints.index("head")) & (used[:, 7] == 1)
            if slot == "Body":
                assert not fixed.any(), name
            else:
                assert cut != 12 and fixed.any() and (cut == 18 or fixed.all()), name
                assert set(used[:, 3:7][used[:, 7:11] > 0]) <= joints
            together.extend(map(tuple, piece.faces))
        if cut == 12:
            mask = Part(rig, f"costume{tag}{cut}").keys
            fixed = (mask[:, 7] == 1) & (mask[:, 3] == rig.joints.index("head"))
            original = original[~fixed[original].all(axis=1)]
        assert Counter(together) == Counter(map(tuple, original))


def solo(rig, name):
    """Apply just the detached fit. Neither the face nor the suit needs a second set of vertices."""
    piece = Part(rig, name)
    if name in SOLO:
        mesh = rig.meshes[name]
        assert mesh["extras"]["targetNames"][-1] == "mascotSolo"
        part, = mesh["primitives"]
        target = part["targets"][-1]
        delta = rig.read(target["POSITION"])
        normal = rig.read(part["attributes"]["NORMAL"]).reshape(-1, 3) + rig.read(target["NORMAL"])
        assert np.allclose(np.linalg.norm(normal, axis=1), 1)
        changed, = np.where(delta.any(axis=1))
        assert len(changed) == SOLO[name] and np.isin(changed, piece.faces).all()
        piece.keys[:, :3] += delta
        piece.points = piece.keys[:, :3]
        piece.check_shapes()
    return piece


def rotation(pitch, yaw):
    a, b = np.cos(pitch), np.sin(pitch)
    c, d = np.cos(yaw), np.sin(yaw)
    return np.array([[1, 0, 0], [0, a, b], [0, -b, a]]) @ [[c, 0, -d], [0, 1, 0], [d, 0, c]]


def turned(rig, rows, neck, head, build, fitness):
    """Pose in neck space. Move the head about its pivot and the shoulders by the inverse neck turn."""
    neck_id, head_id = rig.joints.index("neck_01"), rig.joints.index("head")
    origin = -rig.bind[neck_id, 12:15]
    pivot = -rig.bind[head_id, 12:15] - origin
    p = rows[:, :3].astype(float) - origin
    p += abs(build) * (rows[:, 11:14] if build < 0 else rows[:, 14:17])
    p += abs(fitness) * (rows[:, 17:20] if fitness < 0 else rows[:, 20:23])
    bones, weights = rows[:, 3:7], rows[:, 7:11]
    upper = (weights * (bones == head_id)).sum(axis=1, keepdims=True)
    lower = (weights * ((bones != head_id) & (bones != neck_id))).sum(axis=1, keepdims=True)
    return p + upper * ((p - pivot) @ head + pivot - p) + lower * (p @ neck.T - p)


def concealed(triangles, rim):
    """Each point of the exposed human neck seam needs fabric both in front and behind it."""
    for point in rim:
        hit, barycentric = at_origin(triangles[:, :, :2] - point[:2])
        depth = (triangles[hit, :, 2] * barycentric).sum(axis=1)
        assert len(depth) and depth.min() < point[2] < depth.max()


def seam(base, rig, collar):
    """Share all 42 positions, joint weights and body morphs with the uncovered skin."""
    vertices, weld = np.unique(collar.keys, axis=0, return_inverse=True)
    rim = vertices[np.unique(boundary(weld.ravel()[collar.faces]))]
    assert len(rim) == 42
    expected = set(map(tuple, rim))
    for cut in ["skinHead", "trim1", "trim4"]:
        part = Part(base, cut)
        assert expected <= set(map(tuple, part.keys[np.unique(part.faces)]))
    for cut in range(2, 17):
        assert expected <= set(map(tuple, Part(rig, f"costumeTrim{cut}").keys))
    return rim


def covered(lower, upper, tip):
    """Probe the moving neckline around the entire circumference, up to the inside of the hood."""
    fabric = np.vstack((lower, upper))
    for centre in np.linspace([0, 0, -0.010], tip, 10)[1:]:
        band = fabric - centre
        crossing = (band[:, :, 1].min(axis=1) < 0) & (band[:, :, 1].max(axis=1) > 0)
        assert section(band[crossing], 0, ANGLES + 0.001).all()


def check(base, rig, collar, envelope):
    """Try every hood over a shirt and all three suits, then expose the human neck in each suit."""
    rim = seam(base, rig, collar)
    partition(rig, 12, ("", "Accent"))
    neck = -rig.bind[rig.joints.index("neck_01"), 12:15]
    pivot = -rig.bind[rig.joints.index("head"), 12:15] - neck
    suits, hoods = [], {}
    for cut in (17, 18, 19):
        tags = ("", "Accent", "Plush", "Ink", "Milk", "Rose", "Gold", "Sea", "Iris")
        partition(rig, cut, tags if cut == 19 else tags[:7])
        name = f"costumeHeadPlush{cut}"
        hoods[cut] = Part(rig, name), solo(rig, name)
        shell, faces, edge = envelope([Part(rig, f"costumeBody{cut}"), solo(rig, f"costumeBodyPlush{cut}")])
        assert not len(edge)
        suits.append((shell, faces[shell[faces, 1].max(axis=1) > neck[1] - 0.16]))
    for (pitch, yaw), build, fitness in product(TURNS, (-1, 0, 1), (-1, 0, 1)):
        pose = rotation(0.4 * pitch, 0.5 * yaw), rotation(pitch, yaw), build, fitness
        shirt = turned(rig, collar.keys, *pose)[collar.faces]
        bodies = [turned(rig, shell, *pose)[faces] for shell, faces in suits]
        for body in bodies:
            concealed(body, turned(rig, rim, *pose))
        for cut, (hood, loose) in hoods.items():
            tip = pivot + [0, 0.076 if cut == 18 else 0.032, 0] @ pose[1]
            covered(shirt, turned(rig, loose.keys, *pose)[loose.faces], tip)
            upper = turned(rig, hood.keys, *pose)[hood.faces]
            for body in bodies:
                covered(body, upper, tip)
