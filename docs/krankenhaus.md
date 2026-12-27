# Klinik Lindenholm

![Klinkerfassade mit überdachtem Eingang, Herz und Welle am Giebel](krankenhaus/klinik.png)

**43 eigene Modelle, 87 Platzierungen und 17 Sitzplätze.** Unter dem Vordach geht es geradeaus zur Anmeldung. Die korallfarbene Bodenlinie führt zur Untersuchung, die blaue ins Zweibettzimmer. Rechts geht es zum Seitenausgang. Das Zeichen aus Herz, Welle und Sonne ist ein eigener Entwurf. Die beiden Bänke auf dem Vorplatz verwenden die vorhandene ID `bank`.

[Offener Grundriss](krankenhaus/grundriss.png) · [Untersuchungsplatz in Blender](krankenhaus/behandlung.png)

## Lokal begehen

Im Projektordner mit [gebautem Client](../README.md#aus-dem-quellcode-starten) und Python 3.9 oder neuer starten.

```sh
python3 examples/krankenhaus/demo.py
```

Der [Starter](../examples/krankenhaus/demo.py) sucht `build/roleplaycity` bzw. `build/Release/roleplaycity.exe`. Mit `--engine PFAD` wählst du einen anderen Build. Die [Offline-Demo](../examples/krankenhaus/demo.lua) nutzt B05 Stadttor nur für diesen Prozess. Du startest zehn Meter vor dem Eingang. Bauplan und feste Inselorte bleiben unverändert.

**WASD** bewegt die Figur, **Shift** beschleunigt. Mit den **Pfeiltasten** oder gezogener **rechter Maustaste** siehst du dich um. **C** wechselt die Perspektive, **E** setzt dich auf einen freien Platz und lässt dich wieder aufstehen. **F3** zeigt die Kollisionsboxen, **Esc** beendet den Rundgang.

Direkt aus dem Spiel stammen die Ansichten von [Eingang](krankenhaus/eingang.png), [Empfang](krankenhaus/empfang.png), [Wartebereich mit Figur](krankenhaus/warten.png), [Untersuchung](krankenhaus/untersuchung.png), [Scherenliege](krankenhaus/liege.png) und [Patientenzimmer](krankenhaus/zimmer.png).

## In Lua einsetzen

Die [Platzierungsfunktion](../games/linden/placements/krankenhaus.lua) in einem eigenen Modul vor dem Erzeugen der Welt aufrufen. `objects` ist die bestehende Instanz von `engine.world.objects`. Dieses Beispiel entspricht der Demo.

```lua
local klinik = require("games.linden.placements.krankenhaus")
local standort, licht = klinik(objects, {x = -255, z = 62, yaw = 0})
```

- Drehpunkt ist die Mitte der Hauptschwelle. Ein Meter entspricht einer Spieleinheit. Bei 0° liegt die Front im Süden (+Z), bei 90° im Osten (+X). Das Haus reicht in lokaler Richtung −Z nach hinten.
- Plane eine ebene Fläche mit Platz für die Zugänge ein. Die Hülle misst 17,60 × 12,48 m. Mit Vorplatz und Dach reicht das Ensemble von X −10,52 bis +10,52 m und Z −12,82 bis +5,87 m. Höchster Punkt ist der Schornstein bei 7,45 m. Jede Instanz erhält die Geländehöhe an ihrem Standpunkt.
- `standort` ist die drehbare Gruppe für lokale Versätze. Optional im Client `licht(renderer)` nahe der Klinik aus `scenery.lights` aufrufen. Die acht Deckenlampen belegen zusammen alle acht Lichtplätze des Renderers. Bei mehreren Kliniken die nächstgelegene wählen.
- Hülle, Dach, Vorplatz und Vordach nutzen denselben Grundrissanker. Das Dach sitzt auf `lift = 3.64`. Möbel stehen auf ihrem Bodenpunkt, Wandobjekte hängen an der hinteren Mitte und Leuchten am oberen Anschluss. Die Böden liegen bei 0,008 m außen, 0,012 m im Foyer und 0,017 m in den Zimmern.

Für einzelne Möbel genügt eine eigene Gruppe. [Sitzpunkte](../games/linden/placements/krankenhaus_sitze.lua) vor dem ersten Platzieren der Stühle und Hocker registrieren. Die komplette Klinik macht das bereits selbst.

```lua
require("games.linden.placements.krankenhaus_sitze")(objects)
local platz = objects:group({x = 0, z = 0, yaw = 30})
platz:place("krankenhaus_rollwagen", {})
platz:place("krankenhaus_monitor", {lift = 0.9415})
platz:place("krankenhaus_wartestuhl", {x = 1.4})
```

## Quellen und Export

Die [ID-Liste](../examples/krankenhaus/recipes.py) ordnet jedem Modell sein Rezept zu. Jede ID hat [eine gepackte Blender-Datei](../examples/krankenhaus/quellen/) und in `assets/objects/<id>/` eine `model.glb` und eine `manifest.lua`. Bei der [Liege](../examples/krankenhaus/quellen/krankenhaus_liege.blend) gehören etwa [GLB](../assets/objects/krankenhaus_liege/model.glb) und [Manifest](../assets/objects/krankenhaus_liege/manifest.lua) zusammen. LOD1, LOD2 und COL-Boxen sind im Outliner ausgeblendet. Manuelle Änderungen mit dem [RoleplayCity-Add-on](bauen.md#direkt-exportieren) exportieren. **F5** aktualisiert die Einzelmodelle im Baukatalog.

Für den [Rezeptbau](../examples/krankenhaus/build.py) brauchst du Blender 4.5, Python und Pillow ab 10.1. Die Beispiele setzen `blender` im Suchpfad voraus. Der Rezeptbau akzeptiert auch `--blender PFAD`. Die Schrift kann je nach System variieren.

```sh
python3 examples/krankenhaus/build.py liege --output build/krankenhaus/probe
python3 examples/krankenhaus/build.py --blends examples/krankenhaus/quellen
```

Der erste Aufruf erzeugt eine Probe. Der zweite ersetzt alle 43 Laufzeitmodelle und die gepackten Quellen. Manuelle Blender-Änderungen vorher sichern. Ohne `--blends` bleiben die mitgelieferten Quelldateien erhalten. Roh-GLBs, Texturen und Cache liegen standardmäßig in `build/krankenhaus/`.

## Prüfungen und Grenzen

```sh
luajit tests/krankenhaus.lua
python3 tests/krankenhaus_assets.py
python3 examples/krankenhaus/demo.py --screens build/krankenhaus/screens
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P tests/krankenhaus_blender.py
blender -b --factory-startup --python-exit-code 1 -P examples/krankenhaus/render.py -- --samples 40
```

- Der [Wegtest](../tests/krankenhaus.lua) prüft 0°, 37° und 90°, Wände, Möbel, Türstürze und alle Sitzplätze mit dem echten Spielerradius. Hauptzugang, Seitenausgang und die beiden Zimmerdurchgänge sind 2,68 m, 2,08 m und je 2,02 m breit. Es gibt elf Stühle, zwei Hocker und vier Bankplätze.
- Der [Modelltest](../tests/krankenhaus_assets.py) prüft IDs, drei absteigende LODs, Dreiecke, Normalen, Indizes und eingebettete Basistexturen. Nach einem vollständigen Rezeptbau vergleicht `--sources build/krankenhaus` zusätzlich die importierten Dateien. Der [Blender-Test](../tests/krankenhaus_blender.py) exportiert jede gepackte Quelle über das Add-on in ein temporäres Projekt.
- `--screens` benötigt eine Grafiksitzung. Die Demo zeichnet zehn PNGs in einem versteckten Fenster auf und prüft Instanzen, LOD-Wechsel, Bewegung, Sitzen und F3. Die [Studioansichten](../examples/krankenhaus/render.py) entstehen aus den Spiel-GLBs und den Lua-Positionen unter `build/krankenhaus/renders/`. Für die Renderings und den Modelltest muss `luajit` im Suchpfad liegen.

Die Türen stehen offen und die Fenster sind deckend. Die Wanduhren folgen der [Spielzeit](wetter.md). Scherenmechanik, Rollen und Monitoranzeigen sind statisch. Liegen, Höhenverstellung und medizinische Aktionen sind keine Spielinteraktionen. Die 64 Kollisionsboxen des Ensembles vereinfachen die Umrisse. Kleine Deko, Schilder an der Wand und Auflagen blockieren die Figur nicht.
