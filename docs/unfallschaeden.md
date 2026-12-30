# Unfallschäden auf Lindenholm

Ein langsamer Rempler beim Einparken bleibt folgenlos. Bei höheren Geschwindigkeiten zählt, wie schnell sich die beiden Kontaktflächen aufeinander zubewegen. Ein Streifer verursacht deshalb weniger Schaden als ein frontaler Aufprall bei gleichem Tachostand. Mehrere Unfälle summieren sich. Bei 100 Prozent bleibt das Fahrzeug bis zur Reparatur stehen.

## Vom Kontakt zum Schaden

[Collision.blocked](../games/linden/vehicles/collision.lua) liefert weiterhin zuerst den bisherigen Sperrwert. Bei einem festen Hindernis oder einem anderen Fahrzeug folgt ein Kontakt mit der Einheitsnormalen `nx, nz` vom fahrenden Fahrzeug zum Hindernis. Die Achse mit der kleinsten Überdeckung der beiden gedrehten Rechtecke bestimmt die Richtung. Bei einem Fahrzeug enthält `hit.other` außerdem den Unfallgegner. Fußgänger, Wassergrenzen und der Kartenrand sperren die Fahrt ohne Blechschaden.

[Damage.impact](../games/linden/vehicles/damage.lua) bekommt die mittlere Geschwindigkeit des blockierten Teilschritts in m/s und die Fahrzeugmassen in kg. Das Vorzeichen bleibt beim Rückwärtsfahren erhalten. Die zwei Rückgabewerte zeigen an, an welchem der beiden Fahrzeuge sich der Zustand geändert hat.

```lua
local blocked, hit = Collision.blocked(fleet, car, x, y, z, yaw)
if blocked then
    local other = hit and hit.other
    local changed, otherChanged = Damage.impact(car, hit, (car.speed + nextSpeed)/2,
        Power.spec(car).mass, other and Power.spec(other).mass)
    car.speed = 0
end
```

Die Annäherung `v` ist die Differenz der Geschwindigkeitsvektoren entlang der Normalen. Bis einschließlich 2,5 m/s (9 km/h) entsteht kein Schaden. Ein bereits verbuchter Kontakt kann nicht erneut verrechnet werden. Der Aufprall stoppt den blockierten Wagen und entgegenkommende Fahrzeuge. Ein vorausfahrender Wagen oder ein quer vorbeifahrendes Fahrzeug behält seine Fahrt, sofern es fahrfähig bleibt. Beim Anfahren direkt am Hindernis bleibt der nächste Teilschritt unter der Freigrenze.

Für zwei Fahrzeuge gilt die reduzierte Masse `μ = m₁ m₂ / (m₁ + m₂)`. An einer festen Wand ist `μ` gleich der Fahrzeugmasse. Oberhalb der Freigrenze verteilt sich die Energie `E = ½ μ (v² − 2,5²)` mit dem Anteil `μ / mᵢ` auf jedes Fahrzeug. Der leichtere Unfallgegner nimmt den größeren Anteil auf.

Der Schaden wächst um den Energieanteil geteilt durch das Verformungsbudget `½ (0,8 mᵢ + 0,2 m₀) (v₀² − 2,5²)`. Der feste Anteil bildet eine gemeinsame Grundfestigkeit pro Fahrzeugklasse ab. Die Werte sind für das Spiel abgestimmt. Das Modell simuliert weder Rückprall noch ein Verschieben oder Drehen der Fahrzeuge.

| Fahrzeug | Bezugsmasse m₀ | Frontaler Ausfall an einer Wand bei Bezugsmasse v₀ |
| --- | ---: | ---: |
| Pkw, Lkw, Bus | 1.350 kg | 54 km/h |
| Fahrrad | 140 kg | 21,6 km/h |
| E-Scooter | 140 kg | 18 km/h |
| Motorroller und Motorrad | 140 kg | 36 km/h |

Fehlt eine Masse, gilt die Bezugsmasse der Klasse. Ein Wagen mit 1.350 kg nimmt bei 18 km/h frontal an der Wand 8,6 Prozent Schaden, bei 36 km/h 42,9 Prozent. Trifft er mit 36 km/h auf einen gleich schweren stehenden Wagen, nehmen beide jeweils 10,7 Prozent Schaden.

## Zustand und Darstellung

`car.damage` liegt zwischen 0 und 1. Der Antrieb muss den Stillstand bei 1 auch in folgenden Schritten durchsetzen. Pannenhilfe und die Bezahlung mit Spielgeld liegen beim aufrufenden Spielsystem. Nach erfolgreicher Abrechnung setzt `Damage.repair(car)` ausschließlich `damage` und `dents` auf null.

Für die [Trefferzonen](../games/linden/vehicles/damage/zones.lua) genügt eine weitere vorzeichenlose 16-Bit-Zahl. In `car.dents` belegen Front, Heck, links und rechts jeweils vier Bit von niedrig nach hoch. `0x0502` steht für Stufe 2 vorn und Stufe 5 links. Fehlende Felder entsprechen null. Die Stufen sind für die Anzeige gerundet. Maßgeblich für Fahrfähigkeit und Kosten bleibt `car.damage`.

Der [Renderer](../games/linden/vehicles/damage/render.lua) hängt über `fleet.drawDamage = Damage.draw` an der Originalkarosserie. Die Stufen 1 bis 3 zeigen Kratzer, 4 bis 9 zusätzlich Dellen, gebrochenes Lampenglas oder verbogene Felgen. Ab Stufe 10 und an der am stärksten beschädigten Zone eines Totalausfalls knicken größere Teile ein oder hängen lose. Die Geometrie folgt der gefederten Höhe, Neigung und Lenkung. Die Räder der Zweiräder drehen ihre Schäden mit. In mittlerer Entfernung und im Schatten entfallen feine Kratzer, in der Ferne alle Zusatzflächen.

Die Schäden sind aufgesetzte Geometrie. Kollisionsmaße, Lichtkegel und die gemeinsame Originalhülle bleiben erhalten. Die vier Zonen speichern die getroffene Seite, nicht die genaue Position innerhalb einer Tür.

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

`grime` prüft Strecken, Regen, Dach und Übertragung an zwei Clients, die Grafikprüfung `bodywork` Wasser, Schmutzhöhe, Lesbarkeit und Ruhe aus der Ferne.


`luajit tests/vehicle_damage.lua` prüft die beiden Geschwindigkeitsgrenzen in 3.601 Richtungen, Gegenverkehr, Auffahren, Quertreffer, Reparatur und wiederholte Kontaktversuche. Die [Geometrieprobe](../tests/vehicle_damage_render.lua) durchläuft alle 15 Modelle mit vier Seiten und drei Schadensstufen.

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
