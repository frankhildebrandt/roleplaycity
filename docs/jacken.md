# Jacken

**Ohne Jacke** lässt die bisherige Kleidung sichtbar. Die Plätze 2 bis 145
stehen beiden erwachsenen Grundkörpern in jeder Statur offen. Bei den offenen
Schnitten wählst du die [Schichten darunter](schichten.md) selbst.
Alle Schnitte lassen sich mit den 128 Farben und 128 Mustern aus dem
[Stoffkatalog](stoffe.md) kombinieren. Die Anprobe sortiert die Modelle
zuerst nach Schnitten wie **Hoodies**, **Mäntel**, **Westen** und **Blazer**.
Die Kollektionen zeigen dir alle Modelle eines Modehauses zusammen.

Die [fünf Modehäuser](modemarken.md#jacken) ergänzen die Tabelle um 57 Modelle. Sie
bieten formelle Blazer und Boleros (54–66), Motorrad- und Clubjacken (67–78),
Streetwear (79–91), Arbeits- und Wetterjacken (92–103) sowie
[Rollenmode von Tidenbruch](rollenmode-oberteile.md) (104–110). Dazu kommen die drei
[Jacken der Betriebe](betriebsmode-schnitte.md) (111–113) und sechs Schnitte
von [Kaimasche](reviermode-schnitte.md) (114–119). Die fünf Häuser am
[Nordsteg](herrennordsteg.md) ergänzen 26 weitere Schnitte (120–145).
Der [Blazer mit schwarzem Revers](../scripts/characters/street/blazer.py) (236) behält Kragen,
Revers und Taschenpatten bei jeder Stofffarbe in Schwarz.
Die [Passform](jackenpassform.md) berücksichtigt
Schultern, Taillen und den Platz für die Schicht darunter.

## Öffnen und schließen

Bei 194 Jacken einschließlich der drei klassischen Modelle erscheint in der Anprobe oder der Garderobe
eine Schaltfläche an der Figur. Drücke sie oder **V**, um die Jacke zu öffnen
oder zu schließen. Im Spiel bleibt **V** die Sprechtaste. In der Anprobe und im
eigenen Kleiderschrank lässt sich der Wechsel wie ein Kleidungswechsel
rückgängig machen. Der Verschluss kostet nichts.

Die [Verschlüsse](../games/linden/character/fastenings.lua) geben pro Schnitt
den Weg der Hand und die Höhe des ersten und letzten Verschlusspunkts vor.
Während die Vorderteile zusammenziehen, glättet sich der Stoff darunter Stück
für Stück. Rückwärts öffnet sich die Jacke mit derselben Bewegung. Schnitte
ohne passenden Verschluss behalten ihre Form. Die Animation kann jederzeit
die Richtung wechseln. Der Test `roleplaycity test coat_closure` prüft Auswahl,
Speichern und Richtungswechsel. `roleplaycity check3d closure` vergleicht die
Vorderteile, Seitennähte und Handbewegungen an beiden Grundkörpern.

## Bisherige Modelle

| Nr. | Schnitt | Erkennbares Detail | Stoffvorschlag |
| --- | --- | --- | --- |
| 2 | Brandung · Collegejacke | Kontrastärmel und brechende Welle mit Sonne | Bordeaux, Uni |
| 3 | Nachtfalter · Bikerkutte | Nieten, schräger Reißverschluss und geflügelter Falter | Schwarz, Spinnennetz |
| 4 | Taktwerk · Crew-Hoodie | Schallplatte mit Tonarm, Pegelanzeige und Kängurutasche | Petrol, Fischgrat |
| 5 | Dachfüchse · Trainingsjacke | Fuchskopf, Stehkragen und doppelte Brustwinkel | Tanne, Sportstreifen |
| 6 | Oversize-Bomber | Weite Ärmel, breite Strickbündchen und schräge Leistentaschen | Marine, Kreidestreifen |
| 7 | Baseballjacke | Offene Kurzarmjacke mit rundem Saum | Mohnrot, Nadelstreifen |
| 8 | Skaterhemd | Hochgeschlagene Ärmel und Brusttaschen | Kastanie, Schottenkaro |
| 9 | Steppweste mit Kapuze | Gewölbte Steppbahnen mit Kapuze | Kornblume, Ringel |
| 10 | Schlupfanorak | Kurzer Reißverschluss und breite Brusttasche unter einer Patte | Salbei, Vichykaro |
| 11 | Werkstattjacke | Vier Taschen, Stiftfach und Hemdkragen | Schiefer, Tupfen |
| 12 | Warnschutzjacke | Durchgehende Schulterstreifen und zwei Querbänder | Ocker, Uni |
| 13 | Friesennerz | Tiefe Kapuze, Sturmleiste und verlängerter Rücken | Ocker, Uni |
| 14 | Handwerkerlatz | Gekreuzte Träger, zwei Schnallen und dreigeteilte Werkzeugtasche | Kastanie, Fischgrat |
| 15 | Anglerweste | Fünf aufgesetzte Taschen und Werkzeugschlaufe | Sand, Blütenranken |
| 16 | Zunftjacke | Spitzes Revers und zwei Reihen mit je sechs Knöpfen | Schwarz, Kreidestreifen |
| 17 | Fächerkragen | Zwei gefaltete Kragenflügel, Sternbrosche und Glockenärmel mit Spitzenborte | Pflaume, Spitzbögen |
| 18 | Atelierkittel | Schräger Wickelsaum, Schärpe und drei Pinsel | Eisblau, Wiesenblumen |
| 19 | Schwalbenschwanz | Geteilter Rücken, Fliege und vier Paare geschwungener Borten | Bordeaux, Spitze |
| 20 | Faltencape | Asymmetrischer Überwurf mit gefütterten Falten und schrägem Saum | Petrol, Mondphasen |
| 21 | Sternenbolero | Puffärmel und achtstrahliger Stern | Altrosa, Fledermäuse |
| 22 | Arbeitslatz | Latz mit Trägern, separat vom Arbeitsshirt | Marine, Uni |
| 23 | Kurze Jeansjacke | Brusttaschen mit Druckknöpfen, Taillenbund und Rückenriegel | Kornblume, Fischgrat |
| 24 | Café-Racer · Lederjacke | Schmale Taille, Stehkragen, abgesteppte Schultern und schräge Reißverschlüsse | Schwarz, Uni |
| 25 | Kurzblazer | Taillierter Schnitt, fallendes Revers, Dreiviertelärmel und Abnäher | Bordeaux, Glencheck |
| 26 | Strickcardigan | Langer, lockerer Fall mit großen Knöpfen und breiten Taschen | Sand, Zopfmuster |
| 27 | Kurzer Zip-Hoodie | Kapuze, geteilte Kängurutasche und weite Ärmel mit Strickbund | Petrol, Konfetti |
| 28 | Safariweste | Vier Taschen, Gürtelschlaufen und Schnalle | Sand, Fensterkaro |
| 29 | Küstenparka | Tiefe Kapuze, Regenpatten und geteilter Rückensaum | Tanne, Uni |
| 30 | Smokingjacke | Figurbetontes Sakko mit Schalkragen, einem Knopf und Einstecktuch | Schwarz, Nadelstreifen |
| 31 | Strandkimono | Weite Glockenärmel und ein Reiher über Wellen | Eisblau, Hibiskus |
| 32 | Westernjacke | Spitzer Kragen, Fransen an der Passe und Perlmuttknöpfe | Kastanie, Paisley |
| 33 | Rallyejacke | Schräge Farbbahnen, Startnummer 27 und breite Bündchen | Mohnrot, Schachbrett |
| 34 | Wanderfleece | Lockerer Rumpf, Stehkragen, Brusttasche und Bergsilhouette | Salbei, Nordstern |
| 35 | Matrosenjacke | Kurze Ärmel, eckiger Rückenkragen mit zwei Borten und Anker | Marine, Bretonisch |
| 36 | Dragonerjacke | Taillierter Rock mit Schulterriegeln, hohen Manschetten und fünf Tressenpaaren | Bordeaux, Kreidestreifen |
| 37 | Flügelbolero | Kurzer Saum, Spitzenbesatz und zwei Paillettenflügel | Pflaume, Sternenspitze |
| 38 | Asymmetrische Kapuzenjacke | Schräger Saum, versetzte Schnallen und Reißverschluss am Rücken | Schiefer, Blitze |
| 39 | Deichwacht · Einsatzweste | Abgesteppte Gurte, Koppelschlaufen, Ausrüstungstaschen und Leuchtfeuer | Marine, Uni |
| 40 | Salzkurve · Motorradkutte | Taillierte Lederkutte mit breitem Revers und geflügeltem Speichenrad | Schwarz, Uni |
| 41 | Hafenrost · Motorradkutte | Kurze Jeanskutte, breite Schultern und gekreuzte Kolben im Zahnrad | Kornblume, Fischgrat |
| 42 | Fernfahrt · Tourenkutte | Verlängerter Rücken mit Kompassrose und Kartentasche | Sand, Fensterkaro |
| 43 | Glutwind · Chopperkutte | Tiefe Armausschnitte, geschnürte Frontspitzen und Flamme | Bordeaux, Kreidestreifen |
| 44 | Nachtflug · Rennkutte | Schräge Passe, kontrastierende Armlöcher und Integralhelm | Petrol, Uni |
| 45 | Eisenriff · Metal-Kutte | Offene Brusttaschen, Nieten und E-Gitarre mit sechs Wirbeln | Marine, Ringel |
| 46 | Düsterflut · Metal-Kutte | Langer Bogensaum, Sanduhr und zwei Ketten am Rücken | Pflaume, Nadelstreifen |
| 47 | Widderhorn · Metal-Kutte | Zickzacksaum, doppelte Nietenreihen und Widderschädel | Schiefer, Uni |
| 48 | Stahlorkan · Metal-Kutte | Einseitige Schnürung, schräger Bund und Blitz über gekreuzten Trommelstöcken | Mohnrot, Uni |
| 49 | Rabenschlag · Metal-Kutte | Schmale Schultern, Federbesatz und Rabe über dem langen Rückenzipfel | Schwarz, Spinnennetz |
| 50 | Filzmantel | Breites Revers, zwei Knopfreihen, Rückenriegel und Gehschlitz | Schiefer, Glencheck |
| 51 | Daunenjacke | Kapuze, gewölbte Steppbahnen und Kordeln am Saum | Ocker, Uni |
| 52 | Fliegerjacke · Leder | Lockerer Schnitt, breiter Kontrastkragen und seitliche Schnallen | Kastanie, Uni |
| 53 | Jeansjacke · Oversize | Tiefer Bund, Kellerfalten, große Pattentaschen und geschwungener Rücken | Kornblume, Fischgrat |

Die vier Crews sind erfunden. Ihre [Motive](../scripts/characters/coats/badges.py)
erscheinen vorn als kleiner Aufnäher und hinten als großes Emblem. Sie bleiben
beim Umfärben erhalten. Die Arbeitskleidung hat rein optische Details. Die
Warnstreifen verwenden das Kontrastband des Stoffs.

Die Modelle 23 bis 53 haben einen offenen Grundschnitt. Unter dem Kurzblazer bleibt das Shirt sichtbar,
unter der kurzen Jeansjacke die Schnürung einer Korsage. Zum Strandkimono passen
ein Triangel-Bikini und ein einseitiges Crop-Top. Die [Deichwacht](../scripts/characters/coats/outdoor.py)
ist eine erfundene Inselwache. Ihre Weste verleiht keine Dienstrechte. Die fünf
[Motorradkutten](../scripts/characters/coats/riders.py) und fünf
[Metal-Kutten](../scripts/characters/coats/metal.py) haben eigene, direkt aus
Stoffbahnen, Nähten und Beschlägen aufgebaute Rückenbilder.

## Leder

Café-Racer (24), Fliegerjacke (52), Zweitakt (126), Kernbruch (127) und
Langstrecke (129) sind aus Leder. Es ist fein genarbt, wirft an den Ärmeln
glänzende Falten und nimmt jede Stofffarbe an. Säume und Blenden bestehen aus
demselben Leder, Nieten, Schnallen und Reißverschlüsse aus Stahl. Die
Fliegerjacke behält Kragen und Bündchen aus hellem Strick.

Wählt jemand am Schrank oder beim [Schneider](kleidung.md) einen anderen Stoff,
ersetzt er das Leder. Gefärbte Säume, Knöpfe und Applikationen behalten ihre
eigene Farbe.

[`Coats.fit`](../games/linden/character/coats.lua) wählt die Oberfläche
`leather` oder `ribbedLeather`. Den Glanz und die Falten zeichnet
[leather.glsl](../shaders/leather.glsl).

## Einbindung

[`Coats.fit(look, add, parts, targets, animated, lowerSkin)`](../games/linden/character/coats.lua)
liest `coat`, `coatColor` und `coatPrint` aus dem Look. Bei Platz 1 oder einer
unbekannten Nummer fügt der Aufruf nichts hinzu. Bei den geschlossenen Schnitten
4, 10, 17, 18, 111 und 112 verdecken `coatN` und `coatTrimN` das gewählte Oberteil. Beim
Ablegen wird es wieder sichtbar. Die offenen Schnitte `openCoatN` bis 22 und
die klassischen Jacken `jacketN` stammen aus der Bibliothek `separates`. Für
23 bis 53 lädt die Garderobe beim ersten Anziehen je Grundkörper die eigene
Bibliothek `coats-open`. Für die neuen Modelle gilt `coats-<Paket>-<Körper>.glb`.
Jeder Schnitt fügt ein Stoffmesh hinzu. Das Oberteil
darunter behält seinen Ausschnitt, seinen Aufdruck und die sichtbare Haut.
Auch bei gleichen Outfit- und Hosennummern wird die Hose einzeln geladen.
Shorts, Schuhe und Handschuhe bleiben eigene Schichten. In der Prüfung für lange
Frisuren liefert `Coats.collar(look)` den Haarwinkel einschließlich Staturzuschlag.

Für die neuen Schnitte liefert `Coats.runRoom(look)` je nach Grundkörper und
Saumhöhe die zusätzliche Schulterdrehung beim Laufen. Bei älteren Schnitten,
im Dienst und im Studio bleibt der Zuschlag null.

Die Stofffläche nutzt Material 15. `TEXCOORD_1.x` trennt Druck, Kontrastbänder,
Nähte, Spitzenborten, Knöpfe, Pailletten und dunkle Besätze. `TEXCOORD_1.y` führt die Spitze von
der freien Kante zur Naht. Die sichtbaren Umschläge offener Jacken messen je nach Stoff 1 bis 8 mm.
Die Weite für die Kleidung darunter wird am Schnitt unabhängig davon berechnet. Der Filzmantel folgt unterhalb der Hüfte beiden
Oberschenkeln. Bei den offenen Jacken ab Platz 23 lässt der Schnitt am Hals
und hinter den Vorderkanten Platz für Blusenkragen und locker fallende Oberteile.
Die Seiten bleiben bei den taillierten Modellen eingezogen. Unter den
Dreiviertelärmeln des Kurzblazers bleiben lange Blusenmanschetten sichtbar.

Bei geschlossenen Jacken schlägt der [Generator](../scripts/characters/coats/edges.py)
den unteren Rand um 2,5 mm nach innen und führt das Futter 8 mm zurück.
Das lässt die Öffnung über der Hose frei. An den weiten Ärmeln der Schnitte
8, 11, 13, 14, 17 und 18 reicht die Haut mit ihren Tätowierungen einige
Zentimeter in den Ärmel hinein. Die Glockenärmel von 17 und 18 werfen
Längsfalten. Kragen und enge Bündchen schließen weiterhin an die Haut an.

Bei offenen Jacken können die unteren Vorderkanten beim Drehen einzeln
nachschwingen. Das Futter folgt dem Saum. Ein kurzer Bolero gibt weniger
nach als ein langer Mantel. Bei gleicher Weite dämpft eine dicke Steppung
die Bewegung stärker als ein dünner Stoff. Die [Passform](jackenpassform.md)
beschreibt, wo der Schnitt dafür Spiel lässt.

## Herstellung und Prüfung

Der [Generator](../scripts/characters/coats/build.py) nutzt die lokalen
[CC0-Formdaten und Gelenke](../assets/characters/README.md) sowie die
Schnittwerkzeuge für Wäsche, Oberteile und Kleider. Er schreibt
`coats-male.glb`, `coats-female.glb`, `coats-open-male.glb` und
`coats-open-female.glb` nach `assets/characters/`. Mit `--open-only` erzeugt er
nur die beiden Erweiterungen. Mit `--pack` entstehen die einzelnen Kollektionen,
mit `--output` lässt sich ein anderes Ziel wählen.

```sh
build/characters/venv/bin/python -B scripts/characters/coats/build.py
for pack in atelier rider metro baltic shift; do
    build/characters/venv/bin/python -B scripts/characters/coats/build.py --pack "$pack"
done
build/characters/venv/bin/python -B scripts/characters/trade/build.py --pack coats
build/characters/venv/bin/python -B scripts/characters/revier/build.py --pack coats
build/characters/venv/bin/python -B scripts/characters/nordsteg/build.py
build/characters/venv/bin/python -B tests/coats_fit.py
build/roleplaycity check3d cloth coat 31
build/roleplaycity check3d cloth coat 50 fit
luajit tests/coats.lua
```

Die Geometrieprüfung vergleicht Skelett, Gewichte, Hals- und Handanschlüsse,
Stoffmasken und geschlossene Querschnitte an Brust und Bund für alle 63
Kombinationen aus Statur und Muskulatur je Grundkörper. Sie prüft auch den
Überlappungsbereich der sieben Hosen und der Shorts sowie die freien Säume
und den Überstand der Arme im Ärmel. Die [Prüfung der Saumbewegung](../tests/coat_motion.py)
vergleicht beide Vorderkanten, den festen Halsausschnitt und den Gleichlauf
der umgeschlagenen Stofflagen in allen Jackenbibliotheken. Bei den Erweiterungen
misst sie die Öffnung vorn, die Weite an der Taille und die Position beider
Ärmelenden oder Armlöcher sowie die elf Rückenbilder der Einsatzweste und der
Kutten. Der Lua-Test variiert alle 16.384 Farb- und Musterpaare je Schnitt und
liest einen gespeicherten Arbeitslatz wieder ein. Er prüft für jeden Platz
den Einzelkauf und die Rückkehr zum vorherigen Outfit nach dem Ablegen.

`./build-public/roleplaycity check3d coats` erzeugt im verborgenen Fenster
96 Tafeln in `build/`. Jede Serie zeigt die Ansichten `front`, `back`, `prints`,
`wave`, `seat` und `run` für die Körpermodelle 1 und 2.

| Dateiname | Inhalt |
| --- | --- |
| `coats-<Ansicht>-<Körper>.png` | Plätze 2–21 |
| `coats-open-<Ansicht>-<Körper>.png` | Plätze 22–39 |
| `coats-ride-<Ansicht>-<Körper>.png` | Plätze 40–53 und die frühere Bikerkutte 3 zum Vergleich |
| `coats-atelier-<Ansicht>-<Körper>.png` | Plätze 54–66 |
| `coats-rider-<Ansicht>-<Körper>.png` | Plätze 67–78 |
| `coats-metro-<Ansicht>-<Körper>.png` | Plätze 79–91 |
| `coats-baltic-<Ansicht>-<Körper>.png` | Plätze 92–103 |
| `coats-shift-<Ansicht>-<Körper>.png` | Plätze 104–110 und die Bikerkutte 3 zum Vergleich |

`check3d coats new` rendert die fünf zusätzlichen Serien. Der Generator erzeugt
sie mit `--pack atelier`, `--pack rider`, `--pack metro`, `--pack baltic` und `--pack shift`.
`check3d coats open` erzeugt die Serien für die Plätze 22 bis 53, `check3d coats ride`
nur die dritte. `check3d coats pixels` färbt Shirt, Korsage, Crop oder Bikini
um und misst die Farbänderung vorn sowie die Blickdichte am mittleren Rücken
im Stand, im Schritt, im Sitzen und bei zwei extremen Staturen.
Bei den taillierten Jacken 24, 25, 30 und 36 prüft der Test zusätzlich die
Vorderteile und Ärmel über einer Wickelbluse. Mit dem erweiterten Katalog
kommen Schluppenbluse, Baseballshirt, Häkel-Top und Wasserfalltop dazu.
Beim Kurzblazer prüft er auch die sichtbaren Blusenmanschetten.
