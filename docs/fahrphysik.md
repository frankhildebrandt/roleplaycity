# Fahrphysik und Tuning in Lindenholm

Der Kleinwagen schiebt am Kurvenausgang über die Vorderräder, der Sielbrand kommt mit dem Heck. Wer beim Einlenken
kurz die Handbremse zieht, rutscht quer um die Ecke und fängt den Wagen mit Gas wieder. Der Bus braucht für dieselbe
Kurve Anlauf und Geduld.

| Taste | Am Steuer |
| --- | --- |
| **W / S** | Gas geben, bremsen, im Stand rückwärts |
| **A / D** | Lenken. Je schneller der Wagen, desto weniger schlagen die Räder ein. |
| **Leertaste** | Handbremse. Sie blockiert die Hinterräder. |
| **Shift** | Lachgas öffnen, sofern eingebaut |

Mit einem [Gamepad](gamepad.md) lassen sich Lenkung, Gas und Bremse stufenlos dosieren.

## Kräfte

Der [Rechenkern](../games/linden/vehicles/dynamics/init.lua) führt Tempo in beide Richtungen und die Drehung um die
Hochachse. Vorder- und Hinterachse haben je einen Reifen mit eigener Last.

| Datei | Aufgabe |
| --- | --- |
| [feel.lua](../games/linden/vehicles/dynamics/feel.lua) | Alle Werte, die das Spiel vom gemessenen Auto unterscheiden. Hier wird abgestimmt. |
| [layout.lua](../games/linden/vehicles/dynamics/layout.lua) | Antriebsart, Gewichtsverteilung, Haftung und Auftrieb je Modell |
| [setup.lua](../games/linden/vehicles/dynamics/setup.lua) | Modell, Umbau und Schäden zu einem Satz Zahlen zusammengefasst |
| [tyre.lua](../games/linden/vehicles/dynamics/tyre.lua) | Reifenkräfte im Kraftschlusskreis, blockierte Achse |
| [ground.lua](../games/linden/vehicles/dynamics/ground.lua) | Haftung und Rollwiderstand auf Straße, Schotter, Wiese und Sand, dazu Regen und Schnee |
| [drivetrain.lua](../games/linden/vehicles/dynamics/drivetrain.lua) | Pedale, Ladedruck, Lachgas und Drosselung |
| [steering.lua](../games/linden/vehicles/dynamics/steering.lua) | Lenkung per Taste mit Gegenlenkhilfe |
| [impact.lua](../games/linden/vehicles/dynamics/impact.lua) | Stöße mit Wänden, Autos und Personen |
| [upset.lua](../games/linden/vehicles/dynamics/upset.lua) | Wann ein Auto den Boden verlässt: Kuppe, Bordstein, harter Stoß |
| [tumble.lua](../games/linden/vehicles/dynamics/tumble.lua) | Flug, Überschlag und das Liegen auf Seite oder Dach |

Beim Bremsen wandert Last nach vorn, beim Beschleunigen nach hinten. Ein hoher Aufbau belastet in der Kurve die
äußeren Reifen stärker und verliert dadurch Haftung. Spoiler und Schürzen drücken mit dem Quadrat der Geschwindigkeit.
Luftwiderstand, Wind und Steigung wirken als Kräfte in Newton.

Die Traktionskontrolle und eine Fanghilfe sind Teil der Abstimmung. Ohne sie endet mit Tasten fast jeder Drift im
Dreher.

| Modell | 0–100 km/h | Spitze | 100–0 km/h | Kurve bei 80 km/h |
| --- | ---: | ---: | ---: | ---: |
| Lindenkai 4 | 8,4 s | 200 km/h | 24 m | 1,00 g |
| Reetwerft Luv S | 6,7 s | 222 km/h | 24 m | 1,04 g |
| Sielwerk Vesper | 5,8 s | 214 km/h | 24 m | 1,10 g |
| Sielwerk Förde | 8,2 s | 219 km/h | 24 m | 1,02 g |
| Sielwerk Tide | 8,9 s | 203 km/h | 27 m | 0,96 g |
| Kliffwerk Skar | 6,8 s | 217 km/h | 25 m | 0,99 g |
| Riffwerft Kapp | 9,3 s | 195 km/h | 27 m | 0,95 g |
| Sielbrand | 4,8 s | 236 km/h | 22 m | 1,15 g |
| Strandhafer | 6,5 s | 232 km/h | 24 m | 1,07 g |
| Kliffwerk Orkan | 2,5 s | 280 km/h, gedrosselt | 21 m | 1,24 g |
| Tordalk Säbler | 4,5 s | 280 km/h, gedrosselt | 22 m | 1,20 g |
| Tordalk Sterntaucher | 3,6 s | 280 km/h, gedrosselt | 21 m | 1,18 g |
| Tordalk Skua | 3,2 s | 280 km/h, gedrosselt | 19 m | 1,32 g |

