# Autohaus Lindenholm

![Schauraum mit zwei Spielern am Beratungstisch, Podest links und Übergabe rechts](autohaus/ensemble.png)

## Lokal besuchen

Nach dem [Spielbuild](../README.md#aus-dem-quellcode-starten) im Projektordner starten. Die Modelle sind bereits importiert.

```sh
./build/roleplaycity play --game autohaus --port 27286
```

Die [Demo](../games/autohaus/init.lua) öffnet zwei lokale Fenster. Auf **B06 Ostend** schaut ihr zum Eingang. Mit **WASD** gehen, mit der rechten Maustaste umsehen, mit **C** die Perspektive wechseln. **E** setzt euch neben einem freien Sessel hin und lässt euch wieder aufstehen. Je drei Plätze stehen an zwei Tischen, einer hinter der Theke. **Esc** schließt das aktive Fenster.

Im normalen Spiel steht das Autohaus am **Osttor**. Du erreichst es über **Tab → Gebäude → Autohaus**. B06 bleibt frei. Die Demo ergänzt elf Kiefern. Beide Standorte nutzen [warmes Licht](../games/linden/placements/lamps.lua) an den sechs Ringleuchten.

[Außenansicht](autohaus/aussen.png) · [Küstenwagen und Preistafel](autohaus/angebot.png) · [Empfang](autohaus/empfang.png) · [Felgen und Lacke](autohaus/felgen.png) · [Schnittansicht aus Blender](autohaus/grundriss.png)

## In Lua platzieren

Die [Platzierungsfunktion](../games/linden/placements/autohaus.lua) erhält die Objektwelt und die Mitte der Türschwelle. Beim Erstellen einer eigenen Welt etwa neben `lakeside(objects)` in [placements/init.lua](../games/linden/placements/init.lua) aufrufen. Die Demo enthält diesen Aufbau schon.

```lua
local autohaus = require("games.linden.placements.autohaus")
autohaus(objects, {x = 388, z = 64, yaw = 0})
```

`yaw` dreht die Gruppe in Grad. Bei 0° zeigt die Front nach Süden (+Z), bei 90° nach Osten (+X). Die Halle misst rund 24 × 16 m. Mit Vorplatz und Dach reicht sie lokal von X −16 bis +20 m und Z −16,59 bis +8 m. Der Haupteingang misst 3,35 × 2,95 m, das Seitentor an der Übergabe hinten rechts 4,71 × 3,39 m.

**Ebenen Boden wählen.** Jede Instanz folgt dem Gelände. `lift` addiert Meter. Der Hallenboden liegt bei 0,012 m, das Pflaster bei 0,009 m. Vom jeweiligen Fußpunkt aus liegen die Reifenspur bei 0,184 m, der Tresen bei 1,08 m und die Schlüsselablage bei 0,806 m. Schilder an der Wand drehen um die Mitte der unteren Rückkante.

Eine einzelne Sitzgruppe in einer neuen Objektwelt braucht den Sitzpunkt vor der ersten Platzierung. Der komplette Bausatz registriert ihn selbst.

```lua
objects:define("autohaus_sessel", {seats = {{z = 0.0725}}})
local tisch = objects:group({x = 388, z = 64, yaw = 25})
tisch:place("autohaus_beratungstisch", {})
tisch:place("autohaus_sessel", {x = -1, yaw = 90})
tisch:place("autohaus_sessel", {x = 1, yaw = -90})
```

## Einzelmodelle

Jede ID beginnt mit `autohaus_` und hat eine eigene Funktion in den [Quellen](../examples/autohaus/). In `assets/objects/<ID>/` liegen [model.glb](../assets/objects/autohaus_halle/model.glb) und [manifest.lua](../assets/objects/autohaus_halle/manifest.lua). In der Bauansicht lädt **F5** die Modelle, **F3** zeigt Kollisionen.

| Quelle | IDs ohne Präfix |
| --- | --- |
| [Hülle](../examples/autohaus/halle.py) und [Dach](../examples/autohaus/dach.py) | `halle` |
| [Schilder](../examples/autohaus/schilder.py) und [Übergabe](../examples/autohaus/uebergabe.py) | `fassadenschild`, `hafenuhr`, `wandbild`, `uebergabeschild`, `uebergabefeld`, `schleife`, `ringlicht` |
| [Vorplatz](../examples/autohaus/vorplatz.py) | `pflaster`, `stele`, `kuebel`, `strandhafer` |
| [Wagen](../examples/autohaus/wagen.py), [Karosserie](../examples/autohaus/karosserie.py) und [Räder](../examples/autohaus/raeder.py) | `kuestenwagen` |
| [Ausstellung](../examples/autohaus/ausstellung.py) und [Farben](../examples/autohaus/muster.py) | `fahrzeugpodest`, `preisaufsteller`, `prospektstaender`, `prospekt`, `felgendisplay`, `lackwand`, `lackfaecher` |
| [Beratung](../examples/autohaus/beratung.py) und [Empfang](../examples/autohaus/verkauf.py) | `sessel`, `beratungstisch`, `teppich`, `verkaufstheke`, `terminal`, `schluessel` |

97 Instanzen teilen 26 Modelle mit drei Detailstufen und eingebetteten PNG-Basistexturen. Beide Autos nutzen denselben Entwurf, die Schleife ist separat. 35 Kollisionsboxen bilden die Hülle mit offenen Fenstern über den Brüstungen. Boden, Prospekte, Preisaufsteller und kleine Deko bleiben durchlässig.

## Erzeugen und prüfen

Die [Modellrezepte](../examples/autohaus/build.py) benötigen Python ab 3.11 und `greenware==0.1.7` mit NumPy und Pillow. Der erste Befehl schreibt GLBs mit `LOD0_` bis `LOD2_` und `COL_` nach `build/autohaus/quellen/` und aktualisiert alle 26 Modelle über den [Projektimporter](../scripts/objects/import_asset.py). Der zweite exportiert nur den Wagen zur Probe.

```sh
python3 examples/autohaus/build.py
python3 examples/autohaus/build.py autohaus_kuestenwagen --output build/autohaus/probeexport
python3 examples/autohaus/test_assets.py
luajit tests/autohaus.lua
python3 examples/autohaus/spiel.py --test
python3 examples/autohaus/spiel.py
blender -b --factory-startup --python-exit-code 1 --python examples/autohaus/grundriss.py
```

Der [Assettest](../examples/autohaus/test_assets.py) prüft Import, Manifeste, Dreiecke, Texturen und Kollisionen. Der [Lauftest](../tests/autohaus.lua) deckt Demo, 360 Drehwinkel, Doppelplatzierung, beide Zugänge, Kamerasicht, Sitzrichtung und Belegung ab. Der [Zweispielertest](../tests/autohaus_clients.lua) nutzt lokales UDP, ein verborgenes Spielfenster und simulierte Audiogeräte.

[Spielaufnahmen](../examples/autohaus/fotos.lua) und [Blender-Schnitt](../examples/autohaus/grundriss.py) landen in `build/autohaus/bilder/`. Der Schnitt lädt die Lua-Positionen per LuaJIT und blendet Dach, hohe Frontteile, Leuchten und Vorplatz aus. Getestet auf macOS mit Blender 4.5. Die Spielaufnahmen benötigen eine Grafiksitzung und symbolische Links. Beim Neubau kann sich die Schrift je nach System ändern.

**Grenzen.** Beide Zugänge sind dauerhaft offen. Die Hafenuhr folgt der [Spielzeit](wetter.md). Die Fahrzeuge sind statisch. Preise und Ausstattung dienen dem Rollenspiel. Fahrbetrieb, Kaufabwicklung und eigene Raumakustik sind nicht enthalten.
