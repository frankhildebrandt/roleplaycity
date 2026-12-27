"""Install this file as a local Blender add-on. The project supplies the importer."""

import importlib.util
import re
import sys
import tempfile
from pathlib import Path
from uuid import uuid4

import bpy
from bpy.props import BoolProperty, StringProperty


bl_info = {
    "name": "RoleplayCity Objekt",
    "author": "RoleplayCity",
    "version": (1, 0, 0),
    "blender": (4, 5, 0),
    "location": "File > Export > RoleplayCity Objekt",
    "category": "Import-Export",
}
ADDON_ID = __package__ or __name__


def _bake(tools, source, name, base):
    """Keep the trusted project's modules separate from Blender and other add-ons."""
    package = "_roleplaycity_" + uuid4().hex
    spec = importlib.util.spec_from_file_location(
        package, tools / "__init__.py", submodule_search_locations=[str(tools)]
    )
    module = importlib.util.module_from_spec(spec)
    sys.modules[package] = module
    try:
        spec.loader.exec_module(module)
        importer = importlib.import_module(package + ".import_asset")
        return importer.import_asset(source, name, base)
    finally:
        for key in tuple(sys.modules):
            if key == package or key.startswith(package + "."):
                sys.modules.pop(key, None)


def export_object(project, name, *, overwrite=False):
    """Export the active scene, including its hidden LOD and collision collections."""
    root = Path(project).expanduser()
    if not root.is_absolute() or str(project).startswith(("//", "\\\\")):
        raise ValueError("Bitte einen absoluten, lokalen Projektpfad wählen.")
    if not re.fullmatch(r"[a-z][a-z0-9_]*", name):
        raise ValueError("Objekt-ID mit a–z beginnen. Danach sind auch 0–9 und _ erlaubt.")
    root = root.resolve()
    tools, base = root / "scripts" / "objects", root / "assets" / "objects"
    if not (tools / "__init__.py").is_file() or not (tools / "import_asset.py").is_file():
        raise ValueError("RoleplayCity-Importer im gewählten Projekt nicht gefunden.")
    target = base / name
    if tools.resolve() != tools or target.resolve() != target:
        raise ValueError("Importer und Zielordner müssen direkt im Projekt liegen.")
    if target.exists() and not overwrite:
        raise FileExistsError(f"Objekt „{name}“ existiert bereits. Überschreiben bitte bestätigen.")

    with tempfile.TemporaryDirectory(dir=root, prefix=".rpc-export-") as directory:
        source = Path(directory) / "scene.glb"
        result = bpy.ops.export_scene.gltf(
            filepath=str(source), export_format="GLB", use_active_scene=True,
            use_selection=False, use_visible=False, use_renderable=False,
            export_apply=True, export_yup=True, export_texcoords=True, export_normals=True,
            export_animations=False, export_lights=False, export_cameras=False,
            export_draco_mesh_compression_enable=False,
        )
        if "FINISHED" not in result:
            raise RuntimeError("Blender hat den GLB-Export abgebrochen.")
        return _bake(tools, source, name, base)


class RPCPreferences(bpy.types.AddonPreferences):
    bl_idname = ADDON_ID
    project: StringProperty(name="Vertrautes RoleplayCity-Projekt", subtype="DIR_PATH")

    def draw(self, context):
        self.layout.prop(self, "project")
        self.layout.label(text="Der Export führt Python aus scripts/objects dieses Projekts aus.", icon="INFO")


class RPCExport(bpy.types.Operator):
    bl_idname = "export_scene.roleplaycity_object"
    bl_label = "RoleplayCity Objekt"
    bl_description = "Aktive Szene mit ausgeblendeten Detailstufen und Kollisionen ins Spiel exportieren"

    asset_id: StringProperty(name="Objekt-ID", options={"SKIP_SAVE"})
    overwrite: BoolProperty(name="Vorhandenes Objekt überschreiben", options={"SKIP_SAVE"})

    def invoke(self, context, event):
        stem = Path(bpy.data.filepath).stem.lower()
        self.asset_id = re.sub(r"[^a-z0-9_]+", "_", stem).strip("_") or "objekt"
        if self.asset_id[0].isdigit():
            self.asset_id = "objekt_" + self.asset_id
        self.overwrite = False
        return context.window_manager.invoke_props_dialog(self, width=490, confirm_text="Exportieren")

    def draw(self, context):
        prefs = context.preferences.addons[ADDON_ID].preferences
        self.layout.prop(prefs, "project")
        self.layout.label(text="Nur eigene Projekte wählen. Python aus scripts/objects wird ausgeführt.", icon="INFO")
        self.layout.prop(self, "asset_id")
        self.layout.label(text=f"assets/objects/{self.asset_id}/", icon="FILE_FOLDER")
        self.layout.prop(self, "overwrite")

    def execute(self, context):
        prefs = context.preferences.addons[ADDON_ID].preferences
        try:
            asset = export_object(prefs.project, self.asset_id, overwrite=self.overwrite)
        except Exception as error:
            self.report({"ERROR"}, str(error))
            return {"CANCELLED"}
        status = f"{self.asset_id} exportiert · {len(asset.levels)} LOD · {len(asset.colliders)} Kollisionen"
        self.report({"INFO"}, status)
        return {"FINISHED"}


def menu(self, context):
    self.layout.operator(RPCExport.bl_idname)


def register():
    bpy.utils.register_class(RPCPreferences)
    bpy.utils.register_class(RPCExport)
    bpy.types.TOPBAR_MT_file_export.append(menu)


def unregister():
    bpy.types.TOPBAR_MT_file_export.remove(menu)
    bpy.utils.unregister_class(RPCExport)
    bpy.utils.unregister_class(RPCPreferences)
