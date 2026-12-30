# Röcke für Linden

Die beiden erwachsenen Figuren teilen sich die Nummern im
[Katalog](../games/linden/character/skirts.lua). Nummer 1 bedeutet „Kein Rock“.
Für die Schnitte 2 bis 26 lassen sich Oberteil, Jacke, Strümpfe und Schuhe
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
| 12 | Tulpenrock | 52,9 % | Drei geraffte Biesen am Knopf, weiche Längsfalten und hochgezogene Vorderkante |
| 13 | Knopfrock | 41,5 % | Eckige Taschen, sieben Knöpfe und ein mittiger Schlitz |
| 14 | Plissee-Midi | 35,4 % | Dicht gelegte Falten, schmale Borte und Schleife hinten |
| 15 | Schrägsaum | 39,5 % | Seitlich auslaufender Fächer mit drei schrägen Biesen |
| 16 | Chiffonstufen | 46,6 % | Zwei eingerollte Volants und drei Spitzenkanten auf blickdichtem Stoff |
| 17 | Godetrock | 23,7 % | Schmale Hüfte mit tief angesetzten, kontrastierenden Stoffkeilen |
| 18 | Abendrock mit Schlitz | 21,3 % | Diagonale Raffung und hoher, seitlich versetzter Schlitz |
| 19 | Fischschwanzrock | 12,8 % | Rückenknöpfe und tiefer, ausgestellter Saum mit Spitze |
| 20 | Boho-Maxi | 12,6 % | Kordelzug, drei versetzte Faltenstufen und breite Abschlussborte |
| 21 | Zipfelrock | 33,7 % | Vier lange Spitzen mit eingefassten Kanten |

## Faltenminis

Der [Streetwear-Zuschnitt](../scripts/characters/street/pleats.py) formt jede
Falte aus zehn Stützpunkten. Beim **Kolleg · Schnürfaltenrock** (49) hängen
18 schmale Falten unter einem hohen Bund mit acht Ösen und gekreuzten
Schnürbändern. Die Grundlinie liegt bei 79,8 % der Hüfthöhe.
Der **Vinyl · Lederfaltenrock** (50) hat zwölf breitere Falten mit gerundeten
Glanzkanten und eine Grundlinie bei 77,4 %. Die Vorderbahn reicht jeweils etwas
weiter über den Schoß. Unter den Händen gibt die Seitenbahn nach.

Die beiden Röcke nutzen die Hüft- und Kniepunkte, die Saumbewegung und die
Innenhose der übrigen Röcke. Beim Schnürfaltenrock stehen die Materialrollen
0, 1, 2 und 4 für Stoff, Bund, Schnürbänder und Ösen. Rolle 7 markiert
bei beiden die schmale Innenseite des offenen Saums.

Mit `hemline(shell, hem, support_lap=True)` markiert der
[Saumgenerator](../scripts/characters/dresses/lining.py) kurze Bahnen mit
freier Weite über den Knien. Beim Export mit `draped=True` steht die mittlere
Höhe der Außenkante abzüglich der Hüftgelenkhöhe in `TEXCOORD_1.y`, in Metern.
Das negative Vorzeichen unterscheidet diese Angabe von einer Druckkoordinate.
Der [Sitzshader](../shaders/skirt.glsl) lässt die Spannung an der freien
Kante nach, sobald beide Oberschenkel angehoben sind. So legt sich die
Vorderbahn auf den Schoß und die Seiten fallen an den Beinen herunter.
Die zusätzliche Senkung setzt bei 45 % der Strecke von der Hüfte bis zum
Saum ein. Über dem höchsten Punkt jedes Oberschenkels bleibt der Stoff
abgestützt. Bei 62 bis 88 % der Oberschenkellänge klingt der Effekt aus.
Beide Faltenminis und das weite Strickkleid 119 nutzen diese Angabe.
Eng geschnittene Säume wie beim Bandeaukleid 120 und lange Röcke verwenden
die normale Abstützung am Knie.
Bei Spitze bleibt der Kanal für den Verlauf von Naht zu Kante reserviert.

## Passform und Bewegung

Der [Bund](../scripts/characters/skirts/waist.py) übernimmt die abgesenkte
Vorderkante und die Gelenkgewichte der Cargohose 14. Der obere Rand bleibt
frei von Beschlägen. `Bottoms.backEase` wählt die Rückenform für separate
Oberteile oder den eingezogenen Bund unter klassischen Shirts. Die beiden
Formziele `backEase` und `underShirt` gelten nur beim Anpassen des Rocks.

Die [Schnittbahnen](../scripts/characters/skirts/fall.py) fallen ab der
Hüfte nach unten. Weite, Faltentiefe und Verlauf hängen vom Schnitt ab.
Beim Zipfelrock ziehen die vier langen Ecken die Falten nach unten und
leicht nach innen. Die Zugabe für Knie und Wade liegt beim Zipfelrock,
beim Plissee-Midi und beim Knopfrock in der Tiefe der Falten. Die Volants am
Chiffonrock hängen unter ihrer Ansatznaht.
Beim Tulpenrock folgen die Raffung im Stoff und die aufgesetzten Nähte
derselben Kurve. Der Generator setzt die Gelenkgewichte auf die geformten
Bahnen. Nur deren vier Körperformziele werden für die Kompression auf
1/65536 m gerundet. Der Bund behält die Originalwerte der Cargohose.

