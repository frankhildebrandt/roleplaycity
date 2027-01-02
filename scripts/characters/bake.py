"""Build the two adult character libraries from the pinned CC0 inputs."""

from copy import copy
import subprocess
import sys

import numpy as np

import refine
from complexion import fade, masks
from features import SKINS, features
from gltf import Wardrobe
from groom import attach, clear_frames, comb, fringe_sheen, locks, parting, side_part
from layers_shoes import Classic
from source import DATA, OUTPUT, PACK, ROOT, Garment, Mesh, shape_bust, skeleton, target
import visage

WORK = ROOT / "build/characters"
OUTFITS = ["male_casualsuit01", "male_casualsuit05", "male_elegantsuit01",
           "male_casualsuit06", "male_casualsuit02", "male_casualsuit03", "male_worksuit01"]
HAIR = ["short02", "short01", "short04", "afro01", "bob02", "ponytail01", "braid01", "long01",
        "short03", "bob01"]
BROWS = {"brows": "eyebrows/eyebrow001", "arched": "eyebrows/eyebrow003", "fine": "eyebrows/eyebrow006",
         "heavy": "eyebrows/eyebrow009", "natural": "eyebrows/eyebrow012"}
# Sweep in radians at the temple, loose and tucked above the frame.
FRINGES = {"bob01": (0.32, 0.53), "bob02": (0.15, 0.37), "braid01": (0.0, 0.02), "short03": (0.06, 0.11)}
DETAILS = {"eyes": "eyes/high-poly", "lashes": "eyelashes/eyelashes01", "teeth": "teeth/teeth_base", **BROWS}
EYES = ["brown", "green", "blue", "grey", "bluegreen", "brownlight", "deepblue", "ice"]
AGES = ["young", "middleage", "old"]
GLASSES = {"frame": "spamrakuen_tbm_glasses_frames_01", "reader": "spamrakuen_sagerfrogs_glasses_02",
           "round": "toigo_round_glasses_leopard"}


def textures():
    def compile_map(source, dest, size, *extra):
        subprocess.run([WORK / "texture", source, OUTPUT / dest, str(size), *extra], check=True)

    for gender in ("male", "female"):
        for i, tone in enumerate(SKINS, 1):
            for j, age in enumerate(AGES, 1):
                skin = next((PACK / f"skins/{age}_{tone}_{gender}").glob("*.png"))
                compile_map(skin, f"{gender}{i}{j}.jpg", 2048, WORK / "visible.uv")
    for name, folder in GLASSES.items():
        compile_map(next((PACK / "clothes" / folder).glob("*.png")), f"{name}.png", 512)
    for outfit in OUTFITS + ["shoes03"]:
        compile_map(PACK / f"clothes/{outfit}/{outfit}_diffuse.png", f"{outfit}.jpg", 1536)
    for name in HAIR:
        compile_map(next((PACK / f"hair/{name}").glob("*_diffuse.png")), f"{name}.png", 1024)
    for eye in EYES:
        compile_map(PACK / f"eyes/materials/{eye}_eye.png", f"{eye}.png", 512)
    for name in (*BROWS, "lashes"):
        compile_map(next((PACK / DETAILS[name]).glob("*.png")), f"{name}.png", 512)
    compile_map(PACK / "teeth/teeth_base/teeth.png", "teeth.jpg", 512)


def fitted(item, name, adult, center):
    points = item.fit(adult)
    if name in HAIR:
        # Leave room for the scalp even on a wider head, without moving the long ends.
        blend = np.clip((points[:, 1:2] - center[1] + 1.15) / 0.8, 0, 1)
        points += (points - center) * blend * [0.024, 0.014, 0.016]
    if name in BROWS:
        points += [0, 0.032, 0.023]
    if name in GLASSES:
        points[:, 2] += 0.05
    return points


def accessory_targets(name, shapes):
    """Keep accessories attached as the surface under them changes."""
    for key, delta in shapes.items():
        if key.startswith("profile") or key in ("round", "square", "age"):
            yield key, delta
        elif name == "lashes" and (key.startswith("blink") or key == "smile"):
            yield key, delta
        elif name in BROWS and key.startswith(("brow", "spacing-", "eyeSize-", "tilt-")):
            yield key, delta
        elif name in ("eyes", "lashes") and key.startswith(("spacing-", "eyeSize-", "tilt-", "fold-")):
            yield key, delta
        elif name == "teeth" and key.startswith(("speech", "lips-", "mouthY-", "width-", "corners-")):
            yield key, delta
        elif key.rsplit("-", 1)[0] in visage.FEATURES and name in DETAILS and visage.carries(name, key):
            yield key, delta


