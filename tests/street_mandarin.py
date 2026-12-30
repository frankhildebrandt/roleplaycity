"""Verify the slouched pullover and its halter on both shipped rigs."""

import numpy as np

from street_bandeau import section
from stockings_fit import shape
from tattoo_layers import Part, joined
from underwear_assets import border
from wardrobe_assets import ASSETS, Library


def rims(part):
    """Split the free edges of the garment into closed loops."""
    following = dict(border(part))
    while following:
        point = next(iter(following))
        loop = []
        while point in following:
            loop.append(point)
            point = following.pop(point)
        assert point == loop[0], "Open or branching edge"
        yield np.array(loop)


def openings(part, shoulder, hip):
    """Require a single hem, one opening per cuff and a slanted collar, all without a lid."""
    loops = list(rims(part))
    hem = [p for p in loops if p[:, 1].max() < hip]
    cuffs = [p for p in loops if abs(p[:, 0]).min() > 0.24 and np.ptp(p[:, 0]) < 0.2 and p[:, 1].max() < shoulder - 0.2]
    collar = [p for p in loops if np.ptp(p[:, 0]) > 0.33 and p[:, 1].min() > hip]
    assert (len(hem), len(cuffs), len(collar)) == (1, 2, 1)
    assert len(hem[0]) == 100
    left, right = (collar[0][collar[0][:, 0] * side > 0.07] for side in (-1, 1))
    assert left[:, 1].max() > shoulder + 0.03 and right[:, 1].max() < shoulder - 0.06
    return hem[0]


def clearance(library, standard, hip):
    """Keep the ribbed hem outside the legs and shorts for every body shape."""
    dress = library.garment("dressMandarin")
    legs, shorts = (standard.garment(name) for name in ("dressLegs", "danceShorts"))
    faces = np.vstack((legs[1], shorts[1] + len(legs[0])))
    angles = np.arange(96) * np.pi / 48
    directions = np.stack((np.cos(angles), np.sin(angles)))
    for build in (-1, 0, 1):
        for fitness in (-1, 0, 1):
            outer = shape(dress, build, fitness)
            inner = np.vstack([shape(part, build, fitness) for part in (legs, shorts)])
            for h in np.arange(outer[:, 1].min() + 0.006, hip, 0.010):
                cloth = section(outer, dress[1], h) @ directions
                leg = section(inner, faces, h) @ directions
                assert (cloth.max(axis=0) > leg.max(axis=0) + 0.002).all(), (build, fitness, h)


def check(body):
    name = "street-mandarin-" + body
    assert (ASSETS / f"{name}.glb").stat().st_size < 3.2 * 2**20
    library, standard = Library(name), Library("dresses-" + body)
    assert library.joints == standard.joints and np.array_equal(library.bind, standard.bind)
    assert set(library.meshes) == {"dressMandarin", "dressTrimMandarin"}
    dress, trim = Part(library, "dressMandarin"), Part(library, "dressTrimMandarin")
    assert dress.texture == "fabrics.png" and np.ptp(dress.uv, axis=0).max() == 0
    attrs = library.meshes["dressMandarin"]["primitives"][0]["attributes"]
    role, support = library.read(attrs["TEXCOORD_1"]).reshape(-1, 2).T
    assert "_DRAPE" in attrs and set(role) == {0, 1, 2, 7} and not np.ptp(role[dress.faces], axis=1).any()
    trim.check_atlas()
    trim.check_shapes()
    dress.check_shapes()
    assert joined(trim, Part(Library(body), "skin")) >= 82
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    hip = -library.bind[library.joints.index("thigh_r"), 13]
    hem = openings(dress, shoulder, hip)
    assert np.allclose(support, -hip + hem[:, 1].mean() - 0.002, atol=0.001)
    clearance(library, standard, hip)
    print(f"PASS {body} | bare shoulder, open collar, cuffs and hem, 63 shapes, leg clearance")


if __name__ == "__main__":
    check("male")
    check("female")
