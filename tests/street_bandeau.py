"""Verify the standalone mini on both shipped rigs and their standard dance shorts."""

import numpy as np

from costumes_fit import envelope, layouts, poses
from dress_details import details
from stockings_fit import shape
from tattoo_layers import Part, joined
from underwear_assets import border
from wardrobe_assets import ASSETS, Library


def section(points, faces, height):
    """Intersect every crossing edge with a horizontal plane through the thigh."""
    triangles = points[faces]
    above = triangles[:, :, 1] >= height
    cross = above != np.roll(above, 1, axis=1)
    a, b = triangles[cross], np.roll(triangles, 1, axis=1)[cross]
    t = (height - a[:, 1]) / (b[:, 1] - a[:, 1])
    return (a + t[:, None] * (b - a))[:, [0, 2]]


def clearance(library, standard, hip):
    """Check the skirt surrounds the shorts and both legs from the turned hem to the hip."""
    dress = library.garment("dressBandeau")
    legs, shorts = (standard.garment(name) for name in ("dressLegs", "danceShorts"))
    faces = np.vstack((legs[1], shorts[1] + len(legs[0])))
    angles = np.arange(96) * np.pi / 48
    directions = np.stack((np.cos(angles), np.sin(angles)))
    for build in (-1, 0, 1):
        for fitness in (-1, 0, 1):
            outer = shape(dress, build, fitness)
            inner = np.vstack([shape(part, build, fitness) for part in (legs, shorts)])
            for h in np.arange(outer[:, 1].min() + 0.005, hip, 0.010):
                cloth = section(outer, dress[1], h) @ directions
                leg = section(inner, faces, h) @ directions
                assert (cloth.max(axis=0) > leg.max(axis=0) + 0.002).all(), (build, fitness, h)


def waistline(library, dress):
    """Keep the change of panel density from leaving a horizontal shadow under the print."""
    waist = -library.bind[library.joints.index("spine_02"), 13]
    attrs = library.meshes["dressBandeau"]["primitives"][0]["attributes"]
    ny = library.read(attrs["NORMAL"]).reshape(-1, 3)[:, 1]
    x, y, z = dress.points.T
    a, b = dress.faces.ravel(), np.roll(dress.faces, 1, axis=1).ravel()
    seam = (abs(y[a] - waist) < 1e-5) & (y[b] > waist + 0.0001)
    front = seam & (abs(x[a]) < 0.075) & (z[a] < -0.040)
    turn = abs(ny[a] - ny[b])
    assert turn[front].max() < 0.15 and turn[seam].max() < 0.25


def check(body):
    name = "street-bandeau-" + body
    assert (ASSETS / f"{name}.glb").stat().st_size < 0.6 * 2**20
    library, standard = Library(name), Library("dresses-" + body)
    layouts(library)
    assert library.joints == standard.joints and np.array_equal(library.bind, standard.bind)
    assert set(library.meshes) == {"dressBandeau", "dressTrimBandeau"}
    dress, trim = Part(library, "dressBandeau"), Part(library, "dressTrimBandeau")
    assert details(library, "Bandeau", dress) == {0, 2, 7}
    trim.check_atlas()
    assert joined(trim, Part(Library(body), "skin")) == 85
    assert trim.texture == f"layers-{body}11.jpg"
    dress.check_shapes()
    trim.check_shapes()
    waistline(library, dress)
    shoulder = -library.bind[library.joints.index("upperarm_r"), 13]
    hip = -library.bind[library.joints.index("thigh_r"), 13]
    seam = np.array(list(set(map(tuple, dress.keys)) & set(map(tuple, trim.keys))))
    front = seam[(abs(seam[:, 0]) < 0.090) & (seam[:, 2] < -0.075)]
    assert np.ptp(front[:, 0]) > 0.14 and np.allclose(front[:, 1], shoulder - 0.076, atol=0.001)
    assert dress.points[:, 1].max() < shoulder - 0.075
    vertices, faces, rim = envelope((dress, trim))
    assert len(border(dress, trim)) == len(rim) == 82 + 90
    hem = rim[rim[:, 1] < hip]
    assert len(hem) == 90 and np.allclose(hem[:, 1], 0.758 * hip, atol=0.004)
    shorts = Part(standard, "danceShorts")
    assert hem[:, 1].max() < shorts.points[:, 1].min() - 0.020
    poses(library, np.vstack((vertices, shorts.keys)), np.vstack((faces, shorts.faces + len(vertices))))
    clearance(library, standard, hip)
    print(f"PASS {body} | 63 shapes, straight front, open hem, leg clearance, seated coverage")


if __name__ == "__main__":
    check("male")
    check("female")
