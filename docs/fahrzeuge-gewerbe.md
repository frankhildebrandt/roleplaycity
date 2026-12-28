# Güterverkehr und Inselbus in Lindenholm

Der **Boddengut 72** ist ein zweiachsiger Frontlenker der Inselspedition Boddengut. Über dem Fahrerhaus führt ein Windabweiser zum Koffer. Die beiden Hecktüren haben Drehstangenverschlüsse. Das Bild des Frachters vor der Sonne findet sich auf beiden Seiten und auf der rechten Hecktür wieder.

Der **Dünensprung 86** fährt mit der Anzeige **7 WESTHAFEN**. Sie ist vorn und auf der Einstiegsseite zu lesen, am Heck steht die Liniennummer. Der niedrige Mittelgang führt bis zur Hinterachse. Drei Stufen verbinden ihn mit dem erhöhten Heckbereich. Neben den beiden Doppeltüren bleibt Platz für 18 Fahrgastsitze, Haltestangen und Haltewunschtasten.

Beide Fahrzeuge nutzen den Fahrersitz der [gemeinsamen Fahrzeugsteuerung](autos.md). Beifahrer- und Fahrgastsitze, Kartenleser, Anzeigen und Türen gehören zur festen Ausstattung. Die Linie 7 hat keinen Fahrplan.

## Maße und Einbau

Die [Karosserien](../games/linden/vehicles/transit/init.lua) entstehen in Lua aus `Geometry`. Eine Spieleinheit entspricht einem Meter. Der Ursprung liegt auf der Straße zwischen den Achsen. Die Front zeigt nach −Z, die Einstiegsseite des Busses nach +X.

| Maß in Metern | Boddengut 72 | Dünensprung 86 |
| --- | ---: | ---: |
| Kollisionslänge | 7,16 | 8,60 |
| Breite einschließlich Außenspiegeln im Kollisionsmodell | 2,68 | 2,73 |
| Höhe | 3,26 | 3,04 |
| Radstand | 4,12 | 4,36 |
| Spurweite | 1,82 | 1,88 |
| Reifenradius | 0,435 | 0,415 |
| Anhebung der sitzenden Figur | 0,82 | 0,49 |
| Länge des seitlichen Folienstreifens | 4,28 | 1,62 |

`require("games.linden.vehicles.transit")` liefert `truck` und `bus`. Jeder Eintrag stellt `build(g, level, paint, accent)` bereit. Die beiden optionalen RGB-Farben ersetzen Hauptlack und Kontrastfarbe. Auf dem Lkw färbt der Akzent die Kofferwände, beim Bus unter anderem das Dach und die Dünen. Für einen zwölf Zentimeter hohen Streifen liegen die Montageflächen unter dem Frachter und zwischen den Bustüren. Auf dem Dach bleibt jeweils vor dem Windabweiser oder der Klimaanlage Platz für Aufbauten.

Die Flotte ergänzt Räder, Kennzeichen, Lenkrad, Zifferblätter, Zeiger und aktive Lampen. Die Karosserie enthält die festen Leuchten und die Lenksäule. Die Fenster sind in den beiden näheren Stufen offen. Aus der Ferne schließen getönte Flächen die Kabine. Die Radkästen bleiben in allen drei Stufen ausgeschnitten.

## Prüfen

`luajit tests/transit.lua` baut beide Karosserien mit Standardfarben und mit einer zweiten Lackierung. Der Test prüft Geometriegrenzen, freie Sicht, Radkästen, Montageflächen und Dreieckszahlen. Die Werte gelten für die Karosserie ohne die gemeinsam gezeichneten Teile.

| Modell | Nah | Mittel und Schatten | Fern |
| --- | ---: | ---: | ---: |
| Boddengut 72 | 3 542 | 1 470 | 348 |
| Dünensprung 86 | 5 072 | 1 748 | 312 |
