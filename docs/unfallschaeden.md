# Unfallschäden auf Lindenholm

Ein langsamer Rempler beim Einparken bleibt folgenlos. Bei höheren Geschwindigkeiten zählt, wie schnell sich die beiden Kontaktflächen aufeinander zubewegen. Ein Streifer verursacht deshalb weniger Schaden als ein frontaler Aufprall bei gleichem Tachostand. Mehrere Unfälle summieren sich. Bei 100 Prozent bleibt das Fahrzeug bis zur Reparatur stehen.

## Vom Kontakt zum Schaden

[Collision.blocked](../games/linden/vehicles/collision.lua) liefert weiterhin zuerst den bisherigen Sperrwert. Bei einem festen Hindernis oder einem anderen Fahrzeug folgt ein Kontakt mit der Einheitsnormalen `nx, nz` vom fahrenden Fahrzeug zum Hindernis. Die Achse mit der kleinsten Überdeckung der beiden gedrehten Rechtecke bestimmt die Richtung. Bei einem Fahrzeug enthält `hit.other` außerdem den Unfallgegner. Fußgänger, Wassergrenzen und der Kartenrand sperren die Fahrt ohne Blechschaden.

[Impact.move](../games/linden/vehicles/dynamics/impact.lua) sucht die Berührungsstelle und tauscht dort Impuls aus. Dabei zählt auch die Drehung beider Autos. Ein Rest von 14 Prozent des Aufpralltempos federt zurück, an der Seite bremst Reibung. Ein geparkter Wagen rutscht weg, bis seine Reifen ihn halten. Wer eine Person mit mindestens 3 m/s trifft, wirft sie um und verliert selbst kaum Tempo. Ihre Gesundheit ändert sich nicht.

[Damage.impact](../games/linden/vehicles/damage.lua) bekommt dafür die Annäherung in m/s, die am Kontakt wirksame Masse und die Fahrzeugmassen in kg. Ein Treffer neben der Mitte dreht das Auto und verformt es weniger. Die zwei Rückgabewerte zeigen an, an welchem der beiden Fahrzeuge sich der Zustand geändert hat.

Die Annäherung `v` ist die Differenz der Geschwindigkeitsvektoren entlang der Normalen. Bis einschließlich 2,5 m/s (9 km/h) entsteht kein Schaden. Ein bereits verbuchter Kontakt kann nicht erneut verrechnet werden.

Für zwei Fahrzeuge gilt die reduzierte Masse `μ = m₁ m₂ / (m₁ + m₂)`. An einer festen Wand ist `μ` gleich der Fahrzeugmasse. Oberhalb der Freigrenze verteilt sich die Energie `E = ½ μ (v² − 2,5²)` mit dem Anteil `μ / mᵢ` auf jedes Fahrzeug. Der leichtere Unfallgegner nimmt den größeren Anteil auf. Ist die wirksame Masse am Kontakt kleiner als `μ`, zählt sie für die Energie.

Der Schaden wächst um den Energieanteil geteilt durch das Verformungsbudget `½ (0,8 mᵢ + 0,2 m₀) (v₀² − 2,5²)`. Der feste Anteil bildet eine gemeinsame Grundfestigkeit pro Fahrzeugklasse ab. Die Werte sind für das Spiel abgestimmt.

| Fahrzeug | Bezugsmasse m₀ | Frontaler Ausfall an einer Wand bei Bezugsmasse v₀ |
| --- | ---: | ---: |
| Pkw, Lkw, Bus | 1.350 kg | 94 km/h |
| Fahrrad | 140 kg | 21,6 km/h |
| E-Scooter | 140 kg | 18 km/h |
| Motorroller und Motorrad | 140 kg | 50 km/h |

Fehlt eine Masse, gilt die Bezugsmasse der Klasse. Ein Wagen mit 1.350 kg nimmt bei 18 km/h frontal an der Wand 2,8 Prozent Schaden, bei 36 km/h 14 Prozent. Trifft er mit 36 km/h auf einen gleich schweren stehenden Wagen, nehmen beide jeweils 3,5 Prozent Schaden.

## Zustand und Darstellung

`car.damage` liegt zwischen 0 und 1. Der Antrieb muss den Stillstand bei 1 auch in folgenden Schritten durchsetzen. Pannenhilfe und die Bezahlung mit Spielgeld liegen beim aufrufenden Spielsystem. Nach erfolgreicher Abrechnung setzt `Damage.repair(car)` ausschließlich `damage`, `dents` und die Türen in `doors` auf null.

