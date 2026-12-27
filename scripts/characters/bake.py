"""Build the two adult character libraries from the pinned CC0 inputs."""

from copy import copy
import subprocess
import sys

import numpy as np

import refine
from complexion import masks
from gltf import Wardrobe
from groom import attach, comb, locks, parting
from source import DATA, OUTPUT, PACK, ROOT, Garment, Mesh, skeleton, target

WORK = ROOT / "build/characters"
OUTFITS = ["male_casualsuit01", "male_casualsuit05", "male_elegantsuit01"]
HAIR = ["short02", "short01", "short04", "afro01", "bob02", "ponytail01", "braid01", "long01"]
DETAILS = {"eyes": "eyes/high-poly", "brows": "eyebrows/eyebrow001", "lashes": "eyelashes/eyelashes01",
           "teeth": "teeth/teeth_base"}
EYES = ["brown", "green", "blue", "grey"]
SKINS = ["caucasian", "asian", "african"]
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
    for name in ("brows", "lashes"):
        compile_map(next((PACK / DETAILS[name]).glob("*.png")), f"{name}.png", 512)
    compile_map(PACK / "teeth/teeth_base/teeth.png", "teeth.jpg", 512)


def features(body, gender, adult):
    base = body.positions
    def offset(path):
        return target(path, len(base))

    # Change facial proportions without moving the neck seam or the skeleton.
    eyes = sorted(body.groups["joint-l-eye"] | body.groups["joint-r-eye"])
    center = adult[eyes].mean(axis=0)
    blend = np.clip((adult[:, 1:2] - center[1] + 1.56) / 0.75, 0, 1)
    shapes = {}
    for i, tone in enumerate(SKINS[1:], 2):
        profile = base + offset(f"macrodetails/{tone}-{gender}-young")
        aligned = profile + center - profile[eyes].mean(axis=0)
        shapes[f"profile{i}"] = (aligned - adult) * blend
    shapes.update(round=0.68 * offset("head/head-round"), square=0.68 * offset("head/head-square"))
    shapes["age"] = offset("head/head-age-incr")
    for name, paths in {
        "cheeks": ["cheek/l-cheek-volume", "cheek/r-cheek-volume"],
        "nose": ["nose/nose-scale-horiz", "nose/nose-width2"],
        "lips": ["mouth/mouth-upperlip-volume", "mouth/mouth-lowerlip-volume",
                 "mouth/mouth-upperlip-height", "mouth/mouth-lowerlip-height"],
        "chin": ["chin/chin-width", "chin/chin-prominent"],
    }.items():
        for direction in ("decr", "incr"):
            shapes[f"{name}-{direction}"] = sum(offset(f"{p}-{direction}") for p in paths) * 0.60
    for i, profile in enumerate(SKINS, 1):
        prefix = f"expression/units/{profile}/"
        shapes[f"blink{i}"] = offset(prefix + "eye-left-closure") + offset(prefix + "eye-right-closure")
    def expression(name):
        return offset("expression/units/caucasian/" + name)

    shapes["speech"] = expression("mouth-open") * 0.30 + expression("mouth-parling") * 0.40
    shapes["smile"] = expression("mouth-corner-puller") * 0.51
    shapes["brow"] = np.zeros_like(base)
    for side in ("left", "right"):
        shapes["smile"] += expression(f"eye-{side}-slit") * 0.27
        shapes["brow"] += expression(f"eyebrows-{side}-up") * 0.59
        shapes["brow"] += expression(f"eyebrows-{side}-inner-up") * 0.29
    return shapes


def fitted(item, name, adult, center):
    points = item.fit(adult)
    if name in HAIR:
        # Leave room for the scalp even on a wider head, without moving the long ends.
        blend = np.clip((points[:, 1:2] - center[1] + 1.15) / 0.8, 0, 1)
        points += (points - center) * blend * [0.024, 0.014, 0.016]
    if name == "brows":
        points += [0, 0.032, 0.023]
    if name in GLASSES:
        points += [0, 0.065, 0.05]
    return points


def accessory_targets(name, shapes):
    """Keep accessories attached as the surface under them changes."""
    for key, delta in shapes.items():
        if key.startswith("profile") or key in ("round", "square", "age"):
            yield key, delta
        elif name == "lashes" and (key.startswith("blink") or key == "smile"):
            yield key, delta
        elif name == "brows" and key == "brow":
            yield key, delta
        elif name == "teeth" and (key == "speech" or key.startswith("lips-")):
            yield key, delta


