# Klinter Außenwerbung

Die 16 einseitigen Motive greifen die Hausfarben und Signets aus [Firmen und Reklame](../../docs/reklame.md) auf. Der Ursprung liegt unten mittig, die Vorderseite zeigt nach +Z. Bei Wandmontage eine halbe Rahmentiefe vor die Wand setzen. Die Rahmen haben keine Kollision.

| ID | Motiv | Breite × Höhe × Tiefe in Metern |
| --- | --- | --- |
| `klint_ad_signal` | Signal Records, Schallplatte mit Tonarm | 1,15 × 1,72 × 0,07 |
| `klint_ad_morrow` | Morrow’s, gedeckter Tisch | 1,15 × 1,72 × 0,07 |
| `klint_ad_langford` | Langford Trust, Skyline von Crown Point | 1,15 × 1,72 × 0,07 |
| `klint_ad_vega` | Vega Cycle Repair, Laufrad | 1,15 × 1,72 × 0,07 |
| `klint_ad_mercer` | Mercer Marine, Schlepper im Hafen | 6 × 2,7 × 0,17 |
| `klint_ad_cutler` | Cutler & Pike, Nadelstreifenanzug | 6 × 2,7 × 0,17 |
| `klint_ad_thornvane` | Thornvane, Windpfeil vor der Abendsonne | 6 × 2,7 × 0,17 |
| `klint_ad_tansy` | Tansy Drugs, Kapsel im Eisbecher | 6 × 2,7 × 0,17 |
| `klint_ad_seradine`, `klint_ad_strobelle`, `klint_ad_stoopline`, `klint_ad_plainfare`, `klint_ad_ironhook`, `klint_ad_kilnhand`, `klint_ad_pennyloom`, `klint_ad_offgrain` | [Modemarken](labels.py) | 1,15 × 1,72 × 0,07 |

Die Bilder der Modemarken liegen unter [labels](labels). Name, Farben, Schrift und Zeile kommen aus [labels.py](labels.py), das Zeichen aus [marks.py](marks.py). Unten steht der Laden oder das Viertel, in dem es die Marke gibt.

## Bauen und prüfen

Vom Projektstamm aus unter macOS mit Python 3.12 und den Systemschriften Arial Bold, Arial Bold Italic, DIN Condensed Bold, Georgia, Georgia Bold und Georgia Italic. Die Modemarken nutzen außerdem Didot, Futura, Impact, Gill Sans, Rockwell, Super Clarendon und Helvetica Neue. Der erste Lauf schreibt die Drucke, Quellmodelle und den Probeimport nach `build/klint_ads`. Zum Prüfen wird der Skill roleplaycity-assets benötigt.

```sh
python3.12 -m venv build/klint-ads-env
source build/klint-ads-env/bin/activate
python -m pip install -r examples/shop/requirements.txt numpy==2.6.0
python examples/klint_ads/build.py
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/klint_ads/*.glb --output build/klint_ads/objects
```

Der zweite Lauf aktualisiert die Katalogeinträge. Mit Schlüsseln wie `seradine offgrain` baut er nur diese Motive.

```sh
python examples/klint_ads/build.py --output assets/objects
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/klint_ads/*.glb --output assets/objects
```

## Runde Litfaßsäulen

In der Ladenpassage von Ironhook Field stehen zwei beleuchtete Säulen mit einem Durchmesser von 1,74 m und einer Höhe von 2,95 m. Die erste Anzeige zeigt in Modellrichtung +Z. Jede Rolle trägt drei Motive, die sich jeweils über 120 Grad erstrecken. Die Mantelfläche hat im Nahbereich 96 Segmente und durchgehende Normalen an der Texturnaht. Sechs schmale, gedrehte Kollisionsboxen halten den Fußweg an der Rundung frei.

| ID | Motive | Position X / Z | Drehung |
| --- | --- | --- | --- |
| `klint_column_city` | Langford Trust, Morrow’s, Vega Cycle Repair | 88,65 / 13094,20 | −90° |
| `klint_column_travel` | Klint Transit, Marsh Motel, Signal Records | 89,48 / 13087,25 | −62° |

Mit derselben Python-Umgebung lassen sich die Rollen und ihre drei Detailstufen erzeugen und prüfen.

```sh
python examples/klint_ads/columns.py --output assets/objects
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/klint_columns/*.glb --output assets/objects
./build/roleplaycity test klint_airport
./build/roleplaycity check3d klint build/klint-transit drumcity,drumtravel,posters,dutyangle
```
