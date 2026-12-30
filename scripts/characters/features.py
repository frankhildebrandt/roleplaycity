"""MakeHuman targets in model space, before fitting the wardrobe and refining the face."""

import numpy as np

from source import target
import visage

SKINS = ["caucasian", "asian", "african"]
# Shapes that move the lids apart.
OPENING = ("lidInner-incr", "lidMiddle-incr", "lidOuter-incr", "eyeSize-incr", "headHeight-incr")


def proportions(gender, adult, center):
    """Fit the torso and limbs under clothing while keeping the head, feet and wrists in place."""
    relative = adult - center
    extent = np.clip((-relative[:, 1:2] - 1.2) / 0.9, 0, 1)
    extent *= np.clip((relative[:, 1:2] + 15) / 2.8, 0, 1)
    extent *= np.clip((6.3 - abs(relative[:, :1])) / 1.9, 0, 1)
    result = {}
    for direction, level in (("decr", "min"), ("incr", "max")):
        for key, shape, gain in (("build", f"averagemuscle-{level}weight", 0.87),
                                 ("fitness", f"{level}muscle-averageweight", 0.61)):
            delta = target(f"macrodetails/universal-{gender}-young-{shape}", len(adult))
            result[f"{key}-{direction}"] = delta * extent * [gain, 0.16, gain]
    return result


def features(body, gender, adult, collar):
    """Keep the neck seam and eye reference fixed while fitting the face."""
    base = body.positions

    def offset(path):
        return target(path, len(base))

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

    def pair(name, gain, *paths, directions=("decr", "incr")):
        for suffix, ending in zip(("decr", "incr"), directions):
            changes = [offset(f"{path}-{ending}") for path in paths]
            shapes[f"{name}-{suffix}"] = sum(changes) * gain

    vertical = ("down", "up")
    pair("cheeks", 0.60, "cheek/l-cheek-volume", "cheek/r-cheek-volume")
    pair("bones", 0.64, "cheek/l-cheek-bones", "cheek/r-cheek-bones")
    pair("chin", 0.60, "chin/chin-width", "chin/chin-prominent")
    pair("jaw", 0.43, "chin/chin-bones")
    pair("chinHeight", 0.43, "chin/chin-height")
    pair("ears", 0.82, "ears/l-ear-scale", "ears/r-ear-scale")

    pair("spacing", 0.77, "eyes/l-eye-trans", "eyes/r-eye-trans", directions=("in", "out"))
    pair("eyeSize", 0.57, "eyes/l-eye-scale", "eyes/r-eye-scale")
    pair("tilt", 0.95, "eyes/l-eye-corner1", "eyes/r-eye-corner1", directions=vertical)
    pair("fold", 0.90, "eyes/l-eye-eyefold", "eyes/r-eye-eyefold", directions=vertical)
    pair("browHeight", 0.52, "eyebrows/eyebrows-trans", directions=vertical)
    pair("browTilt", 0.42, "eyebrows/eyebrows-angle", directions=vertical)

    pair("nose", 0.60, "nose/nose-scale-horiz", "nose/nose-width2")
    pair("depth", 0.61, "nose/nose-scale-depth")
    pair("noseLength", 0.64, "nose/nose-scale-vert")
    pair("tip", 0.56, "nose/nose-point", directions=vertical)
    pair("bridge", 0.58, "nose/nose-curve", directions=("concave", "convex"))
    pair("lips", 0.60, "mouth/mouth-upperlip-volume", "mouth/mouth-lowerlip-volume",
         "mouth/mouth-upperlip-height", "mouth/mouth-lowerlip-height")
    pair("width", 0.72, "mouth/mouth-scale-horiz")
    pair("mouthY", 0.47, "mouth/mouth-trans", directions=vertical)
    pair("corners", 0.40, "mouth/mouth-angles", directions=vertical)
    shapes.update(expressions(offset, base))
    shapes.update(visage.targets(offset, eyes))
    shapes.update(closing(adult, shapes))
    # Only the shared body morphs may move the seam between the head and the outfit.
    face = np.clip((adult[:, 1:2] - collar) / 0.18, 0, 1)
    shapes = {key: delta * face for key, delta in shapes.items()}
    shapes.update(proportions(gender, adult, center))
    return shapes


def closing(points, shapes):
    """Let the lids meet although a feature opens them wider. The client adds these only while blinking."""
    blink = shapes["blink1"]
    travel = np.linalg.norm(blink, axis=1)
    travel /= travel.max()
    still = np.flatnonzero(travel < 0.25)
    margin = []
    for vertex in np.flatnonzero(travel > 0.75):
        distance = np.linalg.norm((points + blink)[still] - (points + blink)[vertex], axis=1)
        if distance.min() < 0.03:
            margin.append((vertex, still[distance.argmin()]))
    upper, lower = np.transpose(margin)
    moved = np.flatnonzero(travel > 0.02)
    nearest = np.linalg.norm(points[moved, None] - points[upper], axis=2).argmin(axis=1)
    result = {}
    for key in OPENING:
        gap = shapes[key][upper] - shapes[key][lower]
        delta = np.zeros_like(points)
        delta[moved] = -gap[nearest] * np.clip(travel[moved, None] / 0.75, 0, 1)
        result[f"blink:{key}"] = delta
    return result


def expressions(offset, base):
    """Preserve each eyelid profile and keep smiles independent of speech."""
    shapes = {}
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
