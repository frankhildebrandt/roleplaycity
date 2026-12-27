"""Generate three props and an optional pavilion with matching binary glTF exports.

blender --background --factory-startup --python-exit-code 1 \
    --python scripts/examples/requisiten.py -- build/blender/examples
"""

import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

import prop_pavilion
import prop_pine
import prop_seats


def prepare_editor(height, distance):
    """Keep the other meshes available in the Outliner but hide them on first open."""
    for obj in bpy.context.scene.objects:
        visible = obj.name.startswith("LOD0_")
        obj.hide_set(not visible)
        obj.hide_render = not visible
        if obj.name.startswith("COL_"):
            obj.display_type = "WIRE"
        if visible:
            bpy.context.view_layer.objects.active = obj
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            space = area.spaces.active
            space.shading.color_type = "TEXTURE"
            space.shading.show_cavity = True
            space.region_3d.view_location = (0, 0, height / 2)
            space.region_3d.view_rotation = Vector((0.55, -1, 0.41)).to_track_quat("Z", "Y")
            space.region_3d.view_distance = distance


def generate(folder, name, height, distance):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.context.scene.unit_settings.system = "METRIC"
    if name == "kiefer":
        prop_pine.build()
    elif name == "pavillon":
        prop_pavilion.build()
    else:
        prop_seats.build(bench=name == "bank")

    # Export all tiers and the collider before setting the editor visibility.
    result = bpy.ops.export_scene.gltf(
        filepath=str(folder / f"{name}.glb"), export_format="GLB",
        export_yup=True, export_apply=True, export_normals=True, export_texcoords=True,
        export_animations=False, export_draco_mesh_compression_enable=False,
    )
    if "FINISHED" not in result:
        raise RuntimeError(f"GLB export failed for {name}")
    prepare_editor(height, distance)
    result = bpy.ops.wm.save_as_mainfile(filepath=str(folder / f"{name}.blend"), compress=True)
    if "FINISHED" not in result:
        raise RuntimeError(f"Saving the Blender file failed for {name}")


if __name__ == "__main__":
    output = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
    output.mkdir(parents=True, exist_ok=True)
    generate(output, "bank", 0.95, 4.1)
    generate(output, "stuhl", 0.95, 2.25)
    generate(output, "kiefer", 9.0, 18)
    generate(output, "pavillon", 4.1, 11)
