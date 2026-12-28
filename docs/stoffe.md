# Stoffe der Lindenholmer Kollektion

Wähle die Grundfarbe und dann eine Musterfamilie. Die Kacheln zeigen, wie
sich der Stoff mit der gewählten Farbe verändert. Bei T-Shirts kommt auf Wunsch
ein einzelner Aufdruck auf die Vorderseite. So kannst du etwa den Leuchtturm
auf ein Ringelshirt drucken und darüber ein offenes Sakko tragen.

Der [Katalog](../games/linden/character/fabrics.lua) enthält 16 Grundfarben,
64 Stoffvarianten in elf Gruppen und 24 eigene Drucke. Der erste Eintrag unter
**Aufdruck** lässt das Shirt frei. Die ersten 16 Stoffnummern bleiben erhalten.
Die Nummern richten sich nach dem Speicherformat, die Reihenfolge im Menü
nach den Familien.

| Familie | Stoffnummern | Beispiele |
| --- | --- | --- |
| Uni | 1 | Unbedruckter Grund |
| Streifen | 2, 4–6, 24–27 | Nadelstreifen, Bretonisch, Diagonal |
| Spitze | 12, 17–23 | Klassisch, Rosen, Fächer, Wimpern, Klöppelrauten, Efeu, Muscheln, Sterne |
| Karo | 8, 9, 28–32 | Vichy, Glencheck, Pepita, Madras |
| Strick & Web | 3, 33–36 | Fischgrat, Zopf, Flechtwerk |
| Botanik | 10, 11, 37–40 | Wildrosen, Farn, Hibiskus |
| Punkte & Formen | 7, 41–45 | Konfetti, Waben, Op-Art |
| Maritim | 46–50 | Anker, Segelboote, Kompassrosen |
| Tiermuster | 51–55 | Leopard, Zebra, Giraffe |
| Grafik | 56–60 | Bauhaus, Schachbrett, Paisley |
| Nacht | 13–16, 61–64 | Fledermäuse, Mondphasen, Motten, Ketten |

Die [Vorschaubilder](../games/linden/editor/fabric_preview.lua) verwenden
dieselben Vorlagen wie der Stoff am Körper. Die Kachel gibt einen Ausschnitt
des Musters wieder. In der Anprobe siehst du die Größe, Falten, Säume und
Überdeckungen am gewählten Schnitt.

## Ein Kleidungsstück ausstatten

Für Material 15 liefert [`fabricColor()`](../shaders/fabrics.glsl) die Farbe
vor der Beleuchtung. Der Aufruf erfolgt mit voller Deckkraft vor dem normalen
Texturzugriff des Figuren-Shaders. Das Material bindet `texture` aus dem
Katalog an `texture0`, die Grundfarbe an `colDiffuse.rgb` und die ganzzahlige
Stoffnummer oder die Kombination mit einem Aufdruck an `detail.w`. Auch das Netz der Spitze liegt auf gefärbtem Grund.
Weder die Stickerei noch die Bogenkante schneiden Löcher in die Oberfläche.

| `secondary.x` | Verwendung |
| --- | --- |
| 0 oder unbekannt | Gewählter Druck |
| 1 | Kontrastband oder Saum |
| 2 | Naht |
| 3 | Spitzenborte |
| 4 | Knopf mit Perlmuttstruktur |
| 5 | Pailletten |

Die drei Ecken eines Dreiecks bekommen dieselbe Kennung. Für die Borte läuft
`secondary.y` von 0 an der freien Kante bis 1 an der Ansatznaht. Dieser Verlauf
spannt genau eine Bogenreihe über die Höhe der Borte. Fehlt er, wiederholt
sich die Borte wie der Grundstoff. Der Druck folgt `rest.xyz` in Metern in der
Ruhepose. An starken Falten und seitlichen Rundungen kann er sich stauchen.

## Druckposition und Stoffstruktur

Ein Aufdruck erhält zur Stoffnummer zusätzlich `64 * (Motivnummer - 1)`
und für Körperform B weitere 4096. Bei den kurzen Oberteilen 5 bis 9
versetzt der Zuschlag 1600 den Druck auf eine kleinere Fläche oberhalb
des Saums. Eine Schnürung oder ein offener Kragen kann Teile davon überlagern.
Helle und dunkle Stoffe bekommen unterschiedliche Druckfarben.

Bei Modellen mit eigener zweiter UV-Belegung ersetzen 8192 plus Stoffnummer
die Rollen der Borte durch normalen Grundstoff. 16384 und 24576 als Zuschlag
wählen Feinripp und Doppelripp. Die Rippen folgen dem Körper und blenden
unterhalb der sichtbaren Auflösung aus.

## Atlas erzeugen und prüfen

Der [Generator](../scripts/characters/fabrics/build.py) zeichnet die Mustervorlagen
mit Python, Pillow und NumPy. Der [RGB-Atlas](../assets/characters/fabrics.png) misst
2048 × 2048 Pixel. Rot und Grün tragen zwei Druckfarben, Blau das Fadenrelief
oder bei den Blumendrucken das Blattwerk. Für die 24 einzelnen Aufdrucke sind die unteren drei Kachelreihen
reserviert. Dort tragen die drei Kanäle die Deckung der drei Druckfarben. Ein Achtel jeder Kachelbreite ist an jedem Rand als Wiederholung
reserviert. Der Shader bestimmt die Abtastbreite vor der Wiederholung und
blendet in großer Entfernung zur letzten eigenen Mipmap der Kachel über.
SDL filtert schräg sichtbare Flächen anisotrop. Unter OpenGL erhält eine
schmale, noch erkennbare Spitzenborte bei Bedarf zwei versetzte Abtastpunkte.

Aus dem Projektverzeichnis erzeugt der erste Befehl die Stofftextur und die
[Vorschautextur](../assets/characters/swatches.png) neu. Die Prüfungen vergleichen
Katalog, Pixel und Kachelabstände. Der letzte Befehl erzeugt die Übersichten
`build/stoffe.png` und `build/drucke.png` im unsichtbaren Grafikfenster.

```sh
python3 -B scripts/characters/fabrics/build.py
python3 -B tests/fabrics.py
luajit tests/fabrics.lua
./build-gpu/roleplaycity check3d fabrics
```
