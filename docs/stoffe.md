# Stoffe der Lindenholmer Kollektion

Im [Stoffkatalog](../games/linden/character/fabrics.lua) gehören die deutschen
Farbnamen in `colors` zu den RGB-Werten in `palette`. Jede der 16 Farben lässt
sich mit jedem der 16 Drucke kombinieren. Die IDs in `prints` beginnen bei 1.
Auch die Strümpfe verwenden diese Reihenfolge für ihre eigenen Motive.

| IDs | Drucke in dieser Reihenfolge |
| --- | --- |
| 1–4 | Uni, Nadelstreifen, Fischgrat, Kreidestreifen |
| 5–8 | Sportstreifen, Ringel, Tupfen, Vichykaro |
| 9–12 | Schottenkaro, Wiesenblumen, Blütenranken, Spitze |
| 13–16 | Spinnennetz, Fledermäuse, Spitzbögen, Mondphasen |

## Ein Kleidungsstück ausstatten

Für Material 15 liefert [`fabricColor()`](../shaders/fabrics.glsl) die Farbe
vor der Beleuchtung. Der Aufruf erfolgt mit voller Deckkraft vor dem normalen
Texturzugriff des Figuren-Shaders. Das Material bindet `texture` aus dem
Katalog an `texture0`, die Grundfarbe an `colDiffuse.rgb` und die ganzzahlige
Druck-ID an `detail.w`. Auch das Netz der Spitze liegt auf gefärbtem Grund.
Weder die Stickerei noch die Bogenkante schneiden Löcher in die Oberfläche.

| `secondary.x` | Verwendung |
| --- | --- |
| 0 oder unbekannt | Gewählter Druck |
| 1 | Kontrastband oder Saum |
| 2 | Naht |
| 3 | Spitzenborte |
| 4 | Knopf mit Perlmuttstruktur |

Die drei Ecken eines Dreiecks bekommen dieselbe Kennung. Für die Borte läuft
`secondary.y` von 0 an der freien Kante bis 1 an der Ansatznaht. Dieser Verlauf
spannt genau eine Bogenreihe über die Höhe der Borte. Fehlt er, wiederholt
sich die Borte wie der Grundstoff. Der Druck folgt `rest.xyz` in Metern in der
Ruhepose. An starken Falten und seitlichen Rundungen kann er sich stauchen.

## Atlas erzeugen und prüfen

Der [Generator](../scripts/characters/fabrics/build.py) zeichnet die Mustervorlagen
mit Python und Pillow. Der [RGB-Atlas](../assets/characters/fabrics.png) misst
1024 × 1024 Pixel. Rot und Grün tragen zwei Druckfarben, Blau das Fadenrelief
oder bei den Blumendrucken das Blattwerk. Die Spitzenfläche erhält die größte
Kachel. Ein Achtel jeder Kachelbreite ist an jedem Rand als Wiederholung
reserviert. Der Shader bestimmt die Abtastbreite vor der Wiederholung und
blendet in großer Entfernung zur letzten eigenen Mipmap der Kachel über.
SDL filtert schräg sichtbare Flächen anisotrop. Unter OpenGL erhält eine
schmale, noch erkennbare Spitzenborte bei Bedarf zwei versetzte Abtastpunkte.

Aus dem Projektverzeichnis erzeugt der erste Befehl den Atlas neu. Die beiden
Tests prüfen die ausgelieferte Datei und den Katalog unabhängig davon.

```sh
python3 -B scripts/characters/fabrics/build.py
python3 -B tests/fabrics.py
luajit tests/fabrics.lua
```