Für die [Trefferzonen](../games/linden/vehicles/damage/zones.lua) genügen 20 Bit. In `car.dents` belegen Front, Heck, links, rechts und Dach jeweils vier Bit von niedrig nach hoch. `0x0502` steht für Stufe 2 vorn und Stufe 5 links. Fehlende Felder entsprechen null. Die Stufen sind für die Anzeige gerundet. Maßgeblich für Fahrfähigkeit und Kosten bleibt `car.damage`. Die Zone bestimmt, [was leidet](../games/linden/vehicles/damage/wear.lua): vorn die Leistung und der Luftwiderstand, an den Seiten die Haftung und der Geradeauslauf.

Der [Renderer](../games/linden/vehicles/damage/render.lua) hängt über `fleet.drawDamage = Damage.draw` an der Originalkarosserie. Die Stufen 1 bis 3 zeigen Kratzer, 4 bis 9 zusätzlich Dellen, gebrochenes Lampenglas oder verbogene Felgen. Ab Stufe 10 und an der am stärksten beschädigten Zone eines Totalausfalls knicken größere Teile ein oder hängen lose. Die Geometrie folgt der gefederten Höhe, Neigung und Lenkung. Die Räder der Zweiräder drehen ihre Schäden mit. In mittlerer Entfernung und im Schatten entfallen feine Kratzer, in der Ferne alle Zusatzflächen.

![Ein Sielbrand liegt mit zusammengeschobener Front auf der Seite](fahrphysik/wrack.jpg)

Ab einem Treffer knickt auch die Karosserie selbst ein. [crush.lua](../games/linden/vehicles/damage/crush.lua) legt je Zone und in fünf Stufen fest, wo das Blech nachgibt, [crumple.hpp](../native/graphics/crumple.hpp) unterteilt und faltet die Flächen. Eine neue Stufe kostet einmalig Rechenzeit, im schlechtesten Fall mit allen fünf Zonen auf der höchsten Stufe 17 ms auf einem M5 Pro. Kollisionsmaße und Lichtkegel bleiben gleich. Die Zonen speichern die getroffene Seite, nicht die genaue Position innerhalb einer Tür.

## Türen

![Einsteigen durch die Fahrertür, Aussteigen aus dem Bus, Wechsel auf den Beifahrersitz und eine abgerissene Tür](fahrphysik/tueren.jpg)

Ein Treffer in die Seite verbiegt die Tür an dieser Stelle. Ab Stufe 4 klemmt sie, ab Stufe 9 fällt sie ab. Steht sie gerade offen, reicht dafür Stufe 4. Klemmende Türen öffnen nicht mehr. Wer dahinter sitzt, rutscht auf den freien Sitz daneben und steigt auf der anderen Seite aus. Ist der belegt oder klemmt dort auch die Tür, tritt die Person die eigene Tür aus den Angeln. Von außen gilt dasselbe: Über die Beifahrerseite kommt man ans Steuer. Klemmen beide vorderen Türen, gibt eine nach.

Eine offene Tür mit Scharnier bleibt an Hindernissen und anderen Wagen hängen. Ab 1,5 m/s reißt sie ab, darunter drückt der Kontakt sie zu. Neben einer Wand geht sie nur so weit auf, wie Platz ist. Durch ein Loch kann man jederzeit ein- und aussteigen. Die Werkstatt hängt bei der Reparatur alle Türen wieder ein.

Der Server führt je Tür zwei Bit in `car.doors`: zu, offen, verklemmt oder weg. [hinges.lua](../games/linden/vehicles/doors/hinges.lua) schaltet sie, [garage.lua](../games/linden/replication/garage.lua) überträgt sie mit dem Schaden. Die Bewegung rechnet jeder Client [selbst](../games/linden/vehicles/doors/swing.lua), ebenso die [Flugbahn](../games/linden/vehicles/doors/debris.lua) einer abgerissenen Tür. Diese ist nur Zierde, versperrt also niemandem den Weg und verschwindet nach einer Minute.

[shapes.lua](../games/linden/vehicles/doors/shapes.lua) beschreibt die Umrisse je Modell, [cut.hpp](../native/graphics/cut.hpp) schneidet sie aus der fertigen Karosserie. Solange alle Türen zu sind, bleibt es bei einem Mesh pro Modell. Das erste Öffnen kostet einmalig 4 bis 9 ms auf einem M5 Pro.

## Überschlag

