# Tattoo-Atelier auf Lindenholm

Das Atelier ergänzt die 64 bisherigen Tätowierungen um 100 eigene Zeichnungen. Die Nummer gehört zum gespeicherten Motiv. Jede Gruppe belegt zehn aufeinanderfolgende IDs im [Katalog](../games/linden/tattoos/atelier.lua).

| IDs | Gruppe | Beispiele |
| --- | --- | --- |
| 65–74 | Hautschmuck | Brustkette, Spitzenborte, Kamee |
| 75–84 | Tiefsee | Mantarochen, Leuchtqualle, Ammonit |
| 85–94 | Inselsagen | Feentor, Waldgeist, Wolkenmühle |
| 95–104 | Wildnis | Kronenhirsch, Wildpferd, Schuppentier |
| 105–114 | Straßenkunst | Kaimiezen, Tunnelratten, Sprühkrone |
| 115–124 | Nachtclub | Schnürstiefel, Witwennetz, Grätenpunk |
| 125–134 | Schattenwerk | Armtribal, Sturmmaske, Nachtwald |
| 135–144 | Tradition | Sanduhr, Matrosin, Schiffsglocke |
| 145–154 | Herbarium | Pfingstrose, Lavendel, Pusteblume |
| 155–164 | Schriftzüge | Frei, Ebbe und Flut, Glück |

Die ersten fünf Straßenmotive sind Abzeichen und Maskottchen erfundener Hafencrews. Die Tribals 125–130 bestehen aus frei gezeichneten Bögen und Spitzen. Beim Blackout 131–134 scheint durch die Aussparungen die Haut oder eine frühere Tattooschicht.

Als Anregung für Motivarten und Körperstellen dienten die [Tattoo-Kategorie bei GTA5-Mods](https://www.gta5-mods.com/player/tags/tattoo/latest-uploads/2) und die [Beschreibung zu Punk und Gothic](https://www.gta5-mods.com/player/tattoos-designs-for-sp). Alle Formen einschließlich der Schriftzüge entstehen aus lokalen Vektorpfaden. Der Bau benötigt keine Mod-Dateien oder fremden Motivvorlagen.

## Umlaufende Bänder

Sechs Zeichnungen lassen sich waagerecht lückenlos aneinanderlegen.

| ID | Motiv | Verlauf |
| --- | --- | --- |
| 65 | Brustkette | Zwei Ketten mit mittigem Anhänger |
| 69 | Spitzenborte | Vier identische Abschnitte mit je 56 Pixeln |
| 122 | Nietenband | Gewölbtes Band mit Herz und sieben Nieten |
| 127 | Hüfttribal | Zwei durchgehende Linien zwischen den Schwüngen |
| 131 | Schuppenpanzer | Versetzte Schuppenreihen mit spitzem Saum |
| 132 | Nachtwald | Baumreihe mit Mond und schmalen Randstreifen |

Für einen ganzen Umlauf liegen die 224 Nutzpixel in den Spalten 16 bis 239 der 256er-Kachel. Bei einer normierten Position `u` entlang des Umfangs liefert `(16 + 224 * u) / 256` die lokale horizontale Texturkoordinate. Die vertikale Koordinate bleibt unverändert. Links und rechts führen jeweils sechs Pixel das gegenüberliegende Ende für die Texturfilterung fort. Der [Randabschluss](../scripts/characters/ink/atelier/seam.py) lässt die äußeren zehn Spalten für die Einzelvorschau frei.

## Neu bauen und prüfen

Der [Generator](../scripts/characters/ink/atelier/build.py) zeichnet mit dem vorhandenen [Vektorstift](../scripts/characters/ink/inkpen.py) bei achtfacher Auflösung. Der geprüfte Stand verwendet Python 3.12 und Pillow 13.0.0. Führe die Befehle im Projektstamm aus.

```sh
python3 -B scripts/characters/ink/atelier/build.py
python3 -B tests/tattoo_atelier.py
python3 -B tests/tattoo_motifs.py
```

Der Neubau schreibt nur den Lua-Katalog und zwei RGBA-Bilder. Für ein zusätzliches nummeriertes Motivblatt verwende `python3 -B scripts/characters/ink/atelier/build.py --overview build-next-atelier/uebersicht.png`. Nur die Beschriftung dieses Blatts benötigt Arial, DejaVu Sans oder Liberation Sans.

| Datei | Raster | Nullbasierter Index in Zeilenfolge | Freie Felder |
| --- | --- | --- | --- |
| [atelier.png](../assets/characters/ink/atelier.png) | 8 × 13 zu 256 × 256 Pixeln | `id - 65` | 100–103 |
| [atelier-swatches.png](../assets/characters/ink/atelier-swatches.png) | 32 × 32 zu 96 × 96 Pixeln | `(dye - 1) * 100 + id - 65` | 1000–1023 |

Die Tinten 1 bis 8 folgen den Rampen von [Nocturne](../scripts/characters/ink/nocturne.py). Tinte 9 zeigt die Originalfarben, Tinte 10 die Graustufen. Ein Tintenwechsel kann mitten in einer Zeile liegen.

Die [Tests](../tests/tattoo_atelier.py) vergleichen alle 1.000 Vorschauen mit Nocturne und prüfen die ID-Reihenfolge, Randabstände, Bandanschlüsse und den pixelgenauen Neubau. Sie vergleichen die auf 32 × 32 Pixel normierten Silhouetten auch mit den bisherigen 64 Motiven. Für die Kontrastprobe wird die Helligkeitsanpassung der Haut auf den sechs Farbfeldern des Editors angenähert. Rundungen, Beleuchtung und der tatsächliche Umfang an Arm oder Bein bleiben Gegenstand der Prüfung im Spiel.
