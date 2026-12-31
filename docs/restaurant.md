# Kutter & Klee · Küstenküche in Lindenholm

Am **Alten Markt** steht der dreigiebelige Speicher mit Empfang, sechs gedeckten Tischen, Durchreiche und offener Küche. 14 Stühle und zwei Zweierbänke bieten 18 Gästen Platz. Im linken Seitenflügel kommen ein Bürostuhl und ein benutzbares WC hinzu. Die 406 Platzierungen teilen sich 61 eigene und 13 vorhandene Modelle.

![Restaurant mit kleinem Bürofenster links, Tageskarte und offenen Türflügeln](restaurant/front.png)

## Büro und Gäste-WC finden

Vom Eingang nach links am Empfang vorbei, dann zwischen den beiden gepolsterten Bänken hindurch. Im Vorraum liegt **links das Büro und rechts das WC**. An der jeweiligen Tür öffnet und schließt **E** das Türblatt von beiden Seiten. Wer in der Öffnung steht, verhindert das Schließen. Zum Hinsetzen an den Drehstuhl oder vor das WC gehen und **E** drücken. Erneut **E** bringt dich an den freien Ausgangspunkt zurück.

[Wegweiser](restaurant/zugang.png) · [Vorraum](restaurant/vorraum.png) · [Büro mit Tischplan](restaurant/buero.png) · [WC mit Waschtisch](restaurant/wc.png) · [Gebäudeschnitt](restaurant/schnitt.png)

## Lokal besuchen