Beim [Überschlag](fahrphysik.md#unfälle) zählt jede Berührung mit dem Boden für sich. Karosserie nimmt ab 1,6 m/s Schaden, ein Rad ab 6,5 m/s. Die Zone folgt der Stelle, die aufschlägt. So bekommt auch das Dach Beulen. Ein Wagen auf der Seite oder dem Dach braucht jemanden, der ihn mit **E** aufrichtet. Repariert ist er damit nicht.

## Schmutz und Nässe

![Links ein verschmutzter Geländewagen am Abend, rechts Tropfen auf dem Dach eines geparkten Autos](wetter/fahrzeuge.jpg)

`car.dirt` liegt zwischen 0 und 1 und wächst nur auf dem [Server](../games/linden/vehicles/dirt.lua). Ein sauberes Fahrzeug ist nach dieser Strecke rundum schmutzig:

| Untergrund | Trocken | Nass |
| --- | ---: | ---: |
| Asphalt und Pflaster | 40 km | 8 km |
| Schotter, Erde, Sand, Wiese | 3 km | 1,5 km |

Starker Regen spült den Schmutz im Freien bis auf 35 Prozent ab, der Rest haftet. Eine Reparatur wäscht das Auto nicht. Eine Waschanlage braucht nur `car.dirt = 0` zu setzen, alle Clients sehen das mit der nächsten Meldung. Die Übertragung hat 64 Stufen und nutzt dieselbe zuverlässige Meldung wie Energie und Schaden. Dafür ist [Protokoll 33](../engine/protocol.lua) nötig. Einen Neustart des Servers überlebt der Schmutz wie der Unfallschaden nicht, weil der Fahrzeugzustand nicht gespeichert wird.

Wie nass ein Fahrzeug ist, berechnet jeder Client [selbst](../games/linden/vehicles/moisture.lua). Im Freien ist es so nass wie die Straße an dieser Stelle, das folgt aus der gemeinsamen Uhr und den Wetterzellen. Unter einem Dach trocknet es in höchstens 45 Sekunden. Wer in dieser Zeit neu dazukommt, sieht es schon trocken.

[bodywork.glsl](../shaders/bodywork.glsl) malt beides auf die vorhandene Karosserie. Schmutz sitzt an Schwellern, Radläufen und Heck, weiter oben liegt nur Staub. Aus der Nähe stehen Tropfen auf Lack und Blech. Rinnsale laufen im Stand nach unten und bei Fahrt nach hinten. Lackierte Flächen verschwinden fast ganz unter dem Schmutz, Folien und Schriftzüge verlieren höchstens gut 40 Prozent ihres Kontrasts, die Zeichen auf dem Kennzeichen gar nichts. Der Innenraum bleibt sauber. Der Schalter heißt **O → Welt → Nasse und schmutzige Autos**, Bildzeiten stehen unter [Grafik](grafik.md#nasse-und-schmutzige-fahrzeuge).

## Lokale Prüfung

`car_doors` prüft Klemmen, Abreißen, Sitzwechsel und Übertragung der Türen. `check3d doors` fotografiert alle Modelle mit offenen, verbeulten und abgerissenen Türen, `check3d boarding` das Ein- und Aussteigen in Einzelbildern.

`grime` prüft Strecken, Regen, Dach und Übertragung an zwei Clients, die Grafikprüfung `bodywork` Wasser, Schmutzhöhe, Lesbarkeit und Ruhe aus der Ferne.


`luajit tests/vehicle_damage.lua` prüft die beiden Geschwindigkeitsgrenzen in 3.601 Richtungen, Gegenverkehr, Auffahren, Quertreffer, Reparatur und wiederholte Kontaktversuche. Die [Geometrieprobe](../tests/vehicle_damage_render.lua) durchläuft alle 16 Modelle mit vier Seiten und drei Schadensstufen.

Die [Bildprobe](../tests/vehicle_damage_graphics.lua) läuft mit dem vorhandenen Grafikprogramm in einem unsichtbaren Fenster. Im Projektstamm lässt sich dafür eine temporäre Ressourcenwurzel anlegen. Über `RPC_BINARY` lässt sich ein vorhandener Build aus einem anderen Arbeitsverzeichnis auswählen.

```sh
out=$(mktemp -d "${TMPDIR:-/tmp}/linden-schaden.XXXXXX")
mkdir -p "$out/tests"
cp "${RPC_BINARY:-build-gpu/roleplaycity}" "$out/roleplaycity"
ln -s "$PWD/engine" "$out/engine"
ln -s "$PWD/shaders" "$out/shaders"
ln -s "$PWD/games" "$out/games"
ln -s "$PWD/tests/vehicle_damage_graphics.lua" "$out/tests/graphics.lua"
"$out/roleplaycity" check3d damage all
printf '%s\n' "$out/build"
```

`damage-quertreffer.png` zeigt je Zeile beide Fahrzeuge eines berechneten Seitenaufpralls mit 72 km/h. Die übrigen Tafeln setzen die Zonen direkt für den Vergleich der Geometrie. Ohne `all` entfallen die vier Flottenübersichten.
