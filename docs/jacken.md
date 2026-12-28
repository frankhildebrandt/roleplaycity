# Jacken

**Ohne Jacke** lässt die bisherige Kleidung sichtbar. Die Plätze 2 bis 22
stehen beiden erwachsenen Grundkörpern in jeder Statur offen. Bei den offenen
Schnitten wählst du die [Schichten darunter](schichten.md) selbst.
Alle Schnitte lassen sich mit den 16 Farben und 64 Mustern aus dem
[Stoffkatalog](stoffe.md) kombinieren.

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

Die vier Crews sind erfunden. Ihre [Motive](../scripts/characters/coats/badges.py)
erscheinen vorn als kleiner Aufnäher und hinten als großes Emblem. Sie bleiben
beim Umfärben erhalten. Die Arbeitskleidung hat rein optische Details. Die
Warnstreifen verwenden das Kontrastband des Stoffs.

## Einbindung

[`Coats.fit(look, add, parts, targets, animated, lowerSkin)`](../games/linden/character/coats.lua)
liest `coat`, `coatColor` und `coatPrint` aus dem Look. Bei Platz 1 oder einer
unbekannten Nummer fügt der Aufruf nichts hinzu. Bei den geschlossenen Schnitten
4, 10, 17 und 18 verdecken `coatN` und `coatTrimN` das gewählte Oberteil. Beim
Ablegen wird es wieder sichtbar. Die offenen Schnitte `openCoatN` und die
klassischen Jacken `jacketN` stammen aus der Bibliothek `separates`. Sie lassen
den gewählten Ausschnitt, den Aufdruck und die sichtbaren Hautflächen frei.
Auch bei gleichen Outfit- und Hosennummern wird die Hose einzeln geladen.
Shorts, Schuhe und Handschuhe bleiben eigene Schichten. In der Prüfung für lange
Frisuren liefert `Coats.collar(look)` den Haarwinkel einschließlich Staturzuschlag.

Die Stofffläche nutzt Material 15. `TEXCOORD_1.x` trennt Druck, Kontrastbänder,
Nähte, Spitzenborten und Knöpfe. `TEXCOORD_1.y` führt die Spitze von der freien
Kante zur Naht. Der Stoff bleibt überall blickdicht. Die sichtbaren Bereiche
von Hals und Armen erhalten mit Material 1 über `lowerSkin()` die zur Figur
gehörende Hautkarte einschließlich Tätowierungen.

## Herstellung und Prüfung

Der [Generator](../scripts/characters/coats/build.py) nutzt die lokalen
[CC0-Formdaten und Gelenke](../assets/characters/README.md) sowie die
Schnittwerkzeuge für Wäsche, Oberteile und Kleider. Er schreibt
`coats-male.glb` und `coats-female.glb` nach `assets/characters/`.
Mit `--output` lässt sich ein anderes Ziel wählen.

```sh
build/characters/venv/bin/python -B scripts/characters/coats/build.py
build/characters/venv/bin/python -B tests/coats_fit.py
luajit tests/coats.lua
```

Die Geometrieprüfung vergleicht Skelett, Gewichte, Hals- und Handanschlüsse,
Stoffmasken und geschlossene Querschnitte an Brust und Bund für alle 63
Kombinationen aus Statur und Muskulatur je Grundkörper. Sie prüft auch den
Überlappungsbereich der sieben Hosen und der Shorts. Der Lua-Test variiert
alle 1.024 Farb- und Musterpaare je Schnitt.

Nach Registrierung im Grafiktest erzeugt `./build-public/roleplaycity check3d coats`
im verborgenen Fenster zwölf Tafeln in `build/`. Die Dateien heißen
`coats-<Ansicht>-<Körper>.png`. Die Ansichten `front`, `back`, `prints`,
`wave`, `seat` und `run` zeigen beide Körpermodelle mit den Nummern 1 und 2.
