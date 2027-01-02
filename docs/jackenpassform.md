# Passform der Jacken

Die drei klassischen Jacken und die Plätze 2 bis 53 im [Jackenkatalog](jacken.md)
verwenden dieselben beiden erwachsenen Grundkörper. Die Nummern und die
Aufteilung in `separates`, `coats` und `coats-open` bleiben beim Neubau erhalten.
Das Faltencape überspannt die Arme. Der Oversize-Bomber und die weite Jeansjacke
behalten mehr Platz an den Schultern, den Oberarmen und der Taille als das Sakko.

## Schnitt und Schichten

[`measures`](../scripts/characters/coats/fit.py) rechnet die Zugaben an Brust und
Oberarm einmal pro Schnitt aus. Kragen, Armloch, Vorderkanten und der Saum über
der Hose erhalten lokal zusätzlichen Platz. Für einen neuen offenen Schnitt
erzeugt [`layer`](../scripts/characters/coats/open_front.py) ein einziges
Stoffmesh `openCoatN` mit den Gewichten und Formvarianten des Grundkörpers.
An der Hüfte folgt es denselben Gewichten wie Shirt und Hose, damit beim Setzen
keine Lage durch die andere drückt. Sammlungen brauchen dafür keine eigene Regel.

```python
layer(block, index, cut, profile, finish=details, fit="regular")
```

- `index` ist die gespeicherte Katalognummer. `cut` ist ein
  [`Cut`](../scripts/characters/coats/cuts.py). `profile` enthält die halben
  Öffnungsbreiten in Millimetern bei 0, 100, 220, 340 und 500 mm unter der Schulter.
- `fit` wählt `fitted`, `regular`, `loose` oder `oversize`. Ohne Angabe ergeben
  sich die Zugaben aus Stil, Brust und Arm. `thickness` gibt die Stärke des
  Umschlags in Millimetern an. Bei Westen beschreibt `armhole=(Breite, Tiefe)`
  den Armausschnitt im Schnittmaß mit 175 mm Schulterhalbbreite.
- Eigene Stile registrieren `finish(vorn, hinten)` für aufgesetzte Details.
  Beide Argumente sind [`Panel`](../scripts/characters/coats/notions.py).
  Optional schneidet `paneling(piece, cut)` die zusätzlichen Stofffelder direkt
  in die Fläche, bevor der Umschlag entsteht.

Beim Anziehen liefert [`Coats.sleeve`](../games/linden/character/coats.lua)
die Ärmellänge entlang der beiden Armknochen. Die Werte 1 und 2 stehen für
Ellbogen und Handgelenk. Westen und Lätze verwenden −1 für freie Ärmel,
das Cape verwendet 0. [`tuckShirt`](../native/graphics/shirt_fit.hpp) nimmt
beim Erzeugen des Meshs überschüssige Weite an den Seiten und am Rücken ein.
Erst danach folgen Körperform und Animation. So bleibt
eine Korsage unter einem Bolero breit genug, und auf der offenen Seite des
einseitigen Crop-Tops bleibt der Bikiniträger sichtbar. Die Unterlage behält
ihre eigene Farbe und ihren Aufdruck.

Die Haut im Oberteil (`topTrim`) geht denselben Weg und endet 4 mm unter dem
Stoff. Unter einer Jacke mit Ärmeln gibt nur der Rumpf nach, Arme und Ausschnitt
bleiben. Hinter dem Jackenbündchen hält ein Ärmel Abstand zum nackten Unterarm,
und die Seiten einer Kapuze legen sich unter den Jackenkragen.

### Jacke über der Hose

Weite Hosen sind an der Hüfte oft ein bis zwei Zentimeter breiter als eine
schmale Jacke. [`HipRoom`](../native/graphics/hip_room.hpp) misst deshalb beim
Erzeugen der Jacke rundum die äußerste Stofflage der getragenen Hose, samt
Taschen und Knöpfen. Wo das Futter enger ist, weicht die Jacke bis 5 mm vor die
Hose aus. Die Verschiebung ist auf 300 mm begrenzt und läuft weich aus. Die
Hände rücken seitlich mit nach außen. Schmale Hosen verändern den Schnitt nicht.
Lua reicht die Hose über `targets.jacketTrousers` weiter.

