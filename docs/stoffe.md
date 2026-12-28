# Stoffe der Lindenholmer Kollektion

Wähle zuerst eine Farbgruppe und darin einen Ton. Die [gemeinsame Palette](../games/linden/palette.lua)
ordnet 128 Farben in 16 Gruppen mit je acht Tönen von hell bis dunkel. Marine,
Elfenbein und alle weiteren bisherigen Farben behalten ihre Nummern 1–16
und ihre RGB-Werte. Die Nummern gelten auch für Fahrzeuglack und Felgen.

Im [Stoffkatalog](../games/linden/character/fabrics.lua) stehen 128 Muster in
16 Familien. Die Nummern 1–64 bleiben erhalten. Die Reihenfolge im Menü
richtet sich nach der Familie. Die [Vorschau](../games/linden/editor/fabric_preview.lua)
zeigt einen Ausschnitt in der gewählten Farbe. In der Anprobe siehst du die
tatsächliche Größe, die Falten und die Säume am Schnitt.

| Familie | Stoffnummern | Beispiele |
| --- | --- | --- |
| Uni | 1 | Unbedruckter Grund |
| Streifen | 2, 4–6, 24–27, 105–112 | Nadelstreifen, Bretonisch, Ikatstreifen, Zierlitze |
| Häkeln | 65–72 | Luftmaschennetz, Filetherzen, Fächermaschen, Häkelquadrate |
| Spitze | 12, 17–23, 93–96 | Feine Tüll- und Nadelspitze, grobe Guipure- und Bänderspitze |
| Lochstickerei | 89–92 | Madeirastickerei, Ranken, Bögen, Rosetten |
| Jeans | 73–80 | Rohdenim, Steinwäsche, Sitzfalten, Flicken, Bleichspritzer |
| Karo | 8, 9, 28–32 | Vichy, Glencheck, Pepita, Madras |
| Strick & Web | 3, 33–36, 81–88 | Fischgrat, Zopf, Köper, Waffelpiqué, Breitcord, Tweed |
| Botanik | 10, 11, 37–40, 97–104 | Wildrosen, Farn, Kirschblüten, Monstera, Erdbeeren |
| Batik | 113–120 | Wirbel, Ringe, Shibori, Eisbatik, Tauchfärbung |
| Streetwear | 121–128 | Pixeltarn, Sprühschrift, Aufklebermix, Höhenlinien |
| Punkte & Formen | 7, 41–45 | Konfetti, Waben, Op-Art |
| Maritim | 46–50 | Anker, Segelboote, Kompassrosen |
| Tiermuster | 51–55 | Leopard, Zebra, Giraffe |
| Grafik | 56–60 | Bauhaus, Schachbrett, Paisley |
| Nacht | 13–16, 61–64 | Fledermäuse, Mondphasen, Motten, Ketten |

Für ein Häkel-Top kannst du etwa **Elfenbein** mit **Fächermaschen** oder
**Petrol** mit **Häkelblüten** kombinieren. Die Häkelschlingen, Lochstickereien
und ausgefransten Jeans liegen auf blickdichtem Grund. Helle Garnkanten und
dunkle Vertiefungen bilden die Zwischenräume ab.

## T-Shirt-Aufdrucke

Die Auswahl **Ohne Aufdruck** hat die Nummer 1. Die bisherigen 24 Motive
behalten die Nummern 2–25. Acht neue Aufdrucke zeigen erfundene Betriebe
und Angebote der Insel. Die Schriftzüge sind eigens gezeichnet.

| Motivnummer | Aufdruck | Motivnummer | Aufdruck |
| --- | --- | --- | --- |
| 26 | Kaitasse · Hafencafé | 30 | Wattspur · Radclub |
| 27 | Eilmöwe · Inselkurier | 31 | Funkboje · Inselradio |
| 28 | Kielknick · Bootswerft | 32 | Riffklang · Musikbühne |
| 29 | Eisflosse · Eisdiele | 33 | Lindenholm-Fähre · Fahrkarte |