def fit_glasses(name, positions, eyes, offsets, gender):
    """Keep the lenses level and let the front clear the nose without moving the earpieces."""
    z = positions[:, 2]
    lenses = positions[z < z.min() + 0.025, 1]
    positions[:, 1] += eyes[1] - (lenses.min() + lenses.max()) / 2
    if name == "round":
        z -= 0.006 * np.clip((eyes[2] + 0.055 - z) / 0.055, 0, 1)
    reach = 0.0035 if name == "reader" and gender == "female" else 0.001
    front = fade(eyes[2] + 0.045, eyes[2] - 0.008, z)
    for key in ("nose-incr", "depth-incr"):
        offsets[key] = front[:, None] * [0, 0, -reach]


def inset_collar(points, shared):
    """Recess the skin under the open shirt without moving its neckline or the shared head seam."""
    x, _, z = points.T
    depth = 0.004 * fade(0.014, 0.041, abs(x)) * fade(-0.035, -0.085, z)
    depth[shared] = 0
    z += depth


def inset_sleeves(points, joints):
    """Tuck the upper arm under the short sleeve, fading to the original skin above the hem."""
    for side in ("l", "r"):
        shoulder = joints[f"upperarm_{side}"][1]
        axis = joints[f"lowerarm_{side}"][1] - shoulder
        axis = axis / np.linalg.norm(axis)
        distance = (points - shoulder) @ axis
        radial = points - shoulder - distance[:, None] * axis
        sleeve = fade(0, 0.03, distance) * fade(0.147, 0.102, distance)
        sleeve *= fade(0.096, 0.070, np.linalg.norm(radial, axis=1))
        points -= radial * (0.08 * sleeve[:, None])


def raise_waistband(mesh, points):
    """Keep the original jeans under the padded jacket when the thighs rotate into a seated pose."""
    vertices, uv = mesh.triangles.transpose(2, 0, 1)
    jeans = np.unique(vertices[mesh.uv_detail[uv, 0] > 0.5])
    points[jeans, 1] += 0.007 * fade(0.994, 1.035, points[jeans, 1])


