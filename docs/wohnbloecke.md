# Wohnblöcke in Lindenstadt

Die 38 mehrstöckigen Häuser mit `kind = "block"` sind norddeutsche Mietshäuser der 1950er bis 1970er. Niemand kann sie
betreten, ihre Türen sind Kulisse. Der Baustein liegt in
[buildings/block](../games/linden/scenery/buildings/block). Standorte und Höhen nennt
[buildings.lua](../games/linden/island/buildings.lua).

## Aufbau

- Zur Straße liegt der Hauseingang unter einem Vordach, mit Klingeln, Briefkästen und Licht. Darüber folgt das
  Treppenhaus: Häuser mit Flachdach haben ein hohes Glasband, alle anderen ein Fliesenbild und Fenster auf halber Treppe.
- Zum Hof führt eine zweite Tür. Daneben stehen die Mülltonnen. In der Reihe bei z = −88 liegt diese Seite an der
  Hauptstraße, dort führt der Weg bis zum Gehweg. Wege und Absätze kommen aus [doors.lua](../games/linden/island/alleys/doors.lua).
- Die Wohnungen im Hochparterre haben rundum Fenster, im Sockel liegen Kellerfenster.
- Hecken, Fahrradbügel und Kiesstreifen stehen in der Grundfläche des Hauses. Sie brauchen deshalb keine eigene Kollision.
- Die Mitte der Hofseite bleibt unter 2,40 m frei. Dort liegen an vielen Häusern [Spuren](inselspuren.md).

Der Startwert des Hauses wählt Klinker oder Putz im Erdgeschoss, Fliesen, Türfarbe, Bild, Stützen, Heckenseite und ob ein
Fahrrad am Bügel steht, siehe [design.lua](../games/linden/scenery/buildings/block/design.lua).

## Detailstufen

[openings.lua](../games/linden/scenery/buildings/block/openings.lua) nennt alle Öffnungen für das nahe und das ferne
Modell. So bleiben Fenster, Türen und ihr Licht beim Wechsel an ihrem Platz. Ab Stufe 2 sind sie in eine glatte Wand
geschnitten. Vordach, Lampe, Hecken und Müllplatz bleiben dort als einfache Quader stehen.

Die Lampe unter dem Vordach ist leuchtendes Glas ohne Eintrag in der Lampenliste. Ihr Licht entsteht wie bei
[Leuchtreklame](grafik.md#licht-von-leuchtreklame).

| Dreiecke je Haus, Mittel (Maximum) | Stufe 0 | Stufe 1 | Stufe 2 | Stufe 3 |
| --- | ---: | ---: | ---: | ---: |
| Mit Ladenband bis Januar 2027 | 2.422 (3.514) | 542 (754) | 468 (688) | 468 (688) |
| Heute | 9.598 (13.550) | 2.179 (2.504) | 786 (1.022) | 678 (914) |

Ein Fahrrad kostet in der Nähe allein rund 6.000 Dreiecke. Deshalb steht nur an jedem zweiten Haus eines.

## Prüfen

```sh
./build/roleplaycity test blocks
./build/roleplaycity test facades
./build/roleplaycity check3d wohnblock build/wohnblock
./build/roleplaycity check3d wohnblock build/wohnblock klinik
```

`blocks` prüft, dass nichts über die Grundfläche hinausragt, und begrenzt die Dreiecke je Haus. `facades` prüft die
geschlossene Wand in der Ferne. Die Bildprobe zeigt Eingänge, Höfe und Seiten mittags und nachts.
