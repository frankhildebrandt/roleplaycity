# Klinik Lindenholm

![Klinkerfassade mit überdachtem Eingang, Herz und Welle am Giebel](krankenhaus/klinik.png)

**54 eigene Modelle, 152 Platzierungen und 20 Sitzplätze.** Die Klinik steht am Stadtring West. Unter dem Vordach geht es geradeaus zur Anmeldung. Die korallfarbene Bodenlinie führt zur Untersuchung, die blaue ins Zweibettzimmer. Rechts geht es durch den Ostflügel zum Seitenausgang. Das Zeichen aus Herz, Welle und Sonne ist ein eigener Entwurf.

[Offener Grundriss](krankenhaus/grundriss.png) · [Untersuchungsplatz in Blender](krankenhaus/behandlung.png)

## An der Anmeldung

Neben der Klingel stehen Terminkarten mit dem Klinikzeichen. Die vordere Kante der [Eschenplatte](../examples/krankenhaus/surfaces.py) ist an den häufig berührten Stellen blank gerieben. Am niedrigeren Schreibplatz rechts steht eine Tuchbox neben dem Klemmbrett. Das gefaltete Tuch ragt aus einem ovalen Schlitz. Die [Grafik](../examples/krankenhaus/prints.py) mit Wellen, Sonne und Möwen läuft um die Schachtel herum.

Die Griffspuren verändern Farbe und Rauheit des Holzes. Platte und Frontlamellen teilen sich eine Textur, die abgenutzten Stellen liegen nur an der Platte. Am Kartenhalter glänzt die Messingkante der Griffmulde. Das Tuch bleibt auf beiden Seiten matt. Für jedes der drei Modelle reichen zwei Materialgruppen in der Nähe und eine in der Ferne.

Der [Empfang](../examples/krankenhaus/desk.py) steht bei Z −3,40 m auf dem 12 mm hohen Foyerboden. Beide [Requisiten](../examples/krankenhaus/counter.py) sind auch einzeln im Baukatalog verfügbar. Sie haben ihren Ursprung auf der Standfläche und keine Kollisionsbox. Die Höhen in der Tabelle enthalten den Foyerboden.

| ID | Maße in mm (Breite × Tiefe × Höhe) | Auflage |
| --- | --- | --- |
| `krankenhaus_kartenhalter` | 110 × 61 × 63 | Eschenplatte, 1,095 m |
| `krankenhaus_tuchbox` | 222 × 114 × 159 mit Tuch | Schreibfläche, 0,817 m |

Die [zwölf Schalter in Klint](../games/linden/klint/hospital/support.lua) verwenden dasselbe Möbel direkt auf dem jeweiligen Etagenboden. Bildschirm, Tastatur und Klemmbrett liegen dort 0,805 m über dem Boden. Die Klingel und die Vase stehen 1,083 m hoch. Das Klemmbrett ist von der Gangseite rechts neben dem Aufsatz erreichbar. Sechs Modelle mit der Endung `_en` tragen dort den [englischen Druck](../examples/krankenhaus/english.py) des East Cut Medical Center: Bildschirm, Tastatur, Klemmbrett, Aufnahmemappe, Monitor und Zeitschrift.

## Büro und Besucher-WC

Im [Ostflur](krankenhaus/ostflur.png) öffnest und schließt du die Schiebetüren mit **E**. Dafür direkt vor oder hinter der Tür stehen. Solange jemand in der Öffnung steht, bleibt die Tür offen.

| 03 · Büro | 04 · Toilette |
|---|---|
| [![Schreibtisch mit Figur, Ablage und Aktenregal](krankenhaus/arbeitsplatz.png)](krankenhaus/arbeitsplatz.png) | [![WC mit Haltegriff, Waschbecken, Seifenspender und Spiegel](krankenhaus/toilette.png)](krankenhaus/toilette.png) |
| Für den [Besucherstuhl oder den Drehstuhl](krankenhaus/buero.png) am Tisch seitlich herantreten und **E** drücken. | Von vorn an das WC herantreten. **E** setzt dich hin und lässt dich wieder aufstehen. |

