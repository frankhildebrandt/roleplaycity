"""Probe visible surfaces of the installed buildings in game coordinates, in metres."""

import sys
import unittest
from functools import lru_cache
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from objects.geometry import surface
from objects.glb import Source


@lru_cache
def triangles(name, lod):
    source = Source((ROOT / "assets/objects" / name / "model.glb").read_bytes())
    parts = []
    for part in source.doc["meshes"][lod]["primitives"]:
        positions, indices = surface(source, part)
        parts.append(np.array(positions)[np.array(indices).reshape(-1, 3)])
    return np.concatenate(parts)


def layers(name, lod, face, point, tolerance=.00001):
    """Count front-facing triangles on an axis ray within the sampled depth interval."""
    axis = "xyz".index(face[1])
    sign = 1 if face[0] == "+" else -1
    a, b, c = triangles(name, lod).transpose(1, 0, 2)
    normal = np.cross(b-a, c-a)
    hit = sign * normal[:, axis] > 1e-10
    for u, v in ((a, b), (b, c), (c, a)):
        hit &= sign * np.cross(v-u, point-u)[:, axis] > 0
    distance = ((a[hit]-point) * normal[hit]).sum(axis=1) / normal[hit, axis]
    return np.count_nonzero(abs(distance) < tolerance)


