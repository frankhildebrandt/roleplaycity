# Abgrund auf Lindenholm

Abgrund ergänzt das [Atelier](tattoo-atelier.md) um die Motive 165 bis 264. 59 Zeichnungen verwenden mehrere Farben, 41 bestehen ausschließlich aus Graustufen. Die Figuren, Schriftzüge und Ornamente sind von Hand gesetzte Vektorpfade. Der Generator benötigt weder fertige Tattoo-Vorlagen noch Schriften für die Motive.

## Form und Größe

Im [Lua-Katalog](../games/linden/tattoos/abgrund.lua) gehören `motifs[i]` und `sizes[i]` derselben Gruppe zusammen. Der Wert in Millimetern beschreibt die Seitenlänge der quadratischen Kachel einschließlich ihrer transparenten Ränder. Für Waden, Arme und Beine laufen die Zeichnungen meist nach unten schmal aus. Die Rückenstücke nutzen fast die ganze Breite. Insgesamt gibt es 80 verschiedene Voreinstellungen.

| IDs | Gruppe | Voreinstellung | Sichtbare Höhe auf ebener Fläche |
| --- | --- | ---: | ---: |
| 165–174 | Rückenstücke | 520–570 mm | 470–517 mm |
| 175–184 | Ganzes Bein | 825–1.000 mm | 751–902 mm |
| 185–194 | Ganzer Arm | 515–645 mm | 465–582 mm |
| 195–204 | Brust & Kragen | 265–455 mm | 119–276 mm |
| 205–214 | Rippen | 280–395 mm | 250–350 mm |
| 215–224 | Waden | 275–385 mm | 248–346 mm |
| 225–234 | Unterarme | 195–265 mm | 173–238 mm |
| 235–244 | Endlosbänder | 195–340 mm | 61–209 mm |
| 245–254 | Gelenke | 125–205 mm | 112–186 mm |
| 255–264 | Klartext | 85–230 mm | 60–194 mm |

Die Höhe ergibt sich aus der Zahl der Pixelzeilen mit sichtbarer Tinte, multipliziert mit `size / 256`. Der Kühlkreislauf (182) nutzt 231 Zeilen. Bei 1.000 mm Kachelgröße sind das rund 902 mm. Beim Schriftzug Trotz (263) ergeben 180 Zeilen bei 85 mm Kachelgröße rund 60 mm. Körperform, Position und die Projektion im Spiel beeinflussen die tatsächliche Abdeckung.

## Endlosbänder

Die zehn Bänder verwenden wie die [Spitzenborte](tattoo-atelier.md#umlaufende-bänder) 224 Nutzpixel von Spalte 16 bis einschließlich 239. Die jeweils sechs Nachbarspalten führen das andere Ende für die Texturfilterung fort. Die äußersten zehn Spalten bleiben transparent. Der Umfang wird auf die Nutzbreite abgebildet. Für den Anteil `u` eines Umlaufs gilt die lokale Texturkoordinate `(16 + 224 * u) / 256`.

| Kleinste Wiederholung | Motive |
| ---: | --- |
| 32 Pixel | Reifenspur (244) |
| 56 Pixel | Stacheldraht (235), Wirbelreif (239) |
| 112 Pixel | Rubinlitze (236), Werftkette (237), Brandungstribal (238), Fangzahnreif (241), Dornenranken (242), Wachaugen (243) |
| 224 Pixel | Nachtbrücke (240) |

## Bauen und prüfen

Der [Generator](../scripts/characters/ink/abgrund/build.py) zeichnet jede Kachel separat mit dem [Vektorstift](../scripts/characters/ink/inkpen.py) bei achtfacher Auflösung. Der geprüfte Stand verwendet Python 3.12.16 mit Pillow 13.0.0. Im Projektstamm genügen folgende Befehle.

```sh
python3 -B scripts/characters/ink/abgrund/build.py
python3 -B tests/tattoo_abgrund.py
python3 -B tests/tattoo_atelier.py
python3 -B tests/tattoo_motifs.py
```

Der Neubau schreibt den Katalog und zwei RGBA-Bilder. Alle Indizes beginnen bei null und zählen innerhalb jeder Zeile von links nach rechts.

| Datei | Raster | Index | Leere Felder |
| --- | --- | --- | --- |
| [abgrund.png](../assets/characters/ink/abgrund.png) | 8 × 13 zu 256 × 256 Pixeln | `id - 165` | 100–103 |
| [abgrund-swatches.png](../assets/characters/ink/abgrund-swatches.png) | 32 × 32 zu 96 × 96 Pixeln | `(dye - 1) * 100 + id - 165` | 1000–1023 |

Die Tinten 1 bis 8 folgen [Nocturne](../scripts/characters/ink/nocturne.py). Tinte 9 zeigt die Originalfarben und Tinte 10 die Graustufen. Die [Tests](../tests/tattoo_abgrund.py) vergleichen alle 1.000 Vorschauen mit Nocturne und prüfen den pixelgenauen Neubau, die Nummern, Proportionen, Ränder und Bandanschlüsse. Beim Vergleich mit allen früheren Motiven werden die Silhouetten auf 32 × 32 Pixel vereinheitlicht und zusätzlich gespiegelt. Die Kontrastprobe nähert die Helligkeitsanpassung des Spiels auf allen sechs Hauttönen an.

Für die Sichtprüfung erzeugt `--overview` eine nummerierte Übersicht mit Größen. Auf dem Blatt von `--bands` markieren kurze rote Striche die Übergänge zwischen drei Umläufen je Band. `--scale` zeigt sechs Motive aus dem Atlas im gleichen Maßstab von einem Pixel je Millimeter. Nur für die Beschriftung der drei Blätter wird Arial, DejaVu Sans oder Liberation Sans benötigt.

```sh
python3 -B scripts/characters/ink/abgrund/build.py \
    --overview build-next-abgrund/uebersicht.png \
    --bands build-next-abgrund/umlauf.png \
    --scale build-next-abgrund/massstab.png
```