Nach dem [Spielbuild](../README.md#aus-dem-quellcode-starten) im Projektordner starten und den Pfad zur ausführbaren Datei bei Bedarf anpassen.

```sh
python3 examples/restaurant/demo.py build/roleplaycity
```

Die [Demo](../examples/restaurant/demo.lua) beginnt am Kai. Mit **WASD** gehen, mit **Shift** laufen, mit gedrückter rechter Maustaste oder den Pfeiltasten umsehen und mit dem Mausrad zoomen. **C** wechselt die Kamera, **G** winkt, **Esc** beendet den Besuch.

Der [Starter](../examples/restaurant/demo.py) legt eine temporäre Spielkopie unter `build/restaurant/` an. Er braucht weder Server noch Sprachgeräte. Bauplan und Inselorte bleiben unverändert.

[Gastraum](restaurant/innen.png) · [Vier Gäste am Tisch](restaurant/gespraech.png) · [Küche](restaurant/kueche.png) · [Blick durch die Ausgabe](restaurant/service.png)

## In Lua einsetzen

Die [Platzierungsfunktion](../games/linden/placements/restaurant.lua) erwartet den Objektbestand und die **Mitte der Eingangsschwelle**. Dieses Beispiel erzeugt zwei Kopien mit unabhängigen Türen und Sitzplätzen auf einer eigenen ebenen Fläche.

```lua
local Objects = require("engine.world.objects")
local restaurant = require("games.linden.placements.restaurant")
local objects = Objects.new(48, function() return 0 end)
local licht = restaurant(objects, {x = 0, z = 0})
restaurant(objects, {x = 73, z = -23, yaw = 37})
```

Im eigenen Platzierungsmodul den vorhandenen Bestand `objects` verwenden. Bei 0° zeigt die Front nach +Z, bei 90° nach +X. Das Haupthaus misst 15,60 × 13,80 m, der Anbau 3,70 × 9,20 m. Mit Dach, Markisen und Tafel reichen die Bauteile lokal von X −11,82 bis +8,02 m und Z −14,82 bis +1,91 m. Ebenes Gelände wählen, da jede Instanz ihre Höhe vom Boden abliest.

Zwischen den Türflügeln bleiben 2,29 m Kollisionsbreite, an der Anlieferung 2 m. Links und rechts der Durchreiche sind je 2,22 m frei, im Küchengang rund 1,97 m. In den Vorraum führen 1,60 m, beide Innentüren haben je 1,22 × 2,42 m freie Kollisionsöffnung.

Lindenholm und die Demo binden die [Schiebetüren](../games/linden/placements/schiebetueren.lua) bereits ein. In einer eigenen Szene in `scenery.update(world)` die Funktion `require("games.linden.placements.schiebetueren").display(world)` aufrufen. Das Kollisionsobjekt bleibt an der Schwelle, das sichtbare Blatt verschwindet beim Öffnen in der Wand. Der Server überträgt den Türzustand mit dem vorhandenen Spielprotokoll. In `scenery.lights` wählt `licht(renderer, cell, player)` die acht nächstgelegenen der elf Pendelleuchten.

### Einzelteile verwenden

Die [ID-Liste mit Quellfunktionen](../examples/restaurant/recipes.py) führt zu den eigenen Modellen. Die Bauansicht erkennt sie nach **F5**. Für benutzbare Sitzmöbel einmal vor deren Platzierung `restaurant(objects)` ohne Position aufrufen.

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
| [Haupthaus](../examples/restaurant/shell.py) und [Seitenflügel](../examples/restaurant/wing.py) | `restaurant_haus` hat einen seitlichen Durchgang. `restaurant_seitenfluegel` schließt bei X −7,80 und Z −5,10 m an die Westwand an. |
| [Trennwand und Türblatt](../examples/restaurant/joinery.py) | `restaurant_trennwand` und `restaurant_schiebetuer` haben denselben Ursprung in der Öffnung. Das Blatt fährt lokal 1,29 m nach links. Einzeln im Workshop platzierte Türblätter sind statisch. |
| [Schilder](../examples/restaurant/signs.py) und [Bilder](../examples/restaurant/panorama.py) | `restaurant_wegweiser`, `restaurant_bueroschild` und `restaurant_wc_schild` hängen über den Durchgängen. `restaurant_panorama` zeigt nach einer Drehung um 180° den Hafen bei Nacht. |
| [Büro](../examples/restaurant/office.py) und [Einrichtung beider Räume](../games/linden/placements/restaurant/raeume.lua) | `restaurant_dienstplan` an der Wand, `restaurant_notebook` auf 0,761 m. Schreibtisch, Drehstuhl, Ordner, Sanitärkeramik und weitere Ausstattung stammen aus der gemeinsamen Objektbibliothek. |
| [Stühle, Bank und Tische](../examples/restaurant/furniture.py) | Ursprung am Boden, Sitzhöhe 0,47 m, Tischoberfläche 0,771 m. Sitzmöbel in Originalgröße lassen. |
| [Gedeck](../examples/restaurant/tableware.py) | Unterseite auf Tischhöhe. Auf dem Tischset 0,0034 m und für die Serviette auf dem Teller weitere 0,011 m zugeben. |
| [Empfang und Ausgabe](../examples/restaurant/service.py) | Empfang 1,091 m hoch. Die Durchreiche besteht aus drei 2 m breiten Modulen mit Aufsatz ab 1,08 m. |
| [Küchenzeile](../examples/restaurant/appliances.py) | Achsabstand 1,20 m, Arbeitsfläche 0,92 m, Topfauflage 0,961 m. |
| [Leuchten](../examples/restaurant/lights.py) | Deckenanschluss im Gastraum bei 4,05 m, im Seitenflügel bei 3,32 m mit Maßstab 0,64. |

## Prüfen und rendern

```sh
python3 -B tests/restaurant_assets.py
luajit tests/restaurant.lua
python3 examples/restaurant/demo.py build/roleplaycity --render
blender --background --factory-startup --python-exit-code 1 --python examples/restaurant/render.py
```

- Der [Assettest](../tests/restaurant_assets.py) prüft eingebettete RGB-PNGs, UVs, Flächenausrichtung, 16-Bit-Indizes, drei abnehmende Detailstufen und die Manifestzahlen.
- Die 30 Kelche verwenden das Modell `restaurant_glas` mit 756 / 172 / 106 Dreiecken bei LOD 0 / 1 / 2. Die [durchsichtigen Wände](bauen.md#dünnes-glas) teilen sich eine Materialgruppe. Rand, Stiel und Boden bilden die zweite.
- Der [Spieltest](../tests/restaurant.lua) prüft 18 Gastplätze, Belegung, Aufstehen, Sicht, Sprachreichweite, 80 Kollisionsboxen und parallele Laufspuren. Die [Raumprobe](../tests/restaurant_raeume.lua) prüft beide neuen Sitzpunkte, freie Wege, Türbedienung und Sichtschutz in zwei Ausrichtungen sowie am Markt. Sie prüft auch den Weg neben der Außenbank und den übertragenen Türzustand.
- `--render` läuft durch beide Räume, prüft alle 222 Modellstufen im versteckten Grafikfenster und schreibt Spielaufnahmen sowie `layout.tsv` nach `build/restaurant/screens/`. Der [Blender-Schritt](../examples/restaurant/render.py) verwendet diese Positionen für `modell.png`, `schnitt.png` und `build/restaurant/restaurant.blend` mit geteilten Nahmodellen. Der Schnitt öffnet die Front und entfernt Dächer, hohe Wandteile und hängende Ausstattung.

## Modelle neu erzeugen

Für den [Builder](../examples/restaurant/build.py) in einer Python-3.12-Umgebung Greenware 0.1.7 installieren. NumPy und Pillow kommen als Abhängigkeiten mit. Lokale Schriften können die Beschriftung verändern.

```sh
python3 -m pip install greenware==0.1.7
python3 examples/restaurant/build.py restaurant_seitenfluegel restaurant_schiebetuer --output build/restaurant/probe
```

Ohne ID baut das Skript alle 61 eigenen Modelle. Es legt GLBs mit `LOD0_` bis `LOD2_` und `COL_`-Boxen unter `build/restaurant/work/` ab. Ohne `--output` schreibt der [Projektimporter](bauen.md#über-eine-glb-datei) die fertigen Dateien in `assets/objects/restaurant_*/model.glb` und `manifest.lua`.

## Grenzen

Am Haupteingang auf Lindenholm öffnet sich die Tür bei Annäherung. Die Schiebetüren bieten Sichtschutz und lassen sich von beiden Seiten öffnen. Es gibt keine Verriegelung oder eigene Raumakustik. Der Sprachmodus bleibt beim Sitzen erhalten. Fenster verwenden vereinfachte Flächen. Notebook, Dienstplan, Wasserhahn und Küchengeräte sind Requisiten. Die Demo läuft für eine Person. Im regulären Spiel sind 128 Plätze konfiguriert.
