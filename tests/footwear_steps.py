"""Apply the engine's actual gait poses to the two exported soles of every shoe."""

from io import BytesIO
from pathlib import Path
import subprocess
import sys

import numpy as np

from footwear_fit import CUTS
from wardrobe_assets import Library


def sole(library, cut, side):
    """Fold joint weights into homogeneous vertex positions once per shoe."""
    primitive, = library.meshes[f"shoe{cut}"]["primitives"]
    attrs = primitive["attributes"]
    xyz = library.read(attrs["POSITION"]).reshape(-1, 3)
    select = (xyz[:, 0] > 0) == (side == "r")
    select &= xyz[:, 1] < 0.095
    indices = library.read(attrs["JOINTS_0"]).reshape(-1, 4)[select]
    weights = library.read(attrs["WEIGHTS_0"]).reshape(-1, 4)[select]
    joints = [library.joints.index(j + side) for j in ("calf_", "foot_", "ball_")]
    influence = np.stack([(weights * (indices == j)).sum(axis=1) for j in joints], axis=1)
    assert np.allclose(influence.sum(axis=1), 1)
    points = np.column_stack((xyz[select], np.ones(select.sum())))
    vertices = (points[:, None, :] * influence[:, :, None]).reshape(-1, 12)
    return np.unique(vertices, axis=0)


def poses(game, cut):
    """Stream one model at a time to keep the matrix working set small."""
    data = subprocess.check_output([game, "test", "footwear", "steps", str(cut)])
    assert data.endswith(b"PASS footwear\n")
    rows = np.loadtxt(BytesIO(data), comments="PASS")
    assert rows.shape == (2 * 3 * 6 * 4 * 96 * 2, 19)
    return rows


def check(game):
    rigs = [Library("footwear-" + name) for name in ("male", "female")]
    low, high, count = 0, 0, 0
    for cut in CUTS:
        rows = poses(game, cut)
        count += len(rows)
        for body, rig in enumerate(rigs, 1):
            for i, side in enumerate("lr", 1):
                vertices = sole(rig, cut, side)
                frames = rows[(rows[:, 0] == body) & (rows[:, 5] == i)]
                for batch in np.array_split(frames, 12):
                    heights = (batch[:, 7:] @ vertices.T).min(axis=1)
                    contact = batch[:, 6] == 1
                    errors = (heights < -0.0015) | (contact & (heights > 0.0055))
                    assert not errors.any(), (cut, batch[errors][0, :7], heights[errors][0])
                    low = min(low, heights.min())
                    high = max(high, heights[contact].max(initial=0))
    print(f"PASS {count} foot poses | minimum {low * 1000:.2f} mm, maximum while planted {high * 1000:.2f} mm")


if __name__ == "__main__":
    check(Path(sys.argv[1]).resolve())
