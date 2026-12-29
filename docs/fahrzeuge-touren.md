# Luv S, Vesper und Förde auf Lindenholm

Die drei Modelle stammen von zwei fiktiven Inselherstellern. Für alle gilt die [gemeinsame Fahrzeugsteuerung](autos.md). Die Karosserien entstehen aus Lua-Geometrie.

| Modell | Bauform | Erkennungsmerkmale |
| --- | --- | --- |
| Reetwerft Luv S | Sportlicher Kleinwagen | Zwei lange Türen, ansteigende Scheinwerfer, kurzes Kontrastdach mit Spoiler und zwei Endrohre |
| Sielwerk Vesper | Stufenhecklimousine | Gewölbter Dachbogen, flache Heckscheibe, eigener Kofferraumdeckel und durchgehendes Leuchtenband |
| Sielwerk Förde | Großer Kombi | Durchgezogene Schulterkante, hoher Dachabschluss mit Reling, drittes Seitenfenster und Leuchten an den hinteren Dachsäulen |

Der Luv S trägt ein geteiltes Segel. Bei den beiden Sielwerk-Modellen sitzt eine doppelte Schwinge am Kühlergrill und am Heck.

## Maße und Montage

Alle Maße stehen in Metern. Die Länge und Breite sind die vollen Kollisionsmaße einschließlich der Außenspiegel. Der Ursprung liegt auf der Fahrbahn zwischen den Achsen. Die Fahrzeugfront zeigt nach −Z.

| Eintrag | Länge × Breite × Höhe | Radstand | Spurweite | Reifenradius |
| --- | --- | --- | --- | --- |
| `compact` | 3,92 × 2,04 × 1,55 | 2,48 | 1,508 | 0,320 |
| `sedan` | 4,78 × 2,16 × 1,54 | 2,87 | 1,606 | 0,347 |
| `wagon` | 4,98 × 2,20 × 1,70 | 2,96 | 1,648 | 0,360 |

Die [Modellwerte](../games/linden/vehicles/touring/init.lua) legen die Radmitten bei `(±track, radius, ±axle)` fest. Die [Radläufe](../games/linden/vehicles/touring/arch.lua) haben nach innen gezogene Kanten und eine dunkle Verkleidung. Bei allen drei Modellen bleiben zwischen Sitzposition und Trennwand über 1,04 m für das linke Bein.

Der [Innenraum](../games/linden/vehicles/touring/interior.lua) umfasst Vordersitze, Rückbank, Mittelkonsole, Armaturenbrett und Lenksäule. Alle drei Modelle haben [vier nutzbare Sitzplätze](autos.md#zusammen-fahren). Links vorn liegt der Fahrerplatz. Im Luv S teilt sich die Rückbank die Einstiege mit den Vordersitzen. `seatY` verschiebt die gesamte Sitzpose. Die beiden Instrumente sitzen relativ zu `(seatX, seatY, seatZ)` bei `(±0,087, +0,927, −0,612)`. Der gemeinsame Renderer ergänzt die Instrumente mit ihren Zeigern, Lenkrad, Räder, Kennzeichen und aktive Lichtflächen.

| Bauteil | Auflage |
| --- | --- |
| Kennzeichen | Mittig auf Höhe `plateY` bei `frontZ` und `rearZ` |
| Leuchten | Vorn bei `(±lightX, lightY, lightZ)`, hinten bei `(±tailX, tailY, tailZ)` |
| Dachaufbau | Mittig bei `(0, roofY, roofZ)`, beim Förde zwischen den Relingholmen |
| Seitenfolie | Bis 12 cm hoch und `stripeLength` lang, 5 mm vor der Türfläche bei `(±stripeX, stripeY, stripeZ)` |

## Lack und Detailstufen

Für einen einzelnen Aufbau lassen sich Hauptlack und Akzentfarbe überschreiben. Ohne Farbangaben gelten `paint` und `accent` des jeweiligen Modells. Die optionalen Zierstreifen am Schweller lassen die Fläche für die Türbeschriftung frei.

```lua
local car = require("games.linden.vehicles.touring").compact
local g = Geometry.new()
car.build(g, 0, 0xeda839, 0x243037)
g:smooth(car.smooth)
car.decal(g, 0, 0x343b46)
```

Die [Karosserieprofile](../games/linden/vehicles/touring/body.lua) führen die Rundungen von den Kotflügeln über die Front und das Heck. Die Fugen der Motorhaube und des Vesper-Kofferraumdeckels sind in die Fläche eingelassen. Die Glättung folgt direkt auf den Aufbau der Karosserie. Die kleinere Winkelgrenze beim Förde erhält die ausgeprägte Schulterkante.

Die Tabelle zählt nur die Dreiecke aus `build`. In der Nähe bestehen die Radläufe aus 24 Bogenabschnitten. Die mittlere Stufe nutzt neun und dient auch dem Schattenwurf. Der Renderer ergänzt die beweglichen Seitenscheiben in der Nahstufe. In der Ferne bilden getönte Flächen die Fenster nach. Die schmale untere Hülle lässt die Radaußenseiten bis zur Reifenoberkante sichtbar.

| Modell | Glättung | Nah (0) | Mittel (1) | Fern (2) |
| --- | ---: | ---: | ---: | ---: |
| Luv S | 34° | 4.560 | 1.148 | 144 |
| Vesper | 38° | 4.512 | 1.096 | 132 |
| Förde | 26° | 3.668 | 1.176 | 140 |

## Prüfung

`luajit tests/touring.lua` prüft die [Geometrie](../tests/touring_mesh.lua) aller drei Stufen auf gültige Dreiecke, Kollisionsmaße, Radfreiraum und Lackfarben. In der Nahstufe tastet der Test die Hüllkurve des gelenkten Reifens mit 1 cm Reserve ab. Weitere Prüfungen gelten den Rundungen, den Montageflächen, der Trennwand zum Motorraum und den Sichtlinien am Fahrersitz.