Der [Ostflügel](../games/linden/placements/krankenhaus_ostfluegel.lua) nutzt vorhandene Schreibtisch-, Regal- und Sanitärmodelle aus `polizei_*` und den Handtuchhalter aus dem Motel. Die Bänke auf dem Vorplatz haben die ID `bank`. Die sechs Aufnahmemappen und die 24 Ordner sind einzeln platzierte Instanzen. Für einen eigenen Standort alle verwendeten Modelle im gemeinsamen Objektkatalog lassen.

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
- Plane eine ebene Fläche mit Platz für die Zugänge ein. Mit Vorplatz, Anbau und Dach reicht das Ensemble von X −10,52 bis +16,23 m und Z −12,82 bis +5,87 m. Höchster Punkt ist der Schornstein bei 7,45 m. Jede Instanz erhält die Geländehöhe an ihrem Standpunkt.
- `standort` ist die drehbare Gruppe für lokale Versätze. In einem eigenen Client `licht(renderer)` einmal pro Bild im [Lichthaken](grafik.md#lampen) aufrufen. Dann leuchten alle zehn Deckenlampen. Die normale Lindenholm-Szene aktualisiert Licht und [Türblätter](../games/linden/placements/schiebetueren.lua) automatisch. Für dieselben Türnummern auf Server und Client alle Gebäude mit Schiebetüren in derselben Reihenfolge bauen.
- Haupthaus, Vorplatz und Vordach haben denselben Anker. Der Ostflügel mit Dach und Weg beginnt am alten Seitendurchgang bei X 8,66 und Z −3,12 m. Beide Dächer sitzen auf `lift = 3.64`. Die Böden liegen bei 0,008 m außen, 0,012 m im Foyer und 0,017 m in den Behandlungs- und Patientenzimmern. Im Ostflur sind es 0,018 m, in Büro und WC 0,023 m.

Für einzelne Möbel genügt eine eigene Gruppe. [Sitzpunkte](../games/linden/placements/seating.lua) vor dem ersten Platzieren der Stühle und Hocker registrieren. Die komplette Klinik macht das bereits selbst.

```lua
require("games.linden.placements.seating")(objects, {"krankenhaus_wartestuhl"})
local platz = objects:group({x = 0, z = 0, yaw = 30})
platz:place("krankenhaus_rollwagen", {})
platz:place("krankenhaus_monitor", {lift = 0.9415})
platz:place("krankenhaus_wartestuhl", {x = 1.4})
```

## Quellen und Export

Die [ID-Liste](../examples/krankenhaus/recipes.py) ordnet jedem Modell sein Rezept zu. Jede ID der Klinik hat [eine gepackte Blender-Datei](../examples/krankenhaus/quellen/) und in `assets/objects/<id>/` eine `model.glb` und eine `manifest.lua`. Bei der [Liege](../examples/krankenhaus/quellen/krankenhaus_liege.blend) gehören etwa [GLB](../assets/objects/krankenhaus_liege/model.glb) und [Manifest](../assets/objects/krankenhaus_liege/manifest.lua) zusammen. LOD1, LOD2 und COL-Boxen sind im Outliner ausgeblendet. Manuelle Änderungen mit dem [RoleplayCity-Add-on](bauen.md#direkt-exportieren) exportieren. **F5** aktualisiert die Einzelmodelle im Baukatalog.

Für den [Rezeptbau](../examples/krankenhaus/build.py) brauchst du Python, Pillow ab 10.1 und Blender. Mit **Blender 5.2.4 LTS** lassen sich alle 54 gepackten Quellen bytegenau exportieren. Blender 4.5.18 erzeugt bei der neuen Fassade des Haupthauses ein abweichendes Manifest. Die Beispiele setzen `blender` im Suchpfad voraus. Der Rezeptbau akzeptiert auch `--blender PFAD`. Die Schrift kann je nach System variieren.

```sh
python3 examples/krankenhaus/build.py empfang kartenhalter tuchbox --output build/krankenhaus/probe
python3 examples/krankenhaus/build.py empfang kartenhalter tuchbox --blends examples/krankenhaus/quellen
```

Der erste Aufruf erzeugt eine Probe der Anmeldung. Der zweite ersetzt die drei Laufzeitmodelle und ihre gepackten Quellen. Manuelle Blender-Änderungen vorher sichern. Ohne `--blends` bleiben die mitgelieferten Quelldateien erhalten. Roh-GLBs, Texturen und Cache liegen standardmäßig in `build/krankenhaus/`.

Ohne IDs baut das Skript alle 54 Rezepte der Klinik und die sechs englischen Fassungen. Die `_en`-Modelle entstehen nur aus dem Rezept und haben keine eigene Blender-Datei. Dafür zuerst mit `--output build/krankenhaus/probe` vergleichen. Bei Blumenkasten, Haupthaus und Ostflügel kann der Rezeptbau von den gepackten Quellen abweichen.

## Prüfungen und Grenzen

```sh
luajit tests/krankenhaus.lua
python3 tests/krankenhaus_assets.py
python3 examples/krankenhaus/demo.py --screens build/krankenhaus/screens
blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P tests/krankenhaus_blender.py
blender -b --factory-startup --python-exit-code 1 -P examples/krankenhaus/render.py -- --samples 40
```

- Der [Wegtest](../tests/krankenhaus.lua) prüft beide Ebenen der Anmeldung und die Auflagen an allen zwölf Schaltern in Klint. An vier Klinikstandorten prüft er Wände, Möbel, Türstürze und alle 20 Sitzplätze mit dem echten Spielerradius. Hauptzugang, Seitenausgang und die Durchgänge zu Untersuchung und Patientenzimmer sind 2,68 m, 2,08 m und je 2,02 m breit.
- Der [Ostflügeltest](../tests/krankenhaus_ostfluegel.lua) prüft beide 1,20 m breiten Türen, den Schließschutz und die Wege zum Drehstuhl und zum WC bei allen 360 ganzzahligen Drehwinkeln. Der Wegtest prüft außerdem die Übertragung des Türzustands in eine zweite Welt.
- Der [Modelltest](../tests/krankenhaus_assets.py) prüft IDs, drei absteigende LODs, Dreiecke, Normalen, Indizes und eingebettete Texturen. An der Anmeldung prüft er zusätzlich beide Auflagehöhen, Materialgruppen und die Texturen für Rauheit und Metallanteil. Nach einem vollständigen Rezeptbau vergleicht `--sources build/krankenhaus` zusätzlich die importierten Dateien. Die englischen Fassungen müssen dasselbe Manifest haben wie ihr Vorbild. Der [Blender-Test](../tests/krankenhaus_blender.py) exportiert jede gepackte Quelle über das Add-on in ein temporäres Projekt.
- `--screens` benötigt eine Grafiksitzung. Die Demo zeichnet 16 PNGs in einem versteckten Fenster auf, darunter die Nahansicht `anmeldung.png`. Sie prüft Instanzen, LOD-Wechsel, Türen, Bewegung, Sitzen und F3. Die [Studioansichten](../examples/krankenhaus/render.py) entstehen aus den Spiel-GLBs und den Lua-Positionen unter `build/krankenhaus/renders/`. Für die Renderings und den Modelltest muss `luajit` im Suchpfad liegen.

Nur Büro und WC haben bedienbare Türen. Sie lassen sich schließen, aber nicht abschließen. Der Sprachchat bleibt in Reichweite hörbar. Die übrigen Durchgänge stehen offen. Durch die Fenster siehst du hinein und hinaus. An Umkleide, Untersuchung und Patientenzimmern verdeckt Milchglasfolie die untere Hälfte. Aus der Ferne sind die Scheiben gemalt. Der [Spiegel](grafik.md#spiegel-an-der-wand) zeigt den Raum. Die Wanduhren folgen der [Spielzeit](wetter.md). Armaturen, Scherenmechanik, Rollen und Monitoranzeigen sind statisch. Die 98 Kollisionsboxen vereinfachen die Umrisse. Kleine Deko, Wandschilder und Auflagen blockieren die Figur nicht.