Ein Motiv sitzt einmal auf der Vorderseite. So kannst du den Leuchtturm
auf ein Ringelshirt drucken und darüber ein offenes Sakko tragen.
Brusttaschen, Schnürungen und offene Kragen können Teile des Motivs überdecken.
Auf hellen und dunklen Stoffen wechselt die Druckfarbe.

## Ein Kleidungsstück ausstatten

Für Material 15 liefert [`fabricColor()`](../shaders/fabrics.glsl) die Farbe
vor der Beleuchtung. Das Material bindet `texture` aus dem Katalog an
`texture0`, die Grundfarbe an `colDiffuse.rgb` und die ganzzahlige Variante
an `detail.w`. Ein einfacher Stoff braucht nur seine Stoffnummer.

| Bits in `detail.w - 1` | Bedeutung |
| --- | --- |
| 0–6 | Stoffnummer minus 1 |
| 7–12 | Motivnummer minus 1, also 0 ohne Aufdruck und 1–32 mit Aufdruck |
| 13–14 | 0 für die Rollen unten, 1 für Grundstoff, 2 für Feinripp, 3 für Doppelripp |
| 15 | Körperform B bei einem Aufdruck |
| 16 | Kleiner, höher platzierter Aufdruck auf einem Crop-Top |

Für ein Motiv addiert der Aufrufer `128 * (Motivnummer - 1)` zur Stoffnummer,
bei Körperform B weitere 32768 und bei den kurzen Oberteilen 5–9 weitere
65536. Modelle mit eigener zweiter UV-Belegung behalten die Zuschläge
8192, 16384 und 24576 für Grundstoff, Feinripp und Doppelripp. Sie ignorieren
die Rollen in `secondary.x`.

| `secondary.x` | Verwendung |
| --- | --- |
| 0 | Grundstoff mit optionalem Aufdruck |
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

## Atlanten erzeugen und prüfen

Der [Generator](../scripts/characters/fabrics/build.py) zeichnet die Vorlagen
mit Python, Pillow und NumPy. Beide Atlanten messen 2048 × 4096 Pixel.
Im [RGB-Atlas](../assets/characters/fabrics.png) liegen die bisherigen Masken
unverändert in der oberen Hälfte. Die 32 Aufdrucke belegen vier Reihen ab
Pixelzeile 1280. Für die übrigen Stoffe tragen Rot und Grün zwei Druckfarben
oder Licht und Schatten. Blau enthält das Fadenrelief, bei botanischen Motiven
das Blattwerk. Beim einzelnen Aufdruck trägt jeder Kanal eine Druckfarbe.

Ein Achtel jeder Kachelbreite ist an jedem Rand als Wiederholung reserviert.
Der Shader bestimmt die Abtastbreite vor der Wiederholung und blendet in der
Ferne zur letzten eigenen Mipmap der Kachel über. SDL filtert schräge Flächen
anisotrop. Unter OpenGL erhält eine schmale, noch erkennbare Spitzenborte bei
Bedarf zwei versetzte Abtastpunkte.

Die [Vorschautextur](../assets/characters/swatches.png) hat 16 Spalten und
32 Zeilen. Auf 128 Grundflächen folgen je 128 Farbschichten für dunklen und
hellen Stoff, 14 Blütendrucke für warme dunkle Farben und zweimal 32 Aufdrucke.

Aus dem Projektverzeichnis baut der erste Befehl beide Texturen neu. Die
Tests prüfen Farben, Gruppen, Vorschauplätze, Kachelabstände, Ränder und
Kontrast. Der Grafiktest erzeugt im unsichtbaren Fenster die Übersichten
`build/stoffe.png`, `build/stoffe-neu.png` und `build/drucke.png`. Die Tafeln
`build/haekelproben.png` und `build/inseldrucke.png` zeigen die neuen
Häkelarten und Aufdrucke auf beiden Körperformen.

```sh
python3 -B scripts/characters/fabrics/build.py
python3 -B tests/fabrics.py
luajit tests/fabrics.lua
./build-gpu/roleplaycity check3d fabrics
```
