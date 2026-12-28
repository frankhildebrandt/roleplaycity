# Röcke für Linden

Die beiden erwachsenen Figuren teilen sich die Nummern im
[Katalog](../games/linden/character/skirts.lua). Nummer 1 bedeutet „Kein Rock“.
Für die Schnitte 2 bis 21 lassen sich Oberteil, Jacke, Strümpfe und Schuhe
getrennt wählen. `skirtColor` und `skirtPrint` bestimmen Farbe und Muster.
Für den Kettenfaltenrock passt zum Beispiel Schottenkaro aus dem
[Stoffkatalog](../games/linden/character/fabrics.lua).

Die Saumhöhe in der [Schnitttabelle](../scripts/characters/skirts/cuts.py)
ist die Höhe über der Sohle in Prozent der Hüftgelenkhöhe. Sie bezeichnet
die Grundlinie vor Falten, schrägen Säumen und Bewegungszugaben.

| Nr. | Schnitt | Saumhöhe | Ausführung |
| ---: | --- | ---: | --- |
| 2 | Clubmini | 76,8 % | Enger Sitz, hochgezogene Seiten und drei Riemen im Hüftring |
| 3 | Kettenfaltenrock | 67,4 % | Scharfe Falten, zwei kleine Laschen und eine Gliederkette |
| 4 | Lackmini mit Zipper | 71,4 % | Glänzende Bahnen, schräger Reißverschluss mit Zähnen und Ringzug |
| 5 | Wickelmini | 68,5 % | Geschwungener Überschlag, seitliche Schleife und ungleicher Saum |
| 6 | Jeansmini | 63,3 % | Geschwungene Eingriffe, Steppnähte und spitze Gesäßtaschen |
| 7 | Tellerrock | 59,6 % | Weiter Schwung, doppelte Saumborte und kleine Schleife |
| 8 | Schnürrock | 56,4 % | Kreuzschnürung, spitzer Einsatz und langer Spitzenrücken |
| 9 | Cargorock | 51,4 % | Zwei aufgesetzte Pattentaschen und seitliche Teilungsnähte |
| 10 | Bleistiftrock | 48,1 % | Schmale Linie, vordere Abnäher und offener Gehschlitz hinten |
| 11 | Tennisrock | 70,8 % | 16 Falten, flache Passe und zwei Sportstreifen am Saum |
| 12 | Tulpenrock | 52,9 % | Gebauschte Hüfte und hochgeraffte, gerundete Vorderkante |
| 13 | Knopfrock | 41,5 % | Eckige Taschen, sieben Knöpfe und ein mittiger Schlitz |
| 14 | Plissee-Midi | 35,4 % | Dicht gelegte Falten, schmale Borte und Schleife hinten |
| 15 | Schrägsaum | 39,5 % | Seitlich auslaufender Fächer mit drei schrägen Biesen |
| 16 | Chiffonstufen | 46,6 % | Zwei eingerollte Volants und drei Spitzenkanten auf blickdichtem Stoff |
| 17 | Godetrock | 23,7 % | Schmale Hüfte mit tief angesetzten, kontrastierenden Stoffkeilen |
| 18 | Abendrock mit Schlitz | 21,3 % | Diagonale Raffung und hoher, seitlich versetzter Schlitz |
| 19 | Fischschwanzrock | 12,8 % | Rückenknöpfe und tiefer, ausgestellter Saum mit Spitze |
| 20 | Boho-Maxi | 12,6 % | Kordelzug, drei versetzte Faltenstufen und breite Abschlussborte |
| 21 | Zipfelrock | 33,7 % | Vier lange Spitzen mit eingefassten Kanten |

## Passform und Bewegung

Der [Bund](../scripts/characters/skirts/waist.py) übernimmt die abgesenkte
Vorderkante und die Gelenkgewichte der Cargohose 14. Der obere Rand bleibt
frei von Beschlägen. `Bottoms.backEase` wählt die Rückenform für separate
Oberteile oder den eingezogenen Bund unter klassischen Shirts. Die beiden
Formziele `backEase` und `underShirt` gelten nur beim Anpassen des Rocks.

Jeder Rock ist unten offen. Die letzten Millimeter des Saums und die Kanten
der drei Schlitze schlagen nach innen um. Der gemeinsame
[Kleiderexport](../scripts/characters/dresses/shell.py) schreibt in
`TEXCOORD_0` die negative Hüfthöhe und die Kniehöhe. Damit folgen die
Bahnen den Beinen im [Bewegungsshader](../shaders/drape.glsl). In
`TEXCOORD_1.x` steht 7 für die eingeschlagene Kante und 8 für den
Lackglanz an Schnitt 4.

`Skirts.fit(look, add, parts, targets, animated, lowerSkin)` lädt je Figur
eine Bibliothek mit den 20 Außenröcken. `Dresses.lower` ergänzt die
blickdichten, einfarbigen `danceShorts` mit Rolle 6 und die `dressLegs`
aus der [Kleiderbibliothek](kleider.md). Der Rückgabewert ist die
Oberfläche der Beine, auf die die Garderobe die Strümpfe legt.

## Bau und Prüfung

Der [Generator](../scripts/characters/skirts/build.py) benötigt die
[vorbereiteten MakeHuman-Daten](../assets/characters/README.md).
Er schreibt ausschließlich `skirts-male.glb` und `skirts-female.glb`.
Mit `--output build/skirts` lässt sich ein zweiter Satz zum Vergleich erzeugen.

```sh
build/characters/venv/bin/python -B scripts/characters/skirts/build.py
luajit tests/skirts.lua
build/characters/venv/bin/python -B tests/skirts_fit.py
build-gpu/roleplaycity check3d skirts
```

Der Lua-Test prüft Farben, Muster und den Wechsel zwischen Shirt, Top und
BH. Der Geometrietest vergleicht den Bund mit der Cargohose, prüft die
offenen Kanten und alle 63 Kombinationen aus Körperbau und Fitness je
Grundkörper. Der Grafiktest erzeugt unter `build/` für beide Figuren
Vorder- und Rückansichten sowie Bildreihen beim Gehen, Sprinten und Sitzen.
Bei sehr weiten Säumen oder maximalen Körpermaßen können Hände den Stoff
im Sitzen berühren oder teilweise darin verschwinden.