Beim Anziehen bestimmt die [Passform](../native/graphics/skirt_fit.hpp)
die Zugaben an Hüfte, Oberschenkel und Wade. Der Bund folgt dem Körper.
Darunter läuft die Weite über das Knie hinweg weiter. Die Garderobe
speichert das angepasste Netz samt Normalen wie bei anderen Kleidungsstücken.

Jeder Rock ist unten offen. Die letzten Millimeter des Saums und die Kanten
der drei Schlitze schlagen nach innen um. Der gemeinsame
[Kleiderexport](../scripts/characters/dresses/shell.py) schreibt in
`TEXCOORD_0` die negative Hüfthöhe und die negative Kniehöhe. Daran
erkennen Passform und [Bewegungsshader](../shaders/drape.glsl) alle
hängenden Stoffe, also Röcke, Kleider und das Badekleid. In
`TEXCOORD_1.x` steht 7 für die eingeschlagene Kante und 8 für den
Lackglanz an Schnitt 4.

Die [Saumbewegung](../games/linden/character/skirt_motion.lua) rechnet
pro Figur mit drei gedämpften Federn für Seitenbewegung, Nachlauf und
Verdrehung. Schrittphase, Laufrichtung, Tempoänderung und Drehung regen sie an. Im Sitzen
und nach dem Ausschwingen ruhen sie. Die drei Werte stehen in den freien
Farbkanälen des Rocks. Kleider und das Badekleid samt Borte schwingen auf
dieselbe Weise. Bei Kostümen teilen sich Schöße und Besatz diesen Nachlauf.
Im vierten Kanal steht vor dem Komma die Musternummer,
dahinter die Absatzhöhe des Schuhs in Metern. Der Absatz hält die hintere
Bahn vom angehobenen Schuh frei und einen langen Saum über dem Boden.
Der [Rockshader](../shaders/skirt.glsl) lässt die Bewegung erst unterhalb
der Hüfte einsetzen. Erst wenn die Weite aufgebraucht ist, zieht der
Oberschenkel die Bahn mit. In Knienähe kann die Ferse den hinteren Saum
anheben. Bei flacher Sohle gleitet der Stoff leichter an der Wade herunter.
Im Sitzen ruht der Stoff auf den Knien. Bei hohen Knien steigt
die vordere Falte bis zum Bund an. Die äußere Bahn bleibt unter dem
Unterarm. Schatten und Hauptbild verwenden denselben Zustand. Es gibt
keine laufende Netzsimulation auf der CPU.

`Skirts.fit(look, add, parts, targets, animated, lowerSkin)` lädt je Figur
die Bibliothek für den gewählten Schnitt. Die Schnitte 2 bis 21 liegen in
`skirts`, 22 und 23 in `skirts-service`, 24 in `skirts-kaje` und 49 und 50 in
`skirts-street`. `Dresses.lower` ergänzt die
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
build/characters/venv/bin/python -B scripts/characters/street/pleats.py
luajit tests/skirts.lua
build/characters/venv/bin/python -B tests/skirts_fit.py
build/characters/venv/bin/python -B tests/street_pleats.py
cmake --build build-gpu --target roleplaycity figure-shape-test
ctest --test-dir build-gpu -R '^(skirts|figure-shape)$' --output-on-failure
build-gpu/roleplaycity check3d skirts
build-gpu/roleplaycity check3d skirts pixels
build-gpu/roleplaycity check3d skirts fitting
build-gpu/roleplaycity check3d skirts crowd
```

Der Lua-Test prüft die Schichten, die Muster und den Federverlauf bei
30 und 120 Hz. Der Geometrietest vergleicht den Bund mit der Cargohose,
misst Falten und Seitenlinie und prüft die offenen Kanten sowie alle
63 Kombinationen aus Körperbau und Fitness je Grundkörper. Der native
Test prüft beide Figuren an den 256 Extremkombinationen der Körperregler.
Die [Probe der Faltenminis](../tests/street_pleats.py) kontrolliert die beiden
offenen Kanten, Faltentiefe und Ösen. Sie misst den Abstand zu Strümpfen,
Innenhose und Oberschenkeln auch in den extremen Körperformen.

Der Grafiktest erzeugt unter `build/` für beide Figuren Vorder- und
Rückansichten sowie Bildreihen beim Gehen, Sprinten und Sitzen.
Die Schnitte 22 bis 26 erscheinen zusätzlich mit kräftigerer Figur und
weiter gedrehter Kamera. `pixels`
misst durch Farbwechsel die Weite im Stand und die sichtbaren
Strumpfflächen, auch bei hohen Absätzen im Sitzen. Eine Rückenansicht
prüft, ob die Innenhose hinten unter dem Shirt hervorschaut.
`fitting` zeigt den Tulpenrock in der Anprobe, prüft das Nachschwingen
bei gleicher Pose und schreibt die Bewegungsübersicht `skirts-actions.png`.
`crowd` misst 80 animierte Figuren ohne Welt oder Netzwerk. Nach 30 Bildern
zum Aufwärmen folgen 90 Messbilder mit GPU-Synchronisation.
Bei getragenen Röcken berücksichtigt die Armauflage die Falten über den
Oberschenkeln, die Kniehöhe und die Breite der Figur. Der Grafiktest
prüft die Fingerspitzen im Sitzen auch bei entspannter, gebeugter Haltung.
Die Auflage ist eine Näherung. Bei extremen Proportionen können Finger oder
Unterarme einzelne Falten noch durchdringen.
