"""Measure the tabletop, vase and bouquet on all three levels of the imported models."""

import unittest

import numpy as np

from building_surfaces import layers, triangles
from cafe_assets import model, pixels, samples
from objects.geometry import surface


def mesh(asset, lod):
    part, = asset.doc["meshes"][lod]["primitives"]
    xyz, indices = surface(asset, part)
    uv = asset.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0")
    return part, np.array(xyz), np.array(uv), np.array(indices).reshape(-1, 3)


def shoots(xyz, faces):
    """Connect stalks to leaves and petals even where the atlas splits a vertex."""
    _, ids = np.unique(xyz.round(6), axis=0, return_inverse=True)
    links = {}
    for tri in ids[faces]:
        for v in tri:
            links.setdefault(v, set()).update(tri)
    while links:
        seen, todo = set(), {next(iter(links))}
        while todo:
            v = todo.pop()
            seen.add(v)
            todo.update(links.pop(v) - seen)
        yield np.isin(ids, list(seen))


def repetition(grain):
    """Measure recurring edge patterns at offsets beyond one sixth of the sampled square."""
    power = sum(abs(np.fft.fft2(axis))**2 for axis in np.gradient(grain))
    corr = np.fft.fftshift(np.fft.ifft2(power).real)
    y, x = np.indices(grain.shape) - len(grain)//2
    return np.max(abs(corr[np.hypot(x, y) > len(grain)/6])) / corr.max()


class Salon(unittest.TestCase):
    def test_single_slab(self):
        asset = model("bistrotisch")
        for lod in range(3):
            part, pos, uv, faces = mesh(asset, lod)
            pbr = asset.doc["materials"][part["material"]]["pbrMetallicRoughness"]
            image = pixels(asset, pbr["baseColorTexture"])
            top = np.unique(faces[(abs(pos[faces, 1] - 0.779) < 1e-6).all(axis=1)])
            xy = pos[top][:, (0, 2)]
            self.assertAlmostEqual(np.linalg.norm(xy, axis=1).max(), 0.533, places=6)
            self.assertAlmostEqual(np.ptp(pos[:, 0]), 1.104, places=6)
            self.assertGreater(np.ptp(uv[top, 0]), 0.9)
            texels = uv[top] * image.shape[1::-1]
            np.testing.assert_allclose(texels, 512 + 884*xy, atol=0.001)
            self.assertEqual(layers("bistrotisch", lod, "+y", (0.002, 0.779, -0.17)), 1)
        grain = image[192:832, 192:832].mean(axis=2)
        self.assertGreater(grain.std(), 4)
        self.assertLess(repetition(grain), 0.12)

    def test_surface_response(self):
        for name in ("bistrotisch", "blumenvase", "tulpen"):
            asset = model(name)
            self.assertEqual(len(asset.doc["images"]), 3)
            for lod in range(3):
                with self.subTest(name=name, lod=lod):
                    part, pos, uv, faces = mesh(asset, lod)
                    a, b, c = uv[faces].transpose(1, 0, 2)
                    det = np.linalg.det(np.stack((b-a, c-a), axis=1))
                    self.assertTrue((abs(det) > 1e-10).all())
                    self.assertTrue(((uv >= 0) & (uv <= 1)).all())
                    mat = asset.doc["materials"][part["material"]]
                    pbr = mat["pbrMetallicRoughness"]
                    orm = pbr["metallicRoughnessTexture"]
                    self.assertEqual(orm["index"], mat["occlusionTexture"]["index"])
                    normal = pixels(asset, mat["normalTexture"]) / 127.5 - 1
                    np.testing.assert_allclose(np.linalg.norm(normal, axis=2), 1, atol=0.008)
                    slopes = samples(asset, part, mat["normalTexture"])[:2] * 2 - 1
                    self.assertGreater(abs(slopes).max() * mat["normalTexture"].get("scale", 1), 0.02)
                    occ, rough, metal = samples(asset, part, orm)
                    rough *= pbr.get("roughnessFactor", 1)
                    metal *= pbr["metallicFactor"]
                    self.assertEqual(occ.min(), 1)
                    if name == "tulpen":
                        self.assertEqual(metal.max(), 0)
                        self.assertTrue(0.35 < rough.min() < rough.max() < 0.8)
                    else:
                        self.assertGreater(metal.max(), 0.75)
                        self.assertLess(rough[metal == 0].min(), 0.34)
                    if name == "bistrotisch":
                        height = pos[faces, 1].mean(axis=1)
                        top = height > 0.778
                        rim = (height > 0.72) & (height < 0.755)
                        self.assertEqual(metal[top].max(), 0)
                        self.assertGreater(metal[rim].min(), 0.75)
                        self.assertGreater(np.ptp(rough[rim]), 0.2)

    def test_bouquet(self):
        """Keep five open flowers attached to five grounded stems through every detail switch."""
        asset = model("tulpen")
        for lod in range(3):
            vase = triangles("blumenvase", lod)
            self.assertAlmostEqual(vase[:, :, 1].max(), 0.21)
            self.assertEqual(layers("blumenvase", lod, "+y", (0.011, 0.084, 0.003)), 1)
            self.assertEqual(layers("blumenvase", lod, "+y", (0.011, 0.16, 0.003), 0.075), 0)
            _, pos, uv, faces = mesh(asset, lod)
            neck = pos[pos[:, 1] < 0.127][:, (0, 2)]
            self.assertLess(np.linalg.norm(neck, axis=1).max(), 0.02)
            self.assertTrue(0.39 < pos[:, 1].max() < 0.401)
            centres = []
            for shoot in shoots(pos, faces):
                self.assertAlmostEqual(pos[shoot, 1].min(), 0)
                self.assertTrue((shoot & (uv[:, 0] > 0.6) & (uv[:, 0] < 0.8)).any())
                petals = shoot & (uv[:, 0] < 0.6)
                lip = np.unique(pos[petals & (uv[:, 1] < 0.06)].round(6), axis=0)
                base = pos[petals & (uv[:, 1] > 0.93)].mean(axis=0)
                axis = lip.mean(axis=0) - base
                radius = np.linalg.norm(np.cross(lip - base, axis / np.linalg.norm(axis)), axis=1)
                self.assertGreater(radius.min(), 0.014)
                self.assertFalse((petals[faces] & (uv[faces, 1] < 0.06)).all(axis=1).any())
                centres.append(lip.mean(axis=0))
            self.assertEqual(len(centres), 5)
            centres = np.array(sorted(centres, key=lambda p: p[0]))
            self.assertGreater(np.ptp(centres[:, 1]), 0.1)
            if lod == 0:
                close = centres
            else:
                np.testing.assert_allclose(centres, close, atol=0.006)


if __name__ == "__main__":
    unittest.main()
