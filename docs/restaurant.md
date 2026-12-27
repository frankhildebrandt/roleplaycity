# Kutter & Klee · Küstenküche in Lindenholm

52 Modelle bilden einen dreigiebeligen Speicher mit Empfang, sechs gedeckten Tischen und offener Küche. Die 337 Platzierungen teilen sich die Modelle. 14 Stühle und zwei Zweierbänke ergeben 18 Sitzplätze.

![Eingang am Kai mit Kutterwappen, Tageskarte und zwei offenen Türflügeln](restaurant/front.png)

## Lokal besuchen

Nach dem [Spielbuild](../README.md#aus-dem-quellcode-starten) im Projektordner starten und den Pfad zur ausführbaren Datei bei Bedarf anpassen.

```sh
python3 examples/restaurant/demo.py build/roleplaycity
```

Die [Demo](../examples/restaurant/demo.lua) beginnt am Kai. Mit **WASD** gehen, mit **Shift** laufen, mit gedrückter rechter Maustaste oder den Pfeiltasten umsehen und mit dem Mausrad zoomen. **C** wechselt die Kamera, **E** setzt dich hin oder lässt dich aufstehen, **G** winkt, **Esc** beendet den Besuch.

Der [Starter](../examples/restaurant/demo.py) legt eine temporäre Spielkopie unter `build/restaurant/` an. Er braucht weder Server noch Sprachgeräte. Bauplan, Katalogdatei und feste Inselorte bleiben unverändert.

[Gastraum](restaurant/innen.png) · [Vier Gäste am Tisch](restaurant/gespraech.png) · [Küche](restaurant/kueche.png) · [Blick durch die Ausgabe](restaurant/service.png) · [Dachschnitt aus Blender](restaurant/schnitt.png)

## In Lua einsetzen

Die [Platzierungsfunktion](../games/linden/placements/restaurant.lua) erwartet den Objektbestand und die **Mitte der Eingangsschwelle**. Dieses Beispiel erzeugt zwei Kopien auf einer eigenen ebenen Fläche.

```lua
local Objects = require("engine.world.objects")
local restaurant = require("games.linden.placements.restaurant")
local objects = Objects.new(48, function() return 0 end)
local licht = restaurant(objects, {x = 0, z = 0})
restaurant(objects, {x = 73, z = -23, yaw = 37})
```

Im eigenen Platzierungsmodul den vorhandenen Bestand `objects` verwenden. Bei 0° zeigt die Front nach +Z, bei 90° nach +X. Das Haus misst 15,60 × 13,80 m. Mit Dach, Markisen und Tafel reichen die Bauteile lokal von X −8,02 bis +8,02 m und Z −14,82 bis +1,91 m. **Ebenes Gelände wählen**, da jede Instanz ihre Höhe vom Boden abliest. Wege vor beiden Türen freihalten.

Zwischen den Türflügeln bleiben 2,29 m Kollisionsbreite, an der Anlieferung 2 m. Links und rechts der Durchreiche sind je 2,22 m frei, im Küchengang rund 1,97 m.

Optional `licht(renderer)` in `scenery.lights` aufrufen. Die acht Pendelleuchten nutzen zusammen alle acht Lichtplätze des Renderers. Die Demo bindet sie bereits ein.

### Einzelteile verwenden

Die [ID-Liste mit Quellfunktionen](../examples/restaurant/recipes.py) führt zu jedem Modell. `restaurant_haus` enthält die leere Hülle. Die Bauansicht erkennt die Einzelmodelle nach **F5**. Für benutzbare Sitzmöbel einmal vor deren Platzierung `restaurant(objects)` ohne Position aufrufen.

```lua
restaurant(objects)
local ecke = objects:group({x = 12, z = 4, yaw = 30})
ecke:place("restaurant_tisch", {})
ecke:place("restaurant_bank", {z = 0.99, yaw = 180})
ecke:row("restaurant_stuhl", {x = -0.46, z = -0.92, dx = 0.92, count = 2})
ecke:place("restaurant_teller", {x = -0.46, z = 0.29, lift = 0.771})
```

| Bauteil | Bezug zum Aufstellen |
| --- | --- |
| [Stühle, Bank und Tische](../examples/restaurant/furniture.py) | Ursprung am Boden, Sitzhöhe 0,47 m, Tischoberfläche 0,771 m. Sitzmöbel in Originalgröße lassen. |
| [Gedeck](../examples/restaurant/tableware.py) | Unterseite auf Tischhöhe. Auf dem Tischset 0,0034 m und für die Serviette auf dem Teller weitere 0,011 m zugeben. |
| [Empfang und Ausgabe](../examples/restaurant/service.py) | Empfang 1,091 m hoch. Die Durchreiche besteht aus drei 2 m breiten Modulen mit Aufsatz ab 1,08 m. |
| [Küchenzeile](../examples/restaurant/appliances.py) | Achsabstand 1,20 m, Arbeitsfläche 0,92 m, Topfauflage 0,961 m. |
| [Leuchten](../examples/restaurant/lights.py) | Unterkante der Pendelleuchte bei 2,61 m, Deckenanschluss bei 4,05 m. |

## Prüfen und rendern

```sh
python3 -B tests/restaurant_assets.py
luajit tests/restaurant.lua
python3 examples/restaurant/demo.py build/roleplaycity --render
blender --background --factory-startup --python-exit-code 1 --python examples/restaurant/render.py
```

- Der [Assettest](../tests/restaurant_assets.py) prüft eingebettete RGB-PNGs, UVs, Flächenausrichtung, 16-Bit-Indizes, drei abnehmende Detailstufen und die Manifestzahlen.
- Der [Spieltest](../tests/restaurant.lua) prüft beide Drehungen, 18 erreichbare Plätze, Belegung, Aufstehen, Sicht und Sprachreichweite, 60 Kollisionsboxen und zwei parallele Laufspuren durch Türen und Servicegänge. Ein weiterer Durchlauf verwendet eine eigene Inselkopie.
- `--render` prüft alle 156 Modellstufen im versteckten Grafikfenster und schreibt Spielaufnahmen sowie `layout.tsv` nach `build/restaurant/screens/`. Der optionale [Blender-Schritt](../examples/restaurant/render.py) verwendet diese Positionen für `modell.png`, `schnitt.png` und `build/restaurant/restaurant.blend` mit geteilten Nahmodellen. Nur im Schnitt fehlen Dach, Front und Pendelleuchten.

## Modelle neu erzeugen

Für den [Builder](../examples/restaurant/build.py) in einer Python-3.12-Umgebung Greenware 0.1.7 installieren. NumPy und Pillow kommen als Abhängigkeiten mit. Lokale Schriften können die Beschriftung verändern.

```sh
python3 -m pip install greenware==0.1.7
python3 examples/restaurant/build.py restaurant_stuhl --output build/restaurant/probe
```

Ohne ID baut das Skript alle 52 Modelle. Es legt GLBs mit `LOD0_` bis `LOD2_` und `COL_`-Boxen unter `build/restaurant/work/` ab. Ohne `--output` schreibt der [Projektimporter](bauen.md#über-eine-glb-datei) die fertigen Dateien in `assets/objects/restaurant_*/model.glb` und `manifest.lua`.

## Grenzen

Die Türen stehen fest offen. Die Fenster haben offene Rahmen mit Wandkollision, die Gläser deckende Farben. Kleinteile blockieren niemanden. Geräte, Klingel und Speisen sind Requisiten. Bestellablauf und eigene Raumakustik fehlen. Die Demo läuft für eine Person. Im regulären Spiel können weiterhin höchstens 16 Personen gleichzeitig teilnehmen.
