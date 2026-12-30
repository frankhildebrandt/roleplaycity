# Armstulpen

Beide erwachsenen Figuren verwenden dieselben 39 Schnitte. Handabschluss und Seite
sind unabhängig vom Schnitt. Der bisherige Filter **Abend** heißt jetzt
**Zierstulpen**. Die fünf Schnitte von
[Stichlot](rollenmode-zubehoer.md#stichlot) stehen unter **Viertel**.

| Feld im Look | Auswahl |
| --- | --- |
| `armwear` | 1 aus, 2–40 in der Reihenfolge von `Armwear.names` |
| `armEnd` | 1 Hand frei, 2 fingerlos, 3 Vollhandschuh |
| `armSide` | 1 beide, 2 links, 3 rechts, jeweils aus Sicht der Figur |
| `armColor` und `armPrint` | je 1–128 aus der gemeinsamen Palette und Stoffbibliothek |

Bei freier Hand bleibt ein separat gewähltes Handschuhpaar erhalten. Fingerlos
und Vollhandschuh ersetzen jeweils nur die gewählte Seite. Auf der Gegenseite
bleiben Schnitt, Farbe und Muster des bisherigen Handschuhs erhalten. Die
gespeicherte Wahl ändert sich dabei nicht.

## Abendmode

Unter **Hände → Stulpen → Abendmode** zieht die Wahl eines neuen
Schnitts den Vollhandschuh an. **Hand** ändert danach den Abschluss. Die
gespeicherte Wahl bleibt beim Öffnen erhalten. Das Paar enthält den Vollhandschuh
auch dann, wenn es mit freien Fingern mitgenommen wurde. In der Nahansicht bleibt
das Kleid sichtbar, sofern die gewählte Seite und Länge neben den Ärmeln Platz haben.

![Satin, florale Spitze und Samt in Opernlänge, jeweils in Bordeaux mit demselben Kleid](abendhandschuhe.png)

| Stoff | Kurz | Ellbogen | Oper | Eigener Schnitt und Fotoreferenzen |
| --- | ---: | ---: | ---: | --- |
| Satin | 23 | 24 | 25 | Schmaler Glanzstreifen, weiche [Raffungen](https://www.bonanza.com/listings/Long-and-Longer-Ruched-Satin-Wedding-Opera-Full-Finger-Gloves-in-White-or-Black/196130847) und drei kleine [Perlen am Handgelenk](https://www.etsy.com/listing/1767299570/pair-of-satin-glove-with-line-of-pearls) |
| Spitze | 26 | 27 | 28 | Rosen und Blattranken auf einem offenen Rautennetz, acht Bögen am Saum. Vorbilder waren [Alex von Catherine Deane](https://www.catherinedeane.co.uk/products/alex-lace-gloves) und die [kurzen Brauthandschuhe von Cocomelody](https://www.cocomelody.com/products/fingertips-wrist-length-lace-wedding-gloves-cd0105) |
| Samt | 29 | 30 | 31 | Matter Flor, aufgehellte Kontur, schräger Umschlag mit einer Perle. Anregung durch die [Abendhandschuhe von Dents](https://www.dentsgloves.com/products/womens-long-velvet-evening-gloves) |

Kurz endet etwa 7 cm über dem Handgelenk, Ellbogen kurz vor der Armbeuge und
Oper etwa 15 cm darüber. Zu Morgenlicht und Sirene passt Elfenbein (2), zum
Cocktailkleid Bordeaux (9) und zum Ballkleid Mitternachtsblau (98).
Die Fotos dienten der Anschauung. Die Muster stammen aus dem eigenen Stoffatlas.

## Einbindung

- In `Layers.fit` das bisherige Paar nur bei `not Armwear.replaces(look)` anziehen.
- In `Wardrobe.fit` direkt nach `Layers.fit` die Funktion
  `Armwear.fit(look, add, parts, targets)` aufrufen. Der bestehende Aufruf von
  `add` übernimmt Körperform, Bewegungen und Mesh-Cache.
- Für Schmuck meldet `Armwear.covered(look, sign)` die Handschuhbelegung mit
  −1 für links und +1 für rechts. `Armwear.clearance` gibt den Ringzuschlag in
  Millimetern an, 2 für Abendhandschuhe und 3 für die bisherigen Handschuhe.
- `tests.armwear` und `tests.armwear_graphics` unter `armwear` registrieren.

Die Ärmelmaße in `character/armwear/length.lua` folgen der Schnittkonstruktion
mit Schulter bei 0, Ellbogen bei 1 und Handgelenk bei 2. Die bestehende Anpassung
über `outerSleeve` zieht verdeckte Abschnitte unter kürzere Ärmel. Ab 1,70 entfällt
die Stulpe auf dieser Seite. Der Handabschluss bleibt sichtbar. Im Dienst und
im Tattoostudio wird keine Stulpe angezogen.

## Stoffbewegung

Bei Kathedrale (9) und Lilie (13) hängt der Saum frei. Die drei Volants von
Fächer (17) bewegen sich vom Ellbogen zur Hand zunehmend stärker. Ihre freien
Kanten haben 5, 7 und 9 mm Spielraum. Bei Woge (12) und Wolke (14) halten
die beiden Bündchen den Stoff fest. Nur die Falten dazwischen bewegen sich.

`armwear/evening.py` beschreibt den Spielraum jeder Stoffreihe in Millimetern.
`armwear/mesh.py` richtet ihn am linken oder rechten Unterarm aus und übernimmt
für die Innenseite des Umschlags denselben `_DRAPE`-Vektor. Zum Prüfen des
Glockensaums und der Volants auf beiden Seiten eignet sich die Mesh-Probe.

```sh
python3 -B .agents/skills/roleplaycity-clothing/scripts/probe.py armwear13L armwear13R armwear17L armwear17R
```

## Herstellung und Prüfung

Der Export verwendet die vorhandenen `layers-male.glb` und `layers-female.glb`.
Die Stulpen übernehmen Gelenkgewichte und Formziele der Haut. Freie Stellen in
Netz, Schnürung und Schlitzen lassen die tätowierte Haut sichtbar. Der Vollhandschuh
verwendet die Geometrie des vorhandenen Handschuhs mit allen 15 Fingergelenken pro
Hand. Die fingerlose Form bekommt fünf einzeln eingefasste Öffnungen.
Material 15 nutzt den vorhandenen Stoffatlas samt Borten, Nähten, Spitze und Knöpfen.
Die separaten Bibliotheken `armwear-gala-{male,female}.glb` haben eine schlankere
Hand ohne Sportbund und eigene Stoffkoordinaten in Metern. Die wiederverwendbaren
Oberflächen aus `Fabrics.finish` verwenden Bits 20–21 der Materialvariante.
Sie belegen keinen Platz im gespeicherten Look. Nach Shaderänderungen das
GPU-Paket vor dem Rendern mit `python3 scripts/shaders/compile.py` aktualisieren.

Aus dem Projektverzeichnis mit der Python-Umgebung der Figurenpipeline ausführen.
Die Laufzeittests benötigen die Einbindung oben und die 128 Farben und
Stoffe aus `2e3cbae`.

```sh
python -B scripts/characters/armwear/build.py
python -B scripts/characters/armwear/build.py --quarter
python -B scripts/characters/armwear/build.py --gala
python -B tests/armwear_fit.py
build/roleplaycity test armwear
build/roleplaycity test collection
build/roleplaycity check3d armwear
```

Der Geometrietest prüft 168 Teile aus zehn Bibliotheken mit jeweils 63 Körperformen.
Bei beweglichen Säumen prüft er zusätzlich Umlaufrichtung, Ansatz und Bewegungsvektoren.
Der verdeckte Grafiktest schreibt die Schnittübersichten, Stoffe, Handabschlüsse,
Bewegungen, Körperextreme und Schichten nach `build/armwear-*.png`. Er vergleicht
zusätzlich die Bildpunkte bei freier und bedeckter Haut, Hemd, Jacke und
einseitig erhaltenen Handschuhen. Bei gleicher Farbe bleibt eine Tätowierung
auf dem Handrücken nur durch die Spitze sichtbar. Die Fläche des Opernhandschuhs
wächst mit jeder der neun Stufen des Armumfangs. `check3d armwear gala` rendert
allein die neuen Ansichten unter `build/armwear-gala*.png`.
