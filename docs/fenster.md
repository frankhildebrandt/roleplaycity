# Zimmer hinter Fassadenfenstern

Die undurchsichtigen Scheiben der Kulissen zeigen Wohnraum, Küche, Atelier, Büro oder eine Ladentheke.
Beim Vorbeigehen verschieben sich Gardinen, Leuchte, Möbel und Rückwand gegeneinander. Die
Blickrichtung bestimmt, ob man die seitliche Wand, den Boden oder die Decke sieht. Der Blick
endet an der ersten dieser Flächen. Spiegelung und Glanz bleiben auf der Scheibe.

## Anbindung

- In den Detailstufen 0 und 1 markiert `Kit:window` Glasflächen an leeren Gebäuden. Nur ausgewählte
  Kulissen verwenden dafür auch rechteckige `Kit:panel`-Scheiben. Am Kai betrifft das die
  Obergeschosse. Glas an Türen, in begehbaren Räumen und an Objekten behält seine Materialnummer.
- `Materials.window` liefert die Farben für zwei nach außen gerichtete Dreiecke. Von außen gesehen
  läuft das erste von links unten über rechts unten nach rechts oben, das zweite von links unten
  über rechts oben nach links oben. Die Alpha-Kennungen sind `0x19/0x1b` für dunkel und `0x1a/0x1c`
  für abends beleuchtet. RGB bleibt unverändert. `Materials.isPane` erkennt auch gewöhnliches Glas.
- `world.vs` setzt für diese Dreiecke aus dem Vertexindex modulo drei die Eckkoordinaten in `uv`.
  Über `secondary` laufen die Nummer und das Gewicht der gemeinsamen unteren Ecke. Ihr Verhältnis
  ergibt eine stabile Zimmerwahl. Die Fenstermaße folgen aus den Bildschirmableitungen der Position
  und von `uv`. Das setzt achsenparallele, nicht indizierte Dreiecke voraus.
- Zwischen 13 und 34 Metern blendet das Bild zur vorhandenen Glasdarstellung über. Danach und
  ab Detailstufe 2 entfällt die Zimmerberechnung. Es gibt keine zusätzlichen Zeichenaufrufe,
  Sampler, Lichtquellen oder Raumgeometrie. Am Kai ersetzt ein Dreieckspaar den früheren Glaskasten.

## Prüfung

```sh
./roleplaycity test windows
./roleplaycity test facades
./roleplaycity check3d windows build
./roleplaycity check3d windows build timing
python3 scripts/shaders/compile.py --check
```

Der Bildtest erzeugt `build/fenster-*.png` im versteckten Fenster und vergleicht zusätzlich
unverkleinerte Ausschnitte bei Tag, Nacht, Seitenblick, minimaler Kamerabewegung und gleicher
scheinbarer Fenstergröße aus 3, 26 und 42 Metern. Die Zeitmessung zeichnet pro Ansicht 45
Aufwärmbilder und 180 Messbilder mit GPU-Synchronisation bei 1280 × 720. Sie misst die
gesamte Bildzeit einschließlich CPU und Wartezeit. Für die Referenz auf `120f4fb` nur den
Test und den Einstieg in `tests/graphics.lua` übernehmen und denselben Client verwenden.

Auf einem Apple M5 Pro ergaben sich folgende Mediane der Laufmediane in Millisekunden,
jeweils vorher → nachher. Für jeden Grafikpfad liefen acht Durchgänge pro Stand in
wechselnder Reihenfolge. Der Vulkan-Test auf dem Mac lief über MoltenVK.

| Ansicht | OpenGL | Metal | Vulkan |
| --- | ---: | ---: | ---: |
| Nahaufnahme | 0,749 → 0,853 | 0,370 → 0,438 | 0,399 → 0,481 |
| Schaufenster | 0,885 → 0,997 | 0,383 → 0,456 | 0,418 → 0,497 |
| Wohnblock | 0,742 → 0,835 | 0,385 → 0,429 | 0,410 → 0,466 |
| Kai | 0,619 → 0,658 | 0,318 → 0,354 | 0,351 → 0,385 |
| 60 Meter | 0,530 → 0,543 | 0,306 → 0,315 | 0,342 → 0,350 |

Die Aufnahme aus 60 Metern war auf jedem Grafikpfad bytegleich mit seiner Referenz.
Die Zeiten hängen von der Bildabdeckung und der Systemlast ab.
