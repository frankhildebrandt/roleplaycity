# Gürtel

Beide Figuren können dieselben 25 Gürtel tragen. Platz 1 ist „Ohne Gürtel“.
Unter **Viertel** stehen die fünf Modelle von [Sielschloss](rollenmode-zubehoer.md#sielschloss).
Riemen und Schließe lassen sich unabhängig mit den Farben aus dem
[Stoffkatalog](stoffe.md) färben. Ein kurzes Top lässt den ganzen Gürtel sehen.
Unter einem langen Saum können zum Beispiel die Quasten oder die Tasche hervorschauen.
Die bisherigen Kleidungsstücke behalten ihre eigenen Schlaufen und Verzierungen.

Die Breite bezeichnet das Band im flachen Schnitt. Schnallen, Besatz und Anhänger
können darüber hinausragen.

| Nr. | Modell | Breite in mm | Erkennbares Detail |
| --- | --- | ---: | --- |
| 2 | Kernleder | 33 | Rechteckige Dornschnalle, Lederschlaufe und vier Löcher |
| 3 | Feinriemen | 15 | Zwei ineinandergreifende Ringe mit schmalen Metallstegen |
| 4 | Doppeldorn | 47 | Zwei Lochreihen und doppelte Schlaufe |
| 5 | Westernmedaillon | 33–45 | Gewellter Rand, erhabene Rosette und zwei Seitenplaketten |
| 6 | Flechtleder | 25 | Drei geflochtene Stränge mit genieteten Enden |
| 7 | Rollschnalle | 29 | Geriffelte Rolle und helle Sattlerstiche |
| 8 | Ösenband | 37 | Rundum eingefasste Metallösen und breiter Dorn |
| 9 | Pyramidennieten | 43 | Versetzte Nietenreihen und sechseckige Schließe |
| 10 | Doppelriemen | 2 × 13 | Getrennte Bänder mit versetzten Schnallen |
| 11 | Gliederkette | 13 | Zwei Bögen aus gedrehten Ovalgliedern und ein Tropfen |
| 12 | Segeltuch | 32 | Gestreiftes Gurtband, doppelte D-Ringe und umgelegtes Ende |
| 13 | Sprintclip | 27–37 | Steckschließe mit seitlichen Pfeilen |
| 14 | Koppel | 51 | Gerippter Verschluss und breite Halteschlaufen |
| 15 | Werkzeuggurt | 41 | Klappentasche mit Druckknopf, Haltering und drei Schlaufen |
| 16 | Laufgurt | 22–42 | Gewölbte Tasche mit Reißverschluss und Zugöse |
| 17 | Wickelschärpe | 27–45 | Seitliche Schleife mit unterschiedlich langen Enden |
| 18 | Quastenkordel | 12 | Gedrehte Kordeln mit zwei gefassten Quasten |
| 19 | Art déco | 24–44 | Facettierte Raute zwischen gestuften Metallstreben |
| 20 | Schnürmieder | 46–70 | Über Kreuz geschnürtes Vorderteil mit acht Ösen |
| 21 | Mond und Sterne | 18 | Geschwungener Halbmond mit Sternen und zwei Kettchen |
| 22 | Hammerbügel | 44 | Abgesetzter Lederträger mit offenem Stahlbügel |
| 23 | Kesselring | 32 | Drei Metallringe, zwei hängende Riemen und Nieten |
| 24 | Stoßnaht | 31–41 | Vernähte Gurtstücke, gekreuzte Schnüre und loses Ende |
| 25 | Doppelfach | 29 | Reißverschluss, vorgesetzte Tasche und seitlicher Clip |
| 26 | Onyxspange | 23 | Ovaler Stein zwischen zwei offenen Rahmen |

## Einbindung und Passform

[`Belts.fit(look, add, parts, targets, animated)`](../games/linden/character/belts.lua)
ergänzt das normale Schichtoutfit nach der Wahl des Unterteils. `belt` wählt das
Modell, `beltColor` und `buckleColor` sind Indizes in `Fabrics.palette`.
Ohne passenden Bund bleibt die Auswahl gespeichert und der Gürtel unsichtbar.
Bei `belt = 1` oder einer unbekannten Nummer lädt die Funktion keine Bibliothek.
Kleider, Kostüme, einteilige Badeanzüge und Dienstkleidung haben Vorrang.

Der [Generator](../scripts/characters/belts/build.py) vermisst die fertigen
Hosen und Taillen beider Figuren auf 192 Strahlen pro Querschnitt. Er überträgt
Umfang, Körperformen und Gelenkgewichte auf die [Schnittteile](../scripts/characters/belts/).
Die Mitte liegt bei klassischen Hosen 19 mm über dem Beckengelenk. Die
[modernen Hosen](hosen.md) nutzen je nach Schnitt 23, 36 oder 49 mm. Vorn sinkt
das Band um 5 mm ab. Überziehshorts bestimmen den äußeren Bund. Röcke verwenden
das Profil der Cargohose auf 36 mm.

Je Modell gibt es `beltClassicN` für die vier klassischen Bundformen und
`beltN` für die drei modernen Höhen. `underShirt` folgt dem eingezogenen Bund
unter einem klassischen Oberteil oder geschlossenen Mantel. `underTop` drückt
die Schließe unter einem eng anliegenden Saum flacher. Die Garderobe zeichnet
pro Gürtel nur ein blickdichtes Mesh mit [Oberfläche 18](../shaders/footwear.glsl).
Riemen, Beschläge und Anhänger bewegen sich mit der Figur. Für die freien
Enden gibt es keine eigene Physiksimulation.

## Herstellung und Prüfung

Für den Neubau reichen die vorhandenen GLBs der Figuren, Unterwäsche und Hosen
in `assets/characters` und die Python-Umgebung der Figurenwerkzeuge. Der
Schalter `--output` wählt ein anderes Zielverzeichnis.

```sh
build/characters/venv/bin/python -B scripts/characters/belts/build.py --output build/guertel
build/characters/venv/bin/python -B scripts/characters/belts/build.py --quarter --output build/guertel
cmp assets/characters/belts-male.glb build/guertel/belts-male.glb
cmp assets/characters/belts-female.glb build/guertel/belts-female.glb
luajit tests/belts.lua
build/characters/venv/bin/python -B tests/belts_fit.py
./build-gpu/roleplaycity check3d belts
```

Der [Geometrietest](../tests/belts_fit.py) prüft die ursprünglichen GLBs zusammen auf
8 MiB und beide Zusatzdateien für die Nummern 22 bis 26 zusammen auf 3 MiB.
Er kontrolliert die geschlossenen Bänder, die Materialflächen
und die Dreiecksrichtung bei 63 Körperformen pro Figur im Stand und mit um
82 Grad gebeugten Oberschenkeln. Beim Kernleder und allen fünf Sielschloss-Modellen misst er den Abstand
der Bandaußenseite zu allen sieben klassischen und 23 modernen Hosen.
Der [Grafiktest](../tests/belts_graphics.lua) schreibt acht Tafeln nach
`build/belts-*.png`. Sie zeigen alle Schnitte von vorn, beim Gehen, im Sitzen
und mit weiteren Kleidungsschichten.
