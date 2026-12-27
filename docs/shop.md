# Korn & Koje · Nachbarschaftsladen für Lindenholm

![Laden mit Klinkerfassade, zwei Markisen und Schaufenstern im Blender-Modell](shop/modell.png)

## Im Spiel ausprobieren

Alle Modelle sind fertig importiert. Bei Verwendung des ZIP den Inhalt ins Stammverzeichnis von RoleplayCity entpacken. Dort nach dem [normalen Build](../README.md) starten.

```sh
./build/roleplaycity play --game shop --lan 127.0.0.1 --port 27282
```

Ohne `--lan 127.0.0.1` öffnen sich zwei lokale Spielfenster. Die [Demo](../games/shop/init.lua) startet vor dem Laden auf B05 am Stadttor. Sie nutzt einen eigenen Objektindex, dazu die vorhandene Bank und Kiefern. Der reguläre Bauplan und die festen Inselorte bleiben unverändert.

Mit **WASD** hineingehen, mit der rechten Maustaste umsehen, mit **C** in die Egoperspektive wechseln. Rechts hinter der Kasse neben den Hocker stellen und mit **E** hinsetzen oder aufstehen. Vor dem rechten Schaufenster sind zwei weitere Sitzplätze. Durch den Mittelgang geht es zwischen den Kühlregalen wieder hinaus.

[Start im Spiel](shop/start.png) · [Regalgang](shop/gang.png) · [Kassenplatz](shop/gespraech.png) · [Blick vom Hocker](shop/sitzblick.png) · [Grundriss in Blender](shop/grundriss.png)

## Als Gruppe einbauen

[shop.lua](../games/linden/placements/shop.lua) in der eigenen Platzierungsfunktion mit dem vorhandenen `objects` aufrufen. Drehpunkt ist die Mitte der vorderen Schwelle. Bei 0° liegt die Fassade nach +Z, bei 90° nach +X. Die Rückwand liegt lokal bei Z = −10 m.

```lua
local shop = require("games.linden.placements.shop")
local lamps = shop(objects, {x = -238, z = 72, yaw = 0})
```

Für Dach und Auslagen rund 13 × 13 m **ebenes Gelände** plus Wege vor beiden Eingängen freihalten. Die Hülle ist mit Dach 12,50 m breit und 11,18 m tief. Durchgänge vorn und hinten sind 2,20 und 1,80 m breit, der Mittelgang knapp 3 m. Der Boden liegt 1 cm über dem Gelände. Neun Boxen sichern Wände, Fenster, Stürze und Decke. Die acht zurückgegebenen Lampenpositionen nutzt der [Demo-Client](../games/shop/client.lua) für das Licht.

## Teile einzeln nutzen

Die 974 Platzierungen des Ladens teilen sich 49 Modelle. Das Pflaster der Demo ist das 50. Modell. Alle IDs stehen in [recipes.py](../examples/shop/recipes.py). Zu jeder ID gehören `assets/objects/<id>/model.glb` und `manifest.lua`, etwa beim [Regalfeld](../assets/objects/shop_regalfeld/). Die Hülle `shop_laden` ist leer. Markisen, Schilder, Möbel, Kasse, Kartenleser, Körbe, Kisten, Preisschilder und Waren lassen sich getrennt setzen. Kleine Gegenstände haben keine Spielerkollision. Bei alleiniger Verwendung des Hockers vor dem Platzieren einmal `objects:define("shop_hocker", {seats = {{z = 0}}})` aufrufen.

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
python3 -B examples/shop/build.py shop_regalfeld shop_tee
python3 -B examples/shop/build.py --work build/shop/probe --output build/shop/probe/objects
```

Ohne IDs werden alle Modelle gebaut. Ohne `--output` werden die gewählten IDs unter `assets/objects/` aktualisiert. Siehe auch [Importformat und Bauansicht](bauen.md).

```sh
luajit tests/shop.lua
python3 -B examples/shop/render.py --check
python3 -B examples/shop/render.py
blender -b --factory-startup --python-exit-code 1 --python examples/shop/studio.py
```

- [Lua-Test](../tests/shop.lua) und [Warenprüfung](../tests/shop_stock.lua) prüfen 974 Instanzen je Laden, eine zweite um 37° gedrehte Kopie, Laufwege, Kollision, Sitzbelegung sowie 704 Packungen und 128 Preise auf 64 Regalböden. Auf dem Band stehen drei weitere Packungen, in den Kisten liegen 69 einzelne Früchte.
- Der [Spieltest](../tests/shop_game.lua) nutzt das gebaute Spiel, eine lokale Verbindung mit zwei Sessions und ein unsichtbares Grafikfenster. Er lädt alle 50 GLBs in drei Detailstufen und prüft das Hinsetzen, Aufstehen und Verlassen des Ladens.
- Spielbilder und die drei Blender-Ansichten landen unter `build/shop/screens/`. Blender 4.5 benötigt für den Szenenaufbau LuaJIT im Suchpfad. Der Schnitt verändert nur die Darstellung in Blender.

**Grenzen.** Beide Eingänge sind dauerhaft offen. Die Schaufenster haben Rahmen und Kollisionsboxen, der Import unterstützt kein transparentes Glas. Preise, Öffnungszeiten und Kassenbon sind fest aufgedruckt. Waren und Korb sind statische Modelle. Aufnehmen, Bezahlen und eigene Raumakustik sind nicht implementiert.
