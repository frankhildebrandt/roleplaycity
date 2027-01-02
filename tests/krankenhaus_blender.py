"""Run with headless Blender. Exercise the project's actual Blender add-on in a disposable project."""

from pathlib import Path
import shutil
import sys
import tempfile

import bpy

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts/objects"))
sys.dont_write_bytecode = True

from roleplaycity_blender import export_object


def verify(project, folder):
    name = folder.name
    path = ROOT / "examples/krankenhaus/quellen" / (name + ".blend")
    bpy.ops.wm.open_mainfile(filepath=str(path), load_ui=False, use_scripts=False)
    assert bpy.context.scene.unit_settings.system == "METRIC"
    visible = [obj.name for obj in bpy.context.scene.objects if not obj.hide_get()]
    assert visible == ["LOD0_" + name], (name, visible)
    for image in bpy.data.images:
        if image.source == "FILE":
            assert image.packed_file and min(image.size) > 0, (name, image.filepath)
    export_object(project, name)
    for file in ("manifest.lua", "model.glb"):
        generated = project / "assets/objects" / name / file
        assert generated.read_bytes() == (folder / file).read_bytes(), (name, file)


def main():
    work = ROOT / "build/krankenhaus"
    work.mkdir(parents=True, exist_ok=True)
    folders = sorted(folder for folder in (ROOT / "assets/objects").glob("krankenhaus_*")
                     if not folder.name.endswith("_en"))
    assert folders
    with tempfile.TemporaryDirectory(dir=work) as directory:
        project = Path(directory)
        shutil.copytree(ROOT / "scripts/objects", project / "scripts/objects")
        for folder in folders:
            verify(project, folder)
    print(f"PASS {len(folders)} packed Blender sources exported via RoleplayCity")


if __name__ == "__main__":
    main()
