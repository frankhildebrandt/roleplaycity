"""Check physical contacts on the imported woodland triangles and packed texture coordinates."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from build import ROOT
from objects.geometry import surface
from objects.glb import Source


def asset(name):
    return Source((ROOT / "assets/objects" / f"wald_{name}" / "model.glb").read_bytes())


def image(model, reference):
    texture = model.element("textures", reference["index"])
    data = model.element("images", texture["source"])
    return Image.open(BytesIO(model.view(data["bufferView"])))


def levels(name):
    """Read positions, per-corner normals and atlas texels for the imported triangles."""
    model = asset(name)
    for mesh in model.doc["meshes"]:
        part, = mesh["primitives"]
        vertices, indices = surface(model, part)
        normals = np.array(model.read(part["attributes"]["NORMAL"], "NORMAL"))
        uv = np.array(model.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0"))
        material = model.element("materials", part["material"])
        colour = material["pbrMetallicRoughness"]["baseColorTexture"]
        faces = np.array(indices).reshape(-1, 3)
        with image(model, colour) as atlas:
            yield np.array(vertices)[faces], normals[faces], uv[faces]*atlas.size


class Woodland(unittest.TestCase):
    def test_surface_mapping(self):
        """Check each normal separately and measure both principal texel densities per triangle."""
        for name in ("halle", "gatter", "abscheider", "buehne", "rangbank", "leuchtfeuer"):
            for lod, (xyz, normals, texels) in enumerate(levels(name)):
                with self.subTest(model=name, lod=lod):
                    edges = np.diff(xyz, axis=1)
                    cross = np.cross(edges[:, 0], edges[:, 1])
                    self.assertTrue(((cross[:, None]*normals).sum(axis=2) > 0).all())
                    mapping = np.linalg.pinv(edges) @ np.diff(texels, axis=1)
                    major, minor = np.linalg.svd(mapping, compute_uv=False).T
                    self.assertTrue((major <= 4*minor).all())
                    if name == "abscheider":
                        self.assertGreater(minor.min(), 0)
                    if name == "halle":
                        width, height, depth = np.ptp(xyz, axis=1).T
                        roof = (depth > 17.8) & (height > .19) & (width > .04)
                        self.assertTrue((roof & (width < .1)).any())
                        self.assertTrue((roof & (width > 1)).any())
                        np.testing.assert_allclose([major[roof], minor[roof]], 80, atol=.01)

    def test_atlas_channels(self):
        """Check that the imported maps share a layout and carry real material variation."""
        for name in ("halle", "gatter", "abscheider", "rundholz", "buehne", "rangbank", "leuchtfeuer"):
            model = asset(name)
            material, = model.doc["materials"]
            pbr = material["pbrMetallicRoughness"]
            orm = pbr["metallicRoughnessTexture"]
            self.assertEqual(pbr["metallicFactor"], 1)
            self.assertEqual(orm["index"], material["occlusionTexture"]["index"])
            with image(model, pbr["baseColorTexture"]) as atlas:
                size = atlas.size
            for reference in (orm, material["normalTexture"]):
                with image(model, reference) as sheet:
                    self.assertEqual(sheet.size, size, name)
                    self.assertTrue(all(lo < hi for lo, hi in sheet.convert("RGB").getextrema()), name)

    def test_stage_and_seats(self):
        """Check the walking surface beneath the cast, the microphone and both seat points."""
        for name, height, places in (("buehne", .024, [(0, -2), (2.95, -1.63)]),
                                     ("rangbank", .478, [(-.485, .062), (.485, .062)])):
            for xyz, _, _ in levels(name):
                top = np.isclose(xyz[:, :, 1], height).all(axis=1)
                plan = xyz[top][:, :, (0, 2)]
                edges = np.roll(plan, -1, axis=1)-plan
                for point in places:
                    d = point-plan
                    cross = edges[:, :, 0]*d[:, :, 1]-edges[:, :, 1]*d[:, :, 0]
                    self.assertTrue((cross <= 1e-6).all(axis=1).any(), (name, point))
        for xyz, _, _ in levels("leuchtfeuer"):
            self.assertAlmostEqual(xyz[:, :, 1].min(), 0)

    def test_bench_feet(self):
        """Match both soles to the footprint sampled on the theatre slope in the game test."""
        for xyz, _, _ in levels("rangbank"):
            points = xyz.reshape(-1, 3)
            soles = np.unique(points[points[:, 1] < 0], axis=0)
            corners = [(x, -.131, z) for x in (-.8135, -.6625, .6625, .8135) for z in (-.2285, .2285)]
            np.testing.assert_allclose(soles, corners, atol=1e-6)

    def test_slabs_and_cladding(self):
        for xyz, _, texels in levels("halle"):
            span = np.ptp(xyz, axis=1)
            width, height, depth = span.T
            floor = np.isclose(xyz[:, :, 1], .024).all(axis=1) & (width > 1)
            side = (depth > 15.9) & (height > 1.4) & (width < .001)
            end = (width > 3.7) & (height > 5) & (depth < .001)
            self.assertAlmostEqual(np.sum(width[floor]*depth[floor])/2, 14.42*16, places=4)
            for mask, axes, minimum in ((floor, (0, 2), 80), (side, (2, 1), 50), (end, (0, 1), 50)):
                self.assertTrue(mask.any())
                density = np.ptp(texels[mask], axis=1)/span[mask][:, axes]
                self.assertGreater(density.min(), minimum)
                np.testing.assert_allclose(density[:, 0], density[:, 1], rtol=.1)

    def test_log_supports(self):
        """The faceted bottom log can have a different bearing height at each level."""
        for xyz, _, _ in levels("rundholz"):
            x, y, z = xyz.reshape(-1, 3).T
            bark = y[abs(z) > 2.6].min()
            for sign in (-1, 1):
                sleeper = y[(abs(x) > 1.35) & (sign*z > 1.8)]
                self.assertAlmostEqual(sleeper.min(), 0)
                self.assertAlmostEqual(sleeper.max(), bark, places=6)

    def test_bark_wrap(self):
        """Check each log's own atlas window and both sides of its seam on all three maps."""
        for name, count in (("gatter", 1), ("rundholz", 10)):
            model = asset(name)
            material, = model.doc["materials"]
            pbr = material["pbrMetallicRoughness"]
            maps = []
            for ref in (pbr["baseColorTexture"], pbr["metallicRoughnessTexture"], material["normalTexture"]):
                with image(model, ref) as sheet:
                    maps.append(np.asarray(sheet.convert("RGB")))
            for xyz, _, texels in levels(name):
                lengths = np.ptp(xyz[:, :, 2], axis=1)
                sides = np.isclose(lengths, 3.24) if name == "gatter" else lengths > 5
                windows = set()
                for length in np.unique(lengths[sides]):
                    u, v = texels[lengths == length].reshape(-1, 2).T
                    ends = [u[v == edge] for edge in (v.min(), v.max())]
                    width = round(np.ptp(ends[0]))
                    self.assertGreater(np.ptp(v), length*50)
                    self.assertGreater(width, 120)
                    np.testing.assert_allclose([np.ptp(end) for end in ends], width, atol=.001)
                    left = [end.min() for end in ends]
                    windows.add((round(left[0]), round(v.min())))
                    y = np.arange(int(v.min())+1, int(v.max()))
                    x = np.interp(y+.5, [v.min(), v.max()], left).astype(int)
                    for sheet in maps:
                        np.testing.assert_array_equal(sheet[y, x], sheet[y, x+width])
                self.assertEqual(len(windows), count)

    def test_cyclone_supports(self):
        """Check all four outer edges from the ground to the underside of the first collar."""
        for xyz, _, _ in levels("abscheider"):
            points = np.unique(xyz.reshape(-1, 3), axis=0)
            x, y, z = points.T
            collar = y[np.isclose(np.hypot(x, z), 1.61)].min()
            outside = np.isclose(abs(x), 1.115) & np.isclose(abs(z), 1.135)
            edges = [(a, h, b) for a in (-1.115, 1.115) for h in (0, collar) for b in (-1.135, 1.135)]
            np.testing.assert_allclose(points[outside], edges, atol=1e-6)

    def test_infeed(self):
        """Compare the log at the infeed end to the roller crowns and both feet to the floor."""
        for xyz, _, _ in levels("gatter"):
            x, y, z = xyz.reshape(-1, 3).T
            log = y[(abs(x) < .26) & (y > 1) & (z > 3.25)]
            rollers = y[(abs(x) > .53) & (abs(x) < .56) & (z > 3.15)]
            self.assertAlmostEqual(rollers.max(), log.min(), places=6)
            for sign in (-1, 1):
                foot = y[(sign*x > .45) & (sign*x < .7) & (z > 3.25)]
                self.assertAlmostEqual(foot.min(), 0)

    def test_end_grain(self):
        """Check the contrast of the cut after a fourfold reduction to player scale."""
        xyz, _, texels = next(levels("gatter"))
        end = texels[np.isclose(xyz[:, :, 2], 3.59).all(axis=1)].reshape(-1, 2)
        x, y = np.rint((end.min(axis=0)+end.max(axis=0))/2).astype(int).tolist()
        model = asset("gatter")
        colour = model.doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]
        with image(model, colour) as atlas:
            heart = atlas.crop((x-52, y-52, x+52, y+52)).convert("L")
            grey = np.asarray(heart.resize((26, 26), Image.Resampling.BOX))
            self.assertGreater(grey.mean(), 160)
            self.assertGreater(grey.std(), 20)

    def test_cuttings(self):
        """Keep the textured spill between the feet low and broad without a radial fan."""
        for lod, (xyz, normals, texels) in enumerate(levels("gatter")):
            x, y, z = xyz.transpose(2, 0, 1)
            self.assertGreaterEqual(y.min(), 0)
            sloped = (y.max(axis=1) < .25) & (np.ptp(y, axis=1) > 0)
            painted = np.ptp(texels, axis=1).max(axis=1) > 0
            spill = sloped & painted & ((abs(x) < .48) | (z > .4)).all(axis=1)
            if lod == 2:
                self.assertFalse(spill.any())
                continue
            points, degree = np.unique(xyz[spill].reshape(-1, 3), axis=0, return_counts=True)
            self.assertLessEqual(degree.max(), 8)
            self.assertGreater(normals[spill][:, :, 1].min(), .7)
            self.assertAlmostEqual(points[:, 1].min(), 0)
            self.assertLess(points[:, 1].max(), .16)
            crest = points[points[:, 1] > .11]
            self.assertGreater(np.ptp(crest[:, (0, 2)], axis=0).min(), .2)


if __name__ == "__main__":
    unittest.main()
