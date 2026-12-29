# Klinter Außenwerbung

Die sechs einseitigen Motive greifen die Hausfarben und Signets aus [Firmen und Reklame](../../docs/reklame.md) auf. Der Ursprung liegt unten mittig, die Vorderseite zeigt nach +Z. Bei Wandmontage eine halbe Rahmentiefe vor die Wand setzen. Die Rahmen haben keine Kollision.

| ID | Motiv | Breite × Höhe × Tiefe in Metern |
| --- | --- | --- |
| `klint_ad_signal` | Signal Records, Schallplatte mit Tonarm | 1,15 × 1,72 × 0,07 |
| `klint_ad_morrow` | Morrow’s, gedeckter Tisch | 1,15 × 1,72 × 0,07 |
| `klint_ad_langford` | Langford Trust, Skyline von Crown Point | 1,15 × 1,72 × 0,07 |
| `klint_ad_vega` | Vega Cycle Repair, Laufrad | 1,15 × 1,72 × 0,07 |
| `klint_ad_mercer` | Mercer Marine, Schlepper im Hafen | 6 × 2,7 × 0,17 |
| `klint_ad_cutler` | Cutler & Pike, Nadelstreifenanzug | 6 × 2,7 × 0,17 |

## Bauen und prüfen

Vom Projektstamm aus unter macOS mit Python 3.12 und den Systemschriften Arial Bold, Arial Bold Italic, DIN Condensed Bold, Georgia, Georgia Bold und Georgia Italic. Der erste Lauf schreibt die Drucke, Quellmodelle und den Probeimport nach `build/klint_ads`. Zum Prüfen wird der Skill roleplaycity-assets benötigt.

```sh
python3.12 -m venv build/klint-ads-env
source build/klint-ads-env/bin/activate
python -m pip install -r examples/shop/requirements.txt numpy==2.6.0
python examples/klint_ads/build.py
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/klint_ads/*.glb --output build/klint_ads/objects
```

Der zweite Lauf aktualisiert die sechs Katalogeinträge.

```sh
python examples/klint_ads/build.py --output assets/objects
python ~/.codex/skills/roleplaycity-assets/scripts/check.py build/klint_ads/*.glb --output assets/objects
```
