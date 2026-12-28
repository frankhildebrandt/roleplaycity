# Kleider für Linden

Beide erwachsenen Grundkörper haben dieselben 23 Schnitte. Die gespeicherte
Nummer 1 bedeutet „Kein Kleid“. Die Reihenfolge im [Lua-Katalog](../games/linden/character/dresses.lua)
und die Nummern in der [Schnitttabelle](../scripts/characters/dresses/cuts.py)
gehören zusammen. Farbe und Stoffmuster sind unabhängig vom Schnitt wählbar.

Die Saumhöhe bezeichnet den Abstand vom Schuhboden in Prozent der Höhe des
Hüftgelenks. Das Gelenk liegt in der Grundgröße bei rund 98 cm für Körper 1
und 88 cm für Körper 2. Die Tabelle gibt die Grundlinie vor Falten, schrägen
Säumen und den Zugaben für die Bewegung an. Bei langen Röcken steigt der
vordere Saum um bis zu 24 mm, die Schleppe um bis zu 62 mm an. Kürzere
Röcke erhalten je nach Schnitt zusätzliche Weite oder Rundung am Knie.

| Nr. | Schnitt | Saumhöhe | Ausführung |
| ---: | --- | ---: | --- |
| 2 | A-Linie | 52,5 % | Rundhals, kurze Ärmel, ausgestellter Rock und seitliche Taillenschleife |
| 3 | Etuikleid | 54,8 % | U-Boot-Ausschnitt, geschwungene Teilungsnähte und schmaler Rock |
| 4 | Wickelkleid | 40,2 % | Überkreuzte Blenden, seitliche Bindung und schräger Überschlag |
| 5 | Sommerträger | 45,5 % | Schmale Träger, kleine Schleife und Spitze am schwingenden Saum |
| 6 | Hemdblusenkleid | 53,4 % | Kragen, Brusttasche, durchgehende Knopfleiste und gerundete Seiten |
| 7 | Tennismini | 70,5 % | Ärmellos, 16 Falten und zwei eingelegte Saumstreifen |
| 8 | Stufenkleid | 21,8 % | Puffärmel und drei lange, gegeneinander versetzte Faltenstufen |
| 9 | Abendrobe | 16,5 % | Schmale Hüfte, tief angesetzte Weite, Brosche und Rückenknöpfe |
| 10 | Strickkleid | 38,3 % | Hoher Hals, lange Ärmel, Schulterknöpfe und breites Bündchen |
| 11 | Matrosenkleid | 61 % | V-Kragen mit Schleife, eckiger Rückenkragen und Doppelborte |
| 12 | Cocktailkleid | 63,1 % | Diagonaler Ausschnitt, drei schräg geführte Bänder und ungleicher Saum |
| 13 | Schürzenkleid | 51,1 % | Latz mit Trägerknöpfen und aufgesetzter Tasche |
| 14 | Kaftan | 25,1 % | Weite Ärmel, lange V-Blende und mehrteiliger Saum |
| 15 | Ballkleid | 13,8 % | Weiter Glockenrock, Rückenschleife und eine 68 mm breite Spitzenborte |
| 16 | Polokleid | 65,5 % | Kragen mit drei Knöpfen und seitlich angehobenem Sportrock |
| 17 | Gothic-Schnürkleid | 27,8 % | Hoher Hals, Ösen mit Kreuzschnürung, Glockenärmel und langer Spitzenrücken |
| 18 | Punk-Mini | 66,8 % | Ein Ärmel, schräger Reißverschluss, Nietengürtel und zwei Hüftketten |
| 19 | Trachtenkleid | 42,6 % | Zweifarbige Puffärmel, geschnürtes Mieder, Schürze und Schleife |
| 20 | Fächerrobe | 38,2 % | Gefalteter Schulterfächer, Brosche und diagonale Strahlen über einem asymmetrischen Rock |
| 21 | Herzrobe | 15,3 % | Herzbögen mit Trägern, Prinzessnähte, tiefe Taillenspitze und eingesetzte Stoffkeile |
| 22 | Karree-Mini | 64,8 % | Breites Karree, kurze Puffärmel, Gürtelschnalle, Taschenklappen und Rückenschleife |
| 23 | Raffkleid | 33,4 % | Weiches U, breite Träger, mittig geknöpfte Raffung und schräger Spitzensaum |
| 24 | Reverskleid | 48,3 % | Tiefes V mit gekerbtem Revers, zwei Knopfreihen und seitlich gerundeter Saum |

