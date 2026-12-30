"""Verify the fitted briefs in both shipped libraries without access to the drafting data."""

import numpy as np

from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import connected_components

from tattoo_layers import Part, joined
from underwear_assets import border, material, shapes
from underwear_cuts import covers
from wardrobe_assets import Library
from dresses.shell import loops
from layers_mesh import boundary


CUTS = (*range(22, 33), *range(117, 123))
PIECES = ("briefs", "waist", "legs")


def elastics(faces, size):
    """Split the closed elastics from the cloth and return the faces of the cloth and the number of elastics."""
    a, b = faces.ravel(), np.roll(faces, -1, axis=1).ravel()
    _, part = connected_components(csr_matrix((np.ones(len(a)), (a, b)), shape=(size, size)), directed=False)
    open_parts = np.unique(part[boundary(faces)])
    cloth = np.isin(part[faces[:, 0]], open_parts)
    return faces[cloth], len(np.unique(part[faces[~cloth, 0]]))


def facing(cloth):
    """Pair each inner edge vertex with its outer twin by weights and body morphs. Each opening has one elastic."""
    keys, weld = np.unique(cloth.keys, axis=0, return_inverse=True)
    faces, count = elastics(weld[cloth.faces], len(keys))
    edges = boundary(faces)
    assert count == len(list(loops(faces))) >= 3
    used, faces = np.unique(faces, return_inverse=True)
    keys, rim = keys[used], np.searchsorted(used, edges[:, 0])
    _, pair, count = np.unique(keys[:, 3:], axis=0, return_inverse=True, return_counts=True)
    assert (count[pair[rim]] == 2).all() and len(np.unique(pair[rim])) == len(rim)
    sides = np.flatnonzero(np.isin(pair, pair[rim]))
    points = keys[sides[np.argsort(pair[sides])], :3]
    thickness = np.linalg.norm(points[::2] - points[1::2], axis=1)
    assert thickness.min() > 0 and 0.00064 < thickness.max() < 0.000651


def panels(cloth, hip, cut):
    """Check front coverage, rear panels, narrow stems and the openings between split bands."""
    def covered(x, y, back=False):
        return covers(cloth, x / 1000, hip + y / 1000, back=back)

    for level in (-85, -65, -40, 0, 20):
        assert all(covered(x, level) for x in (-40, 0, 40)), (cut, level)
        assert covered(0, level, True), (cut, level)
    for side in (-1, 1):
        assert covered(side * 26, 0, True) == (cut not in range(26, 30))
        if cut in range(26, 30):
            assert covered(side * 4, -40, True) and not covered(side * 9, -40, True)
        if cut in (25, 29):
            heights = (63, 80, 95) if cut == 25 else (57, 67, 78)
            for back in (False, True):
                assert [covered(side * 130, h, back) for h in heights] == [True, False, True]
    holes = {117: (95, 62, False), 119: (135, 76, False), 120: (90, 68, False), 121: (0, 70, True)}
    if cut in holes:
        x, y, back = holes[cut]
        assert not covered(x, y, back) and not covered(-x, y, back), cut
    if cut == 118:
        assert covered(110, 90) and not covered(-110, 90)
    return tuple(covered(x, y, back) for back in (False, True)
                 for x in (0, 20, 50, 80, 115, 130) for y in (-40, 0, 45, 60, 75, 90, 105))


def check(body):
    base = Library("underwear-" + body)
    library = Library("underwear-briefs-" + body)
    layers = Library("layers-" + body)
    assert library.joints == base.joints and np.array_equal(library.bind, base.bind)
    assert set(library.meshes) == {slot + str(i) for slot in PIECES for i in CUTS}
    hip = -library.bind[library.joints.index("pelvis"), 13]
    feet = [Part(layers, name) for name in ("feet", "ankles")]
    original = [Part(base, slot + "5") for slot in PIECES]
    for slot, part in zip(PIECES, original):
        shapes(base, slot + "5", part)
    outline = border(*original, fitted=True)
    assert len(outline) == 98
    silhouettes = set()
    for cut in CUTS:
        names = [slot + str(cut) for slot in PIECES]
        parts = [Part(library, name) for name in names]
        for name, part in zip(names, parts):
            roles = material(library, name, part, body)
            if roles:
                assert (3 in roles) == (cut in (24, 28, 30))
            shapes(library, name, part)
        cloth, waist, legs = parts
        assert border(*parts, fitted=True) == outline, cut
        assert not joined(waist, legs) and all(joined(legs, foot) == 42 for foot in feet)
        facing(cloth)
        silhouettes.add(panels(cloth, hip, cut))
    assert len(silhouettes) == len(CUTS)
    print(f"PASS {body} | {len(CUTS)} distinct silhouettes, 63 shapes, closed seams and submillimetre bindings")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
