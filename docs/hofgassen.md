# Hofgassen in Lindenholm

Am Oststrand teilen sich Kapitänshäuser, Wohnzeilen und das Haus mit dem
überdachten Eingang eine Klinkergasse. Kurze, hellere Abzweige reichen bis an
die Hauswand. Dasselbe Prinzip gilt in den übrigen Vierteln und Dörfern. Die
Laufwege zwischen den Häusern lassen Platz für Grün, Sitzgruppen und Gärten.

## Wege ergänzen

Der [Wegeplan](../games/linden/island/alleys/init.lua) entsteht einmal beim
Laden der Insel. Die Dateien der einzelnen Viertel enthalten die Eckpunkte
gemeinsamer Gassen in Weltmetern. `plan:lane(breite, x, z, u, v, ...)` verbindet
sie entlang der Hausfluchten. Die quadratischen Enden reichen eine halbe
Wegbreite über den letzten Punkt hinaus.

Die [Türpositionen](../games/linden/island/alleys/doors.lua) folgen der Drehung
der Gebäude und dem Versatz der Ladentüren im Fassadenmodell. Vor der Tür liegt
ein kleiner Absatz. Ein 1,54 m breiter Weg führt zur Gasse oder zum Gehsteig.
An Rückseiten reichen 1,32 m. An Toren und Marktbögen sind die Absätze breiter.
Die [Anschlüsse bespielbarer Gebäude](../games/linden/island/alleys/venues.lua)
beginnen an der letzten Diele oder Pflasterreihe des Modells. Das betrifft auch
Gartentore, Hinterausgänge und den Seiteneingang der Klinik.

An Reihenhäusern bekommen auch die rückwärtigen Türen einen Rahmen und eine
Steinstufe. Auch die Wohnblöcke der Altstadt haben eine Tür zum Hof, siehe [Wohnblöcke](wohnbloecke.md).
Die Trittfläche sitzt 14,7 cm über dem Gebäudeniveau. Am Hang reicht
die Unterseite der Stufe bis in das Pflaster hinein. In der Ferne bleibt die
Tür als farbiges Feld in der Fassade sichtbar.

Für neue Bepflanzung und Ausstattung prüft
`require("games.linden.island.alleys").near(x, z, radius)` eine Kreisscheibe
in Weltmetern gegen Wege, Absätze und Einfassungen. Ohne Radius genügt ein
Punkttest. Die Abfrage erfasst auch Nachbarkacheln. Bereits vorhandene Plätze,
Straßen, Gehsteige und Gebäudemodelle haben eigene Grundrisse. Um die sieben
Stationsstandorte bleibt ein Radius von 25 m für die Zufahrten frei.

## Gelände und Darstellung

Die [Pflasterflächen](../games/linden/scenery/alleys/courses.lua) schließen an
Einmündungen ohne überlappende Lagen aneinander an. Der [Netzaufbau](../games/linden/scenery/alleys/init.lua)
verwendet die Höhenwerte und die Dreiecksdiagonale des Geländes. Das Pflaster
liegt sechs Millimeter darüber und gehört zur selben 48-m-Nahkachel. Es gibt
keinen eigenen Zeichenaufruf oder zusätzliche Kollisionskörper. Wege und
Vegetationsabstände werden beim Aufbau der Kacheln bestimmt.

In Tannengrund und am Pass verbindet die [Hanganpassung](../games/linden/island/alleys/grade.lua)
die rückwärtigen Hausfundamente. Die Geländepunkte dort werden bei der ersten
Abfrage gespeichert. Die Simulation und die Darstellung nutzen dieselbe Höhe.

## Lokal prüfen

```sh
./build-gpu/roleplaycity test alleys
./build-gpu/roleplaycity check3d alleys build/alleys
./build-gpu/roleplaycity check3d alleys build/alleys kapitaenshof
./build-gpu/roleplaycity check3d streets build/strassen
```

Der [Gehtest](../tests/alleys.lua) kontrolliert 878 Fronten und Tore, 775
Rückseiten und 60 interaktive Außentüren im Erdgeschoss. Am Motel schließt der
Weg beide Treppen und die Rezeption ein. Die [Motelprobe](../tests/motel_walk.lua)
führt über die Laubengänge zu allen 20 Zimmern auf beiden Etagen.
Von jeder Außenschwelle sucht der Gehtest auf einem
25-cm-Raster eine gepflasterte Verbindung zum Gehsteig oder Straßenrand und
geht sie mit dem Kollisionsradius der Spielfigur ab. Die geparkten Fahrzeuge
bleiben stehen. Bei geschlossenen Kulissen endet der Zugang an der Fassade.
Ein weiterer Test prüft entlang aller Gassen und Abzweige, ob Hindernisse
im Weg stehen und ob der Pflanzplan die Laufwege freihält.

Der [Geometrietest](../tests/alley_mesh.lua) prüft die vollständige Abdeckung
aller Wegstücke, ihre Schnittkanten, Höhe und Neigung sowie die Fahrbahnränder.
Der [Stufentest](../tests/alley_steps.lua) gleicht 1.439 modellierte Türstufen
mit ihren Absätzen und der Höhe des Pflasters ab.
Der [verdeckte Grafiktest](../tests/alleys_graphics.lua) speichert 21 Ansichten,
misst den Kontrast zwischen Klinker und Rasen im Kapitänshof und prüft fünf
Blickrichtungen in je acht leicht versetzten Bildern auf Flimmern.
