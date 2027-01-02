# Stoffe der Lindenholmer Kollektion

Der [Corvane-Pilot](corvane-pilot.md) beschreibt den standardmäßigen Zuschnitt der Tops 270–279 im Client.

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
| 7–12 | Motivnummer minus 1, also 0 ohne Aufdruck und 1–32 mit Aufdruck. Ab 33 eigene Schnittarten, 47 färbt Besatz, Nähte und Knöpfe dunkler Anzüge Ton in Ton, 48 zeichnet mattes Leder, 49 stonewashed Denim mit ausgefransten Herzen, 50 feine Rippen |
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

## Stoffwahl, Blickdichte und Futter

Stoff, Blickdichte und Futter gehören zum fertigen Stück. Im Kleiderschrank
wechselst du zwischen deinen Stücken. Bei Nadelöhr zahlst du pro geändertem
Bereich einmal 15 €, auch wenn du dort alle drei Eigenschaften auswählst.
Jede Applikation kostet weitere 15 €. [`materials.lua`](../games/linden/character/materials.lua)
führt die 24 Stoffe, die sechs Stufen der Blickdichte und die Formen des Futters.
Hänge Einträge nur hinten an, denn ihre Nummern stecken in gespeicherten Figuren.
Der Shader fasst 32 Stoffe. Jacken und Mäntel sind gefüttert und haben deshalb
keinen Regler. Leder, Samt, Denim und grober Strick bleiben immer blickdicht.

Das vierte Byte der Farbe trägt den Stoff in den unteren fünf Bits und die Stufe
darüber. Besteht ein Teil aus mehreren Netzen, etwa ein Body, folgen die Stücke
in `part.rest` dem ersten. [`garment_cloth.glsl`](../shaders/garment_cloth.glsl)
zeichnet Gewebe und Glanz, [`openwork.glsl`](../shaders/openwork.glsl) die Fäden
von Netz, Spitze und Häkel.

Dünner Stoff zeigt die Lage darunter. [`SheerMap`](../native/graphics/sheer_map.cpp)
projiziert sie beim Anziehen einmal von vorn und von hinten in eine kleine Textur.
Ausschnitt und Maße müssen dort und in [`sheer.glsl`](../shaders/sheer.glsl)
übereinstimmen. Liegt unter offenem Stoff nichts, näht
[`sheer.lua`](../games/linden/character/sheer.lua) ein blickdichtes Futter ein:
an der Hüfte immer, an der Brust bei der weiblichen Figur. Schon die kleinste
Form deckt die intimen Stellen ganz ab. Ergänze keine kleinere.

`check3d lining` trägt alle Schnitte von Corvane in Netz auf der dünnsten Stufe
und sucht nach Haut, wo das Futter liegt. `check3d sheer` zeigt Stoffe, Stufen
und Futterformen als Bildbogen.

## Netz und offene Maschen

Bei offenem Stoff zeichnet die Engine zuerst die Haut mit Tattoos und Cover,
dann die Wäsche mit ihren Nähten und Bündchen und zuletzt das äußere Netz.
Unter Rock und Hose mit separatem Oberteil ziehen sich Haut und Wäsche gemeinsam
in den Bund ein (`RolledWaist` in
[`waist_fit.hpp`](../native/graphics/waist_fit.hpp)). Das gilt auch
unter geschlossenem Stoff: Reicht ein Slip bei freiem Bauch über den Bund von
Rock, Hose oder Shorts, bleibt er dort sichtbar.

Ohne Rock und Hose behält ein Slip unter einem kurzen Oberteil die Form, die er
ohne Oberteil hat. Reicht der Saum bis an ein hohes Bündchen oder ist ein langes
Oberteil offen, ziehen sich Slip und Haut gemeinsam ein (`Underwear.rolls` in
[`underwear.lua`](../games/linden/character/underwear.lua)). Die Haut des
Oberkörpers tritt überall hinter den sichtbaren Slip zurück. Ein Harness oder
eine Korsage legt sich erst zum Schluss über alle Lagen darunter, auch über
Wäsche, die nur am Bund hervorschaut.

`build/roleplaycity check3d waist_layers check` vergleicht Slips und eine Badehose
unter kurzen, langen und offenen Oberteilen mit denselben Stücken ohne Oberteil,
auch mit Rock, Hose, Shorts und Korsage. `check3d waist_layers melde`, `stoff` und
`haltung` zeichnen die Tafeln `build/waist-*.png`.

Die Innenseite eines ausgestellten Saums kommt vor der Außenseite. Kragen,
Knöpfe und Bündchen bleiben blickdicht. Die Fäden decken jeden Bildpunkt anteilig ab.
Sobald einzelne feine Maschen zu klein werden, zählt ihre mittlere Fläche.

