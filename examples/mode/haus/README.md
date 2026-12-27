# Architektur der vier Modehäuser

Die [Hausgruppe](../../../games/linden/placements/mode/haus.lua) enthält Gebäude, Wortmarke, Licht und eingerichtete Nebenräume. Die [Verkaufseinrichtung](../salon/README.md) nutzt denselben Ursprung und Stil. In Linden setzt die [Standortliste](../../../games/linden/placements/venues.lua) beide Gruppen zusammen.

| Stil | Laden | Schlüssel | Merkmale |
| --- | --- | --- | --- |
| 1 | Fundstück | `fundstueck` | Sheddächer, mintfarbenes Profilblech, Knopfetikett und Emailleleuchten |
| 2 | Wind und Wetter | `wind` | Bergrelief, petrolfarbener Giebel, Eiche und ockerfarbene Akzente |
| 3 | Saum & Seide | `seide` | Segmentbögen, Kalkstein, Salbei, Messing und Opalglas |
| 4 | Atelier Havn | `havn` | Gestaffelte Attika, Nussbaumlamellen und champagnerfarbene Ringleuchten |

## Einbau

```lua
local lights = require("games.linden.placements.mode.haus")(objects, origin, 2)
local cabins = require("games.linden.placements.mode.haus.kabinen")
```

Die Mitte der Eingangsschwelle liegt bei `origin.x` und `origin.z`. Die Ladenfront zeigt bei `yaw = 0` nach +Z. Drehungen erfolgen in Grad. Die Einrichtung steht über der Höhe an der Schwelle oder über `origin.y`, jeweils zuzüglich `origin.lift`. Der Bodenbelag trägt 12 mm auf. Die Spielwelt benötigt eine ebene begehbare Fläche von 20 × 18 m.

Der Haupteingang ist 3 m breit. Die beiden 2,80 m hohen Automatikflügel setzt Linden über [eingangstueren.lua](../../../games/linden/placements/eingangstueren.lua) ein. In der losen Werkstattvorschau bleibt die Öffnung frei. Die Schaufenster nutzen niedrige Brüstungen und freie Sicht zwischen den Pfosten. Der Rückgabewert `lights(renderer, cell, player)` wählt aus 14 Leuchten bis zu acht nahe Lichtquellen aus.

Der Quergang reicht von z = −10,5 bis −12,5 m. Die sechs Schiebetüren liegen bei z = −12,64 m. Von links nach rechts folgen Kunden-WC, drei Umkleiden, Büro und Personal-WC. Die [Kabinenpositionen](../../../games/linden/placements/mode/haus/kabinen.lua) liegen auf den runden Matten bei x = −5,25 / −2,25 / 0,75 m und z = −15,25 m. Die Spiegel zeigen eine gebackene Reflexion. Alle drei Bänke, beide Bürositze und beide Toiletten sind als Sitzplätze registriert.

## Modell-IDs

Alle 33 neuen Modelle tragen das Präfix `mode_haus_`. Pro Schlüssel gibt es `<schlüssel>`, `schrift_<schlüssel>`, `licht_<schlüssel>`, `tuer_<schlüssel>` und `bild_<schlüssel>`.

Die Häuser teilen sich `bank`, `spiegel`, `haken`, `matte`, `muster`, `strahler`, `raumlicht` sowie `schild_kunden`, `schild_team`, `schild_buero` und `schild_kabine_1` bis `schild_kabine_3`. Weitere Büro- und Sanitärmöbel stammen aus dem vorhandenen Katalog.

## Bauen und prüfen

Vom Projektstamm aus mit Python ab 3.11, Greenware 0.1.7, NumPy und Pillow ausführen. Die [Abhängigkeiten](../../shop/requirements.txt) entsprechen dem Ladenbeispiel. Die lokale Schriftauswahl beeinflusst neu erzeugte Beschriftungen. Das Spiel lädt die fertigen Texturen aus den GLBs.

```sh
python3 examples/mode/haus/build.py mode_haus_wind --output examples/mode/haus/.work/objects
python3 examples/mode/haus/build.py
python3 examples/mode/haus/test_assets.py
luajit tests/mode_haus.lua
```

Der [Builder](build.py) erzeugt die Quell-GLBs mit drei Detailstufen und separaten Kollisionskörpern unter `examples/mode/haus/.work`. Mit `--work` lässt sich dieses Verzeichnis ändern. Der [Importer](../../../scripts/objects/import_asset.py) schreibt pro ID `model.glb` und `manifest.lua` nach `assets/objects` oder ins angegebene Ausgabeverzeichnis.

Der Python-Test prüft die Manifeste, Modelle und freien Sicht- und Bewegungsflächen. Der [Lua-Test](../../../tests/mode_haus.lua) prüft alle vier Standorte mit ihren Automatikportalen und jedes Haus in 360 Ausrichtungen mit Türen, Sitzen und Licht. Beide laufen ohne Client und Server.
