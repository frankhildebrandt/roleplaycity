"""Check offline that dresses clear the legs, long hems fall evenly and trim lies flat."""

import numpy as np

from tattoo_layers import Part, at_origin
from underwear_waist import section
from wardrobe_assets import Library

NIGHTLIFE = {25, *range(38, 48)}
BRIDAL = {*range(26, 38), *range(48, 56)}
SLEEVELESS = (5, 7, 9, 12, 15, 20, 21, 23)
CLOTH, PIPING, METAL, LIP = 0, (1, 2), 4, 7
ANGLE = np.linspace(0, 2 * np.pi, 48, endpoint=False)
AXES = np.column_stack((np.sin(ANGLE), np.cos(ANGLE)))


def family(cut):
    if cut == 56:
        return "dresses-trade"
    return "nightlife" if cut in NIGHTLIFE else "bridal" if cut in BRIDAL else "dresses"


def attribute(library, name, key, width):
    return library.read(library.meshes[name]["primitives"][0]["attributes"][key]).reshape(-1, width)


def reach(triangles, height):
    """Furthest extent of a horizontal cut in 48 directions."""
    return (section(triangles, height)[:, [0, 2]] @ AXES.T).max(axis=0)


def hangs(triangles, legs, edge, hip, name):
    """The standing contour lies inside the cloth, from the seat to just above the open hem."""
    for height in np.arange(max(edge, legs[:, :, 1].min()) + 0.075, hip - 0.06, 0.02):
        gap = reach(triangles, height) - reach(legs, height)
        assert gap.min() > -0.003, (name, "leg outside the cloth", round(height, 3), gap.min())


def falls(triangles, edge, name):
    """A long skirt may trail behind, but must not stand deeper than it is wide."""
    points = section(triangles, edge + 0.015)
    width, _, depth = np.ptp(points, axis=0)
    assert depth < 1.1 * width, (name, "deeper than wide", depth / width)


def laced(library):
    """Eyelets press onto the sloping front panel of the laced skirt instead of standing on stalks."""
    part = Part(library, "skirt8")
    role = attribute(library, "skirt8", "TEXCOORD_1", 2)[:, 0]
    triangles = part.points[part.faces[role[part.faces[:, 0]] == CLOTH]]
    metal = part.points[role == METAL]
    assert len(metal) > 300
    for point in metal:
        hit, weights = at_origin(triangles[:, :, :2] - point[:2])
        front = (triangles[hit, :, 2] * weights).sum(axis=1).min()
        assert -0.005 < point[2] - front < 0.001, ("Eyelet off the panel", front - point[2])


def piped(library, cut):
    """The edging at the straps and neckline of a sleeveless dress stays within 3 mm of the cloth."""
    name = f"dress{cut}"
    dress, skin = Part(library, name), Part(library, f"dressTrim{cut}")
    seam = set(map(tuple, skin.keys))
    role = attribute(library, name, "TEXCOORD_1", 2)[:, 0]
    normals = attribute(library, name, "NORMAL", 3)
    edge = np.array([r == CLOTH and tuple(key) in seam for r, key in zip(role, dress.keys)])
    piping = dress.points[np.isin(role, PIPING)]
    assert np.count_nonzero(edge) > 100
    for point, normal in zip(dress.points[edge], normals[edge]):
        near = piping[np.linalg.norm(piping - point, axis=1) < 0.006] - point
        assert len(near) and (near @ normal).max() < 0.003, (name, "thick edge", (near @ normal).max())


def check(body):
    libraries = {key: Library(f"{key}-{body}") for key in ("dresses", "nightlife", "bridal", "skirts", "dresses-trade")}
    bind = libraries["dresses"].bind
    hip, knee = (-bind[libraries["dresses"].joints.index(joint), 13] for joint in ("thigh_r", "calf_r"))
    lining = [Part(libraries["dresses"], name) for name in ("danceShorts", "dressLegs")]
    legs = np.vstack([part.points[part.faces] for part in lining])
    garments = [(family(i), f"dress{i}") for i in range(2, 57)] + [("skirts", f"skirt{i}") for i in range(2, 22)]
    for key, name in garments:
        cloth = Part(libraries[key], name)
        role = attribute(libraries[key], name, "TEXCOORD_1", 2)[:, 0]
        triangles, edge = cloth.points[cloth.faces], cloth.points[role == LIP, 1].max()
        if key != "skirts":
            hangs(triangles, legs, edge, hip, (body, name))
        if edge < knee:
            falls(triangles, edge, (body, name))
    laced(libraries["skirts"])
    for cut in SLEEVELESS:
        piped(libraries["dresses"], cut)
    print(f"PASS {body} | {len(garments)} garments clear the legs, fall evenly and carry flat trim")


if __name__ == "__main__":
    for rig in ("male", "female"):
        check(rig)