Gemessen auf ebener, trockener Straße in der Werksausstattung. Lkw und Bus enden bei 95 km/h und stehen aus 90 km/h
nach gut 26 m. Der Rettungswagen braucht 13 Sekunden auf 100 km/h, fährt 135 km/h und steht aus 100 km/h nach 28 m.
Bei Regen kommen je nach Modell drei bis fünf Meter dazu. Die Bremswege sind bewusst kürzer als bei
einem echten Auto, damit du im Stadtverkehr noch vor der Kreuzung zum Stehen kommst.

## Drosselung bei 280 km/h

Kein Fahrzeug beschleunigt über 280 km/h hinaus, auch nicht mit allen Teilen. Der Orkan käme ohne Drosselung auf
rund 365 km/h. Die Werkstatt verschiebt die Grenze mit dem Regler [Abregelung](#feinabstimmung) auf 40 bis
370 km/h. Ganz aufheben kann sie nur die Serverleitung für den Wagen, in dem sie gerade sitzt ([Adminmenü](admin.md)).
Das gilt bis zum Ausschalten oder bis zum Neustart des Servers.

## Insassen und Gewicht

Vier kräftige Leute im Kleinwagen merkt man. Er braucht 6,2 statt 4,7 Sekunden bis 80 km/h und danach 21,5 statt
15,1 Meter bis zum Stand. Das Auto liegt tiefer, neigt sich zur schwereren Seite und kippt früher.

Das Gewicht kommt aus der [Körperform](../games/linden/character/weight.lua). Grundlage ist das Volumen der sichtbaren
Figur, das etwa so viel wiegt wie Wasser. In der Mittelstellung aller Regler sind das 70 kg beim Mann mit 181 cm und
57,5 kg bei der Frau mit 170 cm. Jeder Formregler verschiebt den Wert um sein gemessenes Volumen, die Körpergröße geht
mit der dritten Potenz ein. Zwischen den Extremen liegen rund 29 und 185 kg.

[riders.lua](../games/linden/vehicles/riders.lua) summiert Masse und Lage aller Insassen. Daraus folgen Schwerpunkt,
Trägheit, Achslasten und [Einfederung](federung.md). Im Leergewicht der Modelle stecken bereits 75 kg für den Fahrer,
gerechnet wird nur die Abweichung. Die Bremskraft bleibt gleich, deshalb wächst der Bremsweg mit der Last. Wer wo
sitzen kann, steht unter [Mitfahren](autos.md#mitfahren).

## Teile

Einbauen kann sie nur die [Werkstatt](autos.md#umbauten-durch-die-werkstatt). Die Zeichnung zeigt zu jedem Teil
Wirkung und Richtpreis. [parts.lua](../games/linden/vehicles/tuning/parts.lua) enthält alle
Werte.

| Teil | Wirkung auf die Fahrt |
| --- | --- |
| Motor, Chip-Tuning, Auspuff | Mehr Kraft, Chip und Auspuff vor allem bei hoher Drehzahl. Laute Anlagen knallen beim Schalten. |
| Turbo | Viel Kraft mit Verzögerung. Der große Lader braucht 1,3 Sekunden bis zum vollen Druck. |
| Kompressor | Weniger Druck als der große Turbo, dafür sofort da, und 28 kg schwerer |
| Getriebe, Übersetzung | Kürzere Schaltpausen. Kurz übersetzt zieht besser, lang nutzt einen starken Motor bis in die Spitze. |
| NOS | 4 bis 8 Sekunden Schub mit 55 oder 105 kW. Die Flasche füllt sich in 75 Sekunden von selbst. |
| Bremsen, Reifen | Kürzerer Bremsweg, mehr Haftung. Semislicks verlieren bei Regen, Driftreifen lassen das Heck los. |
| Federung | Tiefer und härter, weniger Lastwechsel |
| Spoiler | Abtrieb hinten. Große Flügel kosten Spitze. |
| Karosseriekit | Abtrieb vorn, Breitbau mit mehr Haftung, Leichtbau mit 85 kg weniger |
| Unterbodenlicht | Zwölf Farben als Dauerlicht, Atmen oder Lauflicht. Es leuchtet, sobald jemand am Steuer sitzt. |

Elektroautos bekommen kein Teil, das Abgas oder Kraftstoff braucht. Lkw und Bus tragen weder Spoiler noch Kit, Zweiräder
nur Lack und Akzent. Neue Einträge gehören ans Ende einer Liste, weil gespeicherte Umbauten die Position merken.

## Feinabstimmung

13 Regler wirken zusätzlich zu den Teilen. Null ist immer das Werk. Die Bereiche sind absichtlich weit und enden erst
dort, wo Simulation oder Übertragung nicht mehr mitkommen. Für das Maß sorgt das
[Protokoll](autos.md#protokoll).

| Regler | Bereich | Wirkung |
| --- | --- | --- |
| Leistung | -90 bis +400 % | Kraft des Motors |
| Abregelung | 40 bis 370 km/h | Tempo, bei dem der Motor zumacht |
| Achsübersetzung | -50 bis +100 % | Mehr zieht besser, weniger läuft schneller |
| Schaltzeit | -90 bis +200 % | Pause beim Gangwechsel |
| Bremskraft | -80 bis +300 % | Bremsweg, begrenzt durch die Haftung |
| Haftung | -70 bis +200 % | Grip aller Reifen |
| Haftung hinten | -50 bis +50 % | Weniger lässt das Heck los, mehr schiebt über die Vorderräder |
| Abtrieb | 0 bis +579 kg | Zusätzlicher Druck auf die Straße bei hohem Tempo |
| Luftwiderstand | -70 bis +200 % | Weniger bringt mehr Spitze |
| Gewicht | -60 bis +150 % | Beschleunigung, Bremsweg, Wucht beim Aufprall |
| Schwerpunkthöhe | -60 bis +80 % | Höher kippt früher |
| Federhärte | -60 bis +300 % | Nicken, Wanken und Federweg |
| Bodenfreiheit | -60 bis +120 mm | Höhe der Karosserie |

[setting.lua](../games/linden/vehicles/tuning/setting.lua) enthält Reihenfolge und Grenzen.

## Unfälle

![Vier Szenen: Überschlag am Straßenrand, Sprung, Wrack auf der Seite und Lachgas bei Nacht](fahrphysik/unfall.jpg)

Über einer Kuppe hebt der Wagen ab, sobald die Räder frei hängen. In der Luft helfen weder Gas noch Lenkung. Wer quer
gegen einen Bordstein rutscht oder hart in die Seite getroffen wird, kann sich überschlagen. Im Test kippte der Lkw um
94 Grad auf die Seite, der Kleinwagen blieb auf dem Dach liegen. Jeder harte Bodenkontakt drückt das Blech an dieser
Stelle ein.

Liegt der Wagen still, stellt **F** ihn in 1,2 Sekunden wieder auf die Räder. Das geht von innen und von außen. Der
Schaden bleibt. Zweiräder überschlagen sich nicht.

Ein Stoß überträgt Impuls an der Berührungsstelle. Wer schräg trifft, dreht sich. Geparkte Autos lassen sich
wegschieben und rutschen, bis die Reifen sie halten. Personen fallen um und stehen wieder auf, ihre Gesundheit bleibt
unverändert. Eine eingedrückte Front kostet Kühlung und Leistung, eine Delle in der Seite Haftung. Verbogene Radaufhängungen ziehen
den Wagen zur Seite. Mehr dazu unter [Unfallschäden](unfallschaeden.md).

## Was ein Auto umfährt

Hydranten, Zeitungsautomaten, Briefkästen, Straßenschilder, Mülltonnen, Fahrradbügel, Blumenkübel und Kleiderständer
geben nach. Der Wagen verliert dabei je nach Gewicht etwas Tempo, sein Blech bleibt heil. Frühestens nach einer Minute
steht der Gegenstand wieder, sobald niemand mehr in der Nähe ist. Laternen, Ampeln, Bäume, Container, Bänke und Wartehäuschen halten stand. Zu Fuß und auf dem Zweirad
bleiben alle Gegenstände ein Hindernis.

Die Liste steht in [brittle.lua](../games/linden/brittle.lua). `./roleplaycity test brittle` prüft Aufprall, Übertragung
und Wiederaufstellen.

## Vorhersage im eigenen Fenster

Der Client rechnet das eigene Auto sofort mit denselben Schritten wie der Server. Jede Eingabe trägt eine Nummer. Der
Server nennt im [Fahrpaket](../games/linden/replication/helm.lua) den Stand nach der letzten Eingabe, der Client
rechnet die offenen Eingaben von dort neu und blendet einen Rest weich aus. Bei 60 ms je Richtung, 20 ms Schwankung und
5 % Verlust lag die größte Korrektur bei 0,39 m. Dafür ist [Protokoll 35](../engine/protocol.lua) nötig. Alle
Clients und der Server brauchen denselben Stand.

Ein Schritt samt Straßensuche dauert auf einem M5 Pro 25 bis 55 µs. Führen alle 78 möglichen Autos gleichzeitig, wären das
gut 4 ms von 16,7 ms eines Servertakts. Eine Verlagerung nach C++ lohnt sich dafür nicht.

## Bild und Ton

Mit dem Tempo öffnet sich das Sichtfeld um bis zu 15 Grad, und die Kamera fällt zurück. Im Drift blickt sie ein Stück
in Fahrtrichtung. Rutschende Reifen quietschen, qualmen und hinterlassen Gummi. NOS brennt blau am Auspuff.

**O → Grafik → Grafik am Steuer** senkt die Bildkosten, solange jemand fährt. Nach dem Aussteigen gilt wieder die volle
Qualität. Gelände, Modelle und Texturen bleiben gleich, deshalb muss beim Ein- und Aussteigen nichts neu geladen werden.

| Stufe | Änderung | Bildzeit Mittel | Bildzeit Ultra |
| --- | --- | ---: | ---: |
| Optik | keine | 26,2 ms | 30,0 ms |
| Ausgewogen, Vorgabe | 77 % Auflösung, ohne Tiefe im Stein, Spiegelung im Lack und weiche Sonnenschatten | 18,2 ms | 17,7 ms |
| Performance | 67 % Auflösung, zusätzlich ohne Straßenspiegelung, Gras, Sonnenstrahlen und Umgebungsschatten | 11,3 ms | 11,8 ms |

Median bei 1.920 × 1.200 auf der Talstraße. Beide Profile liefen gleichzeitig neben anderen Programmen, die Zeiten
taugen deshalb nur für den Vergleich der Stufen. Die drei Stufen wechselten sich alle 30 Bilder ab.

## Prüfen

- `./roleplaycity test vehicle_dynamics` misst Beschleunigung, Drosselung, Bremsweg, Kurven, Handbremse, Regen, Steigung,
  Schäden und die Wirkung der Teile.
- `./roleplaycity test vehicle_chase` fährt vier Landstraßen mit bis zu 200 km/h, rammt ein geparktes Auto und trifft
  eine Person.
- `./roleplaycity test vehicle_rollover` prüft Sprung, Überschlag, Bordstein, Seitenaufprall, Dachlage und Aufrichten.
- `./roleplaycity test passengers` prüft Sitze, Türen, Körpergewicht und dessen Wirkung auf die Fahrt.
- `./roleplaycity test car_doors` prüft das [Ein- und Aussteigen](unfallschaeden.md#türen) und klemmende oder abgerissene Türen.
- `./roleplaycity test forecast` vergleicht Server und Client bei Verzögerung und Paketverlust.
- `./roleplaycity test tuning_parts` baut alle sichtbaren Teile an allen Modellen.
- `./roleplaycity check3d chase` fotografiert Tempo, Drift und Lachgas durch die Spielkamera, `check3d tuning` die Umbauten.
- `./roleplaycity check3d driving_cost 2` vergleicht die drei Stufen für die Grafik am Steuer.
- `./roleplaycity check3d stream jagd` misst das Nachladen der Landschaft bei 200 km/h.