Kleider und Röcke liefern dieselbe Kontur. Ein langer Mantel fällt so über einen
weiten Rock. Weil der Rock schon im Stand schwingt, wächst der Abstand unterhalb
der Hüfte um 16 mm je 10 cm. Ab dort reicht auch die Messung weiter nach außen.
Oberhalb zählt nur, was näher als 30 cm liegt, damit die Arme nicht stören.
Sehr weite Ärmel eines Kleides rafft `gather` auf 38 mm um den Armknochen.

Unter einer Jacke endet ein loses Shirt an den Seiten 16 mm höher, damit es im
Sitzen nicht unter dem Saum hervorschaut. Unter kurzen Jacken behält es seine Länge. Unter einer Weste gibt
nur die Seite des Shirts nach. Der Ärmel hängt außen und behält seinen Abstand
zum Arm.

### Weste an der Schulter

[`ArmRoom`](../native/graphics/arm_room.hpp) misst das Shirt rund um beide
Schultergelenke. Eine Weste legt sich hinten und oben bis auf 7 mm an, höchstens
35 mm weit. Der kleinste Abstand in der Nachbarschaft zählt, damit Falten nicht
durchstoßen. Brust und Achsel behalten ihren Schnitt. Beide Messungen teilen
sich das Raster aus [`PolarGrid`](../native/graphics/polar_grid.hpp).

### Bewegliche Säume

Nach dem Nähen misst [`release`](../scripts/characters/coats/edges.py) die
Weite in einem waagerechten Schnitt durch den Rumpf. Die Bezugsfläche
`untucked` bewahrt den ursprünglichen Körperumfang auf Höhe des verlängerten
Schnitts. Ein tieferer Rückenzipfel allein erzeugt deshalb kein zusätzliches
Spiel. Für ein Oberteil unter der offenen Jacke bleiben 12 mm reserviert,
bei einem geschlossenen Einteiler 8 mm.

Die Bewegung nimmt mit der Länge und dem verfügbaren Platz zu. Die oberen
16 cm ab der Schulter und die Armausschnitte von Westen bleiben fest.
Das untere Ende einer offenen Leiste kann sich von der Brust bis zum Saum
immer weiter bewegen. Jeder Punkt erhält höchstens einen Bewegungsvektor,
auch an der Ecke zwischen Saum und Leiste. Die Innenkante übernimmt den
Vektor der Außenkante. Die [Stoffbewegung](stoffe.md) überträgt ihn auf
die jeweilige Pose. Bei einem neuen offenen Schnitt `release` nach `sew`
und vor den Taschen und Knöpfen aufrufen. `layer` erledigt das bereits.

### Vorderkanten und Fransen

Beim Anziehen bestimmt die sichtbare Schicht unter der Jacke, wie viel Stoff an der
Vorderkante übrig ist. [JacketPanel](../native/graphics/jacket_panel.hpp) misst
Innen- und Außenfläche in einem Zentimeterraster. Auch ein Knopf in der
Nachbarzelle begrenzt den Zug. Diese Anpassung der Passform lässt die
Schultern und den Saum in ihrer Ausgangsform.
Die Korrektur an der offenen Jacke läuft beim Schließen aus. Bei einem Wechsel des
Oberteils wird die passende Form aus dem Zwischenspeicher geholt oder neu berechnet.

Die 30 Stoffstreifen der Westernjacke tragen im GLB eine gemeinsame Kennung
je Streifen und die Tiefe der Querfalte. [Die Fransen](../native/graphics/jacket_fringe.hpp)
folgen der Passe bis zum letzten Kontakt. Darunter hängen sie mit ihrem eigenen
Querprofil senkrecht. Die Passe sitzt über dem ersten Knopf. Deshalb bleiben die
Fransen beim Schließen frei. Beim Laufen folgen sie der Skelettanimation.

