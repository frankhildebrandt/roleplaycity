"""Optional Cycles views of the imported game assets. Run demo.py --render first."""

import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
SCREENS = ROOT / "build/restaurant/screens"


def mesh(name):
    """Import once per ID. The other LODs must never overlap the near mesh."""
    path = ROOT / "assets/objects" / name / "model.glb"
    bpy.ops.import_scene.gltf(filepath=str(path))
    near = bpy.data.objects["LOD0"].data
    for level in range(3):
        bpy.data.objects.remove(bpy.data.objects[f"LOD{level}"], do_unlink=True)
    near.name = name
    return near


def light(kind, location, energy, colour):
    data = bpy.data.lights.new(kind, kind)
    data.energy, data.color = energy, colour
    obj = bpy.data.objects.new(kind, data)
    SCENE.collection.objects.link(obj)
    obj.location = location
    return obj


def assemble():
    meshes = {}
    restaurant = bpy.data.collections.new("Kutter & Klee")
    SCENE.collection.children.link(restaurant)
    for line in (SCREENS / "layout.tsv").read_text().splitlines():
        name, *values = line.split()
        x, y, z, yaw, scale = map(float, values)
        if name not in meshes:
            meshes[name] = mesh(name)
        obj = bpy.data.objects.new(name, meshes[name])
        restaurant.objects.link(obj)
        obj.location = (x, -z, y)
        obj.rotation_euler.z = yaw
        obj.scale = (scale,) * 3
        if name == "restaurant_pendel":
            glow = light("POINT", (x, -z, y - 0.12), 72, (1, 0.71, 0.46))
            glow.data.shadow_soft_size = 0.36
    return meshes


def studio():
    SCENE.render.engine = "CYCLES"
    SCENE.cycles.samples = 32
    SCENE.cycles.max_bounces = 5
    SCENE.cycles.use_denoising = True
    SCENE.render.image_settings.file_format = "PNG"
    SCENE.render.image_settings.color_mode = "RGB"
    SCENE.render.resolution_percentage = 100
    SCENE.view_settings.view_transform = "AgX"
    SCENE.view_settings.look = "AgX - Medium High Contrast"
    SCENE.world = bpy.data.worlds.new("Sky")
    SCENE.world.color = (0.62, 0.79, 0.96)
    sun = light("SUN", (-12, -16, 20), 3.6, (1, 0.849, 0.66))
    sun.data.angle = 0.17
    sun.rotation_euler = (-sun.location).to_track_quat("-Z", "Y").to_euler()
    bpy.ops.mesh.primitive_plane_add(size=220, location=(0, 0, -0.006))
    floor = bpy.context.object
    floor.name = "Studio"
    ground = bpy.data.materials.new("Studio")
    ground.diffuse_color = (0.43, 0.584, 0.577, 1)
    floor.data.materials.append(ground)
    bpy.ops.object.camera_add()
    SCENE.camera = bpy.context.object
    SCENE.camera.data.type = "ORTHO"
    return floor


def render(name, position, target, span, w, h):
    camera = SCENE.camera
    camera.location = position
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.ortho_scale = span
    SCENE.render.resolution_x, SCENE.render.resolution_y = w, h
    SCENE.render.filepath = str(SCREENS / f"{name}.png")
    bpy.ops.render.render(write_still=True)


def save():
    """Keep the original roof, shared meshes and packed textures for local inspection."""
    bpy.data.orphans_purge(do_recursive=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.object.select_all(action="DESELECT")
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            view = area.spaces.active
            view.overlay.show_overlays = False
            view.shading.color_type = "TEXTURE"
            view.region_3d.view_perspective = "CAMERA"
    SCENE.render.filepath = "//screens/modell.png"
    bpy.ops.wm.save_as_mainfile(filepath=str(SCREENS.parent / "restaurant.blend"), compress=True, copy=True)


def cut(house, planes, edge):
    bm = bmesh.new()
    bm.from_mesh(house)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=0.00001)
    house.materials.append(edge)
    for origin, normal in planes:
        result = bmesh.ops.bisect_plane(bm, geom=[*bm.verts, *bm.edges, *bm.faces],
                                        plane_co=origin, plane_no=normal, clear_outer=True)
        edges = [e for e in result["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        for face in bmesh.ops.holes_fill(bm, edges=edges)["faces"]:
            face.material_index = len(house.materials) - 1
    bm.to_mesh(house)
    bm.free()


def section(meshes):
    """Cut only the studio copy. The saved building retains both complete roofs."""
    edge = bpy.data.materials.new("Schnittkante")
    edge.diffuse_color = (0.76, 0.59, 0.37, 1)
    house = meshes["restaurant_haus"]
    height = ((0, 0, 2.33), (0, 0, 1))
    cut(house, [height, ((0, 0.35, 0), (0, -1, 0))], edge)
    cut(meshes["restaurant_seitenfluegel"], [height, ((0, -4.18, 0), (0, -1, 0))], edge)
    for model in ("restaurant_trennwand", "restaurant_schiebetuer"):
        cut(meshes[model], [height], edge)
    overhead = {"restaurant_pendel", "restaurant_wegweiser", "restaurant_panorama", "restaurant_bild",
                "restaurant_wc_schild", "restaurant_bueroschild", "restaurant_anlieferung", "wanduhr"}
    for obj in SCENE.objects:
        if obj.type != "MESH" or obj.data.name not in meshes:
            continue
        frontage = obj.location.y < 0.5 and obj.data != house
        if frontage or obj.data.name in overhead:
            obj.hide_render = True


def main():
    floor = studio()
    meshes = assemble()
    if "--draft" in sys.argv:
        SCENE.cycles.samples = 5
        SCENE.render.resolution_percentage = 50
    render("modell", (-16, -28, 16), (-1.36, 5.41, 3.06), 25.8, 1800, 1360)
    save()
    floor.location.z = -0.114
    section(meshes)
    render("schnitt", (-4.2, -11, 42), (-1.85, 6.7, 1.35), 23.54, 1800, 1510)


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    SCENE = bpy.context.scene
    main()
