# Quellen der Spielfiguren

Für den Spielbetrieb reichen die GLB-Dateien und ihre Texturen in diesem Ordner. Die Bibliotheken `separates-male.glb` und `separates-female.glb` enthalten die [einzeln kombinierbaren Kleidungsstücke](../../docs/schichten.md). Der Client braucht weder Blender noch einen externen Avatar-Dienst.

Die folgenden Quelldaten sind unter [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) veröffentlicht. MakeHuman beschreibt die [Verwendung in einem eigenen Charaktergenerator](https://www.makehumancommunity.org/mpfb/faq/build_other_chargen.html) ausdrücklich.

| Quelle | Verwendete Daten |
| --- | --- |
| [MPFB 2, Abschnitt C der Lizenz](https://github.com/makehumancommunity/mpfb2/blob/30c159e4632ce72a6c0c6ec9650987cf432608cc/LICENSE.md) | Grundmodell, Formdaten für Erwachsene, Gesichtsausdrücke, Skelett und Gewichtung aus `src/mpfb/data` |
| [MakeHuman System Assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | Haut, Augen, Brauen, Wimpern, Zähne, Haare, Kleidung und Schuhe von `makehuman_system`. In den Dateien genannt sind unter anderem Data Collection AB, Joel Palmius und Jonas Hauquier. |
| [Glasses 01](https://static.makehumancommunity.org/assets/assetpacks/glasses01.html) | `spamrakuen_tbm_glasses_frames_01` und `spamrakuen_sagerfrogs_glasses_02` von spamrakuen sowie `toigo_round_glasses_leopard` von Margaret Toigo (MRT) |

Die Auswahl steht in [bake.py](../../scripts/characters/bake.py). Die Modelle wurden eingepasst, trianguliert und für 56 Gelenke gewichtet. Die Texturen wurden verkleinert und Hautkarten auf die benötigten Bereiche begrenzt. Die Spielfiguren enthalten keinen Programmcode des GPL-lizenzierten Blender-Add-ons.

[features.py](../../scripts/characters/features.py) kombiniert die Formdaten für Körperbau, Muskulatur, Gesichtszüge und Mimik. Für die sieben Outfits überträgt der Konverter die Körperverformung auf den Stoff. [source.py](../../scripts/characters/source.py) trennt die Farbflächen von Oberteil und Hose entlang der Texturinseln. Die sichtbaren Hautbereiche schließen die Unterarme bei kurzen Ärmeln ein.

[refine.py](../../scripts/characters/refine.py) verfeinert die Kopfgeometrie und den Scheitel der langen Frisur samt Formdaten. [complexion.py](../../scripts/characters/complexion.py) berechnet die Masken für Bart, Hautrötung, Glanz und Lippen. [groom.py](../../scripts/characters/groom.py) bestimmt die Wuchsrichtung, erzeugt aus den vorhandenen Haarflächen mit festem Zufallsstartwert zusätzliche Strähnen und gewichtet die beweglichen Spitzen. Bei vier Frisuren legt es auch die Form für das Tragen einer Brille an. Die Ergebnisse sind in den beiden GLB-Dateien enthalten.

## Daten neu erzeugen

Dieser Schritt ist nur für Änderungen an den Modellen nötig. Getestet auf macOS mit eingerichtetem CMake-Build unter `build/`, C++20, Python 3.12 und NumPy 2.5.5. Die Befehle im Projektverzeichnis ausführen. Beim erneuten Bauen werden die generierten Dateien in diesem Ordner ersetzt.

```sh
set -e
work=build/characters
mkdir -p "$work/system" "$work/mpfb"
revision=30c159e4632ce72a6c0c6ec9650987cf432608cc
packs=https://files.makehumancommunity.org/asset_packs
curl -fL "$packs/makehuman_system_assets/makehuman_system_assets_cc0.zip" -o "$work/system.zip"
curl -fL "$packs/glasses01/glasses01_cc0.zip" -o "$work/glasses01.zip"
curl -fL "https://codeload.github.com/makehumancommunity/mpfb2/tar.gz/$revision" -o "$work/mpfb.tar.gz"
shasum -a 256 -c <<'HASHES'
b542127a8e25547c7c29c19f2d1d2adb9a664c80396ecd694095dbc8028a0107  build/characters/system.zip
f215c58e09e31b7ee568c814067cb47704cee6da1f6fc01cffb8e9fca37bafdd  build/characters/glasses01.zip
8ba904806c11fd138585a35f739ecb84d56f4eec3839baf2a912e4ec877eb6a6  build/characters/mpfb.tar.gz
HASHES
unzip -qo "$work/system.zip" -d "$work/system"
unzip -qo "$work/glasses01.zip" -d "$work/system"
tar -xzf "$work/mpfb.tar.gz" -C "$work/mpfb" --strip-components=3 "mpfb2-$revision/src/mpfb/data"
python3.12 -m venv "$work/venv"
"$work/venv/bin/python" -m pip install numpy==2.5.5
c++ -std=c++20 -O2 -Ibuild/_deps/raylib-src/src/external scripts/characters/texture.cpp -o "$work/texture"
"$work/venv/bin/python" scripts/characters/bake.py
"$work/venv/bin/python" scripts/characters/garments.py
"$work/venv/bin/python" scripts/characters/layers.py
```

Die Reihenfolge ist wichtig. `garments.py` ergänzt die beiden frisch erzeugten GLBs einmalig um separate Oberteile, Hosen und Jacken. `layers.py` baut die beiden `layers-*.glb` für Unterwäsche, Handschuhe, Socken, Schuhe und Grundschichten aus denselben CC0-Quelldaten. Accessoires für Hände, Ohren und Gesicht entstehen direkt [in Lua](../../games/linden/character/accessories).

Bei abweichender Prüfsumme zuerst die Quelle und die Lizenz des geänderten Archivs prüfen. Für reine Geometrieänderungen lässt sich die Texturverarbeitung mit `--meshes-only` überspringen, sofern die sichtbaren Hautbereiche gleich bleiben.

## Aufgeklebte Wimpern zeichnen

`build/characters/venv/bin/python -B scripts/characters/lashes.py` zeichnet die sieben Texturen `lashes-*.png` für das vorhandene Wimpernnetz. Sie sind selbst erzeugte Projektinhalte.

## Zusätzliche Frisuren erzeugen

Die beiden Basisfiguren werden zuerst gebaut. Anschließend erzeugt `python3 scripts/characters/bake_styles.py` mit NumPy und SciPy acht GLB-Bibliotheken für die Frisuren und `strands.png`. `bake_beards.py` ergänzt vier Bibliotheken für die Bärte. Beide benutzen die Einträge im Katalog der [Frisuren](../../games/linden/character/hair_catalog.lua) und der [Bärte](../../games/linden/character/beard_catalog.lua), um für beide Grundkörper dieselbe Form auf die jeweilige Kopfoberfläche zu übertragen. Kiefer, Profil und Alter bleiben Teil der Figur. Die Haarwurzeln folgen der Kopfbreite und den Alters- und Profilformen. Die Spitzen sind an die Haar- und Endgelenke gebunden.

Je 20 Formen teilen sich eine Datei. Der Client lädt die Bibliothek bei der ersten Verwendung und teilt bereits angepasste Meshes zwischen Figuren. Die neuen Haarformen sind selbst erzeugte Projektinhalte auf den bestehenden CC0-Skeletten. Quellen und Bedienung stehen im [Frisurenkapitel](../../docs/charaktere.md#frisuren).
