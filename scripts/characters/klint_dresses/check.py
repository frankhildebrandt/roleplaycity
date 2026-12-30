"""Check both shipped Klint dress rigs without the game or MakeHuman source data."""

from pathlib import Path
import sys

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))

from cloth_edges import dress_hem
from costumes_fit import envelope, layouts, poses
from dress_sleeves import sleeve, tucked
from drape_fit import attribute, falls, hangs
from klint_dresses.patterns import PATTERNS
from tattoo_layers import Part, joined
from underwear_assets import border, shapes
from wardrobe_assets import Library


def check(body):
    """Weld matching skin, probe the underlayer, and bend each shape into a seated pose."""
    base = Library(body)
    head = Part(base, "skin")
    lower = Library("dresses-" + body)
    shorts, legs = (Part(lower, name) for name in ("danceShorts", "dressLegs"))
    lining = np.vstack([part.points[part.faces] for part in (shorts, legs)])
    hip, knee = (-base.bind[base.joints.index(joint), 13] for joint in ("thigh_r", "calf_r"))
    layers = Library("layers-" + body)
    body_edge = border(Part(layers, "sportSkin"), Part(layers, "sport"))
    seen = set()
    for group in range(1, 11):
        lib = Library(f"dresses-klint-{group}-{body}")
        assert base.joints == lib.joints and np.array_equal(base.bind, lib.bind)
        layouts(lib)
        assert len(lib.meshes) == 12
        first = 59 + 6 * (group - 1)
        for index in range(first, first + 6):
            name, skin = f"dress{index}", f"dressTrim{index}"
            cloth, trim = Part(lib, name), Part(lib, skin)
            assert cloth.texture == "fabrics.png" and trim.texture == f"layers-{body}11.jpg"
            assert np.allclose(cloth.uv, [-hip, -knee]) and joined(head, trim) == 85
            trim.check_atlas()
            shapes(lib, name, cloth)
            shapes(lib, skin, trim)
            normals = attribute(lib, name, "NORMAL", 3)
            assert np.allclose(np.linalg.norm(normals, axis=1), 1)
            role = attribute(lib, name, "TEXCOORD_1", 2)[:, 0]
            assert not np.ptp(role[cloth.faces], axis=1).any()
            hem = cloth.points[role == 7]
            assert hem.tobytes() not in seen, (body, name)
            seen.add(hem.tobytes())
            edge = hem[:, 1].max()
            triangles = cloth.points[cloth.faces]
            hangs(triangles, lining, edge, hip, (body, name))
            if edge < knee:
                falls(triangles, edge, (body, name))
            points, faces, rim = envelope((cloth, trim))
            tucked(lib, trim, PATTERNS[index])
            arm = sleeve(lib, name, cloth, PATTERNS[index])
            assert dress_hem(border(cloth, trim), body_edge, rim, hip, arm), (body, name)
            poses(lib, np.vstack((points, shorts.keys)), np.vstack((faces, shorts.faces + len(points))))
    print(f"PASS {body} | {len(seen)} distinct hems, seams, 63 body shapes, standing and seated", flush=True)


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
