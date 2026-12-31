"""Probe the collector's UV cut, ladder and roof flashing in the imported game meshes."""

import unittest

import numpy as np

from build import Display, coated_atlas, mill
from test_contacts import asset, image, levels


class Cyclone(unittest.TestCase):
    def test_seam(self):
        """The two sides of the wrap must share the same radial normal and all three texel columns."""
        model = asset("abscheider")
        for lod, (xyz, normals, uv) in enumerate(levels("abscheider")):
            self.assertLessEqual(len(xyz), (2200, 960, 256)[lod])
            barrel = np.isclose(np.hypot(xyz[:, :, 0], xyz[:, :, 2]), 1.58).all(axis=1)
            radial = xyz[barrel][:, :, (0, 2)]/1.58
            np.testing.assert_allclose(normals[barrel][:, :, (0, 2)], radial, atol=1e-6)
            cut = uv[barrel][np.isclose(radial[:, :, 0], 1)]
            left, top = cut.min(axis=0).astype(int)
            right, bottom = cut.max(axis=0).astype(int)
            self.assertLess(left, right)
            for index in range(3):
                with image(model, {"index": index}) as sheet:
                    self.assertTrue(((uv >= 0) & (uv < sheet.size)).all())
                    strip = np.asarray(sheet)[top:bottom+1]
                    np.testing.assert_array_equal(strip[:, left], strip[:, right])

    def test_ladder(self):
        """All four corners at each end of every tread must land inside the corresponding rail."""
        for lod, (xyz, _, _) in enumerate(levels("abscheider")):
            p = np.unique(xyz.reshape(-1, 3), axis=0)
            ends = p[np.isclose(abs(p[:, 2]-1.69), .025)]
            if lod == 2:
                self.assertEqual(len(ends), 0)
                continue
            for side in (-1, 1):
                rail = p[(side*p[:, 0] > 0) & np.isclose(abs(p[:, 2]-1.69), .032)]
                tread = ends[side*ends[:, 0] > 0]
                self.assertEqual(len(tread), 27*4)
                self.assertAlmostEqual(rail[:, 1].min(), 0)
                self.assertTrue(((tread > rail.min(axis=0)) & (tread < rail.max(axis=0))).all())

    def test_flashing(self):
        """Fit the actual west-facing roof plane in collector coordinates at each distance."""
        for (xyz, _, _), (hall, normals, _) in zip(levels("abscheider"), levels("halle")):
            x, y, z = (hall+(11.2, 0, 10)).transpose(2, 0, 1)
            roof = (x.min(axis=1) < 4.1) & (x.max(axis=1) > 4.88) & (np.ptp(z, axis=1) > 17.8)
            roof &= normals[:, :, 1].min(axis=1) > .9
            slope, offset = np.polyfit(x[roof].ravel(), y[roof].ravel(), 1)
            x, y, z = xyz.reshape(-1, 3).T
            radius = np.hypot(x-4.49, z)
            rim = np.isclose(radius, .374)
            self.assertTrue(rim.any())
            np.testing.assert_allclose(y[rim], slope*x[rim]+offset, atol=1e-6)
            pipe = y[np.isclose(radius, .246)]
            self.assertLess(pipe.min(), y[rim].min())
            self.assertGreater(pipe.max(), y[rim].max())

    def test_export(self):
        """Rebuild the source twice from fresh geometry, including the collision node."""
        def export():
            models = [Display(i) for i in range(3)]
            for model in models:
                mill.cyclone(model)
            return coated_atlas(models)

        self.assertTrue(export() == export(), "The same recipe must produce identical source GLBs")


if __name__ == "__main__":
    unittest.main()