Für die Anprobe passen beispielsweise Schwarz mit Spitzbögen zum Schnürkleid,
Schottenkaro zum Punk-Mini, Tanne mit Vichykaro zur Tracht und einfarbiges
Mohnrot zur Fächerrobe. Die Namen stehen im [Stoffkatalog](../games/linden/character/fabrics.lua).

## Ausschnitte und Referenzen

Die Auswahl reicht vom geschlossenen Kragen über Boot, Rundhals und kurze
V-Form bis zu den vier offeneren Vorderteilen 21 bis 24. Ihre Konturen werden
in die Geometrie geschnitten und mit der sichtbaren Haut vernäht. Die
Schulterbreite steuert die Ausschnittweite. Rücken und Ärmel bleiben separat
formbar. Die Kleider sind blickdicht, auch am Futter und unter der Spitze.

Die Herzrobe erhält ihre endgültige Naht erst nach dem Formen der Bögen.
An den Trägern folgt die Stoffkante dem neuen Verlauf. Der Test in
[tests/dresses.py](../tests/dresses.py) prüft die Blickrichtung der
angrenzenden Dreiecke beider Stoff- und Hautkanten in allen 63 Kombinationen
aus Statur und Muskulatur je Körper. Am Raffkleid laufen die Stoffbänder
flach zur Knopfleiste und zur Seite aus.

Bei den kurzen Schnitten 11, 12, 16 und 22 verteilt sich die Zugabe an
den Knien über die Vorderbahn und die Seiten. Das Futter schließt dadurch
näher am Saum ab. Die überarbeiteten Bahnen wurden erneut in 362.880
Sprintproben auf Kontakte mit den Beinen und den Standardschuhen geprüft.
Die Stand- und Sitzprobe mit allen 23 Schnitten wurde ebenfalls wiederholt.

Als gestalterische Orientierung für die vier offenen Ausschnitte dienten
öffentliche Produktseiten und deren Bildbeschreibungen. Sämtliche Schnitte
und Verzierungen sind im Projekt konstruiert. Fotos, Musterdateien und
Schnittvorlagen der Hersteller sind in den Spieldaten nicht enthalten.

