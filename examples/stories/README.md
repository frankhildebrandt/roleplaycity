# Fünf Orte auf Lindenholm

Die Anreisepunkte stehen in `games/linden/places/stories.lua`. Im gleichnamigen
Unterordner legt `sites.lua` die Bauflächen fest und `paths.lua` die Zugänge.
Die Ortsmodule platzieren die festen Gebäude und ihre Einrichtung. Die einzelnen
`story_*`-Modelle stehen auch in der Bauansicht zur Verfügung.

## Modelle

Im Projektstamm mit Python ab 3.11, Greenware 0.1.7, Pillow und NumPy ausführen.
Ohne Modellnamen verarbeitet der Builder alle 50 Rezepte. `--check` vergleicht
die erzeugten GLBs und Manifeste mit den Spieldateien, ohne diese zu verändern.

```sh
python3 examples/stories/build.py --check
python3 examples/stories/build.py --output build/stories/objects story_bogen
python3 examples/stories/build.py story_bogen
```

Die Quelldateien für den Import entstehen in `build/stories/source`.
Die fertigen Modelle liegen standardmäßig in `assets/objects`.

## Spieltests und Ansichten

```sh
./build/roleplaycity test stories
./build/roleplaycity check3d workshop
python3 examples/stories/render.py
python3 examples/stories/render.py bogen glutbucht wurzel faerberei schrott
```

Der erste Test prüft Anreisen, Wege, Sitzplätze und die begehbaren Bereiche.
Er enthält eine Treppenprobe und eine Fahrt über die Waage. Die Anzeige am
Wiegehäuschen und die Geräte in der Färberei sind statische Kulissen.

`render.py` startet den gebauten Spielclient in einem temporären Verzeichnis.
Ohne Orts-IDs nimmt er alle fünf Orte auf. Die PNGs landen in
`build/stories/screens`. Pro Ansicht meldet der Client Instanzen, Batches,
Dreiecke und Detailstufen für den Farbdurchgang der platzierten Objekte.
