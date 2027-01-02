# Straßenbäume in Lindenholm

Der [Straßenplan](../games/linden/island/streets/avenues.lua) bestimmt weiterhin
alle 205 Standorte, Baumarten, Höhen und Drehungen. Am Stadtring und im Fischerweg
stehen Linden, an der Seestraße Birken, am Mühlenweg Eichen und am Kaiweg sowie
am Fährkai Erlen.

Die [Laubbäume](../games/linden/scenery/nature/trees.lua) haben je nach Art fünf
bis sieben Hauptäste. In der Nähe verzweigt sich jeder Ast in drei Zweige mit
eigenen Blattgruppen. Die Blattbüschel liegen locker um die Zweigenden und lassen
Licht durch. Bei Birken hängen die äußeren Blattspitzen weiter herab.

Die mittlere Detailstufe behält die Hauptäste und alle Blattgruppen an ihrem Platz,
mit weniger Blättern je Gruppe. In der Ferne steht das
[Bild des Baums](grafik.md#ferne-bäume) auf zwei Dreiecken. Die Geometrie bleibt im bestehenden Zeichenaufruf der Kachel.
Die Laubbäume im Wald und an den Alleen teilen sich ihre Modelle mit
55 weiteren Bäumen in Pflanzbeeten. 31 davon stehen in der Altstadt,
je sechs am Lindenkai und an der Speicherstraße und zwölf am Brunnenplatz.
Am Kai bleiben die Kronen auch auf der fernsten Detailstufe sichtbar.
Die Rinde folgt am Übergang von der Wurzel zum Stamm derselben Achse.

Die zwölf Pflanzkübel in der Stadt und zehn vor den Läden am Wasser tragen
Blüten in Korallrot, Violett, Gelb oder Creme. Der Wind bewegt die Stiele
und Blattgruppen über der Erde. Ton und Erde bleiben fest, die kleineren
Tischpflanzen in Innenräumen ebenfalls.

## Kronen und Wind

Stamm und starke Äste bleiben geschlossen. Ein eigener Fragmentshader für Kacheln mit Bewuchs löst die Blatt- und Nadelgruppen vom Rand her in einzelne Blätter auf. Mit der Entfernung wird das Laub etwas dichter, damit die kleinen Lücken weniger flimmern. Unbepflanzte Flächen nutzen auf Metal und Vulkan die Version ohne Ausschnitte. Der Wind bewegt die verankerten Gruppen im Vertexshader.

## Geometriekosten

Die Tabelle zählt für jede Stufe alle 205 Bäume im Straßenplan. Im Spiel mischen
sich die Stufen je nach Abstand zur Kachel.

| Detailstufe | Dreiecke vorher | Dreiecke jetzt | Änderung |
|---|---:|---:|---:|
| Nah | 153.406 | 107.971 | −29,6 % |
| Mittel | 22.020 | 43.570 | +97,9 % |
| Fern | 4.715 | 410 | −91,3 % |

Im Projektverzeichnis prüft `luajit tests/avenue_crowns.lua` die Dreieckszahlen,
die Astspitzen beim Detailwechsel, die lichte Höhe unter dem Laub und den
Platz für die Windbewegung. Der Test läuft ohne Grafikfenster.

Die Grafiktests `check3d neighbours` und `check3d streets` zeigen die Alleen bei
unterschiedlichem Licht. Der Markt eignet sich für die mittlere Stufe,
der Westhafen für die Verzweigungen und die Seestraße für die Birken.
Die Ansichten `sitzplatz` und `lindenkai` in `check3d neighbours` zeigen
Pflanzkübel und Baumreihen aus Fußgängerhöhe. `check3d bewegung` prüft
die Windbewegung.

## Messfahrt

Zwei Durchläufe von `check3d stream alle 3 gross` auf einem Mac mit M5 Pro nutzten Metal, 2.560 × 1.600 Pixel, Stufe 3 und eine GPU-Synchronisierung pro Bild. Eine Fahrt enthält je zwei Durchgänge durch Stadt und Forst mit zusammen 6.600 Bildern. Die Werte sind lokale Messungen mit dem neuen Baumbestand.

| Lauf | Stadt, 99. Perzentil je Durchgang | Forst, 99. Perzentil je Durchgang | Bilder über 16,7 ms | Langsamstes Bild |
| --- | --- | --- | ---: | ---: |
| 1 | 14,91 / 12,07 ms | 7,83 / 7,66 ms | 13 | 26,49 ms |
| 2 | 10,79 / 10,69 ms | 8,47 / 8,01 ms | 1 | 17,45 ms |

Beim 99. Perzentil bleiben 99 Prozent der gemessenen Bildzeiten unter dem angegebenen Wert. Die beiden Läufe zeigen die Schwankung besonders in der Stadt. Sie erlauben keine Aussage über die Bildzeiten auf anderen Grafikkarten oder die Netzlast.
