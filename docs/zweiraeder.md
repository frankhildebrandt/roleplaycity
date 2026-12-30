# Zweiräder in Lindenholm

Die vier Modelle entstehen direkt in Lua mit `Geometry`. Das [Modul](../games/linden/vehicles/cycles/init.lua) liefert die Fahrzeugdaten und getrennte Netze für Rahmen, Lenkung, Räder und eingeschaltete Lampen. Das Fahrrad hat zusätzlich eine Kurbel und zwei einzeln geführte Pedale.

| Schlüssel | Fahrzeug | Besonderheiten |
| --- | --- | --- |
| `bike` | [Sielwind Sprint](../games/linden/vehicles/cycles/bike.lua) · Fahrrad | 28 gekreuzte Speichen je Rad, Schaltwerk, Trinkflasche und Klingel |
| `scooter` | [Kaimücke](../games/linden/vehicles/cycles/scooter.lua) · E-Scooter | Trittbrett mit Längsrillen, Faltgelenk und Hinterradmotor |
| `moped` | [Fährliebe 50](../games/linden/vehicles/cycles/moped.lua) · Motorroller | Weißwandreifen, Beinschild, zweifarbige Seitenhauben und lange Sitzbank |
| `motorbike` | [Wattfalke 72](../games/linden/vehicles/cycles/motorbike.lua) · Motorrad | Gitterrahmen, Zweizylinder mit Doppelkrümmer, Gussräder und zwei vordere Bremsscheiben |

Die Anzeigen auf den Lenkern und die Spiegel sind feste Modellteile. Mit dem Lenker schwenken auch Gabel, Scheinwerfer und gegebenenfalls das vordere Schutzblech.

## Einbau und Maße

`require("games.linden.vehicles.cycles")` liefert die vier Einträge der Tabelle. Eine Einheit entspricht einem Meter. Der Fahrzeugursprung liegt auf der Fahrbahn zwischen den Radaufstandspunkten. +X zeigt nach rechts, +Y nach oben und −Z in Fahrtrichtung. `halfLength` und `halfWidth` sind die halben Kollisionsmaße, `axle` ist der halbe Radstand und `track` ist null.

| Fahrzeug | Länge × Breite × Höhe | Radstand | Radradius | Oberkante am Sitzpunkt oder Deck |
| --- | --- | --- | --- | --- |
| Fahrrad | 1,80 × 0,72 × 1,10 | 1,08 | 0,35 | 0,91 |
| E-Scooter | 1,22 × 0,60 × 1,24 | 0,93 | 0,13 | 0,165 |
| Motorroller | 2,00 × 0,96 × 1,28 | 1,31 | 0,235 | 0,77 |
| Motorrad | 2,16 × 0,96 × 1,25 | 1,45 | 0,32 | 0,82 |

`seatY` hebt die gesamte Spielfigur an. Beim Sitzen liegt die Auflage etwa 0,46 m darüber. Beim E-Scooter steht die Figur direkt auf Höhe `seatY`. Die Griffmitten bei Geradeausfahrt liegen bei `(±gripX, gripY, gripZ)`. Lenkeinschlag und Neigung müssen die Handziele genauso bewegen wie die Griffe.

* Auf dem E-Scooter liegen die Schuhmitten links bei `(-0.035, 0.165, -0.145)` und rechts bei `(0.035, 0.165, 0.145)`.
* Beim Motorroller ruhen die Schuhmitten bei `(±0.135, 0.245, -0.21)`.
* Die Fußrasten des Motorrads tragen die Fußballen bei `(±0.245, 0.345, 0.155)`.

## Bewegliche Teile

Die folgenden Funktionen werden mit Punkt aufgerufen. `level` ist 0 für die Nähe, 1 für mittlere Entfernung und Schatten oder 2 für die Silhouette. `paint` und `accent` sind RGB-Zahlen, die gleichnamigen Felder am Modell geben die Standardfarben vor.

1. `spec.build(g, level, paint, accent)` erzeugt alle starren Teile im Fahrzeugursprung.
2. Beide Räder aus `spec.wheel(g, level, front)` drehen sich um ihre lokale X-Achse. Bei Vorwärtsfahrt nimmt der Winkel ab. Das Vorderrad erhält danach die Drehung `-car.steer` um Y. Die Radmitten liegen bei `(0, radius, -axle)` und `(0, radius, axle)`.
3. `spec.handlebar(g, level, paint, accent)` schwenkt bei `(0, handleY, handleZ)` ebenfalls um `-car.steer`. Das Lenklager liegt senkrecht über der Vorderachse. Bei besetztem Fahrzeug folgt `spec.headlight(g)` demselben Drehpunkt, während `spec.lights(g, stop)` das Rücklicht im Fahrzeugursprung ergänzt. `stop` ist beim Bremsen die Farbe des Bremslichts, sonst `false`. Mofa und Motorrad haben in `turn` Blinker, die vorderen des Motorrads (`barTurn`) schwenken mit dem Lenker. Fahrrad und Tretroller haben keine. Die Lichtanker `lightX/Y/Z` und `tailX/Y/Z` gelten in Fahrzeugkoordinaten bei Geradeausfahrt.
4. Beim Fahrrad rotiert `spec.crank(g, level)` bei `(0, crankY, crankZ)` um X. Bei Winkel null zeigt der rechte Arm nach oben. Für die rechte Seite ist `s = 1`, für die linke `s = -1`. Die beiden Instanzen von `spec.pedal(g, level)` bleiben im Fahrzeugkoordinatensystem waagerecht. Die Trittfläche liegt 0,012 m über der Pedalmitte.
5. Erst nach den lokalen Bewegungen folgen Fahrzeugneigung, Ausrichtung und Weltposition.

Die Pedalmitten ergeben sich aus dem Kurbelwinkel `a` im Bogenmaß.

```lua
local x = s * spec.pedalX
local y = spec.crankY + s * spec.crankRadius * math.cos(a)
local z = spec.crankZ + s * spec.crankRadius * math.sin(a)
```

## Prüfen

`luajit tests/cycles.lua` prüft die Geometrie aller Stufen, die Lenkerbreite beim Einschlagen, Bodenkontakt, Lackwechsel, Lichtanker und Pedalwege. [Die Reifenprobe](../tests/cycles_clearance.lua) tastet das Reifenprofil an 96 Umfangspositionen ab und prüft das Vorderrad bei 21 Lenkwinkeln gegen die Rahmenrohre.

[Der unsichtbare Grafiktest](../tests/cycles_graphics.lua) erzeugt je Modell sechs Ansichten unter `build/cycles-*.png`. Er lässt sich als `require("tests.cycles_graphics")` im Modus `check3d` aufrufen. Das optionale dritte Argument wählt einen Modellschlüssel aus. Der Test zeichnet die Fahrzeuge ohne Spielfigur und verwendet für den Schatten die mittlere Detailstufe.
