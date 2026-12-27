# Motel Strandläufer

Vier Zimmer mit eigenem Bad, Rezeption und 14 Sitzplätze am Meer. **Düne** hat ein Doppelbett mit zwei Nachttischen. **Reede** hat zwei quer gestellte Einzelbetten, eine gemeinsame Lampe und die Sitzecke auf der anderen Fensterseite.

![Motel an der Küstenstraße im Spiel](motel/kueste.png)

[Leuchtschild](motel/rueckschild.png) · [Giebel](motel/giebel.png) · [Außengang](motel/gang.png) · [Rezeption](motel/empfang.png) · [Düne](motel/duene.png) · [Reede](motel/reede.png) · [Bad](motel/bad.png) · [Sitzprobe](motel/sitzplatz.png)

## Lokal spielen

Im Projektordner mit [gebautem Client](../README.md#macos-auf-apple-silicon) starten. Der [Starter](../examples/motel/run.py) nutzt eine temporäre Kopie unter `build/motel/` und Verzeichnissymlinks. Getestet auf macOS. Die [Küstenszene](../examples/motel/scene.lua) läuft ohne Server und ändert keinen Inselort.

```sh
python3 examples/motel/run.py
python3 examples/motel/run.py --render
```

**WASD** zum Gehen, **Shift** zum Rennen, **Pfeiltasten** oder Ziehen mit der rechten Maustaste für den Blick. Das Mausrad zoomt. **C** wechselt die Kamera, **E** setzt dich hin oder lässt dich aufstehen, **G** winkt, **Esc** beendet die Demo.

Mit `--exe PFAD` lässt sich ein anderer Client wählen. `--render` lädt alle 48 GLBs, prüft Kamera und Sitzaktion und speichert 14 Spielansichten in `build/motel/screens/`. Das versteckte Fenster braucht Grafikzugriff.

## Mit Lua platzieren

Das [Modul](../games/linden/placements/motel.lua) nimmt eine Objektwelt, einen Ursprung und optional eine Folge von einem bis sechs Zimmern entgegen. Das Beispiel baut die beiden Varianten in einer leeren Welt.

```lua
local Objects = require("engine.world.objects")
local motel = require("games.linden.placements.motel")
local objects = Objects.new(48, function() return 0 end)
local lights = motel(objects, {x = -6, z = 0, yaw = 0}, {"duene", "reede"})
```

![Blender-Schnitt durch den Empfang und die beiden Zimmer des Lua-Beispiels](motel/schnitt.png)

- Ohne Liste entsteht `duene, reede, duene, reede` mit 191 Instanzen von 46 Modellen. Nummern und Schlüssel folgen der Zimmerfolge. Die Schilder 05 und 06 ergänzen das Set.
- Der Drehpunkt liegt mittig am Eingang der Rezeption. Bei 0° zeigt die Front nach Süden (+Z), bei 90° nach Osten (+X). Die Reihe wächst lokal in +X um je 6 m. Für vier Zimmer samt Dach und Schild X −8 bis +27,2 m und Z −7,6 bis +6,7 m auf ebenem Gelände freihalten. Stellplätze kommen hinzu.
- Vor der Zellenerzeugung aufrufen, damit Bank und Sessel ihre Sitzpunkte erhalten. Pro Zelle `cell.seats = {}` anlegen und `objects:populate(cell)` aufrufen. Die zurückgegebene Funktion passt zu `scenery.lights(renderer, cell, player)`. Vorhandene Lichtfunktionen mit aufrufen. Alle teilen acht Lichtplätze, das Motel berücksichtigt nur Quellen im Umkreis von 40 m.
- Zimmer, Badwand und Außengang teilen den Fassadenursprung. Das linke Türband ist der Drehpunkt des Türblatts. Möbel stehen bei `lift = 0.01`, Badmöbel bei `0.017`. Zum Platzieren von Gegenständen addierst du die Höhe der Ablage zum jeweiligen `lift`. Sie beträgt 1,08 m am Tresen, 0,57 m am Nachttisch, 0,557 m am Beistelltisch, 0,54 m an der Kofferablage und 0,585 m am Bett.

## Nachbauen und prüfen

[recipes.py](../examples/motel/recipes.py) verknüpft jede ID mit ihrer Quelle in [examples/motel](../examples/motel/). Fertige Modelle und Manifeste liegen unter `assets/objects/motel_*/`. Der Neubau nutzt Python 3.12 mit `greenware==0.1.7`, NumPy und Pillow. Ohne IDs erzeugt er alle Modelle. Er schreibt Zwischen-GLBs mit `LOD0_` bis `LOD2_` und `COL_`-Boxen nach `build/motel/source/` und ruft den [Projektimporter](../scripts/objects/import_asset.py) gemäß [bauen.md](bauen.md) auf.

```sh
python3 examples/motel/build.py motel_zimmer motel_leuchtschild
python3 examples/motel/build.py --check
luajit tests/motel.lua
blender --background --factory-startup --python-exit-code 1 --python examples/motel/section.py
```

- `--check` vergleicht `model.glb` und `manifest.lua` mit einem Neubau im Speicher. Andere Schriften und Bibliotheksversionen können Texturbytes verändern. Jede ID hat eine eingebettete PNG-Basistextur und eine Materialgruppe pro Stufe. 19 Modelle enthalten 40 Kollisionsboxen, 29 bleiben durchlässig.
- Der [Lua-Test](../tests/motel.lua) prüft Wege von der Straße hinter den Tresen, in alle Zimmer, Duschen und zu den Sitzplätzen. Er prüft Kamerakollision, Belegung und Aufstehen, fünf Drehwinkel über Zellgrenzen sowie zwei Motels mit gemeinsamer Modellbibliothek.
- Der optionale [Schnitt](../examples/motel/section.py) liest die LuaJIT-Platzierungen und die GLBs mit Blender 4.5. Nur für `build/motel/screens/schnitt.png` entfallen Dach, Schild und hohe Anbauteile.

**Grenzen.** Die Türen sind offen fixiert. Fenster haben freie Sicht zwischen den Sprossen und feste Kollision. Die Leuchtschrift kombiniert eine gebackene Textur mit Lua-Punktlicht. Schlüssel, Wasser und Gästebuch sind Dekoration.
