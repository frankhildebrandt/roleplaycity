"""Build the editable Seehaus and its three-level static GLB in Blender 4.5.

Run with blender --background --factory-startup --python-exit-code 1
    --python scripts/examples/seehaus.py -- build/blender/examples
"""

import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

from house_interior import furniture, hearth
from house_mesh import Model
from house_palette import OAK, materials
from house_shell import roof, walls
from house_signs import sign
from house_trim import trim


def collection(name):
    group = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(group)
    return group


def colliders(oak):
    model = Model()

    def solid(name, x, y, w, d, top=4.05, base=0.02):
        model.box(name, x, y, (base + top) / 2, w, d, top - base)

    for s, suffix in [(-1, "West"), (1, "East")]:
        solid("Front" + suffix, s * 4.2, -4.35, 5.70, 0.78)
        solid("FlowerBox" + suffix, s * 4.61, -4.85, 2.64, 0.22, 1.19)
        solid("Post" + suffix, s * 6.46, -5.33, 0.52, 0.52, 4.30)
        solid("Wall" + suffix, s * 6.73, 0, 0.68, 8.80)
    solid("Lintel", 0, -4.25, 2.70, 0.49, base=2.71)
    solid("Rear", 0, 4.08, 13.95, 0.68)
    solid("Desk", -4, 0.1, 3.88, 1.04, 1.11)
    solid("Hearth", 5.82, 0, 1.53, 1.36, 1.61)
    solid("Table", 3.25, 0.54, 2.64, 1.18, 0.89)
    solid("SouthBench", 3.25, -0.524, 2.55, 0.49, 0.54)
    solid("NorthBench", 3.25, 1.604, 2.55, 0.49, 0.54)
    solid("Roof", 0, 0, 15.64, 11.64, 7.01, base=3.80)
    model.emit(collection("COL"), dict.fromkeys(model.batches, oak))


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "METRIC"
    palette = materials()
    for lod in range(3):
        model = Model()
        walls(model, lod)
        roof(model, lod)
        trim(model, lod)
        sign(model, lod)
        hearth(model, lod)
        if lod == 0:
            furniture(model)
        model.emit(collection(f"LOD{lod}"), palette)
    colliders(palette[OAK])


def edit_view():
    """Keep inactive levels and collision proxies available in the Outliner."""
    for group in bpy.context.scene.collection.children:
        group.hide_render = group.hide_viewport = group.name != "LOD0"
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            space = area.spaces.active
            space.shading.color_type = "TEXTURE"
            space.region_3d.view_location = (0, 0, 2.9)
            space.region_3d.view_rotation = Vector((-0.41, 1, -0.27)).to_track_quat("-Z", "Y")
            space.region_3d.view_distance = 23.0


def main(output):
    output.mkdir(parents=True, exist_ok=True)
    build()
    bpy.ops.export_scene.gltf(
        filepath=str(output / "seehaus.glb"), export_format="GLB",
        export_yup=True, export_materials="EXPORT", export_normals=True,
        export_texcoords=True, export_cameras=False, export_lights=False,
        export_animations=False, export_draco_mesh_compression_enable=False,
    )
    edit_view()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(output / "seehaus.blend"))


if __name__ == "__main__":
    main(Path(sys.argv[sys.argv.index("--") + 1]).resolve())