- [House of CB, Giselle](https://app.houseofcb.com/giselle-ivory-satin-strapless-bridal-gown) für die Herzlinie und die ausgestellten Godets.
- [Reformation, Evianna](https://www.thereformation.com/products/evianna-linen-dress/1312296.html) für Karree, kurze Puffärmel und Rückenbindung.
- [Reformation, Hendrix](https://www.thereformation.com/products/hendrix-silk-dress/1311442.html) für die weiche U-Linie und den fallenden Midirock.
- [Ralph Lauren, Pleated-Bodice Shirtdress](https://www.ralphlauren.com/women-clothing-dresses/pleated-bodice-shirtdress/100112689.html) für das gekerbte Revers und die Knopfleiste.

## Anschluss an die Garderobe

Die Garderobe ruft `Dresses.fit(look, add, parts, targets, animated, lowerSkin)`
nach der gemeinsamen Haut und vor Schuhen und Handschuhen auf. Bei aktivem
Kleid entfallen das Shirt, die Hose und die Standardbeine. Eine offene Jacke oder
ein Sakko lässt sich als [eigene Schicht](schichten.md) darüber tragen.
Der Aufrufer wählt für Dienstkleidung und Sportvorschauen den jeweiligen
anderen Pfad. Die Kleiderbibliothek lädt pro Grundkörper bei der ersten
Nutzung ein GLB und verwendet angepasste Meshes für neue Farben erneut.
Beim Wechsel von Statur oder Oberkörperform wählt `Torso.key` für Stoff
und Haut die zur neuen Form gehörenden Meshes. Das gilt auch für getrennte
Anpassungen der linken und rechten Seite.

| Mesh mit Schnittnummer | Material | Aufgabe |
| --- | --- | --- |
| `dressN` | 15 | Oberteil, Rock, Futter und Besatz. `dressColor` wählt die Palette, `dressPrint` die Variante. |
| `dressTrimN` | 1 | Hals, Ausschnitt und sichtbare Armflächen bis zu den Händen |
| `dressLegsN` | 1, mit Strümpfen 16 | Beine vom Futter bis zu den Knöcheln. Rückgabewert von `fit` für die Strumpfschicht. |

Beide Hautteile übernehmen Hautton und `lowerSkin()`. Sie sind eigene
Materialinstanzen, sodass Strümpfe den Ausschnitt und die Arme unangetastet
lassen. Die UV-Ecken folgen den vorhandenen Hautinseln. An den vier tieferen
Ausschnitten verwendet der Generator für die zusätzliche obere Brustfläche
den Hautverlauf aus [underwear/finish.py](../scripts/characters/underwear/finish.py).
Hals, Handgelenke und Knöchel teilen sich Positionen, Formänderungen und
Gewichte mit den Anschlüssen der Grundfigur.

Das Gewebe richtet sich nach der Ruheposition. In `TEXCOORD_1.x` steht 0
für Grundstoff, 1 für Kontrast oder Saum, 2 für Naht, 3 für Spitze und 4
für Metall oder Knöpfe. Bei Spitze läuft `y` einmal von 1 an der Ansatznaht
bis 0 an der freien Kante. Die beiden Streifen am Tennismini und am
Matrosenkleid sind getrennte Kontrastbahnen.

## Lokaler Bau und Prüfung

Der [Generator](../scripts/characters/dresses/build.py) benötigt die
[vorbereiteten MakeHuman-Daten](../assets/characters/README.md) unter
`build/characters`. Die Grundkörper sind 181 und 170 cm groß. Die neun
Größen skalieren die Figur in 4-cm-Schritten. Vier Formziele bilden die neun
Stufen für Körperbau und sieben für Fitness ab. Jeder Punkt verwendet bis zu
vier der 56 Gelenke. Identische Datenblöcke teilen sich den Speicherplatz
im GLB, die Attribute behalten eigene Buffer-Views. Die beiden Bibliotheken
belegen zusammen 24,26 MiB.

```sh
build/characters/venv/bin/python -B scripts/characters/dresses/build.py
luajit tests/dresses.lua
build/characters/venv/bin/python -B tests/dresses.py
build-gpu/roleplaycity check3d dresses
```

Der erste Befehl erzeugt ausschließlich `dresses-male.glb` und
`dresses-female.glb`. Mit `--output build-next-dresses/assets/characters`
kann die Ausgabe separat geprüft werden. Der Lua-Test prüft die Materialwahl
und die Trennung von Haut und Strümpfen bei 16 Farben und 64 Stoffmustern.
Für die Oberkörperregler prüft er, ob der Cache die passende Form liefert.
Der Python-Test kontrolliert in beiden Bibliotheken die 63 Körperformen,
UV-Ecken, Gelenkgewichte, offenen Kanten, Ausschnittformen, Spitzenborten
und den vorderen Tennismini-Saum. Er prüft rund um Becken und Rumpf auch,
ob der Stoff im Stand und bei um 82 Grad gebeugter Hüfte geschlossen bleibt.
Zusammen dürfen die GLBs höchstens 25 MiB belegen.

Der Grafiktest `require("tests.dresses_graphics")(renderer)` prüft die
Anbindung an gespeicherte Looks und die Garderobe. Er schreibt 23 Bildtafeln
mit insgesamt 398 Feldern nach `build/`. Der letzte Befehl nutzt dazu einen
lokal gebauten Client. Einige gezielte Vergleiche sind besonders nützlich.

- `dresses-necklines.png`, `dresses-contours.png`, `dresses-slim.png` und
  `dresses-offsets.png` zeigen die vier offenen Ausschnitte mit derselben
  Kamera bei breitem und schmalem Körper sowie mit seitlichen Korrekturen.
- Das erste Feld von `dresses-hems.png` zeigt den Tennismini mit Bogenspitze
  an den Strümpfen. Körper 2 hat Körperbau, Fitness und Größe jeweils auf 5.
  Der Blickwinkel beträgt 0,24 Radiant.
- `dresses-seat-heights.png` vergleicht die kleinste und größte Figur bei
  fester Sitzhöhe.
- Die Reihen von `dresses-stride-1.png` und `dresses-stride-2.png` zeigen
  von oben nach unten Gehen mit 1,55 m/s, Joggen mit 3,25 m/s, Rennen mit
  5,8 m/s und Sprinten mit 7,6 m/s. Die Figur durchläuft vor der Aufnahme
  die vorherigen Gangarten jeweils für 150 Schritte bei 60 Hz.
- `dresses-gowns-1.png` und `dresses-gowns-2.png` zeigen die sechs langen
  Röcke 8, 9, 14, 15, 17 und 21 an der größten, breitesten und trainiertesten
  Figur. Auf die seitliche Gehansicht folgen drei Sprintphasen von vorn,
  von der Seite und von hinten.

## Bewegungsprüfung und Grenzen

Für eine zusätzliche lokale Messung wurden die Gelenkmatrizen aus der
Spielanimation aufgezeichnet. Je Gangart gingen die letzten 80 von
150 Animationsschritten in die Prüfung ein. Bei den sechs langen Kleidern,
beiden Körpern, neun Größen und 63 Staturen ergaben sich so 2.177.280
Bewegungsproben. Dabei schnitten die Dreiecke des Außenrocks weder die Beine
noch die Standardschuhe.

Für den Sprint mit 7,6 m/s wurden alle 23 Schnitte über beide Körper, alle
neun Größen und 63 Staturen geprüft. Die 2.086.560 Proben einschließlich
der sechs langen Kleider blieben ebenfalls ohne gemessene Überschneidungen
mit Beinen oder Standardschuhen. Im Stand und in der festen Sitzpose waren
die Außenröcke in allen 26.082 Kombinationen frei von Bein- und Handkontakten.
Diese Messungen umfassen die äußeren Rockbahnen. Besätze und Futter sind
ausgenommen. Sie liefen separat vom Grafiktest und sind Momentaufnahmen
der geprüften Animationen.

Für den Faltenvergleich liefen die sechs langen Schnitte auf beiden
Grundkörpern mit Körperbau 9 und Fitness 7 in den Größen 1, 5 und 9. In
jeweils 80 Sprintphasen wurden benachbarte Dreiecke am Außenrock ab 11 cm
unterhalb der Taille verglichen. Die Zahl der Kanten, an denen die
Flächennormalen um mehr als 90 Grad voneinander abwichen, sank über alle
Phasen von 96.128 auf 30.561. Das entspricht rund 68 Prozent weniger
scharfen Knicken. Die Messung erfasst auch gewollte Falten.

Die Rockbewegung entsteht aus vorberechneten Gelenkgewichten. Die vordere
Bahn hängt überwiegend an Hüfte und Oberschenkeln, die Schleppe nimmt den
Schwung beider Unterschenkel auf. Kurze Röcke führen die oberen Beinränder
mit dem Futter mit. Zum Knöchel hin übernehmen wieder die ursprünglichen
Gelenkgewichte. Ohne laufende Stoffsimulation kann sich der Saum beim
Sprint stark anheben und das Futter kann scharfe Falten bilden. Andere
Gangarten, Gesten, hohe Stiefel und Übergänge können den Stoff berühren
oder durchdringen. Bei kleinen Figuren bleibt zwischen Händen und Schoß
in der gemeinsamen Sitzpose teils Luft.