class BuildingSurfaces(unittest.TestCase):
    def single(self, name, face, point, tolerance=.00001, levels=(0, 1, 2)):
        for lod in levels:
            with self.subTest(asset=name, lod=lod, point=point):
                self.assertEqual(layers(name, lod, face, point, tolerance), 1)

    def test_shop_passages_and_coolers(self):
        for side in (-1, 1):
            face = "-x" if side > 0 else "+x"
            self.single("shop_laden", face, (side*.9, 1.63, -10.07))
            self.single("shop_anbau", face, (side*.92, 1.63, -4.58))
            self.single("shop_kuehlregal", face, (-side*.78, .31, -.17))

    def test_showroom_passages(self):
        """The jambs and lintels sit in the annex, 16 metres behind the showroom origin."""
        for lod in range(3):
            for side in (-1, 1):
                face = "-x" if side > 0 else "+x"
                for direction, x, y in ((face, side*5.48, 1.57), ("-y", side*4.83, 2.44)):
                    with self.subTest(lod=lod, face=direction, x=x):
                        hall = layers("autohaus_halle", lod, direction, (x, y, -16.07))
                        annex = layers("autohaus_anbau", lod, direction, (x, y, -.07))
                        self.assertEqual(hall + annex, 1)

    def test_shop_and_showroom_floors(self):
        self.single("shop_laden", "+y", (.61, .01, -5.22), .02)
        self.single("shop_anbau", "+y", (.37, .01, -2.62), .02)
        self.single("autohaus_halle", "+y", (.31, .012, -6.27), .02)
        self.single("autohaus_anbau", "+y", (.31, .012, -2.58), .02)

    def test_sign_faces(self):
        self.single("shop_schriftzug", "+z", (.37, .26, .096), .015)
        self.single("autohaus_fassadenschild", "+z", (.31, .55, .234), .028)
        self.single("krankenhaus_schriftzug", "+z", (.37, .13, .167), .015)
        self.single("krankenhaus_emblem", "+z", (.23, .31, .184), .06)

    def test_clinic_finishes(self):
        self.single("krankenhaus_ostfluegel", "-x", (.57, .074, -.998), levels=(0,))
        self.single("krankenhaus_haus", "+z", (4.37, 2.143, .218), .01, levels=(1, 2))
        self.single("krankenhaus_haus", "+z", (6.63, 1.41, .192), levels=(0,))
        self.assertEqual(layers("krankenhaus_haus", 0, "+z", (4.37, 1.41, 0), .3), 0)
        self.assertEqual(layers("seehaus", 0, "+z", (4.37, 2.143, 4.3), .3), 0)
        self.single("krankenhaus_aufnahmemappe", "+y", (.08, .032, .15))
        self.single("krankenhaus_wartestuhl", "+z", (.071, .451, .2825), levels=(0,))
        self.single("krankenhaus_zeitschrift", "+y", (-.108, .012, .05), levels=(0, 1))

    def test_door_reveals(self):
        self.single("polizei_dienstetage", "-x", (-2.33, 1.63, -6.07), levels=(0, 1))
        self.single("polizei_leitungsetage", "-x", (-2.515, 1.63, -6.07), levels=(0, 1))
        self.single("polizei_zellentrakt", "+z", (5.06, 1.61, -1.98))
        for side in (-1, 1):
            self.single("friseur_haus", "-x" if side > 0 else "+x", (side*4.38, 1.62, -9.43))
            self.single("friseur_haus", "-y", (side*3.86, 2.44, -9.46))
        for style in ("wind", "havn", "seide", "fundstueck"):
            house = "mode_haus_" + style
            self.single(house, "+x", (3.9, 1.61, -12.68))
            self.single(house, "-y", (4.39, 2.46, -12.67))
            self.single(house, "+x", (9.97, 1.63, -5.76), .02)
            self.single(house, "-z", (.28, 1.93, -17.99), .02)

    def test_police_windows(self):
        for house, x in (("stadtwache", 5.19), ("dienstetage", .23), ("leitungsetage", -3.2),
                         ("landwache", 2.73), ("miniposten", 1.59)):
            name, point = "polizei_" + house, (x, 1.83, .12)
            self.single(name, "+z", point, .05, levels=(2,))
            for lod in (0, 1):
                with self.subTest(asset=name, lod=lod):
                    self.assertEqual(layers(name, lod, "+z", point, .25), 0)
        self.single("polizei_zellentrakt", "-z", (.13, 2.36, -6.52), .05, levels=(2,))

    def test_roofs_and_floors(self):
        self.single("polizei_landwache", "+y", (2.935, 4.65, -2.57), .02)
        self.single("mode_haus_havn", "+y", (-7.127, 4.575, -4.13), .07)
        self.single("mode_haus_wind", "+x", (.1335, 6.884, -6.12), .12)
        self.single("mode_haus_seide", "+z", (5.13, 4.157, -.078), .09)
        self.single("friseur_haus", "-z", (1.134, 4.362, -.619), .03)
        self.single("friseur_haus", "+y", (.71, .012, -4.36), .005)
        self.single("baudi_haus_halle", "+y", (1.13, .012, -23.17), .02)
        self.single("baudi_haus_oberlicht", "+z", (1.455, .119, 13.8))
        for lod in range(3):
            for x in (1.463, 1.537):
                with self.subTest(lod=lod, x=x):
                    roof = layers("baudi_haus_dach", lod, "-y", (7+x, 0, -14.42))
                    rim = layers("baudi_haus_oberlicht", lod, "-y", (x, 0, 2.13))
                    self.assertEqual(roof + rim, 1)

    def test_fittings(self):
        self.single("polizei_zellenlicht", "-y", (.385, 0, .023))
        self.single("polizei_kaffeeautomat", "+z", (.071, .548, .0185), levels=(0, 1))
        self.single("polizei_schliessfach", "+x", (.29, 2.037, -.118))
        self.single("polizei_ordner", "+z", (.013, .275, .142), levels=(0, 1))
        self.single("polizei_ordner", "+x", (.044, .275, .125), levels=(0, 1))
        self.single("friseur_regal", "+x", (.8035, 1.012, .418))
        self.single("mode_haus_schild_buero", "-y", (.32, 0, .04))
        self.single("mode_haus_bild_havn", "+z", (.2, .48, .025), .01)
        self.single("mode_haus_wind", "+x", (10, .314, -17.912), levels=(0, 1))
        self.single("mode_haus_schrift_fundstueck", "+z", (-2.427, .61, .1385), .03)
        self.single("baudi_haus_kartons", "+z", (.504, .101, .4))
        self.single("baudi_markt_kabel", "+x", (1.34, 2.41, -.32))
        self.single("baudi_markt_bad", "+x", (1.34, 2.462, .065))
        self.single("baudi_markt_siebtraeger", "-z", (.202, .381, -.2705))


if __name__ == "__main__":
    unittest.main()
