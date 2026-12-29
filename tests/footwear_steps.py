"""Apply the engine's actual gait poses to the two exported soles of every shoe."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np

from footwear_pose import PACKS, standing
from wardrobe_assets import Library


def sole(library, name, side, profile):
    """Compare the support points and fold joint weights into homogeneous vertex positions."""
    primitive, = library.meshes[name]["primitives"]
    attrs = primitive["attributes"]
    xyz = library.read(attrs["POSITION"]).reshape(-1, 3)
    planted, ankle, ball = standing(library, name, profile)
    # The sole and ankle follow the foot chain. The tall shafts also follow the thigh.
    select = ((xyz[:, 0] > 0) == (side == "r")) & (xyz[:, 1] < 0.275)
    indices = library.read(attrs["JOINTS_0"]).reshape(-1, 4)[select]
    weights = library.read(attrs["WEIGHTS_0"]).reshape(-1, 4)[select]
    joints = [library.joints.index(j + side) for j in ("calf_", "foot_", "ball_")]
    points = planted[select]
    heel = points[points[:, 1] < 1e-6, 2].max() - ankle[2]
    tread = points[points[:, 1] <= profile[2] + 1e-5]
    tip = tread[tread[:, 2].argmin()]
    assert np.allclose([heel, ball[2] - tip[2], tip[1]], profile[:3], atol=1e-5), (name, side, profile)
    influence = np.stack([(weights * (indices == j)).sum(axis=1) for j in joints], axis=1)
    assert np.allclose(influence.sum(axis=1), 1)
    points = np.column_stack((xyz[select], np.ones(len(points))))
    vertices = (points[:, None, :] * influence[:, :, None]).reshape(-1, 12)
    return np.unique(vertices, axis=0)


def poses(game, cut):
    """Stream one model at a time to keep the matrix working set small."""
    data = subprocess.check_output([game, "test", "footwear", "steps", str(cut)])
    assert data.endswith(b"PASS footwear\n")
    stream = BytesIO(data)
    profiles = np.loadtxt(stream, max_rows=2)
    rows = np.loadtxt(stream, comments="PASS")
    assert rows.shape == (2 * 3 * 6 * 4 * 96 * 2, 19)
    return profiles, rows


def models():
    """Keep only one pair of libraries in use as we walk the catalogue."""
    bodies = ("male", "female")
    yield 1, "shoes03", [Library(body) for body in bodies]
    yield 1, "footwear", [Library("layers-" + body) for body in bodies]
    for pack, cuts in PACKS.items():
        rigs = [Library(f"{pack}-{body}") for body in bodies]
        for cut in cuts:
            yield cut, f"shoe{cut}", rigs


def check(game):
    low, high, count = 0, 0, 0
    for cut, name, rigs in models():
        profiles, rows = poses(game, cut)
        count += len(rows)
        for body, rig in enumerate(rigs, 1):
            for i, side in enumerate("lr", 1):
                vertices = sole(rig, name, side, profiles[body - 1])
                frames = rows[(rows[:, 0] == body) & (rows[:, 5] == i)]
                for batch in np.array_split(frames, 12):
                    heights = (batch[:, 7:] @ vertices.T).min(axis=1)
                    contact = batch[:, 6] == 1
                    errors = (heights < -0.0015) | (contact & (heights > 0.0055))
                    assert not errors.any(), (name, batch[errors][0, :7], heights[errors][0])
                    low = min(low, heights.min())
                    high = max(high, heights[contact].max(initial=0))
    print(f"PASS {count} foot poses | minimum {low * 1000:.2f} mm, maximum while planted {high * 1000:.2f} mm")


if __name__ == "__main__":
    check(Path(sys.argv[1]).resolve())
