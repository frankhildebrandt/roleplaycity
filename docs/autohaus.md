# Autohaus Lindenholm

![Schauraum mit zwei Spielern am Beratungstisch](autohaus/ensemble.png)

Im Schauraum stehen keine Autos mehr. Die Bilder zeigen noch den früheren Ausstellungswagen links und den Wagen auf dem Übergabefeld rechts.

## Lokal besuchen

Nach dem [Spielbuild](../README.md#aus-dem-quellcode-starten) im Projektordner starten. Die Modelle sind bereits importiert.

```sh
./build/roleplaycity play --game autohaus --port 27286
```

Die [Demo](../games/autohaus/init.lua) öffnet zwei lokale Fenster. Auf **B06 Ostend** schaut ihr zum Eingang. Mit **WASD** gehen, mit der rechten Maustaste umsehen, mit **C** die Perspektive wechseln. **E** setzt euch neben einem freien Platz hin und lässt euch wieder aufstehen. **Esc** schließt das aktive Fenster.

Im normalen Spiel steht das Autohaus am **Osttor**. Du erreichst es über **M → Gebäude → Autohaus**. B06 bleibt frei. Die Demo ergänzt elf Kiefern. Beide Standorte nutzen [warmes Licht](../games/linden/placements/lamps.lua) an acht Ringleuchten.

## Auto kaufen

Am Empfang öffnet **E** das Angebot. [Kauf, Schlüssel und Abholung](autos.md#eigenes-auto) funktionieren wie bei den Händlern auf Klint. Die drei Übergabeplätze liegen rechts auf dem Vorplatz.

## Büro und WC

Hinter dem Empfang geht es links ins **Büro** und rechts ins **WC**. Stell dich direkt vor die Schiebetür, öffne sie mit **E**, geh über die Schwelle und schließe sie mit **E** von innen. Solange jemand in der Öffnung steht, bleibt die Tür offen. Beide Spieler sehen denselben Türzustand.

| [Büro mit zwei Sitzplätzen](autohaus/buero.png) | [WC mit Waschtisch](autohaus/wc.png) |
| --- | --- |
| ![Gespräch am Schreibtisch](autohaus/buero.png) | ![WC mit blickdichtem Oberlicht](autohaus/wc.png) |

Die dreizehn Sitzpunkte verteilen sich auf die drei Beratungsgruppen mit je drei Sesseln, den Empfang, den Bürodrehstuhl, den Besuchersessel und das WC. Der [Übergabeplan](autohaus/plan.png) zeigt eine Beispielwoche. Die beiden Hafenuhren laufen mit der [Spielzeit](wetter.md).

[Außenansicht](autohaus/aussen.png) · [Küstenwagen und Preistafel](autohaus/angebot.png) · [Empfang](autohaus/empfang.png) · [Felgen und Lacke](autohaus/felgen.png) · [Schnittansicht aus Blender](autohaus/grundriss.png)

## In Lua platzieren

Die [Platzierungsfunktion](../games/linden/placements/autohaus.lua) erhält die Objektwelt und die Mitte der Türschwelle. Beim Erstellen einer eigenen Welt etwa neben `lakeside(objects)` in [placements/init.lua](../games/linden/placements/init.lua) aufrufen. Die Demo enthält diesen Aufbau schon.

```lua
local autohaus = require("games.linden.placements.autohaus")
autohaus(objects, {x = 388, z = 64, yaw = 0})
```

`yaw` dreht die Gruppe in Grad. Bei 0° zeigt die Front nach Süden (+Z), bei 90° nach Osten (+X). Die Halle misst rund 24 × 16 m. Mit Anbau, Vorplatz und Dach reicht die Gruppe lokal von X −16 bis +20 m und Z −21,09 bis +8 m. Der Haupteingang misst 3,35 × 2,95 m, das Seitentor an der Übergabe hinten rechts 4,71 × 3,39 m.

Der [Anbau](../games/linden/placements/autohaus/raeume.lua) sitzt mittig an der Hallenrückwand bei Z −16 m. Beide Durchgänge sind 1,36 × 2,44 m groß. Ihre Mittelpunkte liegen bei X −4,80 und +4,80 m. Die [gemeinsame Türsteuerung](../games/linden/placements/schiebetueren.lua) registriert für jede Kopie eigene Türen. [Lindenholms Szene](../games/linden/scenery/init.lua) verschiebt das Türblatt beim Öffnen um 1,44 m in die Wand. Eine einzeln im Baueditor gesetzte Tür ist statisch.

**Ebenen Boden wählen.** Jede Instanz folgt dem Gelände. `lift` addiert Meter. Der Hallenboden liegt bei 0,012 m, das Pflaster bei 0,009 m. Vom jeweiligen Fußpunkt aus liegen die Reifenspur bei 0,184 m, der Tresen bei 1,08 m und die Schlüsselablage bei 0,806 m. Schilder an der Wand drehen um die Mitte der unteren Rückkante.

Auf beiden Beratungstischen liegt ein aufgeschlagenes **Polstermusterbuch** (43,2 × 29 cm) hinter dem Lackfächer. Die Eichenplatte endet 0,761 m über dem Tischfuß. Mit Hallenboden und Teppich ergibt das `lift = 0.780`. Am Empfang liegt die **Auftragsmappe** (26,2 × 33,4 cm) links neben den Schlüsseln auf der niedrigen Ablage bei `lift = 0.818`. Beide Modelle haben ihren Ursprung mittig unter dem Einband und lassen sich einzeln ohne Kollision platzieren.

Eine einzelne Sitzgruppe in einer neuen Objektwelt braucht den Sitzpunkt vor der ersten Platzierung. Der komplette Bausatz registriert ihn selbst.

```lua
objects:define("autohaus_sessel", {seats = {{z = 0.0725}}})
local tisch = objects:group({x = 388, z = 64, yaw = 25})
tisch:place("autohaus_beratungstisch", {})
tisch:place("autohaus_polstermusterbuch", {x = -0.05, z = -0.175, yaw = -8, lift = 0.761})
tisch:place("autohaus_sessel", {x = -1, yaw = 90})
tisch:place("autohaus_sessel", {x = 1, yaw = -90})
```

## Einzelmodelle

Jede eigene ID beginnt mit `autohaus_` und hat eine Funktion in den [Quellen](../examples/autohaus/). In `assets/objects/<ID>/` liegen [model.glb](../assets/objects/autohaus_halle/model.glb) und [manifest.lua](../assets/objects/autohaus_halle/manifest.lua). In der Bauansicht lädt **F5** die Modelle, **F3** zeigt Kollisionen.

| Quelle | IDs ohne Präfix |
| --- | --- |
| [Hülle](../examples/autohaus/halle.py) und [Dach](../examples/autohaus/dach.py) | `halle` |
| [Anbau](../examples/autohaus/anbau.py), [Türen](../examples/autohaus/tueren.py) und [Inventar](../examples/autohaus/inventar.py) | `anbau`, `schiebetuer`, `bueroschild`, `wcschild`, `uebergabeplan`, `treteimer` |
| [Schilder](../examples/autohaus/schilder.py) und [Übergabe](../examples/autohaus/uebergabe.py) | `fassadenschild`, `hafenuhr`, `wandbild`, `uebergabeschild`, `uebergabefeld`, `schleife`, `ringlicht` |
| [Vorplatz](../examples/autohaus/vorplatz.py) | `pflaster`, `stele`, `kuebel`, `strandhafer` |
| [Wagen](../examples/autohaus/wagen.py), [Karosserie](../examples/autohaus/karosserie.py) und [Räder](../examples/autohaus/raeder.py) | `kuestenwagen` |
| [Ausstellung](../examples/autohaus/ausstellung.py) und [Farben](../examples/autohaus/muster.py) | `fahrzeugpodest`, `preisaufsteller`, `prospektstaender`, `prospekt`, `felgendisplay`, `lackwand`, `lackfaecher` |
| [Beratung](../examples/autohaus/beratung.py) und [Empfang](../examples/autohaus/verkauf.py) | `sessel`, `beratungstisch`, `teppich`, `verkaufstheke`, `terminal`, `schluessel` |
| [Musterbuch](../examples/autohaus/polster.py), [Auftragsmappe](../examples/autohaus/auftrag.py) und [Einband](../examples/autohaus/einband.py) | `polstermusterbuch`, `auftragsmappe` |

168 Instanzen teilen 34 eigene und 12 vorhandene Modelle mit drei Detailstufen und eingebetteten PNG-Basistexturen. Die Halle hat 39 Kollisionsboxen, der Anbau elf und jede Tür eine. Boden, Prospekte, Preisaufsteller und kleine Deko bleiben durchlässig.

Die sechs [Stoffproben](../examples/autohaus/bezuege.py) zeigen Fischgrät, Rips und Karo. Auf dem [Auftragsblatt](../examples/autohaus/auftragsdruck.py) zum Küstenwagen ist der Bezug **04 Tiefblau** mit der Felge **Sund** kombiniert. Gewebe und Leder haben eigene Normalenkarten. Eine zweite Farbpalette legt Rauheit und Metallanteil für Einband, Bügel, Klammer und Druckknopf fest.

Tisch und Ablage teilen das [Eichenfurnier](../examples/autohaus/oberflaechen.py) mit feinen Poren und einer kleinen Aststelle. Die vereinfachten Platten schließen auf derselben Höhe ab wie das Furnier in der Nahansicht. In der Ferne nutzen Buch und Mappe für Papier, Kopfzeile und Einband jeweils eine gemeinsame Materialgruppe.

Die [Einrichtung](../games/linden/placements/autohaus/raeume.lua) nutzt vorhandene Modelle direkt. Zum Kopieren in ein anderes Projekt gehören auch `polizei_schreibtisch`, `polizei_drehstuhl`, `polizei_schreibtischlampe`, `polizei_becher`, `polizei_regal`, `polizei_ordner`, `polizei_wc`, `polizei_papierhalter`, `polizei_waschbecken`, `polizei_spiegel`, `krankenhaus_spender` und `motel_handtuchhalter`.

## Erzeugen und prüfen

Die [Modellrezepte](../examples/autohaus/build.py) benötigen Python ab 3.11 und `greenware==0.1.7` mit NumPy und Pillow. Der erste Befehl schreibt GLBs mit `LOD0_` bis `LOD2_` und gegebenenfalls `COL_` nach `build/autohaus/quellen/` und aktualisiert alle 34 eigenen Modelle über den [Projektimporter](../scripts/objects/import_asset.py). Der zweite exportiert nur Buch und Mappe zur Probe.

```sh
python3 examples/autohaus/build.py
python3 examples/autohaus/build.py autohaus_polstermusterbuch autohaus_auftragsmappe \
    --work build/autohaus-muster/quellen --output build/autohaus-muster/objects
python3 examples/autohaus/test_assets.py
luajit tests/autohaus.lua
python3 examples/autohaus/spiel.py --test
python3 examples/autohaus/spiel.py
blender -b --factory-startup --python-exit-code 1 --python examples/autohaus/grundriss.py
```

Der [Assettest](../examples/autohaus/test_assets.py) prüft Import, Manifeste, Dreiecke, Texturen, Kollisionen und die Auflagehöhen aller Detailstufen. Der [Lauftest](../tests/autohaus.lua) prüft Osttor, Demo, 360 Drehwinkel, Doppelplatzierung und alle zehn Sitzpunkte. Er kontrolliert auch die [Abstände auf Tischen und Theke](../tests/autohaus_ablagen.lua). Der [Raumtest](../tests/autohaus_raeume.lua) prüft zusätzlich Sichtlinien, beide Türrichtungen und die belegte Schwelle. Der [Zweispielertest](../tests/autohaus_clients.lua) vergleicht über lokales UDP die Türzustände und Sitzbelegungen beider Clients.

[Spielaufnahmen](../examples/autohaus/fotos.lua) und [Blender-Schnitt](../examples/autohaus/grundriss.py) landen in `build/autohaus/bilder/`. Der Schnitt lädt die Lua-Positionen per LuaJIT und blendet Dach, hohe Frontteile, Leuchten und Vorplatz aus. Getestet auf macOS mit Blender 4.5. Die Spielaufnahmen benötigen eine Grafiksitzung und symbolische Links. Beim Neubau kann sich die Schrift je nach System ändern.

## Grenzen

Die beiden Außenzugänge bleiben offen. Die Innentüren bieten Sichtschutz. Sie sind von beiden Seiten bedienbar, ohne Verriegelung oder eigene Raumakustik. Das WC hat einen Sitzpunkt. Wasserhahn, Spülung, Übergabeplan und Fahrzeuge sind statisch. Kaufabwicklung und Fahrbetrieb sind nicht enthalten.
