# Korn & Koje · Nachbarschaftsladen für Lindenholm

![Laden mit Klinkerfassade, zwei Markisen und Schaufenstern im Blender-Modell](shop/modell.png)

## Im Spiel ausprobieren

In Lindenholm steht **Korn & Koje am Brunnenplatz**. Die separate [Demo](../games/shop/init.lua) startet mit eigenem Objektindex direkt vor dem gleichen Laden auf B05 am Stadttor. Alle Modelle sind importiert. Nach dem [normalen Build](../README.md) im Projektstamm starten.

```sh
./build/roleplaycity play --game shop --lan 127.0.0.1 --port 27282
```

Ohne `--lan 127.0.0.1` öffnen sich zwei lokale Spielfenster. Mit **WASD** laufen, mit der rechten Maustaste umsehen, mit **C** in die Egoperspektive wechseln. **E** setzt die Figur auf den Kassenhocker oder die Bank vor dem rechten Schaufenster und lässt sie wieder aufstehen.

Zwischen den Kühlregalen geht es geradeaus zum Hof. Im Flur liegt **links das Büro und rechts das WC**. An die jeweilige Tür herantreten und mit **E** öffnen oder schließen. Beide Seiten reagieren an der Türöffnung. Solange jemand in der Öffnung steht, bleibt die Tür offen. Am Drehstuhl oder vor dem WC mit **E** hinsetzen und wieder aufstehen.

[Start im Spiel](shop/start.png) · [Regalgang](shop/gang.png) · [Kassenplatz](shop/gespraech.png) · [Blick vom Hocker](shop/sitzblick.png) · [Grundriss in Blender](shop/grundriss.png)

[Wegweiser](shop/wegweiser.png) · [Büro](shop/buero.png) · [Am Schreibtisch](shop/bestellung.png) · [WC mit Waschplatz](shop/wc.png)

## Als Gruppe einbauen

[shop.lua](../games/linden/placements/shop.lua) in der eigenen Platzierungsfunktion mit dem vorhandenen `objects` aufrufen. Drehpunkt ist die Mitte der vorderen Schwelle. Bei 0° liegt die Fassade nach +Z, bei 90° nach +X.

```lua
local shop = require("games.linden.placements.shop")
local lamps = shop(objects, {x = -238, z = 72, yaw = 0})
```

Für die vollständige Gruppe **13 × 18 m ebenes Gelände** vorsehen, dazu Wege an beiden Eingängen. Mit den Auslagen reicht sie lokal von Z = +1,86 bis −15,40 m und seitlich bis X = ±6,25 m. Der Boden liegt 1 cm über dem Gelände. Auf die 2,20 m breite Hauptöffnung folgen ein knapp 3 m breiter Mittelgang, ein 1,80 m breiter Durchgang zum Flur und der 1,84 m breite Hofausgang. Der [Demo-Client](../games/shop/client.lua) nutzt sechs Lichtquellen im Laden und je eine in Büro und WC.

## Büro und WC

[shop_rooms.lua](../games/linden/placements/shop_rooms.lua) setzt den Anbau bei Z = −10,12 m an die vorhandene Rückwand. Die [Türsteuerung](../games/linden/placements/schiebetueren.lua) nutzt die synchronisierten Türzustände des Spiels. Die Türblätter gleiten jeweils 1,41 m Richtung Hof und geben 1,24 m frei. Die Anbauhülle hat 14 Kollisionsboxen, jedes Türblatt eine eigene. Im Baukatalog sind die Teile einzeln verfügbar. Die Lua-Gruppe ergänzt die Türaktionen und Sitzpunkte.

| Neue Modelle | Quelle |
|---|---|
| `shop_anbau` | [Hülle](../examples/shop/annex.py) und [Oberflächen](../examples/shop/room_finishes.py) |
| `shop_buerotuer`, `shop_wctuer`, `shop_wegweiser`, `shop_waschhinweis`, `shop_abfalleimer` | [Türen, Schilder und Badzubehör](../examples/shop/room_fittings.py) |
| `shop_bestellmonitor`, `shop_lieferschein`, `shop_pinnwand` | [Büroausstattung](../examples/shop/office.py) |

Schreibtisch, Stuhl, Ordner und Sanitärkeramik stammen aus dem Bestand der Wache. Tastatur, Seifenspender und Pflanzen kommen aus der Klinik, der Handtuchhalter aus dem Motel, Vase und Tulpen aus dem Café. Die Wanduhr zeigt die gemeinsame Spielzeit.

## Teile einzeln nutzen