## Nachmessen

Für den Neubau werden die [lokalen Charakterquellen](../assets/characters/README.md)
benötigt. Die Prüfungen lesen die ausgelieferten GLBs. Für die Abstandsmessung
werden NumPy und ein C++20-Compiler benötigt.

```sh
python3 -B scripts/characters/coats/build.py
python3 -B scripts/characters/separates/build.py
python3 -B tests/coats_fit.py
python3 -B tests/separates_fit.py
python3 -B tests/coat_clearance.py
python3 -B tests/coat_front_fit.py
./build-gpu/roleplaycity check3d coats fall
./build-gpu/roleplaycity check3d coats fit
./build-gpu/roleplaycity check3d coats pixels
./build-gpu/roleplaycity check3d combinations pixels
```

[`coat_front_fit.py`](../tests/coat_front_fit.py) vergleicht die offene Jacke
über dem Balconette mit und ohne Anpassung. Auf beiden Grundkörpern
werden in vier Brustgrößen je 64 Strahlen auf die Vorderseite geschossen.
Nur Strahlen mit Treffern auf beiden Lagen gehen in die Messung ein.
Im Stand mit 115 offenen Schnitten sank der Median der Abstände am ersten
Grundkörper von 28,69 auf 14,52 mm und am zweiten von 25,11 auf 18,08 mm.
Die engste gemessene Stelle lag bei 1,69 mm. [Die Anprobe](../tests/coat_fall.lua)
zeigt zusätzlich die Westernjacke über vier Schichten, jeweils einzeln getragen,
sowie in der Seitenansicht bei drei Brustgrößen.

[`coat_clearance.py`](../tests/coat_clearance.py) misst in der Bindepose je
Richtung den ersten Treffer auf der Jacke und zieht den Abstand zur Grundschicht
mit Sport-BH und Klassikslip ab. Die sieben Strahlen prüfen Schulter, Brust,
Rücken, Oberarm, seitliche und vordere Taille sowie Hüfte. Ein Strich kennzeichnet
eine freie Stelle, etwa den fehlenden Ärmel einer Weste. Mit
`--before VERZEICHNIS` liest der Test dort zusätzlich die sechs früheren GLBs.

Die Tabelle vergleicht den Stand `4c02df2d` mit der neuen Passform in Millimetern.
Die Schulterprobe liegt 15 mm innerhalb des Armgelenks. Die Oberarmprobe
liegt bei 56 Prozent des Wegs zum Ellbogen und die seitliche Taille 285 mm
unter der Schulter.

| Schnitt | Grundkörper | Schulter | Oberarm | Taille seitlich |
| --- | --- | ---: | ---: | ---: |
| Sakko | 1 | 36,2 → 17,5 | 20,6 → 11,0 | 41,4 → 17,9 |
| Kurzblazer 25 | 2 | 39,2 → 18,6 | 18,4 → 9,7 | 20,6 → 14,3 |
| Sakko | 2, kräftig | 35,7 → 17,7 | 30,3 → 15,5 | 43,1 → 20,2 |
| Trainingsjacke 5 | 1, kräftig | 35,5 → 16,1 | 35,1 → 16,8 | 40,3 → 17,4 |
| Jeansjacke 53 | 2, kräftig | 46,1 → 33,2 | 45,0 → 30,7 | 65,6 → 50,4 |

[`coats fit`](../tests/coat_silhouettes.lua) erzeugt unter `build/coats-fit-*.png`
die Ansichten `front`, `broad`, `side`, `stride` und `seat`. Die kräftigen Figuren
in `broad` und `seat` verwenden Statur 9, Muskulatur 6, Brustkorb und Brust 6,
Fülle, Bauch, Hüftbreite und Armstärke 8 sowie Gesäß 7. Die beiden Pixeltests
färben die inneren Stoffe um und prüfen die sichtbaren und verdeckten Bereiche
in der tatsächlichen Anprobe. Diese Stichproben ergänzen die Geometrieprüfung
aller 63 Kombinationen aus Statur und Muskulatur pro Grundkörper.