Mit `build/roleplaycity check3d sheer ink 2` und derselben Probe für Körper 1
prüfst du die Tattoo-Sichtbarkeit und harte Helligkeitssprünge im feinen Netz.
Die Tafeln `build/stoffe-ink-motion-*.png` zeigen die drei Maschengrößen beim
Gehen von schräg vorn und von der Seite.

## Freie Säume und Stofffall

Weite Öffnungen haben einen schmalen Umschlag. Der Besatz folgt dem
Rand nach innen. Die Haut läuft ein Stück hinter der Öffnung weiter.
Bei Volants brauchen beide Lagen dieselben Dreiecksdiagonalen und
Bewegungsgewichte. Sonst schneidet die Innenseite beim Beugen durch.
Eng eingefasste Bündchen dürfen direkt am Körper anliegen.

Der [Generator](../scripts/characters/layers_drape.py) misst die nutzbare Weite
zwischen Körper und Stoff am Rand. Die Beweglichkeit klingt über die
Dreiecke der Stoffbahn ab. Dadurch zieht ein Ärmel die benachbarte
Brustpartie auch bei gesenktem Arm nicht mit. Die Stärke des Umschlags
und die Weite bestimmen, wie viel eine Kante nachgibt. Die gewählte
Druckfarbe oder Textur ändert den Schnitt nicht.

Das optionale GLB-Attribut `_DRAPE` speichert drei normalisierte Bytes
pro beweglichem Punkt. In Viertelmillimetern ist der Vektor der
Ruhepose `(R - 128, -G, B - 128)`. Fehlende Einträge bleiben fest.
Das [Laden](../native/graphics/skin_mesh.cpp) nutzt die vorhandenen
Farbkanäle und misst die Breite loser Oberteile auf Handhöhe für den
Armschwung. Unter einer Jacke hat deren Passform Vorrang.

Bei einem überhängenden Oberteil bestimmt zuerst der Hosenschnitt die
Bundhöhe. Die [Bundform](../native/graphics/waist_fit.hpp) drückt Falten
und Schnallen unter den Stoff. Erst danach passen sich beide Lagen dem
Körperbau an. `check3d cloth pixels` prüft Rücken und Seitennaht auch
unter einer kurzen Jacke bei schmalen und kräftigen Figuren.

Der [Vertexshader](../shaders/drape.glsl) richtet den vom Gelenk
mitgenommenen Vektor zur Schwerkraft aus. Die [gedämpfte Bewegung](../games/linden/character/skirt_motion.lua)
liefert pro Figur Nachlauf, Seitversatz und Verdrehung. Beim Abbremsen
schwingt der Stoff in Laufrichtung weiter. Die Bewegung ruht im Sitzen.
[Rockbahnen](roecke.md) verwenden die Hüft- und Kniehöhe in UV0.
Ein Kleid kann zugleich offene Ärmel tragen. Bei Jacken haben die Ärmel
zusätzlich 4 mm Reserve für das Hemd. Der Verschluss hat eigene Daten
in `detail.xyz`. Ärmel und Saum einer geschlossenen Jacke folgen deshalb
weiter der Schwerkraft und schwingen nach.
Schwerer Stoff gibt am Rand weniger nach, seine Dicke ist im Vektor
eingerechnet. Enge Röcke und Kleider haben in der Bewegung einen eigenen
Faktor.
Schatten und Hauptbild teilen sich die Verformung. Das Modell löst
keine flächigen Kollisionen zwischen beliebigen Stofflagen.

Der [Projekt-Skill](../.agents/skills/roleplaycity-clothing/SKILL.md)
ordnet die geladenen Meshes den Generatoren und Tests zu. Die Grafikprobe
erzeugt Tafeln beider Körper mit Front, Profil, Untersicht und Bewegung.
Mit `reel` entstehen Filmstreifen vom Bremsen, Drehen, Winken und Setzen.
Ohne weitere Argumente prüft `check3d cloth` den Wind an Fahnen und Säumen.

```sh
python3 -B .agents/skills/roleplaycity-clothing/scripts/probe.py top16 bottom60
build/roleplaycity check3d cloth
build/roleplaycity check3d cloth 16 60
build/roleplaycity check3d cloth 16 60 fit
build/roleplaycity check3d cloth reel top=16,bottom=60
build/roleplaycity check3d cloth pixels
build/roleplaycity check3d cloth 16 60 crowd
```

## Atlanten erzeugen und prüfen

Der [Generator](../scripts/characters/fabrics/build.py) zeichnet die Vorlagen
mit Python, Pillow 13.0.0 und NumPy. Neuere Versionen zeichnen runde
Linienverbindungen etwas anders. Der [Stofftest](../tests/fabrics.py) meldet
dann einen veralteten Atlas. Beide Atlanten messen 2048 × 4096 Pixel.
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
