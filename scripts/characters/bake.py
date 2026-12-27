"""Build the two adult character libraries from the pinned CC0 inputs."""

from copy import copy
import subprocess
import sys

import numpy as np

from gltf import Wardrobe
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
    shapes["speech"] = (offset("expression/units/caucasian/mouth-open") * 0.28
                        + offset("expression/units/caucasian/mouth-parling") * 0.30)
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
        elif name == "lashes" and key.startswith("blink"):
            yield key, delta
        elif name == "teeth" and (key == "speech" or key.startswith("lips-")):
            yield key, delta


def beard_mask(body, adult, gender):
    """Paint the jaw and upper lip weights on the undeformed adult face."""
    def fade(a, b, values):
        x = np.clip((values - a) / (b - a), 0, 1)
        return x * x * (3 - 2 * x)

    center = adult[sorted(body.groups["joint-l-eye"] | body.groups["joint-r-eye"])].mean(axis=0)
    x, y, z = (adult - center).T
    x = abs(x)
    depth = -y * (1.0 if gender == "male" else 1.13)
    edge = fade(-0.74, -0.5, z) * fade(1.40, 1.10, depth) * fade(0.75, 0.63, x)
    lip = fade(0.55, 0.59, depth) * fade(0.66 + x * 0.18, 0.61 + x * 0.18, depth) * fade(0.32, 0.23, x)
    jaw = fade(0.57, 0.73, depth + 0.5 * (x - 0.37) + 0.27 * np.maximum(0, -z))
    jaw *= fade(0.79, 0.91, depth + 0.15 * x) + fade(0.24, 0.34, x)
    return np.stack((np.minimum(1, jaw) * edge, lip * edge, edge), axis=1)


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

    joints, weights = skeleton(body, convert(adult))
    wardrobe = Wardrobe(joints)
    wardrobe.part("skin", body, convert(adult), weights, f"{gender}11.jpg", colors=beard_mask(body, adult, gender),
                  targets={key: values * scale for key, values in shapes.items()})
    for i, patch in enumerate(cuffs, 1):
        wardrobe.part(f"trim{i}", patch, convert(adult), weights, f"{gender}11.jpg", visible=i == 1)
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
        wardrobe.part(name, item.mesh, convert(points), item.transfer(weights),
                      texture, targets=offsets,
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
