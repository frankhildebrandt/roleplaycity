# Ironhook Field

Die neunzehn Katalogobjekte lassen sich einzeln platzieren. Die festen Gruppen im Terminal stehen in [ironhook_hall.lua](../../games/linden/placements/ironhook_hall.lua). Die Z-Koordinaten der Gruppe beginnen bei 13056. Für Wandobjekte liegt der Ursprung unten an der Rückwand, die Vorderseite zeigt nach +Z.

| ID | Verwendung |
| --- | --- |
| `ironhook_signal` | Leuchtplakat für Signal Records |
| `ironhook_pier` | Leuchtplakat für Pier Coffee |
| `ironhook_sterling` | Leuchtplakat für Sterling Florist |
| `ironhook_harbor` | Klinter Hafenpanorama |
| `ironhook_directory` | Stadtplan mit den sechs Zielen der Abfahrtstafel |
| `ironhook_cigarettes` | Zigarettenautomat mit sechs Zugknöpfen, 0,85 × 0,67 × 1,72 m |
| `ironhook_bin` | Abfalleimer mit Metallrand |
| `ironhook_phone` | Wandtelefon mit Hörer und Münzschlitz |
| `ironhook_news` | Zeitungskasten mit einer Ausgabe der Ledger News |
| `ironhook_terrazzo` | Bodeneinlage mit Messingrand, 6 × 3 m, ohne Kollision |
| `ironhook_twin` | Zweimotorige Turbopropmaschine mit Fahrwerk, Bremsklötzen und elf Kollisionskörpern |
| `ironhook_gate_leaf` | Beidseitig gebürsteter Schiebeflügel mit Sichtfenster und Bügelgriffen |
| `ironhook_security_leaf` | Schmaler Türflügel der Sicherheitskontrolle mit Drahtglas, Edelstahlgriff und Trittblech |
| `ironhook_gate_frame` | Edelstahlrahmen mit Lichtleisten und Statusanzeige |
| `ironhook_guard_steel` | Verzinkte Vorfeldabsperrung mit Warnmanschetten und verschraubten Fußplatten |
| `ironhook_seat_teal` | Sitz- und Lehnenpolster aus grünblauem Kunstleder für einen Flughafenplatz |
| `ironhook_seat_blue` | Gleiches Polsterpaar in Marineblau, nur im Katalog |
| `ironhook_armchair_blue` | Clubsessel mit marineblauem Kunstleder und Messingfüßen, nur im Katalog |
| `ironhook_armchair_chestnut` | Gleiche Form mit etwas matterem, kastanienbraunem Leder, nur im Katalog |

Die [Vorfeldmaschine](aircraft.py) steht bei X = 103 und Z = 13140 mit einer Drehung von −117°. Die Nase zeigt im Modell nach +Z. [Rumpf](fuselage.py), [Triebwerke](nacelles.py), [Tragflächen](airfoils.py) und [Fahrwerk](landing.py) teilen sich die [Lackierung](livery.py). Die Maschine ist ein abgestelltes Objekt. **twin**, **prop**, **fin** und **wing** zeigen die Konturen aus vier Richtungen.

Für das [Vorfeldtor](gate.py) wird derselbe Flügel zweimal an der vorhandenen Schiebetür gezeichnet. Der rechte Flügel ist um 180° gedreht. Beide Flügel folgen der Bewegung ihrer Kollisionskörper. Die Ansichten `gatefront`, `gateopen`, `guardsteel` und `hidestitch` lassen sich einzeln über das vierte Argument von `check3d klint` aufrufen.

Die [Absperrung](guard.py) steht mit den Fußplatten auf Y = 0,033 m. Die Pfosten liegen bei X = −2,35 m, 0 m und +2,35 m. Die Kollision gehört zum [Terminaleingang](../../games/linden/klint/airport/terminal/entrance.lua).

Jeder der 90 Plätze im Gebäude und der zehn Plätze an der Vorfahrt trägt ein [Polsterpaar](seat.py) im ursprünglichen Grünblau `#394946`. Das Modell übernimmt die Standfläche des Gestells als Ursprung. Die Sitzfläche endet bei Y = 0,5085 m, die Lehne liegt bei Z = 0,29 m. Das Metallgestell, die Kollision und der Sitzpunkt gehören zur [Wartebank](../../games/linden/klint/airport/terminal/fixtures.lua).

Die [Sessel](armchair.py) stehen mit den Füßen auf Y = 0. Bei 0° liegt die Lehne in Richtung +Z, der Gast schaut nach −Z. Der lokale Sitzpunkt liegt bei (0, 0.430, 0). [upholstery.py](upholstery.py) glättet die Polster vor der UV-Aufteilung. Aus der Narbung des Bezugs entstehen über [finish.py](../finish.py) die Normalen- und Rauheitskarten.

An den drei Zigarettenautomaten öffnet **I**, dann **B** das Sortiment. Eine Packung mit 20 Zigaretten kostet 8,00 EUR. Bar- und Kartenzahlung nutzen die normale Ladenkasse. Telefone und Zeitungskästen sind statische Kulissen. Die Leuchtplakate haben dieselbe Bildfläche von 1,4 × 2,1 m. Für einen Motivwechsel genügt es, die ID in der Platzierung zu ändern. Eigene Drucke kommen in [prints.py](prints.py), der Zigarettenautomat in [cigarettes.py](cigarettes.py), die Rahmen und übrigen Requisiten in [fixtures.py](fixtures.py). Die Druckvorlage des Stadtplans verwendet über [plan.lua](plan.lua) die Küsten, Brücken, Straßen und Haltepunkte der Spielwelt sowie [die Reihenfolge der Tafel](../../games/linden/klint/airport/destinations.lua). Nach Änderungen daran die Modelle neu bauen.

## Bauen und prüfen

Vom Projektstamm aus mit LuaJIT, Python 3.12 und den macOS-Schriften Arial Bold, DIN Condensed Bold und Georgia Bold. Der erste Lauf erstellt die Quellmodelle und einen Probeimport im Build-Verzeichnis.

```sh
python3.12 -m venv build/ironhook-env
source build/ironhook-env/bin/activate
python -m pip install -r examples/shop/requirements.txt numpy
python examples/ironhook/build.py
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/ironhook-assets/*.glb --output build/ironhook-assets/objects
```

Der folgende Lauf aktualisiert die achtzehn Katalogobjekte. Für einzelne Modelle die gewünschten IDs angeben, zum Beispiel `python examples/ironhook/build.py ironhook_seat_teal --output assets/objects`. Der Vergleich benötigt das Prüfskript aus dem Skill roleplaycity-assets.

```sh
python examples/ironhook/build.py --output assets/objects
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/ironhook-assets/*.glb
./build/roleplaycity test klint_airport
./build/roleplaycity test doors
./build/roleplaycity test objects
./build/roleplaycity test seating
./build/roleplaycity check3d klint build/ironhook
```

Die Ansichten `printwall`, `newsstand`, `harborprint`, `directory`, `klintlounge` und `barrier` zeigen die neuen Modelle im Terminal. `apronentry` und `rampnight` zeigen den Weg vom Vorfeld zur Halle.

Die Ansichten `cigarettes`, `dutyvend` und `taxivend` zeigen die drei Automaten bei den Telefonen, beim Geldautomaten und am Vorplatz.
