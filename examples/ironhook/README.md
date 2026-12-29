# Ironhook Field

Die zehn Katalogobjekte lassen sich einzeln platzieren. Die festen Gruppen im Terminal stehen in [ironhook_hall.lua](../../games/linden/placements/ironhook_hall.lua). Die Z-Koordinaten der Gruppe beginnen bei 13056. Für Wandobjekte liegt der Ursprung unten an der Rückwand, die Vorderseite zeigt nach +Z.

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

Der folgende Lauf aktualisiert ausschließlich die zehn Katalogobjekte. Der Vergleich benötigt das Prüfskript aus dem Skill roleplaycity-assets.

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
