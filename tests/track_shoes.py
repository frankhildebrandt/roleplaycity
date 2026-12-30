"""Check the sports silhouettes, concealed ankle seams and tucked trainers in both GLBs."""

from itertools import combinations
from pathlib import Path
import sys

import numpy as np

from footwear_clearance import covered
from footwear_fit import read
from stockings_fit import shape
from tattoo_layers import at_origin
from underwear_assets import SHAPES
from wardrobe_assets import ASSETS, Library
from layers_mesh import boundary


def outline(points):
    """Measure the right shoe from the side and above, ignoring trim colours and topology."""
    angles = np.deg2rad(np.arange(0, 360, 10))
    directions = np.array([np.sin(angles), np.cos(angles)])
    points = points[points[:, 0] > 0]
    return np.concatenate([(view @ directions).max(axis=0) for view in (points[:, 1:], points[:, ::2])])


def ankle(shoe, insert, pivot, case):
    """Cast a horizontal ray outward at every cut edge of the bare or socked ankle."""
    points, faces, _ = insert
    skin, weld = np.unique(points, axis=0, return_inverse=True)
    edges = skin[np.unique(boundary(weld.reshape(-1)[faces]))]
    lower = edges[(edges[:, 0] > 0) & (edges[:, 1] < 0.16)]
    assert len(lower), case
    for vertex in lower:
        x, _, z = vertex - pivot
        local = shoe - vertex
        hits, weights = at_origin(local @ np.array([[-z, 0], [0, 1], [x, 0]]))
        reach = (local[hits] @ (x, 0, z) * weights).sum(axis=1)
        assert np.any(reach > 0), (case, vertex)


def clearance(trousers, shoe, sock, pivot, case, shapes):
    """Keep tongues, heel pulls and shafts beneath each long hem when tucked, above its slanted edge."""
    origin = np.array([pivot[0], 0, pivot[2] + 0.009])
    heights = np.arange(trousers[0][:, 1].min() + 0.006, 0.19, 0.004)
    for build, fitness in shapes:
        def shin(item, tucked=False):
            points = shape(item, build, fitness)
            if tucked:
                points += item[2].get("tucked", 0)
            faces = item[1]
            y = points[faces, 1]
            use = (points[faces[:, 0], 0] > 0) & (y.max(axis=1) > heights[0]) & (y.min(axis=1) < heights[-1])
            return points[faces[use]] - origin

        tucked = np.vstack((shin(shoe, True), shin(sock, True)))
        covered(shin(trousers), tucked, heights, (case, build, fitness))


def check(body, directory=ASSETS):
    lib = Library(directory.resolve() / f"footwear-track-{body}")
    bottoms = Library("bottoms-" + body)
    hems = {
        5: bottoms.garment("bottom5"),
        12: bottoms.garment("bottom12"),
        49: Library("bottoms-extra-" + body).garment("bottom49"),
        57: Library("bottoms-night-" + body).garment("bottom57"),
    }
    pivot = -lib.bind[lib.joints.index("foot_r"), 12:15]
    silhouettes = {}
    for cut in range(98, 116):
        data, faces, offsets = read(lib, f"shoe{cut}")
        points = data["POSITION"]
        silhouettes[cut] = outline(points)
        triangles = points[faces[points[faces[:, 0], 0] > 0]]
        feet = f"shoeFeet{cut}"
        sock = lib.garment(feet + "Sock")
        ankle(triangles, lib.garment(feet), pivot, (body, cut, "skin"))
        ankle(triangles, sock, pivot, (body, cut, "sock"))
        for hem, trousers in hems.items():
            sizes = SHAPES if hem == 5 else ((0, 0),)
            clearance(trousers, (points, faces, offsets), sock, pivot, (body, cut, hem), sizes)
    for a, b in combinations(silhouettes, 2):
        difference = np.max(abs(silhouettes[a] - silhouettes[b]))
        assert difference > 0.004, (body, a, b, difference)
    print(f"PASS {body} | {len(silhouettes)} sports cuts, bare and socked ankles, "
          f"{len(hems)} trouser hems and {len(SHAPES)} calf shapes")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig, Path(sys.argv[1]) if len(sys.argv) > 1 else ASSETS)
