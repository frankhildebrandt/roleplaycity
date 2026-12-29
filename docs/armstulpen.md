# Armstulpen

Beide erwachsenen Figuren verwenden dieselben 21 Schnitte. Handabschluss und Seite
sind unabhängig vom Schnitt. In der Vorschau zeigen ein ärmelloses Oberteil und
eine seitliche Ansicht die volle Länge. Die fünf Schnitte von
[Stichlot](rollenmode-zubehoer.md#stichlot) stehen unter **Viertel**.

| Feld im Look | Auswahl |
| --- | --- |
| `armwear` | 1 aus, 2–22 in der Reihenfolge von `Armwear.names` |
| `armEnd` | 1 Hand frei, 2 fingerlos, 3 Vollhandschuh |
| `armSide` | 1 beide, 2 links, 3 rechts, jeweils aus Sicht der Figur |
| `armColor` und `armPrint` | je 1–128 aus der gemeinsamen Palette und Stoffbibliothek |

Bei freier Hand bleibt ein separat gewähltes Handschuhpaar erhalten. Fingerlos
und Vollhandschuh ersetzen jeweils nur die gewählte Seite. Auf der Gegenseite
bleiben Schnitt, Farbe und Muster des bisherigen Handschuhs erhalten. Die
gespeicherte Wahl ändert sich dabei nicht.

## Einbindung

- In `Layers.fit` das bisherige Paar nur bei `not Armwear.replaces(look)` anziehen.
- In `Wardrobe.fit` direkt nach `Layers.fit` die Funktion
  `Armwear.fit(look, add, parts, targets)` aufrufen. Der bestehende Aufruf von
  `add` übernimmt Körperform, Bewegungen und Mesh-Cache.
- Für Schmuck meldet `Armwear.covered(look, sign)` die Handschuhbelegung mit
  −1 für links und +1 für rechts. Die Funktion berücksichtigt auch klassische Handschuhe.
- `tests.armwear` und `tests.armwear_graphics` unter `armwear` registrieren.

Die Ärmelmaße in `character/armwear/length.lua` folgen der Schnittkonstruktion
mit Schulter bei 0, Ellbogen bei 1 und Handgelenk bei 2. Die bestehende Anpassung
über `outerSleeve` zieht verdeckte Abschnitte unter kürzere Ärmel. Ab 1,70 entfällt
die Stulpe auf dieser Seite. Der Handabschluss bleibt sichtbar. Im Dienst und
im Tattoostudio wird keine Stulpe angezogen.

## Herstellung und Prüfung

Der Export verwendet die vorhandenen `layers-male.glb` und `layers-female.glb`.
Die Stulpen übernehmen Gelenkgewichte und Formziele der Haut. Freie Stellen in
Netz, Schnürung und Schlitzen lassen die tätowierte Haut sichtbar. Der Vollhandschuh
verwendet die Geometrie des vorhandenen Handschuhs mit allen 15 Fingergelenken pro
Hand. Die fingerlose Form bekommt fünf einzeln eingefasste Öffnungen.
Material 15 nutzt den vorhandenen Stoffatlas samt Borten, Nähten, Spitze und Knöpfen.

Aus dem Projektverzeichnis mit der Python-Umgebung der Figurenpipeline ausführen.
Die beiden Laufzeittests benötigen die Einbindung oben und die 128 Farben und
Stoffe aus `2e3cbae`.

```sh
python -B scripts/characters/armwear/build.py
python -B scripts/characters/armwear/build.py --quarter
python -B tests/armwear_fit.py
build/roleplaycity test armwear
build/roleplaycity check3d armwear
```

Der Geometrietest prüft 92 Teile aus vier Bibliotheken mit jeweils 63 Körperformen.
Der verdeckte Grafiktest schreibt die Schnittübersichten, Stoffe, Handabschlüsse,
Bewegungen, Körperextreme und Schichten nach `build/armwear-*.png`. Er vergleicht
zusätzlich die Bildpunkte bei freier und bedeckter Haut, Hemd, Jacke und
einseitig erhaltenen Handschuhen.