def bake(body, cuffs, clothes, details, hair, gender, height):
    adult = body.positions + target(f"macrodetails/caucasian-{gender}-young", len(body.positions))
    collar = max(adult[patch.triangles[:, :, 0], 1].max() for patch in cuffs)
    shapes = features(body, gender, adult, collar)
    adult += 0.36 * target("mouth/mouth-angles-up", len(adult))
    for side in ["l", "r"]:
        adult += 0.92 * target(f"hands/{side}-hand-fingers-distance-decr", len(adult))
    floor = clothes["shoes03"].fit(adult)[:, 1].min()
    scale = np.array([-1, 1, -1]) * height / (adult[:13380, 1].max() - floor)

    def convert(points):
        return (points - [0, floor, 0]) * scale

    eyes = convert(details["eyes"].fit(adult))
    pupil = eyes.mean(axis=0)
    joints, weights = skeleton(body, convert(adult), eyes)
    wardrobe = Wardrobe(joints)
    detail, body.secondary = masks(body, adult, gender)
    deltas = {key: values * scale for key, values in shapes.items()}
    surface = refine.face(body, convert(adult), weights, detail, deltas, joints["neck_01"][1][1])
    wardrobe.part("skin", texture=f"{gender}11.jpg", **surface)
    build = {key: value for key, value in deltas.items() if key.startswith(("build-", "fitness-"))}
    if gender == "female":
        shape_bust(adult)
    for i, patch in enumerate(cuffs, 1):
        patch.secondary = body.secondary
        points = convert(adult)
        if i == 1:
            inset_collar(points, body.triangles[:, :, 0])
        elif i == 4:
            inset_sleeves(points, joints)
        wardrobe.part(f"trim{i}", patch, points, weights, f"{gender}11.jpg", colors=detail,
                      targets=build, visible=i == 1)
    for name, garment in clothes.items():
        fitted_points = garment.fit(adult)
        points = convert(fitted_points)
        if name == "male_casualsuit05" and gender == "female":
            # Recess the jacket seam under both lapels on the shorter frame (pinned OBJ indices).
            points[[1165, 628], 2] += 0.0035
            points[[1168, 629, 851, 306], 2] += 0.0015
        fitted_shapes = {}
        if name == "shoes03":
            pivots = {key: point for key, (_, point) in joints.items()}
            points, skin = Classic(pivots, garment.mesh, points).bind()
        else:
            skin = garment.transfer(weights)
            garment.mesh.uv_detail = garment.fabric(points, name == "male_worksuit01")
            if name == "male_casualsuit05" and gender == "male":
                raise_waistband(garment.mesh, points)
            for key in build:
                moved = garment.fit(adult + shapes[key]) - fitted_points
                fitted_shapes[key] = moved * scale
        wardrobe.part(name, garment.mesh, points, skin, f"{name}.jpg",
                      targets=fitted_shapes, visible=name in (OUTFITS[0], "shoes03"))
    center = adult[sorted(body.groups["joint-head"])].mean(axis=0)
    accessories = {key: Garment("clothes/" + folder) for key, folder in GLASSES.items()}
    front = convert(fitted(accessories["frame"], "frame", adult, center))[:, 2].min()
    for name, item in (details | hair | accessories).items():
        points = fitted(item, name, adult, center)
        offsets = {key: (fitted(item, name, adult + delta, center) - points) * scale
                   for key, delta in accessory_targets(name, shapes)}
        texture = {"eyes": "brown.png", "teeth": "teeth.jpg"}.get(name, f"{name}.png")
        mesh, positions, skin = item.mesh, convert(points), item.transfer(weights)
        if name in GLASSES:
            fit_glasses(name, positions, pupil, offsets, gender)
        colors = None
        if name == "eyes":
            skin.fill(0)
            for side, sign in [("l", -1), ("r", 1)]:
                skin[positions[:, 0] * sign > 0, list(joints).index("eye_" + side)] = 1
        if name in HAIR:
            if name in FRINGES:
                loose, turn = FRINGES[name]
                tucked = positions + side_part(positions, pupil, turn, 0.023)
                positions += side_part(positions, pupil, loose, 0.008)
                offsets["glasses"] = tucked - positions + clear_frames(tucked, pupil, front)
            attach(name, positions, joints, skin)
            head = convert(center) + [0, 0.03, 0.006]
            if name == "long01":
                mesh, positions, skin, offsets = refine.crown(mesh, positions, skin, offsets, head)
            flow = comb(name, mesh, positions, head)
            sheen = parting(positions, mesh, head, flow) if name == "long01" else flow
            if name in FRINGES:
                sheen = fringe_sheen(mesh, positions - head, flow)
            colors = sheen * 0.5 + 0.5
            ribbons, strands, rig, shapes_fitted, tangent = locks(
                name, positions, mesh, head, flow, skin, offsets, HAIR.index(name))
            wardrobe.part(name + "_locks", ribbons, strands, rig, texture, targets=shapes_fitted,
                          colors=tangent * 0.5 + 0.5, visible=False)
        wardrobe.part(name, mesh, positions, skin, texture, targets=offsets, colors=colors,
                      visible=name in ("eyes", "teeth", "lashes", "brows")
                      or name == ("short02" if gender == "male" else "ponytail01"))
    wardrobe.save(OUTPUT / f"{gender}.glb")
    print(gender, "eyes", eyes.mean(axis=0).round(3))
    for name, (_, pivot) in joints.items():
        if not name.endswith("_r"):
            print(f"  {name:12}", pivot.round(3))


def main():
    OUTPUT.mkdir(exist_ok=True, parents=True)
    body = Mesh(DATA / "3dobjs/base.obj", "body")
    clothes = {name: Garment(f"clothes/{name}") for name in OUTFITS + ["shoes03"]}
    details = {name: Garment(path) for name, path in DETAILS.items()}
    hair = {name: Garment(f"hair/{name}") for name in HAIR}
    faces = body.triangles[:, :, 0]
    body.smoothing = faces
    visible = np.array([~np.isin(faces, sorted(clothes[name].hidden)).all(axis=1) for name in OUTFITS])
    visible &= body.positions[faces, 1].mean(axis=1) > -1
    body.uv[body.triangles[visible.any(axis=0), :, 1]].astype("<f4").tofile(WORK / "visible.uv")
    # Keep one shared head and hands mesh, plus the exposed collar and wrist edges per garment.
    common = visible.all(axis=0)
    cuffs = []
    for mask in visible:
        patch = copy(body)
        patch.triangles = body.triangles[mask & ~common]
        cuffs.append(patch)
    body.triangles = body.triangles[common]
    for gender, height in [("male", 1.81), ("female", 1.70)]:
        bake(body, cuffs, clothes, details, hair, gender, height)
    if "--meshes-only" not in sys.argv:
        textures()


if __name__ == "__main__":
    main()
