# Verkaufseinrichtung der vier Modehäuser

[Die Platzierung](../../../games/linden/placements/mode/salon.lua) ergänzt eine Hülle mit demselben Ursprung und Stil. Die Mitte der Eingangsschwelle ist der Ursprung. Die Straße liegt in Richtung +Z, der Verkaufsraum in Richtung −Z. `yaw` dreht in Grad. Die Einrichtung folgt der Höhe an der Schwelle oder dem expliziten `origin.y`, jeweils zuzüglich `origin.lift` und 12 mm Bodenbelag.

```lua
local salon = require("games.linden.placements.mode.salon")
salon(objects, origin, 2)
```

[Die Grundrisse](../../../games/linden/placements/mode/salon/grundrisse.lua) bestimmen die Anordnung. Die Hülle liefert auch das Schaufensterlicht. Kleider, Preisschilder und Kassen bleiben statisch. Die Preise je Sortiment stehen in [houses.py](houses.py).

| Stil | Laden | Schlüssel | Ständer | Regal und Tisch |
| --- | --- | --- | --- | --- |
| 1 | Fundstück | `fundstueck` | `shirts`, `denim` | Sneaker, Sweatshirts |
| 2 | Wind und Wetter | `wind` | `parka`, `fleece` | Rucksäcke, Wanderschuhe |
| 3 | Saum & Seide | `seide` | `kleider`, `blazer` | Ledertaschen, Seidentücher |
| 4 | Atelier Havn | `havn` | `anzug`, `mantel` | Maßhemden, Maßwesten |

## Einzelmodelle

Jeder Schlüssel ergibt zehn IDs nach dem Muster `mode_salon_<schlüssel>_<teil>`. Die Teile heißen `puppe_links`, `puppe_rechts`, `podest`, `kasse`, `tuete`, `regal`, `tisch`, `teppich` und zweimal `staender_<sortiment>`. Hinzu kommen `mode_salon_kartenleser` und `mode_salon_havn_bueste`. Das Modul verwendet außerdem `autohaus_terminal`, `krankenhaus_gruenpflanze`, `restaurant_vase` und `restaurant_strandflieder`.

Puppen stehen 28 cm über dem Podestfuß, die Tüten auf der seitlichen Stufe bei 53,7 cm. Kassenzubehör sitzt bei 103,2 cm. Die Schneiderbüste steht 81,3 cm über dem Tischfuß. Der Teppich trägt 8 mm auf. Lose Deko und Teppiche haben keine Kollisionsbox.

## Erzeugen und testen

Vom Projektstamm mit Python ab 3.11, Greenware 0.1.7, NumPy und Pillow ausführen. Die Schrift kann je nach Betriebssystem variieren. Der [Builder](build.py) erzeugt die Quell-GLBs in `.work/` und importiert standardmäßig über [scripts/objects](../../../scripts/objects/import_asset.py) nach `assets/objects/`. Mit einer ID und `--output` ist ein einzelner Probeimport möglich.

```sh
python3 examples/mode/salon/build.py mode_salon_wind_staender_parka --output examples/mode/salon/.work/objects
python3 examples/mode/salon/build.py
python3 examples/mode/salon/test_assets.py
luajit tests/mode_salon.lua
```

Die Tests prüfen Import, Oberflächen, Preisabstände, freie Gänge, Erreichbarkeit beider Kassenseiten und aller ausgestellten Sortimente sowie Drehung und Höhenversatz. Sie starten keine Spielsession.
