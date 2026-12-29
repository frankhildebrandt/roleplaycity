# Güterverkehr und Inselbus in Lindenholm

Der **Boddengut 72** ist ein zweiachsiger Frontlenker der Inselspedition Boddengut. Über dem Fahrerhaus führt ein Windabweiser zum Koffer. Die beiden Hecktüren haben Drehstangenverschlüsse. Das Bild des Frachters vor der Sonne findet sich auf beiden Seiten und auf der rechten Hecktür wieder.

Der **Dünensprung 86** fährt mit der Anzeige **7 WESTHAFEN**. Sie ist vorn und auf der Einstiegsseite zu lesen, am Heck steht die Liniennummer. Der niedrige Mittelgang führt bis zur Hinterachse. Drei Stufen verbinden ihn mit dem erhöhten Heckbereich. Neben den beiden Doppeltüren bleibt Platz für 18 Fahrgastsitze, Haltestangen und Haltewunschtasten.

Drücke an der rechten Tür des Lkw **E**, um auf dem Beifahrersitz Platz zu nehmen. Im Bus führen die beiden Doppeltüren rechts zu den 18 [Fahrgastsitzen](../games/linden/vehicles/transit/places.lua). Beide Fahrzeuge steuerst du von links vorn. Im Stand wechselst du mit **Q** zum nächsten freien Platz und mit **1** auf den freien Fahrersitz. Die Linie 7 fährt ohne festen Fahrplan. Im Lkw hat jeder Platz einen Fensterschalter. Im Bus lässt sich nur [das Fahrerfenster](autos.md#fenster-und-gespräche) öffnen.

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

Die Flotte ergänzt Räder, Kennzeichen, Lenkrad, Zifferblätter, Zeiger und aktive Lampen. Die Karosserie enthält die festen Leuchten und die Lenksäule. Im Nahbereich bewegen sich die beiden Seitenscheiben des Lkw und die Fahrerscheibe des Busses einzeln. Die mittlere Stufe lässt die Öffnungen frei. Aus der Ferne schließen getönte Flächen die Kabine. Die Radkästen bleiben in allen drei Stufen ausgeschnitten.

## Rundungen

Am Bus laufen die Rundungen der Stoßfänger bis in die Seitenwände. Die Frontscheibe sitzt in der Rundung der A-Säulen, damit der Fahrer seitlich am Spiegel vorbeisehen kann. Das Dach wölbt sich über die Ecken. Beim Lkw bleiben der Koffer, der Kühlergrill und die rechteckigen Leuchten kantig. Fahrerhaus, Stoßfängerenden und Windabweiser folgen weicheren Profilen.

Die Radläufe haben im Nahbereich 24 Segmente und eine gewölbte Einfassung. In den beiden weiteren Stufen genügen zehn und fünf Segmente. Nach dem Aufbau glättet die Flotte mit `g:smooth(spec.smooth)` die Normalen an gemeinsamen Kanten. Beide Modelle verwenden 40 Grad. Bei größeren Winkeln oder Farbwechseln bleibt eine scharfe Kante erhalten.

## Prüfen

`luajit tests/transit.lua` baut beide Karosserien mit Standardfarben und mit einer zweiten Lackierung. Der Test prüft Geometriegrenzen, freie Sicht, Radkästen, Montageflächen und Dreieckszahlen. An den Dachbögen und Stoßfängern misst er die Abweichung vom elliptischen Profil und die Winkel zwischen benachbarten Flächennormalen. Die Werte gelten für die Karosserie ohne die gemeinsam gezeichneten Teile.

| Modell | Nah | Mittel und Schatten | Fern |
| --- | ---: | ---: | ---: |
| Boddengut 72 | 5 486 | 1 898 | 348 |
| Dünensprung 86 | 8 000 | 2 278 | 312 |
