"""Docklauf silhouette, closure, flexion and toe-cover checks against the shipped GLBs."""

from itertools import combinations
from pathlib import Path
import sys

import numpy as np

from breeze_shoes import attached
from breeze_shoes_fit import flex
from footwear import Shoe, docklauf
from footwear_fit import read
from footwear_pose import OPEN, PACKS, profiles, standing
from salon_shoes import clearance
from track_shoes import ankle, outline
from wardrobe_assets import ASSETS, Library


def fastenings(lib, cut, data, right, case):
    """Match the mirrored export to the generator and test each patch at three joint limits."""
    shoe = Shoe()
    docklauf.build(shoe, cut)
    ends = np.cumsum([len(faces) for _, _, faces in shoe.patches])
    assert len(right) == ends[-1] and shoe.open == (cut in OPEN), case
    for bone, angle in (("foot_r", -0.60), ("foot_r", 0.42), ("ball_r", 0.72)):
        points = flex(lib, data, bone, angle) * 1000
        attached(np.split(points[right], ends[:-1]), (case, bone, angle))


def toes(lib, cut, layer, profile, ball, triangles):
    """The paddle sandal covers only the ends of the toes. The slide leaves them free."""
    foot, _, _ = standing(lib, layer, profile)
    start = ball[2] - (0.040 if cut == 191 else 0.023)
    sample = foot[(foot[:, 1] > profile[3] + 0.005) & (foot[:, 2] < start)]
    cap = triangles[triangles[:, :, 2].min(axis=1) < start]
    gap = clearance(sample, cap)
    assert len(gap) and gap.min() > 0.001, (layer, gap.min(initial=np.inf))
    return gap.min()


def check(body, directory):
    """Use bind space for the cropped ankle edge and the planted pose for the outsole."""
    lib = Library(directory / f"footwear-docklauf-{body}")
    sizes = profiles(body)
    pivot = -lib.bind[lib.joints.index("foot_r"), 12:15]
    silhouettes, smallest = {}, np.inf
    for cut in docklauf.CUTS:
        case, name = (body, cut), f"shoe{cut}"
        data, faces, _ = read(lib, name)
        right = faces[data["POSITION"][faces[:, 0], 0] > 0]
        fastenings(lib, cut, data, right, case)
        pair, _, ball = standing(lib, name, sizes[cut])
        silhouettes[cut] = outline(pair)
        for suffix in ("", "Sock"):
            layer = f"shoeFeet{cut}{suffix}"
            if cut not in OPEN:
                ankle(data["POSITION"][right], lib.garment(layer), pivot, (case, layer))
            elif cut != 188:
                gap = toes(lib, cut, layer, sizes[cut], ball, pair[faces])
                smallest = min(smallest, gap)
    closest, a, b = min((np.max(abs(silhouettes[a] - silhouettes[b])), a, b)
                        for a, b in combinations(silhouettes, 2))
    assert closest > 0.004, (body, a, b, closest)
    print(f"PASS {body} | 28 pairs at three bends, bare and socked ankles, "
          f"minimum toe cover {smallest * 1000:.2f} mm, closest outlines {a}/{b} differ by {closest * 1000:.2f} mm")


if __name__ == "__main__":
    root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ASSETS
    assert tuple(docklauf.CUTS) == tuple(PACKS["footwear-docklauf"]) == tuple(range(165, 193))
    assert len(set(docklauf.CUTS.values())) == 28
    rigs = ("male", "female")
    assert sum((root / f"footwear-docklauf-{body}.glb").stat().st_size for body in rigs) <= 18 * 2**20
    for rig in rigs:
        check(rig, root)
