# Überlappende und ineinanderragende Flächen suchen

`overlap-scan` läuft ohne Fenster und Grafikkarte über die Insel und sucht Flächen, die sich überlagern oder
schneiden. Das Ergebnis ist eine nach Auffälligkeit sortierte Liste für den Feinschliff, mit Bild, Koordinate und
den Lua-Zeilen, die beide Teile gezeichnet haben.

```sh
cmake --build build --target overlap-scan
./build/overlap-scan kai markt              # die Umgebung von Orten ablaufen
./build/overlap-scan "Am Fährkai"           # eine Straße entlanggehen
./build/overlap-scan 12,-40                 # um eine Koordinate
./build/overlap-scan 12,-40:80,-40          # eine Strecke, auch mit mehreren Punkten
./build/overlap-scan insel:klint            # alle Ziele einer Insel, auch insel:lindenholm oder alle
./build/overlap-scan ziele                  # Ziele und Straßen auflisten
./build/overlap-scan check                  # den Prüfer selbst testen, auch als CTest overlap-scan
```

| Option | Bedeutung |
| --- | --- |
| `--radius 40` | Meter um ein Ziel, die der Rundgang abläuft |
| `--sicht 20` | Entfernung in Metern, aus der eine Stelle noch zählt |
| `--bilder 12` | Bilder und Einträge im Terminal je Art |
| `--jobs 4` | Prozesse nebeneinander, ab vier Zielen. Jeder braucht rund 1 GB Speicher |
| `--ordner build/ueberlappungen` | Ziel für `bericht.md`, die Bilder und `stellen.csv`. Ein neuer Lauf überschreibt sie |
| `--alles` | Auch Teile desselben Bauwerks auflisten, die ineinanderstecken |

## Den Bericht abarbeiten

Gleiche Stellen aus denselben Codezeilen stehen in einem Eintrag. Eine Korrektur dort behebt meist alle auf einmal.

| Art | Bedeutung | Wie verlässlich |
| --- | --- | --- |
| Flimmernde Flächen | Zwei verschieden gefärbte Flächen in einer Ebene | Der beste Kandidat. Manche Stellen bleiben im Spiel ruhig, weil beide Tiefen exakt gleich sind. Eine Seite um einige Millimeter versetzen oder die verdeckte Fläche weglassen |
| Modelle, die in etwas stecken | Ein platziertes Modell ragt in ein anderes oder in die Kulisse | Bild ansehen. Türen, Markisen und Schilder stecken oft mit Absicht in der Wand |
| Schleifende Schnitte | Flächen mit weniger als 12° zueinander schneiden sich | Meist kleine Stellen an Belägen und Pflanzen |
| Ineinanderragende Kulissen | Teile aus verschiedenen Skripten schneiden sich | Nur Hinweise. Gesimse, Rahmen und Stufen sind häufig so gebaut |
| Doppelte Flächen | Gleiche Farbe in einer Ebene | Unsichtbar, kostet aber Dreiecke |

Orange und Blau markieren im Bild die beiden Teile, der rote Ring die Stelle. Wo sich die Farben körnig mischen,
entscheidet schon die Rundung, welche Fläche vorn liegt. Die Flächenangabe zählt die ganze gemeinsame Fläche, auch
verdeckte Abschnitte. `stellen.csv` enthält jede einzelne Stelle samt dem Standpunkt, von dem aus sie zu sehen ist.

## Wie der Rundgang prüft

[walk.lua](../tests/overlaps/walk.lua) geht mit der Kollision des Spiels von jedem Ziel aus überallhin, wo ein Spieler
hinkommt, auch über Treppen und durch Türen. Alle 2,5 m merkt es sich die Augenhöhe.
[source.lua](../tests/overlaps/source.lua) baut die Zellen in Sichtweite mit demselben Lua-Code wie der Client und
setzt die Modelle dazu, jeweils in der feinsten Detailstufe. [scan.cpp](../tests/overlaps/scan.cpp) vergleicht die
Dreiecke und prüft mit Sehstrahlen, ob ein Standpunkt die Stelle sieht. Was niemand sieht, fehlt im Bericht.
[judge.lua](../tests/overlaps/judge.lua) enthält die Schwellen und entscheidet, was als Kandidat gilt.

Zwei Flächen liegen in einer Ebene, wenn sie überall höchstens 0,1 mm trennt. Teile, die weniger als 2 cm
ineinanderstecken, und alles, was nur im Boden steht, zählen nicht. Bei Modellen im Boden beginnt die Meldung bei 10 cm.

## Was der Rundgang nicht sieht

- eingerichtete Wohnungen und Hoteletagen in Klint, sie haben eigene Meshes
- gröbere Detailstufen und die Landschaft am Horizont
- Türblätter, die das Spiel selbst zeichnet, geöffnete Türen, Fahrzeuge, Figuren und alles andere Bewegliche
- Glas, Wasser, Laub, Stoff und Schriftzüge
- Lücken zwischen Teilen und Dinge, die in der Luft schweben
- Durchdringungen innerhalb eines Modells. Flimmernde Flächen in einem Modell findet er
