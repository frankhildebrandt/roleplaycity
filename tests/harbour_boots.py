"""Check both baked boot libraries. Pass their file prefix without -male.glb or -female.glb."""

import argparse
from pathlib import Path

import numpy as np

from footwear_clearance import covered
from footwear_fit import read
from stockings_fit import seam, shape
from underwear_assets import SHAPES
from wardrobe_assets import Library


# Last heights in millimetres just below the lowest notch of each opening.
LIMITS = {48: 330, 49: 260, 50: 395, 51: 310, 52: 440, 53: 330, 54: 445, 55: 340, 56: 420, 57: 275}


def check(prefix, body):
    """Test the sock and full calf inside each boot, then both inside the tightest hem."""
    lib = Library(f"{prefix}-{body}")
    layers = Library("layers-" + body)
    legs = layers.garment("legs")
    tights = Library("bottoms-" + body).garment("bottom5")
    knee = -lib.bind[lib.joints.index("calf_r"), 13]
    origin = -lib.bind[lib.joints.index("foot_r"), 12:15].copy()
    origin[1] = 0
    origin[2] += 0.009
    scale = 0.001 if body == "male" else 0.000903
    hem = np.arange(tights[0][:, 1].min() + 0.004, 0.19, 0.004)

    pairs = {}
    for cut, limit in LIMITS.items():
        name = f"shoeFeet{cut}"
        seam(layers, "legs", lib, name)
        sock = lib.garment(name + "Sock")
        data, faces, offsets = read(lib, f"shoe{cut}")
        boot = data["POSITION"], faces, offsets
        assert limit * scale < boot[0][:, 1].max() < knee, (body, cut)
        assert (boot[0] + offsets["tucked"])[:, 1].max() <= 0.191, (body, cut)
        pairs[cut] = boot, sock, np.arange(152, limit, 8) * scale

    for build, fitness in SHAPES:
        def right(item, tucked=False):
            """Keep the ankle and calf triangles on the right side of the rig."""
            points = shape(item, build, fitness)
            if tucked:
                points += item[2]["tucked"]
            triangles = points[item[1]]
            y = triangles[:, :, 1]
            use = (triangles[:, 0, 0] > 0) & (y.max(axis=1) > 0.125) & (y.min(axis=1) < knee)
            return triangles[use] - origin

        leg, trousers = right(legs), right(tights)
        for cut, (boot, sock, heights) in pairs.items():
            case = body, cut, build, fitness
            covered(right(boot), np.vstack((right(sock), leg)), heights, ("calf", case))
            covered(trousers, np.vstack((right(boot, True), right(sock, True))), hem, ("hem", case))
    print(f"PASS {body} | {len(LIMITS)} boots, {len(SHAPES)} shapes, seams, calf and trouser clearance")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prefix", type=Path)
    args = parser.parse_args()
    for rig in ("male", "female"):
        check(args.prefix.resolve(), rig)
