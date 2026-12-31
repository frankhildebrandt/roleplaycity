"""Run with python3 -m unittest discover -s scripts/objects."""

import base64
import math
import tempfile
import unittest
from array import array
from pathlib import Path

from scripts.objects.glb import GLOW, Source
from scripts.objects.import_asset import convert, import_asset
from scripts.objects.output import Batch, Output

PNG = base64.b64decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk"
                       "+A8AAQUBAScY42YAAAAASUVORK5CYII=")


def triangle():
    model = Output()
    position = model.accessor(array("f", [0, 0, 0, 1, 1, 0, 0, 0, 1]), 3, positions=True)
    normal = model.accessor(array("f", [2**-0.5, -(2**-0.5), 0] * 3), 3)
    model.add("meshes", {"primitives": [{"attributes": {"POSITION": position, "NORMAL": normal}}]})
    model.add("nodes", {"mesh": 0, "name": "Chair"})
    model.doc["scenes"][0]["nodes"] = [0]
    return model


def png_texture(model):
    view = model.view(PNG)
    return model.add("textures", {"source": model.add("images", {"bufferView": view, "mimeType": "image/png"})})


def glass_triangle(alpha=0.25, **settings):
    model = triangle()
    pbr = {"baseColorFactor": [0.6, 0.8, 1, alpha], "metallicFactor": 0, "roughnessFactor": 0.15}
    material = {"name": "RPC_thin_glass", "alphaMode": "BLEND", "pbrMetallicRoughness": pbr, **settings}
    model.doc["meshes"][0]["primitives"][0]["material"] = model.add("materials", material)
    return model


def lit_triangle(**material):
    """A textured triangle that glows orange. The two textures hold copies of the same image."""
    model = triangle()
    primitive = model.doc["meshes"][0]["primitives"][0]
    primitive["attributes"]["TEXCOORD_0"] = model.accessor(array("f", [0, 0, 1, 0, 0, 1]), 2)
    primitive["material"] = 0
    base, _ = png_texture(model), png_texture(model)
    model.doc["extensionsUsed"] = [GLOW]
    model.add("materials", {"pbrMetallicRoughness": {"baseColorTexture": {"index": base}},
                            "emissiveFactor": [1, 0.5, 0], "extensions": {GLOW: {"emissiveStrength": 6}},
                            **material})
    return model


def with_collider(yaw=0):
    model = triangle()
    corners = [(i & 1, (i >> 1) & 1, i >> 2) for i in range(8)]
    c, s = math.cos(yaw), math.sin(yaw)
    corners = [(c * x + s * z, y, c * z - s * x) for x, y, z in corners]
    points = model.accessor(array("f", (n for point in corners for n in point)), 3, positions=True)
    faces = array("H")
    for axis, u, v in [(1, 2, 4), (2, 1, 4), (4, 1, 2)]:
        for i in [0, axis]:
            faces.extend([i, i + u, i + v, i + u, i + v, i + u + v])
    indices = model.accessor(faces, 1)
    model.add("meshes", {"primitives": [{"attributes": {"POSITION": points}, "indices": indices}]})
    model.add("nodes", {"mesh": 1, "name": "COL_seat", "scale": [2, 3, 4], "translation": [10, 0, 0],
                        "rotation": [0, 2**-0.5, 0, 2**-0.5]})
    model.doc["scenes"][0]["nodes"].append(1)
    return model


