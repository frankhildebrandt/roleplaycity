"""Check actual shader inputs and texture density in the shipped Wattfein props."""

import unittest
from io import BytesIO

import numpy as np
from PIL import Image

from waescherei_assets import ROOT, Source, surface


def texture(model, slot):
    """Follow glTF indices instead of assuming image and texture order agree."""
    image = model.doc["textures"][slot["index"]]["source"]
    data = model.view(model.doc["images"][image]["bufferView"])
    return np.asarray(Image.open(BytesIO(data)))


def materials(name, lod=0):
    """Pair each material with the triangles and UVs that actually use it."""
    model = Source((ROOT / "assets/objects" / ("waescherei_" + name) / "model.glb").read_bytes())
    for batch in model.doc["meshes"][lod]["primitives"]:
        material = model.doc["materials"][batch["material"]]
        points, indices = surface(model, batch)
        faces = np.array(indices).reshape(-1, 3)
        uv = model.read(batch["attributes"]["TEXCOORD_0"], "TEXCOORD_0")
        yield model, material, np.array(points)[faces], np.array(uv)[faces]


def axes(points, pixels):
    """Return both principal texel densities, weighted by physical triangle area."""
    xyz = points[:, 1:] - points[:, :1]
    uv = pixels[:, 1:] - pixels[:, :1]
    area = np.linalg.norm(np.cross(xyz[:, 0], xyz[:, 1]), axis=1)
    rates = np.linalg.svd(np.linalg.pinv(xyz) @ uv, compute_uv=False)
    for rate in rates.T:
        order = np.argsort(rate)
        yield np.interp(.5, np.cumsum(area[order])/area.sum(), rate[order])


class Finishes(unittest.TestCase):
    def test_partition_sill(self):
        """All exposed sill faces share the oak swatch. The distant parapet retains its ivory cap."""
        oak = (177, 109, 66, 255, 255, 0)
        ivory = (255, 241, 210, 255, 138, 0)
        for lod, expected in enumerate((oak, oak, ivory)):
            samples = set()
            for model, material, points, uv in materials("ausbau", lod):
                low, high = points.min(axis=1).round(5), points.max(axis=1).round(5)
                inside = (low >= (1.655, .838, -3.07)).all(axis=1) & (high <= (2.045, .92, -.46)).all(axis=1)
                a, b, c = points.transpose(1, 0, 2)
                up = np.cross(b-a, c-a)[:, 1] > 0
                sill = inside & (up | (low[:, 1] < .92))
                if sill.any():
                    pbr = material["pbrMetallicRoughness"]
                    maps = [texture(model, pbr[key]) for key in ("baseColorTexture", "metallicRoughnessTexture")]
                    atlas = np.concatenate(maps, axis=2)
                    for u, v in np.unique(uv[sill].reshape(-1, 2), axis=0):
                        samples.add(tuple(atlas[int(v*atlas.shape[0]), int(u*atlas.shape[1])]))
            self.assertEqual(samples, {expected}, lod)

    def test_hardware(self):
        for name in ("theke", "kantenblech", "kleiderbuegel", "fleckbuerste", "waschpulver"):
            with self.subTest(model=name):
                samples = []
                for model, material, _, uv in materials(name):
                    pbr = material["pbrMetallicRoughness"]
                    orm = texture(model, pbr["metallicRoughnessTexture"])
                    x, y = ((uv.mean(axis=1) % 1) * orm.shape[1::-1]).astype(int).T
                    factors = (pbr.get("roughnessFactor", 1), pbr["metallicFactor"])
                    samples.extend(orm[y, x, 1:]*factors/255)
                rough, metal = np.array(samples).T
                self.assertTrue(((metal > .5) & (rough < .6)).any())
                self.assertTrue((metal == 0).any())

    def test_fabric(self):
        """Guard against a seam cutting across the entire print on a millimetre-scale fold."""
        for name, minimum in (("paket", 650), ("buegeltuch", 450), ("fundsocke", 450)):
            with self.subTest(model=name):
                cloth, = (batch for batch in materials(name) if "normalTexture" in batch[1])
                self.check_weave(*cloth, minimum)

    def check_weave(self, model, material, points, uv, minimum):
        pbr = material["pbrMetallicRoughness"]
        self.assertEqual(pbr["metallicRoughnessTexture"]["index"], material["occlusionTexture"]["index"])
        image = texture(model, pbr["baseColorTexture"])
        normal = texture(model, material["normalTexture"])
        self.assertEqual(normal.shape, image.shape)
        self.assertGreater(np.ptp(normal[:, :, :2]), 10)
        pixels = uv * image.shape[1::-1]
        for rate in axes(points, pixels):
            self.assertTrue(minimum < rate < 950, rate)
        lengths = np.linalg.norm(points - np.roll(points, 1, axis=1), axis=2)
        spans = np.linalg.norm(pixels - np.roll(pixels, 1, axis=1), axis=2)
        self.assertLess((spans/lengths).max(), 1600)


if __name__ == "__main__":
    unittest.main()
