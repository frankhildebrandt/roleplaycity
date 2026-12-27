# Baudi – Verkaufshalle und Bäckerei

## Bauen und prüfen

Die Befehle laufen vom Projektstamm aus mit LuaJIT und Python ab 3.11. NumPy,
Pillow und Greenware kommen aus der Umgebung für `examples/shop/requirements.txt`.
Für das Baudi-Logo nutzt der Druck die Fassadenkontur aus `haus` über `hof/druck.py`.
Die Schriftwahl hängt vom System ab. Die beiliegenden Modelle verwenden Avenir Next.

```sh
python3 examples/baudi/markt/build.py --output examples/baudi/markt/.work/probe
python3 examples/baudi/markt/build.py
python3 examples/baudi/markt/test_assets.py
luajit tests/baudi_markt.lua
```

Der Probelauf schreibt nur nach `.work`. Der reguläre Lauf erzeugt pro Rezept
eine Quelle unter `.work/quellen` und importiert sie mit `scripts/objects` nach
`assets/objects/baudi_markt_*`. Einzelne IDs lassen sich angeben, etwa
`python3 examples/baudi/markt/build.py baudi_markt_backdach`. Mit `--work` lässt
sich der Quellordner ändern.

Pro Modell teilen sich drei Detailstufen einen eingebetteten RGB-Atlas.
Ein Regal enthält beide Warenseiten und die Preisschienen. Jede Stufe belegt
eine Materialgruppe. Die geschlossenen `COL_*`-Quader kommen ins Manifest.
Kassengeräte, Einkäufe und Kaffeemaschine stehen auf den kollidierenden Möbeln.

Der Python-Test erzeugt die Manifeste neu und prüft die installierten Modelle
auf LOD-Abstufung, Geometrie, UVs, Texturen und Kollision. Der Lua-Test dreht
die Einrichtung durch alle ganzzahligen Winkel und prüft Wege, Sichtlinien,
Platzierungsgrenzen, Sitze, Licht und zwei unabhängig platzierte Gruppen.

## Einbau und Maße

```lua
local site, lights = require("games.linden.placements.baudi.markt")(objects, origin)
```

Die Gruppe übernimmt die Mitte der Eingangsschwelle als `origin` mit `x`, `z`
und optionalem `yaw` in Grad. Die Generatoren arbeiten in Spielmetern mit +Y
nach oben und +Z zum Kunden. Der Hallenboden liegt 12 mm über dem Gelände.
Die Sitzregistrierung umfasst zehn Caféstühle, vier Kassenhocker und einen
Hocker an der Retoure. `lights(renderer, cell, player)` ergänzt im Umkreis von
sieben Metern um das Bäckereidach drei warme Pendelleuchten.

| Bereich | Lokale Position |
| --- | --- |
| Korn & Kante, Café und Pinnwand | links, z von −10 bis −1 |
| Vier Kassen, Service und Abholung | rechts, z von −10 bis −1 |
| Farbberatung und Werkstatt | x = ±5,3 zwischen z = −16 und −19 |
| Leitern, Mietpark und Holzzuschnitt | x = −5,3, +5,3 und −24,3 bei z = −25,57 |
| Weg zum Lager | x von −2,5 bis +2,5 frei |
| Weg zum Garten | z von −14 bis −10 frei |
| Weitere Querwege | z = −21,68 und z von −33 bis −29 frei |

## Katalog

Alle folgenden IDs beginnen mit `baudi_markt_`.

- Orientierung – `marktplan`, `gang_holz`, `gang_bau`, `gang_boden`, `gang_farbe`, `gang_werkzeug`, `gang_eisen`, `gang_elektro`, `gang_wasser`
- Kassen und Service – `kasse`, `kasse_1`, `kasse_2`, `kasse_3`, `kasse_4`, `terminal`, `kartenleser`, `einkauf`, `service`, `abholung`
- Bäckerei und Café – `backdach`, `brottheke`, `brotregal`, `backkasse`, `kaffeebar`, `siebtraeger`, `baguettekorb`, `bistro`, `stammtisch`, `stuhl`, `pinnwand`
- Beratung und Vorführung – `farbmischer`, `farbtheke`, `kursregal`, `werkbank`, `zuschnitt`, `mietpark`, `leitern`
- Holz, Bau und Gestaltung – `balken`, `platten`, `ziegel`, `daemmung`, `rollen`, `fliesen`, `lack`, `pinsel`, `tapeten`
- Werkzeug und Haustechnik – `maschinen`, `handwerk`, `arbeitsschutz`, `schrauben`, `beschlag`, `kabel`, `leuchten`, `rohre`, `bad`, `duschen`

Hocker, Pflanzen, Geschirr, Croissants und Kaffeemühle stammen aus dem
Linden-Bestand. Auf Band 3 steht eine Gießkanne aus dem Gartencenter.
Kassenanzeigen, Kurstafel und Aushänge sind statische Motive.
