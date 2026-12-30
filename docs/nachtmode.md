# Nachtmode für Linden

Das Konzert-Shirtkleid und die zehn Clubschnitte gibt es für beide
erwachsenen Grundkörper. Die Nummern im [Katalog](../games/linden/character/nightlife.lua)
bleiben beim Speichern erhalten. Die Plätze 26 bis 37 gehören zu anderen
Kollektionen. Farbe und Stoffmuster lassen sich für jedes Kleid wählen.

Wie bei den [Grundschnitten](kleider.md) bezeichnet die Saumhöhe den
Abstand vom Boden in Prozent der Hüftgelenkhöhe. Sie gilt vor dem Zuschnitt
von Schlitzen, Schößen und schrägen Säumen.

| Nr. | Schnitt | Saumhöhe | Ausführung |
| ---: | --- | ---: | --- |
| 25 | Konzert-Shirtkleid | 65,7 % | Weite kurze Ärmel, Doppelbündchen, eigenes Motiv „EBBE / FLUT“ mit Schallplatte und Blitz, Pegelanzeige am Rücken |
| 38 | Zipper-Mini | 72,2 % | Durchgehender Reißverschluss mit Ringgriff und seitlichen Paillettenbahnen |
| 39 | Kettenrückenrobe | 16,1 % | V-Ausschnitt mit Anhänger, tiefer Rücken mit zwei Ketten aus einzelnen Gliedern, ausgestellter Saum |
| 40 | Orbit-Cutout | 60,8 % | Eine freie Schulter, ein langer Ärmel, Metallring im seitlichen Taillenausschnitt und schräger Rock |
| 41 | Korsett-Etui | 51,3 % | Trägerloser Herzausschnitt, sechs Stäbe, spitz zulaufende Knopfleiste und Rückenschnürung |
| 42 | Wasserfallkleid | 36,1 % | Drei abgestufte Stofffalten am tiefen Rundhals, schmale Träger und asymmetrischer Saum |
| 43 | Tresenfrack | 53,7 % | Fliege, Revers, zwei Knopfreihen, breite Manschetten und zwei lange Schöße |
| 44 | Nietengurt-Mini | 69,2 % | Genietete Träger, zwei umlaufende gekreuzte Gürtel mit Schnallen und gewellter Faltensaum |
| 45 | Fransenkleid | 57,2 % | Art-déco-Fächer und drei versetzte Reihen mit je 48 Fransen und Metallspitzen |
| 46 | Schlitzrobe | 19,3 % | Drapierte Hüftspange und ein offener, schmal eingefasster Beinschlitz |
| 47 | Prisma-Bühnenkleid | 63,9 % | Gefaltete Schulterflügel, geometrische Paillettenfelder und zehn Rockspitzen |

## Aufbau

`Nightlife.rig(body, cut)` lädt die Bibliothek für `male` oder `female` beim
ersten passenden Schnitt. Für fremde Nummern und unbekannte Körper liefert
die Funktion `nil`. Pro Nummer enthält die Datei genau ein Kleid `dressN`
und die zugehörige Haut `dressTrimN`. Die Beine `dressLegs` und die
blickdichte, unbedruckte `danceShorts` kommen aus der Grundbibliothek.
Strümpfe liegen auf den Beinen. Der Umschlag folgt nur der freien Kante,
bei Nummer 46 auch beiden Seiten des Schlitzes.

Am Konzert-Shirtkleid fällt der Ärmel in fünf weichen Falten. Sein
Doppelbündchen schlägt nur 1,4 mm nach innen um. Der Arm reicht mit seinen
Hautkoordinaten bis zu 94 mm unter den Stoff. So bleibt der Ärmel beim
Anheben des Arms von unten offen.

Die [Schnitttabelle](../scripts/characters/nightlife/cuts.py) beschreibt
Hals, Armausschnitte, Ärmel und Rockweite. `Nightlife.openings` gibt die
Tiefe des vorderen Ausschnitts ab der Schulter in Metern an. Bei 25, 40
und 47 bleibt das Brustteil geschlossen. Die vier Formziele und die
Gelenkgewichte laufen bis in die Verzierungen. `Shell.export` legt mit
`draped=True` die negativen Gelenkhöhen für Hüfte und Knie in `TEXCOORD_0` ab.
Die Pailletten verwenden Rolle 5 und einen Farbverlauf in `TEXCOORD_1`.
Ketten und Fransen folgen dem Kleid über ihre Befestigungspunkte.

## Erzeugen und prüfen

Der [Generator](../scripts/characters/nightlife/build.py) verwendet die
[lokalen MakeHuman-Daten](../assets/characters/README.md) und die
Schnittfunktionen der Grundkleider mit offenem Saum. Er schreibt nur
`nightlife-male.glb` und `nightlife-female.glb`. Mit `--output` lässt sich
ein separates Zielverzeichnis angeben.

```sh
build/characters/venv/bin/python -B scripts/characters/nightlife/build.py
luajit tests/nightlife.lua
build/characters/venv/bin/python -B tests/nightlife.py
build/characters/venv/bin/python -B tests/drape_fit.py
build-gpu/roleplaycity check3d nightlife
```

Der [Lua-Test](../tests/nightlife.lua) prüft Nummern und das einmalige
Laden pro Körper. Der [Geometrietest](../tests/nightlife.py) prüft die
offenen Kanten, die UV-Koordinaten der Haut, die Materialrollen sowie
die Abdeckung bei 63 Kombinationen aus Körperbau und Fitness im Stand
und mit um 82 Grad gebeugter Hüfte. Die [Grafikprobe](../tests/nightlife_graphics.lua)
legt unter `build/nightlife-*.png` Vorder- und Rückansichten, Nahaufnahmen,
Schritte, Sprints und Sitzproben ab. Die Tafeln zeigen zusammen alle
neun Größenstufen.