class ImportTests(unittest.TestCase):
    def test_parent_matrix_inverse_transpose_and_reflected_winding(self):
        source = triangle()
        source.doc["nodes"][0]["matrix"] = [-2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 4, 0, 1, 2, 3, 1]
        source.add("nodes", {"translation": [10, 20, 30], "children": [0]})
        source.doc["scenes"][0]["nodes"] = [1]
        asset = convert(source.encode())
        result = Source(asset.model)
        self.assertEqual(result.doc["nodes"], [{"name": "LOD0", "mesh": 0}])
        part = result.doc["meshes"][0]["primitives"][0]
        points = result.read(part["attributes"]["POSITION"], "POSITION")
        winding = result.read(part["indices"], "indices")
        self.assertEqual([points[i] for i in winding], [(11, 22, 33), (11, 22, 37), (9, 25, 33)])
        normal = result.read(part["attributes"]["NORMAL"], "NORMAL")[0]
        self.assertAlmostEqual(normal[0], -3 / math.sqrt(13))
        self.assertAlmostEqual(normal[1], -2 / math.sqrt(13))
        self.assertEqual(asset.bounds, dict(x=10, y=23.5, z=35, w=2, h=3, d=4))
        self.assertEqual(asset.colliders, [])

    def test_lods_merge_equivalent_materials_and_embedded_images(self):
        source = triangle()
        view = source.view(bytes([0, 0, 0, 0, 255, 0, 0, 0, 0, 255, 0, 0]))
        source.doc["bufferViews"][view]["byteStride"] = 4
        uv = source.add("accessors", {"bufferView": view, "componentType": 5121, "normalized": True,
                                      "count": 3, "type": "VEC2"})
        primitive = source.doc["meshes"][0]["primitives"][0]
        primitive["attributes"]["TEXCOORD_0"] = uv
        primitive["material"] = 0
        source.add("meshes", {"primitives": [dict(primitive, material=1)]})
        for i in (0, 1):
            png_texture(source)
            source.add("materials", {"name": str(i), "doubleSided": True,
                                     "pbrMetallicRoughness": {"baseColorTexture": {"index": i}}})
        for i in (0, 1, 2):
            source.add("nodes", {"name": f"LOD{i}_Seat", "mesh": 1, "translation": [3, 0, 0]})
            source.doc["scenes"][0]["nodes"].append(i + 1)
        asset = convert(source.encode())
        result = Source(asset.model)
        self.assertEqual(asset.textures, 1)
        self.assertEqual(asset.levels, [{"batches": 1, "triangles": n} for n in (2, 1, 1)])
        self.assertEqual([m["name"] for m in result.doc["meshes"]], ["LOD0", "LOD1", "LOD2"])
        self.assertEqual(len(result.doc["materials"]), 1)
        self.assertTrue(result.doc["materials"][0]["doubleSided"])
        self.assertEqual(result.view(result.doc["images"][0]["bufferView"]), PNG)
        part = result.doc["meshes"][0]["primitives"][0]
        self.assertEqual(result.read(part["attributes"]["TEXCOORD_0"], "TEXCOORD_0")[:3],
                         [(0, 0), (1, 0), (0, 1)])

    def test_emission_keeps_its_strength_and_shares_the_base_image(self):
        source = lit_triangle(emissiveTexture={"index": 1})
        result = Source(convert(source.encode()).model)
        material, = result.doc["materials"]
        self.assertEqual(material["emissiveFactor"], [1, 0.5, 0])
        self.assertEqual(material["extensions"], {GLOW: {"emissiveStrength": 6}})
        self.assertEqual(material["emissiveTexture"], material["pbrMetallicRoughness"]["baseColorTexture"])
        self.assertEqual(result.doc["extensionsUsed"], [GLOW])
        with self.assertRaisesRegex(ValueError, "base colour image"):
            convert(lit_triangle().encode())

    def test_finish_keeps_factors_and_packed_maps(self):
        maps = {"normalTexture": {"index": 1, "scale": 0.5}, "occlusionTexture": {"index": 0, "strength": 0.25},
                "emissiveFactor": [0, 0, 0], "extensions": {}}
        packed = {"baseColorTexture": {"index": 0}, "metallicRoughnessTexture": {"index": 0},
                  "metallicFactor": 0.75, "roughnessFactor": 0.5}
        result = Source(convert(lit_triangle(pbrMetallicRoughness=packed, **maps).encode()).model)
        material, = result.doc["materials"]
        self.assertEqual(material["normalTexture"], {"index": 0, "scale": 0.5})
        self.assertEqual(material["occlusionTexture"], {"index": 0, "strength": 0.25})
        self.assertEqual(material["pbrMetallicRoughness"], dict(packed, baseColorFactor=[1, 1, 1, 1]))
        apart = {k: v for k, v in packed.items() if k != "metallicRoughnessTexture"}
        with self.assertRaisesRegex(ValueError, "same image"):
            convert(lit_triangle(pbrMetallicRoughness=apart, **maps).encode())

    def test_matte_materials_stay_plain(self):
        source = triangle()
        source.add("materials", {"pbrMetallicRoughness": {"metallicFactor": 0, "roughnessFactor": 1}})
        source.doc["meshes"][0]["primitives"][0]["material"] = 0
        material, = Source(convert(source.encode()).model).doc["materials"]
        self.assertEqual(material, {"pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0},
                                    "doubleSided": False})

    def test_thin_glass_keeps_its_opt_in_and_linear_opacity(self):
        source = glass_triangle()
        material = source.doc["materials"][0]
        primitive, = source.doc["meshes"][0]["primitives"]
        for alpha in (0.25, 0.5):
            index = source.add("materials", glass_triangle(alpha).doc["materials"][0])
            source.doc["meshes"][0]["primitives"].append(dict(primitive, material=index))
        asset = convert(source.encode())
        first, second = Source(asset.model).doc["materials"]
        self.assertEqual(first, dict(material, doubleSided=False))
        self.assertEqual(second["pbrMetallicRoughness"]["baseColorFactor"][3], 0.5)
        self.assertEqual(asset.levels, [{"batches": 2, "triangles": 3}])
        self.assertEqual(asset.textures, 0)

    def test_only_plain_single_sided_thin_glass_can_blend(self):
        for settings in ({"name": "Glass"}, {"name": "", "alphaMode": "OPAQUE"},
                         {"alphaMode": "OPAQUE"}, {"alphaMode": "MASK"}, {"alphaCutoff": 0.2},
                         {"alpha": 0}, {"alpha": 1}, {"doubleSided": True}, {"emissiveFactor": [1, 0, 0]}):
            with self.subTest(settings=settings), self.assertRaisesRegex(ValueError, "RPC_thin_glass"):
                convert(glass_triangle(**settings).encode())
        for field in ("baseColorTexture", "metallicRoughnessTexture", "normalTexture", "metallicFactor"):
            source = glass_triangle()
            material = source.doc["materials"][0]
            target = material if field == "normalTexture" else material["pbrMetallicRoughness"]
            target[field] = 0.2 if field == "metallicFactor" else {"index": png_texture(source)}
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, "RPC_thin_glass"):
                convert(source.encode())

    def test_dark_materials_carry_no_emission(self):
        source = triangle()
        source.add("materials", {"emissiveFactor": [0, 0, 0]})
        source.doc["meshes"][0]["primitives"][0]["material"] = 0
        result = Source(convert(source.encode()).model)
        self.assertNotIn("emissiveFactor", result.doc["materials"][0])
        self.assertNotIn("extensionsUsed", result.doc)

    def test_uint16_batches_split_only_at_triangle_boundaries(self):
        output = Output()
        group = Batch(output, 0, False)
        group.extend([(x, y, z, 1, 0, 0) for y, z in ((0, 0), (1, 0), (0, 1))] for x in range(21846))
        parts = group.finish()
        accessors = output.doc["accessors"]
        self.assertEqual([accessors[p["attributes"]["POSITION"]]["count"] for p in parts], [65535, 3])
        self.assertTrue(all(accessors[p["indices"]]["componentType"] == 5123 for p in parts))

    def test_collision_box_uses_world_centre_and_positive_yaw(self):
        asset = convert(with_collider().encode())
        self.assertEqual(len(asset.colliders), 1)
        shape = asset.colliders[0]
        for k, expected in dict(x=12, y=1.5, z=-1, w=2, h=3, d=4, yaw=math.pi / 2).items():
            self.assertAlmostEqual(shape[k], expected)
        self.assertEqual(asset.levels, [{"triangles": 1, "batches": 1}])
        self.assertEqual(asset.bounds["w"], 1)
        self.assertNotIn("COL_seat", asset.manifest())

    def test_rejects_pitch_shear_and_non_boxes(self):
        source = with_collider()
        source.doc["nodes"][1]["rotation"] = [2**-0.5, 0, 0, 2**-0.5]
        with self.assertRaisesRegex(ValueError, "yaw"):
            convert(source.encode())
        source.doc["nodes"][1] = {"mesh": 1, "name": "COL_bad",
                                  "matrix": [1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1]}
        with self.assertRaisesRegex(ValueError, "shear"):
            convert(source.encode())
        source.doc["nodes"][1] = {"mesh": 0, "name": "COL_bad"}
        with self.assertRaisesRegex(ValueError, "closed box"):
            convert(source.encode())

    def test_box_keeps_rotation_applied_to_mesh_in_blender(self):
        source = with_collider(0.37)
        source.doc["nodes"][1] = {"mesh": 1, "name": "COL_rotated"}
        shape = convert(source.encode()).colliders[0]
        self.assertAlmostEqual(shape["yaw"], 0.37)
        self.assertAlmostEqual(shape["w"], 1)
        self.assertAlmostEqual(shape["x"], (math.cos(0.37) + math.sin(0.37)) / 2)

    def test_rejects_invalid_accessors_and_unsupported_materials(self):
        source = triangle()
        source.doc["accessors"][0]["count"] = 4
        with self.assertRaisesRegex(ValueError, "bufferView"):
            convert(source.encode())
        for bad in [{"alphaMode": "BLEND"}, {"normalTexture": {}}, {"pbrMetallicRoughness": {
                "metallicRoughnessTexture": {}}}, {"emissiveFactor": [2, 0, 0]}, {"emissiveFactor": [1, 0, 0],
                "extensions": {"KHR_materials_emissive_strength": {"emissiveStrength": 99}}},
                {"extensions": {"KHR_materials_unlit": {}}}]:
            source = triangle()
            source.add("materials", bad)
            source.doc["meshes"][0]["primitives"][0]["material"] = 0
            with self.subTest(bad=bad), self.assertRaisesRegex(ValueError, "Chair"):
                convert(source.encode())

    def test_invalid_export_preserves_previous_pair(self):
        root = Path(__file__).resolve().parents[2] / "build/object_import"
        root.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=root) as work:
            base = Path(work)
            source = base / "bank.glb"
            source.write_bytes(triangle().encode())
            for name in ("../escape", "con", "Upper", "a\\b", "a.b"):
                with self.subTest(name=name), self.assertRaises(ValueError):
                    import_asset(source, name, base)
            asset = import_asset(source, "bank", base)
            source.write_bytes(b"not glTF")
            with self.assertRaises(ValueError):
                import_asset(source, "bank", base)
            self.assertEqual((base / "bank/model.glb").read_bytes(), asset.model)
            self.assertEqual((base / "bank/manifest.lua").read_text(), asset.manifest())


if __name__ == "__main__":
    unittest.main()
