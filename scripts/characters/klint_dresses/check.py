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


class Fitting:
    """Hold the skin, the inner shorts and the legs that every dress of one rig hangs over. Adapt rounds the shared
    skin like the library under test."""

    def __init__(self, body, adapt=lambda part: part):
        self.body, base = body, Library(body)
        self.joints, self.bind = base.joints, base.bind
        self.head = adapt(Part(base, "skin"))
        lower = Library("dresses-" + body)
        self.shorts, legs = (Part(lower, name) for name in ("danceShorts", "dressLegs"))
        self.lining = np.vstack([part.points[part.faces] for part in (self.shorts, legs)])
        self.hip, self.knee = (-base.bind[base.joints.index(joint), 13] for joint in ("thigh_r", "calf_r"))
        layers = Library("layers-" + body)
        self.edge = border(*(adapt(Part(layers, name)) for name in ("sportSkin", "sport")))

    def try_on(self, lib, index, pattern):
        """Weld matching skin, probe the underlayer, bend the cut into a seated pose and return its hem."""
        name, skin = f"dress{index}", f"dressTrim{index}"
        cloth, trim = Part(lib, name), Part(lib, skin)
        assert cloth.texture == "fabrics.png" and trim.texture == f"layers-{self.body}11.jpg"
        assert np.allclose(cloth.uv, [-self.hip, -self.knee]) and joined(self.head, trim) == 85
        trim.check_atlas()
        shapes(lib, name, cloth)
        shapes(lib, skin, trim)
        normals = attribute(lib, name, "NORMAL", 3)
        assert np.allclose(np.linalg.norm(normals, axis=1), 1)
        role = attribute(lib, name, "TEXCOORD_1", 2)[:, 0]
        assert not np.ptp(role[cloth.faces], axis=1).any()
        hem = cloth.points[role == 7]
        edge = hem[:, 1].max()
        triangles = cloth.points[cloth.faces]
        hangs(triangles, self.lining, edge, self.hip, (self.body, name))
        if edge < self.knee:
            falls(triangles, edge, (self.body, name))
        points, faces, rim = envelope((cloth, trim))
        tucked(lib, trim, pattern)
        arm = sleeve(lib, name, cloth, pattern)
        assert dress_hem(border(cloth, trim), self.edge, rim, self.hip, arm), (self.body, name)
        poses(lib, np.vstack((points, self.shorts.keys)), np.vstack((faces, self.shorts.faces + len(points))))
        return hem.tobytes()


def check(body):
    fitting = Fitting(body)
    seen = set()
    for group in range(1, 11):
        lib = Library(f"dresses-klint-{group}-{body}")
        assert fitting.joints == lib.joints and np.array_equal(fitting.bind, lib.bind)
        layouts(lib)
        assert len(lib.meshes) == 12
        first = 59 + 6 * (group - 1)
        for index in range(first, first + 6):
            hem = fitting.try_on(lib, index, PATTERNS[index])
            assert hem not in seen, (body, index)
            seen.add(hem)
    print(f"PASS {body} | {len(seen)} distinct hems, seams, 63 body shapes, standing and seated", flush=True)


if __name__ == "__main__":
    for body in ("male", "female"):
        check(body)
