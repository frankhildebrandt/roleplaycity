"""Check the toe caps and the cropped ankle edges of the Fleetleder library in stance."""

import sys

import numpy as np

from footwear_fit import heel_contact, read
from footwear_pose import profiles, standing
from stockings_fit import seam
from tattoo_layers import at_origin
from wardrobe_assets import ASSETS, Library

sys.path.insert(0, str(ASSETS.parents[1] / "scripts/characters"))
from footwear import salon
from layers_mesh import boundary


def clearance(points, triangles):
    """Cast parallel rays toward +Y and measure how far each sample sits inside the upper."""
    low, high = triangles[:, :, ::2].min(axis=1), triangles[:, :, ::2].max(axis=1)
    sample = points[:, None, ::2]
    i, j = np.where(((sample >= low) & (sample <= high)).all(axis=2))
    hit, weights = at_origin(triangles[j, :, ::2] - sample[i])
    levels = np.full(len(points), -np.inf)
    np.maximum.at(levels, i[hit], (weights * triangles[j[hit], :, 1]).sum(axis=1))
    return levels - points[:, 1]


def check(body, directory=ASSETS):
    """Test both foot layers against the exported uppers after applying the real shoe pitch."""
    lib = Library(directory.resolve() / f"footwear-salon-{body}")
    layers, sizes = Library("layers-" + body), profiles(body)
    assert tuple(salon.CUTS) == tuple(range(116, 132))
    assert np.array_equal(lib.bind, layers.bind) and lib.joints == layers.joints
    front_view = np.array([[1, 0, 0], [0, 1, 1], [0, -1, 1]]) / [1, np.sqrt(2), np.sqrt(2)]
    smallest = np.inf
    for cut in salon.CUTS:
        name, foot = f"shoe{cut}", f"shoeFeet{cut}"
        profile = sizes[cut]
        seam(layers, "legs", lib, foot)
        _, faces, _ = read(lib, name)
        pair, ankle, ball = standing(lib, name, profile)
        triangles = pair[faces]
        left, right = np.split(pair, 2)
        assert np.allclose(left * [-1, 1, 1], right), name
        for layer in (foot, foot + "Sock"):
            _, faces, _ = read(lib, layer)
            skin, _, _ = standing(lib, layer, profile)
            if cut in salon.OPEN:
                for sign in (-1, 1):
                    heel_contact(triangles, skin, ankle, sign)
                start = ball[2] - 0.023
                toes = skin[(skin[:, 1] > profile[3] + 0.005) & (skin[:, 2] < start)]
                cap = triangles[triangles[:, :, 2].min(axis=1) < start]
                gap = clearance(toes, cap)
                smallest = min(smallest, gap.min(initial=np.inf))
            else:
                points, weld = np.unique(skin, axis=0, return_inverse=True)
                ring = points[np.unique(boundary(weld[faces]))]
                edge = ring[(ring[:, 1] < 0.15) & (ring[:, 2] < ankle[2] - 0.015)]
                gap = clearance(edge @ front_view, triangles @ front_view)
            assert len(gap) and gap.min() > 0.001, (body, layer, gap)
    print(f"PASS {body} | 16 flats, bare and socked ankles, minimum toe cover {smallest * 1000:.2f} mm")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