def bake(body, cuffs, clothes, details, hair, gender, height):
    adult = body.positions + target(f"macrodetails/caucasian-{gender}-young", len(body.positions))
    shapes = features(body, gender, adult)
    adult += 0.36 * target("mouth/mouth-angles-up", len(adult))
    for side in ["l", "r"]:
        adult += 0.92 * target(f"hands/{side}-hand-fingers-distance-decr", len(adult))
    floor = clothes["shoes03"].fit(adult)[:, 1].min()
    scale = np.array([-1, 1, -1]) * height / (adult[:13380, 1].max() - floor)

    def convert(points):
        return (points - [0, floor, 0]) * scale

    joints, weights = skeleton(body, convert(adult), convert(details["eyes"].fit(adult)))
    wardrobe = Wardrobe(joints)
    detail, body.secondary = masks(body, adult, gender)
    deltas = {key: values * scale for key, values in shapes.items()}
    surface = refine.face(body, convert(adult), weights, detail, deltas, joints["neck_01"][1][1])
    wardrobe.part("skin", texture=f"{gender}11.jpg", **surface)
    for i, patch in enumerate(cuffs, 1):
        patch.secondary = body.secondary
        wardrobe.part(f"trim{i}", patch, convert(adult), weights, f"{gender}11.jpg", colors=detail, visible=i == 1)
    for name, garment in clothes.items():
        points = convert(garment.fit(adult))
        if name == "male_casualsuit05" and gender == "female":
            # Recess the jacket seam under both lapels on the shorter frame (pinned OBJ indices).
            points[[1165, 628], 2] += 0.0035
            points[[1168, 629, 851, 306], 2] += 0.0015
        if name == "shoes03":
            # Narrow the top of the socks under the fitted trousers.
            for side in ["l", "r"]:
                ankle = joints[f"foot_{side}"][1]
                leg = points[:, 0] * ankle[0] > 0
                fade = np.clip((points[leg, 1:2] - 0.092) / 0.058, 0, 1)
                points[leg] += (ankle - points[leg]) * fade * [0.46, 0, 0.46]
        wardrobe.part(name, garment.mesh, points, garment.transfer(weights),
                      f"{name}.jpg", visible=name in [OUTFITS[0], "shoes03"])
    center = adult[sorted(body.groups["joint-head"])].mean(axis=0)
    accessories = {key: Garment("clothes/" + folder) for key, folder in GLASSES.items()}
    for name, item in (details | hair | accessories).items():
        points = fitted(item, name, adult, center)
        offsets = {key: (fitted(item, name, adult + delta, center) - points) * scale
                   for key, delta in accessory_targets(name, shapes)}
        texture = {"eyes": "brown.png", "teeth": "teeth.jpg"}.get(name, f"{name}.png")
        mesh, positions, skin = item.mesh, convert(points), item.transfer(weights)
        colors = None
        if name == "eyes":
            skin.fill(0)
            for side, sign in [("l", -1), ("r", 1)]:
                skin[positions[:, 0] * sign > 0, list(joints).index("eye_" + side)] = 1
        if name in HAIR:
            attach(name, positions, joints, skin)
            head = convert(center) + [0, 0.03, 0.006]
            if name == "long01":
                mesh, positions, skin, offsets = refine.crown(mesh, positions, skin, offsets, head)
            flow = comb(name, mesh, positions, head)
            sheen = parting(positions, mesh, head, flow) if name == "long01" else flow
            colors = sheen * 0.5 + 0.5
            ribbons, strands, rig, shapes_fitted, tangent = locks(
                name, positions, mesh, head, flow, skin, offsets, HAIR.index(name))
            wardrobe.part(name + "_locks", ribbons, strands, rig, texture, targets=shapes_fitted,
                          colors=tangent * 0.5 + 0.5, visible=False)
        wardrobe.part(name, mesh, positions, skin, texture, targets=offsets, colors=colors,
                      visible=name in DETAILS or name == ("short02" if gender == "male" else "ponytail01"))
    wardrobe.save(OUTPUT / f"{gender}.glb")
    print(gender, "eyes", convert(details["eyes"].fit(adult)).mean(axis=0).round(3))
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