Die 1.029 Platzierungen teilen sich 58 Ladenmodelle und 19 vorhandene Modelle. Das Pflaster der Demo ist die 59. eigene ID in [recipes.py](../examples/shop/recipes.py). Zu jeder ID gehören `assets/objects/<id>/model.glb` und `manifest.lua`, etwa beim [Regalfeld](../assets/objects/shop_regalfeld/). Die Hüllen `shop_laden` und `shop_anbau` sind leer. Möbel, Markisen, Schilder, Kasse, Körbe, Kisten, Preise und Waren lassen sich getrennt setzen. Kleine Gegenstände haben keine Spielerkollision. Bei alleiniger Verwendung des Hockers vor dem Platzieren einmal `objects:define("shop_hocker", {seats = {{z = 0}}})` aufrufen.

Als eigenständige Alternative zum ganzen Laden drei gleiche Felder setzen, zwei davon automatisch bestücken und auf dem dritten eine einzelne Packung abstellen.

```lua
local stock = require("games.linden.placements.shop_stock")
local row = objects:group({x = -238, z = 72, yaw = 37})
for i = 0, 1 do
    local bay = row:place("shop_regalfeld", {x = 1.20 * i})
    stock.fill(objects, bay)
end
row:place("shop_regalfeld", {x = 2.40})
row:place("shop_muesli", {x = 2.40, z = 0.145, lift = 0.20})
```

[shop_stock.lua](../games/linden/placements/shop_stock.lua) bestückt auch `shop_kuehlregal`. Optional legt eine dritte Angabe wie `{{"tee", "kaffee"}, {"salz", "nudeln"}}` die linke und rechte Ware je Ebene von unten nach oben fest. Die Anzahl folgt der Packungsbreite. Regale in Originalgröße verwenden. Die Ablagehöhen ab Standpunkt sind 0,20 / 0,54 / 0,88 / 1,22 m, beim Kühlregal 0,36 / 0,74 / 1,12 / 1,50 m. Waren stehen mit der Bodenmitte am Ursprung.

![Zwölf eigene Verpackungen und drei einzeln platzierbare Obstsorten in Originalproportionen](shop/sortiment.png)

## Neu bauen und prüfen

Zum Modellbau eine eigene Python-3.12-Umgebung verwenden. Die [Quellen](../examples/shop/) zeichnen alle Motive lokal. Andere Systemschriften können das Schriftbild ändern. Der [Build](../examples/shop/build.py) erzeugt unter `build/shop/<id>/<id>.glb` die Importdatei mit `LOD0_` bis `LOD2_` und gegebenenfalls `COL_` und ruft den [Projektimporter](../scripts/objects/import_asset.py) auf. Jede Stufe verwendet eine Materialgruppe und dieselbe eingebettete PNG-Basistextur.

```sh
python3 -m pip install -r examples/shop/requirements.txt
python3 -B examples/shop/build.py shop_anbau shop_buerotuer shop_wctuer
python3 -B examples/shop/build.py --work build/shop/probe --output build/shop/probe/objects
```

Ohne IDs werden alle Modelle gebaut. Ohne `--output` werden die gewählten IDs unter `assets/objects/` aktualisiert. Siehe auch [Importformat und Bauansicht](bauen.md).

```sh
luajit tests/shop.lua
python3 -B examples/shop/render.py --check
python3 -B examples/shop/render.py
blender -b --factory-startup --python-exit-code 1 --python examples/shop/studio.py
```

- [Laufwege](../tests/shop.lua) und [Raumtest](../tests/shop_rooms.lua) prüfen die leere Anbauhülle sowie Demo, Brunnenplatz und eine um 37° gedrehte Kopie auf Kollision, Sichtlinien, Regenschutz, Türen und Sitzbelegung. Die [Warenprüfung](../tests/shop_stock.lua) erfasst 704 Packungen und 128 Preise auf 64 Regalböden, drei Packungen auf dem Band und 69 Früchte.
- Der [Spieltest](../tests/shop_game.lua) lädt alle 59 eigenen GLBs in drei Detailstufen. Zwei lokale Sitzungen prüfen die Türzustände, die Sitzplätze an Kasse, Schreibtisch und WC und den Weg bis in den Hof.
- Spielbilder und die drei Blender-Ansichten landen unter `build/shop/screens/`. Blender 4.5 benötigt für den Szenenaufbau LuaJIT im Suchpfad. Der Schnitt verändert nur die Darstellung in Blender.

An der Kasse rechts vom Eingang öffnet [**I → B**](wirtschaft.md) den Verkauf von Lebensmitteln, Wasser und Rucksäcken. Über **Bankservice** kannst du Geld einzahlen, abheben und an Kontakte überweisen.

**Grenzen.** Die Außeneingänge bleiben offen. Die Innentüren sind beidseitig bedienbar und haben keine Verriegelung. Stimmen folgen der normalen Hörweite. Die Fenster im Anbau und der Spiegel sind deckende Motive. Bildschirm, Dienstplan und Lieferschein zeigen feste Inhalte. Waschen, Spülen und Warenaufnahme sind keine Spielaktionen.
