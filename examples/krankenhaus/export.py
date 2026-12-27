"""Blender entry point. Export each recipe separately, keeping editable packed .blend files."""

from pathlib import Path
import sys

import bpy
from mathutils import Vector

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parents[1] / "scripts/examples")]
sys.dont_write_bytecode = True

from parts import Parts
from recipes import MODELS


def editor():
    for obj in bpy.context.scene.objects:
        visible = obj.name.startswith("LOD0_")
        obj.hide_set(not visible)
        obj.hide_render = not visible
        if visible:
            bpy.context.view_layer.objects.active = obj
        if obj.name.startswith("COL_"):
            obj.display_type = "WIRE"
    main = bpy.context.view_layer.objects.active
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            space = area.spaces.active
            space.shading.color_type = "TEXTURE"
            space.shading.show_cavity = True
            view = space.region_3d
            view.view_location = sum((Vector(v) for v in main.bound_box), Vector()) / 8
            view.view_rotation = Vector((.59, -1, .44)).to_track_quat("Z", "Y")
            view.view_distance = max(main.dimensions) * 1.65


def export(work, name, recipe):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "METRIC"
    bpy.context.preferences.filepaths.save_version = 0
    for lod in range(3):
        model = Parts(lod)
        recipe(model)
        model.emit(f"LOD{lod}_{name}", work / "textures")
        for label, centre, size in model.boxes:
            box = Parts(0)
            box.box("gold", centre, size)
            box.emit("COL_" + label, work / "textures")
    result = bpy.ops.export_scene.gltf(
        filepath=str(work / f"{name}.glb"), export_format="GLB", export_yup=True, export_animations=False,
        export_texcoords=True, export_normals=True, export_cameras=False, export_lights=False,
        export_draco_mesh_compression_enable=False,
    )
    assert "FINISHED" in result
    editor()
    result = bpy.ops.wm.save_as_mainfile(filepath=str(work / f"{name}.blend"), compress=True)
    assert "FINISHED" in result


def main(folder, *names):
    work = Path(folder)
    selected = [name.removeprefix("krankenhaus_") for name in names] or list(MODELS)
    outputs = []
    for key in selected:
        name = "krankenhaus_" + key
        export(work, name, MODELS[key])
        outputs.append(name)
    (work / "models.txt").write_text("\n".join(outputs) + "\n")


if __name__ == "__main__":
    main(*sys.argv[sys.argv.index("--") + 1:])
