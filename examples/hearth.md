# Feuerstellen

[hearth.py](hearth.py) baut Feuerkästen, Holz und Glut. Die besonderen
UV-Bereiche kennzeichnen das Feuer im [Vertex-Shader](../shaders/fire_uv.glsl)
und im [Flammenmaterial](../shaders/hearth.glsl). Beim Export müssen diese
Koordinaten erhalten bleiben. Das statische Vorschaubild zeigt nur die
Grundfarbe. Flammenbewegung und flackerndes Licht sind im Spiel sichtbar.
Die Animation löst weder Schaden noch Brandausbreitung aus.

## Modelle bauen

Vom Projektstamm aus mit der Python-Umgebung für Greenware und Pillow ausführen.

```sh
python3 examples/eigenheim/build.py --work build/hearth/work --output build/hearth/objects eigenheim_kaminwand eigenheim_ofen
python3 examples/pizzeria/build.py --work build/hearth/work --output build/hearth/objects pizzeria_ofen
python3 examples/fishery/build.py --work build/hearth/work --output build/hearth/objects fishery_fassofen fishery_raeucherhof
python3 examples/stories/build.py --work build/hearth/work --output build/hearth/objects story_feuer
python3 ~/.codex/skills/roleplaycity-assets/scripts/check.py build/hearth/work/*.glb --output build/hearth/objects
```

Je Modell die geprüften Dateien `model.glb` und `manifest.lua` zusammen aus
`build/hearth/objects/<id>/` nach `assets/objects/<id>/` übernehmen.

## Im Spiel prüfen

```sh
python3 scripts/shaders/check.py
python3 scripts/shaders/compile.py --check
./build/local/roleplaycity test eigenheim
./build/local/roleplaycity test fishery
./build/local/roleplaycity check3d klint build/klint-transit crownfire,crownfire2
```
