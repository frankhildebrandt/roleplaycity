"""Run in Blender 4.5. Save editable, packed scenes and full LOD/COL exports."""

import json
from math import radians, sqrt
from pathlib import Path
import sys

import bpy
from mathutils import Vector

FINISHES = {
    "kneipe_bon": (.96, 0),
    "kneipe_wasserglas": (.16, 0),
    "kneipe_wasserglas_benutzt": (.20, 0),
    "kneipe_kronkorken": (.37, .68),
}


def frame(obj):
    """Open each packed source on the textured near mesh, irrespective of its scale."""
    low, high = (Vector(obj.bound_box[i]) for i in (0, 6))
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            space = area.spaces.active
            space.shading.color_type = "TEXTURE"
            view = space.region_3d
            view.view_location = (low + high) / 2
            view.view_distance = (high - low).length * 1.15
            view.view_rotation = Vector((.44, 1, -.45)).to_track_quat("-Z", "Y")
    bpy.context.view_layer.objects.active = obj


def blade(tree, shader, path):
    """Keep the original linear glTF channels in the packed scene and exported GLB."""
    image = bpy.data.images.load(str(path))
    image.colorspace_settings.name = "Non-Color"
    image.pack()
    texture = tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.location = (-880, -95)
    channels = tree.nodes.new("ShaderNodeSeparateColor")
    channels.location = (-500, -95)
    tree.links.new(texture.outputs["Color"], channels.inputs["Color"])
    tree.links.new(channels.outputs["Green"], shader.inputs["Roughness"])
    tree.links.new(channels.outputs["Blue"], shader.inputs["Metallic"])


def material(path):
    atlas = bpy.data.images.load(str(path))
    atlas.pack()
    mat = bpy.data.materials.new(path.stem)
    mat.use_nodes = True
    mat.use_backface_culling = path.stem not in {"kneipe_strandhafer", "kneipe_wimpelkette"}
    nodes = mat.node_tree.nodes
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = atlas
    texture.location = (-620, 280)
    shader = nodes.get("Principled BSDF")
    roughness, metal = FINISHES.get(path.stem, (1, 0))
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metal
    mat.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    if path.stem in {"kneipe_flaschenoeffner", "kneipe_zapfanlage", "kneipe_tresen",
                     "kneipe_tresen_kurz", "kneipe_tresenecke", "kneipe_regal"}:
        blade(mat.node_tree, shader, path.with_name(path.stem + "_orm.png"))
    return mat


def thin_glass(name):
    """Share one material across the walls. Two empty sides together transmit 76% of the light."""
    mat = bpy.data.materials.new("RPC_thin_glass")
    mat.use_nodes = True
    mat.use_backface_culling = True
    mat.surface_render_method = "BLENDED"
    inputs = mat.node_tree.nodes["Principled BSDF"].inputs
    inputs["Base Color"].default_value = (.12, .15, .16, 1)
    inputs["Roughness"].default_value = .11
    inputs["Alpha"].default_value = .16 if name == "kneipe_pils" else 1 - sqrt(.76)
    return mat


def export(raw, name):
    """Number colliders in recipe order so name-sorting exporters keep the same manifest."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    source = json.loads((raw / f"{name}.json").read_bytes())
    finish = material(raw / f"{name}.png")
    glass = thin_glass(name) if any(part["glass"] for part in source["lod"]) else None
    for level, part in enumerate(source["lod"]):
        mesh = bpy.data.meshes.new(f"LOD{level}_{name}")
        mesh.from_pydata([(x, -z, y) for x, y, z in part["vertices"]], [], part["faces"])
        uv = mesh.uv_layers.new()
        assert len(uv.data) == len(part["uv"])
        uv.data.foreach_set("uv", [v for pair in part["uv"] for v in pair])
        mesh.materials.append(finish)
        if part["glass"]:
            mesh.materials.append(glass)
            for index in part["glass"]:
                mesh.polygons[index].material_index = 1
        mesh.update()
        mesh.polygons.foreach_set("use_smooth", part["smooth"])
        mesh.set_sharp_from_angle(angle=radians(48))
        if mesh.validate(verbose=True):
            raise ValueError(f"Fix invalid geometry in {mesh.name} before exporting")
        obj = bpy.data.objects.new(mesh.name, mesh)
        bpy.context.scene.collection.objects.link(obj)
        obj.hide_set(level > 0)
        obj.hide_render = level > 0
    for index, (key, box) in enumerate(source["boxes"].items()):
        (x, y, z), (w, h, d) = box
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, -z, y))
        obj = bpy.context.object
        obj.name = f"COL_{index:02}_{key}"
        obj.scale = w, d, h
        obj.display_type = "WIRE"
        obj.hide_set(True)
        obj.hide_render = True
    frame(bpy.data.objects[f"LOD0_{name}"])
    bpy.ops.wm.save_as_mainfile(filepath=str(raw / f"{name}.blend"), compress=True)
    result = bpy.ops.export_scene.gltf(
        filepath=str(raw / f"{name}.glb"), export_format="GLB", use_active_scene=True,
        export_yup=True, export_animations=False, export_lights=False, export_cameras=False,
        export_texcoords=True, export_normals=True, export_apply=True,
        use_visible=False, use_selection=False, use_renderable=False,
    )
    assert "FINISHED" in result


directory, *models = sys.argv[sys.argv.index("--") + 1:]
for model in models:
    export(Path(directory), model)
