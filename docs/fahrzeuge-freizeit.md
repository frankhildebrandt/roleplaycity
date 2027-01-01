# Freizeitfahrzeuge auf Lindenholm

Alle drei Wagen verwenden die [gemeinsame Fahrzeugsteuerung](autos.md). Die Karosserien entstehen direkt aus Lua-Geometrie. Hersteller und Modelle sind für Lindenholm entworfen, ihre [Zeichen](reklame.md#autohersteller) sitzen an Bug, Heck und Serienfelge.

| Modell | Bauform | Erkennbar an |
| --- | --- | --- |
| [Kliffwerk Skar](../games/linden/vehicles/utility/suv.lua) | SUV | Steiles Heck, langes Fensterband, dunkles Dach mit Reling, eckige Lampen in einer breiten Maske und Kunststoff um Radläufe und Schweller |
| [Riffwerft Kapp](../games/linden/vehicles/utility/pickup.lua) | Pick-up | Kurze Zweierkabine, Ansaugschnorchel, Trittbretter und offene Ladefläche mit Schutzbügel, Zurrösen und Radhausabdeckungen |
| [Sielwerk Tide](../games/linden/vehicles/utility/minivan.lua) | Minivan | Kurze, geneigte Front, langes Fensterband, zwei Schiebetürfugen mit Führungsschienen und drei Sitzreihen |

Die Spielfigur sitzt links vorn. Die übrigen Sitze, die Schiebetüren und die Ladefläche gehören zur festen Ausstattung. Die Modelle selbst verwalten weder Mitfahrer noch Fracht.

## Geometrie und Lackierung

Der Skar entsteht im [Karosseriebau](karosserie.md) aus seiner eigenen [Modelldatei](../games/linden/vehicles/coachwork/models/skar.lua). Die Angaben zu Profilen, Radläufen und Glättung gelten für Kapp und Tide.

Das [Modul](../games/linden/vehicles/utility/init.lua) liefert die Einträge `suv`, `pickup` und `minivan`. Haupt- und Akzentfarbe lassen sich für jeden Aufbau einzeln wählen. Die Vorgaben `paint` und `accent` im Modell bleiben dabei erhalten.

```lua
local car = require("games.linden.vehicles.utility").minivan
local g = Geometry.new()
car.build(g, 0, 0x345863, 0xf2e5c4)
g:smooth(car.smooth)
```

Der Ursprung liegt auf der Fahrbahn zwischen den Achsen. Die Front zeigt nach −Z, +X nach rechts und +Y nach oben. Alle Maße sind in Metern angegeben. Die Kollisionsbreite schließt die Spiegel ein.

| Eintrag | Länge × Breite × Höhe | Radstand | Spurweite | Reifenradius |
| --- | --- | --- | --- | --- |
| `suv` | 4,72 × 2,24 × 1,86 | 2,86 | 1,68 | 0,386 |
| `pickup` | 5,38 × 2,34 × 1,98 | 3,30 | 1,79 | 0,425 |
| `minivan` | 5,02 × 2,24 × 1,86 | 3,08 | 1,66 | 0,355 |

- Die Radmitten liegen bei `(±track, radius, ±axle)`. Die Radläufe sind ausgeschnitten und innen verkleidet. Beim Kapp folgt auch der Ladeboden den hinteren Radkästen.
- Der Renderer ergänzt Räder, Lenkrad, Rundinstrumente, Zeiger, Kennzeichen und aktive Lichtflächen. Der Versatz `seatY` hebt die gesamte Fahrerpose an. Die festen Linsen enden bei `lightZ` und `tailZ`. Die Kennzeichen liegen vor den ebenen Flächen bei `frontZ` und `rearZ` auf Höhe `plateY`.
- Die waagerechte Dachfläche für Aufbauten hat ihre Mitte bei `(0, roofY, roofZ)`. Seitenfolien bis 12 cm Höhe sitzen bei `(±stripeX, stripeY, stripeZ)` und nutzen die Gesamtlänge `stripeLength`. Ein Versatz von 5 mm nach außen hält die Folie vor den Türfugen.

Die [Karosserieprofile](../games/linden/vehicles/utility/profiles.lua) folgen an den Ecken denselben Viertelkreisen wie die Kotflügel und Leuchten. Die Dachbögen haben einen elliptischen Querschnitt. Im Nahbereich bestehen die Radläufe aus 18 Bogenabschnitten beim Kapp und 24 beim Tide. Im mittleren Bereich bleiben zehn, in der Ferne sechs.

Der Renderer glättet die Vertex-Normalen direkt nach dem Aufbau der Karosserie. Die Winkelgrenze `smooth` liegt beim Tide bei 42°. Die niedrigere Grenze von 26° lässt am Kapp die kräftigen Kanten der Ladebordwand und der Front stehen.

## Prüfung

`luajit tests/utility.lua` prüft die [Geometrie](../tests/utility_probe.lua), die [Rundungen](../tests/utility_curves.lua), die Montageflächen, die Sicht am Fahrersitz und die [Reifenfreiheit](../tests/utility_wells.lua) mit einem Zentimeter Reserve. Die Nahstufe durchläuft 21 Lenkeinstellungen. Auch die offene Ladefläche und die Sitzreihen des Minivans werden abgetastet.

Die Tabelle zeigt die Dreiecke aus `car.build` ohne die zentral montierten Teile. Die mittlere Stufe dient auch dem Schattenwurf. Erst die Fernstufe ersetzt die offenen Fenster durch getönte Flächen.

| Modell | Nah (0) | Mittel (1) | Fern (2) |
| --- | ---: | ---: | ---: |
| Kapp | 3.862 | 1.278 | 238 |
| Tide | 5.552 | 1.338 | 258 |
