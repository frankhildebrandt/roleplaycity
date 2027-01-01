# Luv S, Vesper und Förde auf Lindenholm

Die drei Modelle stammen von zwei fiktiven Inselherstellern. Für alle gilt die [gemeinsame Fahrzeugsteuerung](autos.md). Alle entstehen im [Karosseriebau](karosserie.md) aus ihren Modelldateien [luv.lua](../games/linden/vehicles/coachwork/models/luv.lua), [vesper.lua](../games/linden/vehicles/coachwork/models/vesper.lua) und [foerde.lua](../games/linden/vehicles/coachwork/models/foerde.lua). Die übrigen Werte stehen in [luv.lua](../games/linden/vehicles/luv.lua) und [sielwerk.lua](../games/linden/vehicles/sielwerk.lua).

| Modell | Bauform | Erkennungsmerkmale |
| --- | --- | --- |
| Reetwerft Luv S | Sportlicher Kleinwagen | Zwei lange Türen, vier runde Lampen in schwarzer Maske, umlaufendes schwarzes Band, Kontrastdach mit Blende über der schrägen Heckscheibe und zwei Endrohre |
| Sielwerk Vesper | Lange Limousine | Durchgehende Schulterlinie von den schmalen Breitbandlampen bis zum roten Leuchtenband, flacher Dachbogen, helle Fensterrahmen, Innenraum mit Leder und Holz. Sie fährt elektrisch und hat keinen Auspuff |
| Sielwerk Förde | Großer Kombi | Gesicht und Schulterlinie der Vesper, lange Dachlinie mit heller Reling, großes drittes Seitenfenster, schräge Heckklappe mit Leuchtenband. Der Diesel hat ein Endrohr rechts |

Der Luv S trägt die Reetgarbe der Reetwerft, Vesper und Förde das Deichsiel von Sielwerk. Alle Zeichen stehen unter [Autohersteller](reklame.md#autohersteller).

## Maße und Montage

Alle Maße stehen in Metern. Die Länge und Breite sind die vollen Kollisionsmaße einschließlich der Außenspiegel. Der Ursprung liegt auf der Fahrbahn zwischen den Achsen. Die Fahrzeugfront zeigt nach −Z.

| Modell | Länge × Breite × Höhe | Radstand | Spurweite | Reifenradius |
| --- | --- | --- | --- | --- |
| Luv S | 3,92 × 2,04 × 1,55 | 2,48 | 1,508 | 0,320 |
| Vesper | 4,78 × 2,16 × 1,54 | 2,87 | 1,606 | 0,347 |
| Förde | 4,98 × 2,20 × 1,70 | 2,96 | 1,648 | 0,360 |

Die Radmitten liegen bei `(±track, radius, ±axle)`. Bei Vesper und Förde bleiben zwischen Sitzposition und Trennwand über 1,04 m für das linke Bein.

Die Fahrerposition liegt links vorn, `seatY` verschiebt die gesamte Sitzpose. Die beiden Instrumente sitzen relativ zu `(seatX, seatY, seatZ)` bei `(±0,087, +0,927, −0,612)`. Der gemeinsame Renderer ergänzt die Instrumente mit ihren Zeigern, Lenkrad, Räder, Kennzeichen und aktive Lichtflächen.

| Bauteil | Auflage |
| --- | --- |
| Kennzeichen | Mittig auf Höhe `plateY` bei `frontZ` und `rearZ` |
| Herstellerzeichen | An den Stellen in `signs`, vorn auf Höhe der Scheinwerfer, hinten auf Höhe der Rückleuchten |
| Leuchten | Vorn bei `(±lightX, lightY, lightZ)`, hinten bei `(±tailX, tailY, tailZ)` |
| Dachaufbau | Mittig bei `(0, roofY, roofZ)`, beim Förde zwischen den Relingholmen |
| Seitenfolie | Bis 12 cm hoch und `stripeLength` lang auf der Türfläche bei `(±stripeX, stripeY, stripeZ)` |

## Lack und Detailstufen

Ohne Farbangaben gilt `paint` des jeweiligen Modells. Eine zweite Farbe bekommt bei Vesper und Förde das Dach, beim Luv S trägt es ab Werk die Farbe aus `accent`.

Die Tabelle zählt die Dreiecke aus `build`, also Karosserie und Innenraum ohne Räder und Instrumente. Die mittlere Stufe dient auch dem Schattenwurf. In der Ferne bilden getönte Flächen die Fenster nach.

| Modell | Nah (0) | Mittel (1) | Fern (2) |
| --- | ---: | ---: | ---: |
| Luv S | 19.092 | 2.280 | 196 |
| Vesper | 19.838 | 2.472 | 204 |
| Förde | 19.838 | 2.466 | 196 |

## Prüfung

`test coachwork` prüft [jede Karosserie](../tests/coachwork.lua) auf geschlossenes Blech, Dreiecke je Stufe, Kollisionsmaße, Radfreiraum bei vollem Lenkeinschlag, Leuchten, Kennzeichen, Montageflächen, Armaturen, Beinraum und die Sicht vom Fahrersitz.

## Conway Car Rental auf Klint

An der öffentlichen Vorfahrt von Ironhook Field öffnest du mit **E** bei Avery Cole die Fahrzeugauswahl. Wechsle die Klasse mit den Pfeiltasten und bestätige mit **Enter**. Das Spiel bucht die Kaution und den ersten Miettag vom Bankkonto ab, sobald eine freie Bucht feststeht. Der Beleg nennt die Nummer der Bucht. Nur du kannst deinen Mietwagen mit **F** übernehmen.

| Modell | Kaution | Je angefangene 24 Stunden | Je Kilometer |
| --- | ---: | ---: | ---: |
| Reetwerft Luv S | 100 € | 25 € | 0,30 € |
| Sielwerk Vesper | 150 € | 40 € | 0,40 € |
| Sielwerk Förde | 200 € | 50 € | 0,50 € |

Die [Mietzeit](../games/linden/klint/rental/tariff.lua) beginnt mit der Übergabe und läuft auch offline. Nach einem Verbindungsabbruch kannst du bei Avery ohne erneute Anzahlung einen Ersatzwagen der gleichen Klasse abholen oder an jeder Station abrechnen. Der Vertrag behält die bisherige Strecke und den Mietbeginn.

Zum Zurückgeben parkst du in der goldenen Markierung und steigst mit **F** aus. Am Flughafen nutzt du eine der drei Buchten und sprichst Avery mit **E** an. An den Automaten in Mist Wharf, Klint Central, Crown Point, Slate Row, Ashbank und Spindle Yard öffnest du mit **E** die Abrechnung. Auf der Karte findest du sie am goldenen Schlüssel. Bestätige die Rückgabe mit **Enter**.

Conway zieht weitere Miettage und die gefahrenen Kilometer von der Kaution ab. Der Kilometerbetrag wird erst für die Gesamtstrecke auf Cent gerundet. Du erhältst den Rest auf dein Bankkonto oder zahlst die Differenz. Bei einem Kleinwagen kosten 12,84 Kilometer am ersten Tag 3,85 € zusätzlich zu den 25 € Tagesmiete. Von 100 € Kaution erhältst du dann 96,15 € zurück.
