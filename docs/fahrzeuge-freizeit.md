# Freizeitfahrzeuge auf Lindenholm

Alle drei Wagen verwenden die [gemeinsame Fahrzeugsteuerung](autos.md). Die Karosserien entstehen direkt aus Lua-Geometrie. Hersteller und Modelle sind für Lindenholm entworfen, ihre [Zeichen](reklame.md#autohersteller) sitzen an Bug, Heck und Serienfelge.

| Modell | Bauform | Erkennbar an |
| --- | --- | --- |
| [Kliffwerk Skar](../games/linden/vehicles/utility/suv.lua) | SUV | Steiles Heck, langes Fensterband, dunkles Dach mit Reling, eckige Lampen in einer breiten Maske und Kunststoff um Radläufe und Schweller |
| [Riffwerft Kapp](../games/linden/vehicles/utility/pickup.lua) | Pick-up | Kurze Zweierkabine, Chromgrill mit senkrechten Stäben zwischen breiten Lampen, Ansaugschnorchel, Trittbretter und eine abgesetzte Ladefläche mit Bügel, Zurrösen, Radkästen und Heckklappe |
| [Sielwerk Tide](../games/linden/vehicles/utility/minivan.lua) | Minivan | Keilförmige Front, helles Dach, langes Fensterband, schmale Lampenmaske mit Chromlinie, grauer Gürtel, Schiebetüren mit Schienen und drei Sitzreihen |

Die Spielfigur sitzt links vorn. Beim Tide gleiten die hinteren Türen auf. Die Heckklappe des Kapp bleibt zu, sie hat keine eigene Türnummer.

## Geometrie und Lackierung

Alle drei entstehen im [Karosseriebau](karosserie.md) aus eigenen Modelldateien: [skar.lua](../games/linden/vehicles/coachwork/models/skar.lua), [kapp.lua](../games/linden/vehicles/coachwork/models/kapp.lua) und [tide.lua](../games/linden/vehicles/coachwork/models/tide.lua).

Das [Modul](../games/linden/vehicles/utility/init.lua) liefert die Einträge `suv`, `pickup` und `minivan`. Haupt- und Akzentfarbe lassen sich für jeden Aufbau einzeln wählen. Die Vorgaben `paint` und `accent` im Modell bleiben dabei erhalten. Der Kapp hat keine Akzentfarbe, sein Dach folgt dann dem Lack.

```lua
local car = require("games.linden.vehicles.utility").minivan
local g = Geometry.new()
car.build(g, 0, 0x345863, 0xf2e5c4)
```

Der Ursprung liegt auf der Fahrbahn zwischen den Achsen. Die Front zeigt nach −Z, +X nach rechts und +Y nach oben. Alle Maße sind in Metern angegeben. Die Kollisionsbreite schließt die Spiegel ein.

| Eintrag | Länge × Breite × Höhe | Radstand | Spurweite | Reifenradius |
| --- | --- | --- | --- | --- |
| `suv` | 4,72 × 2,24 × 1,86 | 2,86 | 1,68 | 0,386 |
| `pickup` | 5,38 × 2,34 × 1,98 | 3,30 | 1,79 | 0,425 |
| `minivan` | 5,02 × 2,24 × 1,86 | 3,08 | 1,66 | 0,355 |

- Die Radmitten liegen bei `(±track, radius, ±axle)`. Die Radläufe sind ausgeschnitten und innen verkleidet. Beim Kapp folgt auch der Ladeboden den hinteren Radkästen.
- Der Renderer ergänzt Räder, Lenkrad, Rundinstrumente, Zeiger, Kennzeichen und aktive Lichtflächen. Der Versatz `seatY` hebt die gesamte Fahrerpose an. Die festen Linsen enden bei `lightZ` und `tailZ`. Die Kennzeichen liegen vor den ebenen Flächen bei `frontZ` und `rearZ` auf den Höhen `plateY` und `plateRear`.
- Die waagerechte Dachfläche für Aufbauten hat ihre Mitte bei `(0, roofY, roofZ)`. Seitenfolien bis 12 cm Höhe sitzen bei `(±stripeX, stripeY, stripeZ)` und nutzen die Gesamtlänge `stripeLength`. Ein Versatz von 5 mm nach außen hält die Folie vor den Türfugen.

## Prüfung

`./roleplaycity test coachwork` prüft Haut, Montageflächen, Sicht und Reifenfreiheit aller Wagen aus dem Karosseriebau. `luajit tests/utility.lua` tastet die offene Ladefläche, die Klappe, die Sitzreihen des Tide und seine Schiebetüren ab.

Die Tabelle zählt die Dreiecke der Karosserie mit Rohren und Kästen, ohne die zentral montierten Teile. Die Grenzen in `test coachwork` gelten ohne Rohre.

| Modell | Nah (0) | Mittel (1) | Fern (2) |
| --- | ---: | ---: | ---: |
| Skar | 19.084 | 2.342 | 228 |
| Kapp | 18.762 | 2.606 | 236 |
| Tide | 20.674 | 2.382 | 204 |
