"""Keep the finished cargo inside its old envelope, in contact and lit by valid maps."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ASSETS, ROOT, assemble
from export import assemble as plain
from frachtatlas import SIZE
from frachtholz import EDGES, ENDS, FACES, timber
from frachtpapier import paper
from moertelsack import DECK
from objects.geometry import surface
from objects.glb import Source
from objects.import_asset import convert
from schnittholz import BASE, SIDE

TIMBER, SACKS = "baudi_haus_holzpaket", "baudi_haus_saecke"
ENVELOPES = {
    TIMBER: ((0, .558, .0075, 2.614, 1.116, .858), (0, .55, 0, 2.608, 1.1, .862), (3000, 158, 48)),
    SACKS: ((0, .513, 0, 1.2, 1.026, .8), (0, .5125, 0, 1.2, 1.025, .8), (3500, 212, 24)),
}
LOADS = 1.1155


def triangles(name, lod):
    """Corners and texture coordinates of the installed model in game axes, +Y up."""
    glb = Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())
    part, = glb.doc["meshes"][lod]["primitives"]
    points, indices = surface(glb, part)
    faces = np.array(indices).reshape(-1, 3)
    uv = np.array(glb.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0"))
    return np.array(points)[faces], uv[faces]


def planes(corners, sign, least=.05):
    """Heights of level surfaces that face up or down and measure more than the least area."""
    normal = np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0])
    level = normal[:, 1]*sign > .999*np.linalg.norm(normal, axis=1)
    heights, index = np.unique(corners[level, 0, 1].round(5), return_inverse=True)
    return heights[np.bincount(index.ravel(), np.abs(normal[level, 1])/2) > least]


def covered(flat, point):
    """Whether any triangle hides this point in a straight side view."""
    a, b, c = flat.transpose(1, 0, 2)
    u, v, w = (np.cross(np.pad(q-p, ((0, 0), (0, 1))), np.append(point, 0) - np.pad(p, ((0, 0), (0, 1))))[:, 2]
               for p, q in ((a, b), (b, c), (c, a)))
    return bool((((u > 0) & (v > 0) & (w > 0)) | ((u < 0) & (v < 0) & (w < 0))).any())


class Cargo(unittest.TestCase):
    def test_envelope(self):
        for name, (bounds, box, limits) in ENVELOPES.items():
            with self.subTest(asset=name):
                asset = convert(assemble(ASSETS[name]))
                for key, value in zip("xyzwhd", bounds):
                    self.assertAlmostEqual(asset.bounds[key], value, places=6)
                collider, = asset.colliders
                for key, value in zip("xyzwhd", box):
                    self.assertAlmostEqual(collider[key], value, places=6)
                for level, limit in zip(asset.levels, limits):
                    self.assertEqual(level["batches"], 1)
                    self.assertLessEqual(level["triangles"], limit)

    def test_layers_touch(self):
        """Each load-bearing underside meets a surface of the same height."""
        for name, start, layers in ((TIMBER, BASE, 21), (SACKS, DECK, 7)):
            with self.subTest(asset=name):
                corners, _ = triangles(name, 0)
                under, over = planes(corners, -1), planes(corners, 1)
                under = under[under > start - .0001]
                self.assertEqual(len(under), layers)
                for height in under:
                    self.assertLess(np.abs(over - height).min(), .00002)

    def test_double_stack(self):
        """At the mill the second bundle stands on boards of this height, clear of the straps below."""
        for lod in range(3):
            corners, _ = triangles(TIMBER, lod)
            self.assertAlmostEqual(planes(corners, 1, 1).max(), LOADS, places=6)
            self.assertEqual(corners[..., 1].min(), 0)
            across = np.abs(corners[..., 0])
            outer = (corners[..., 1].min(1) < BASE/2) & (across.min(1) > .2)
            straps = corners[..., 1].min(1) > LOADS + .0001
            if straps.any():
                self.assertGreater(across[outer].min() - across[straps].max(), .02)

    def test_fork_openings(self):
        """Near and at medium distance the pallet is open from all four sides above its runners."""
        for lod in (0, 1):
            corners, _ = triangles(SACKS, lod)
            for axis, across, runner in ((0, .26, True), (2, .165, False)):
                flat = corners[..., (axis, 1)]
                for side in (-1, 1):
                    with self.subTest(lod=lod, axis=axis, side=side):
                        self.assertFalse(covered(flat, (side*across, .061)))
                        self.assertTrue(covered(flat, (side*across, .134)))
                        self.assertEqual(covered(flat, (side*across, .011)), runner)

    def test_blocks_from_all_around(self):
        """On a shelf at eye level the blocks of the medium model hide the same gaps as the near ones."""
        across = np.linspace(-.7, .7, 113)
        near, medium = (triangles(SACKS, lod)[0] for lod in (0, 1))
        differs = []
        for turn in np.radians(np.arange(0, 360, 15)):
            views = []
            for corners in (near, medium):
                normal = np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0])
                seen = corners[normal @ (np.sin(turn), 0, np.cos(turn)) > 1e-9]
                flat = np.stack((seen @ (np.cos(turn), 0, -np.sin(turn)), seen[..., 1]), axis=-1)
                views.append([covered(flat, (at, .061)) for at in across])
            differs.append(np.not_equal(*views).mean())
        self.assertLess(np.mean(differs), .12)
        self.assertLess(max(differs), .3)

    def test_grain_direction(self):
        """Growth rings belong on the sawn ends, long fibres on edges and faces."""
        corners, uv = triangles(TIMBER, 0)
        normal = np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0])
        area = np.linalg.norm(normal, axis=1)/2
        axis = np.abs(normal)/(2*area[:, None])
        height = corners[..., 1]
        inside = (height.min(1) > BASE - .0001) & (height.max(1) > BASE + .001)
        inside &= np.abs(corners[..., 2]).max(1) < SIDE + .0001
        row = uv[..., 1].mean(1)*SIZE
        ends = inside & (axis[:, 0] > .999) & (np.abs(corners[:, 0, 0]) > 1.2)
        self.assertGreater(ends.sum(), 900)
        self.assertTrue(np.all(row[ends] < ENDS.y + ENDS.h))
        long = inside & (area > .02)
        self.assertGreater(long.sum(), 300)
        self.assertTrue(np.all((row[long] >= EDGES.y) & (row[long] <= FACES.y + FACES.h)))

    def test_maps(self):
        """Blue stays positive in tangent space. Only fittings are metal, and nothing is glossy."""
        for name in ENVELOPES:
            with self.subTest(asset=name):
                glb = Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())
                material, = glb.doc["materials"]

                def pixels(info):
                    source = glb.doc["textures"][info["index"]]["source"]
                    return np.asarray(Image.open(BytesIO(glb.view(glb.doc["images"][source]["bufferView"]))))/255

                self.assertGreater(pixels(material["normalTexture"])[..., 2].min(), .6)
                finish = pixels(material["pbrMetallicRoughness"]["metallicRoughnessTexture"])
                self.assertGreater(finish[..., 1].min(), .4)
                self.assertLess((finish[..., 2] > 0).mean(), .01)

    def test_repeatable_and_isolated(self):
        for name in ENVELOPES:
            first = assemble(ASSETS[name])
            timber.cache_clear()
            paper.cache_clear()
            self.assertEqual(first, assemble(ASSETS[name]), name)
        for name in ASSETS.keys() - ENVELOPES.keys():
            self.assertEqual(assemble(ASSETS[name]), plain(ASSETS[name]), name)


if __name__ == "__main__":
    unittest.main()
