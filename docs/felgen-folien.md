# Felgen, Folien und Dachaufbauten

Auf Lindenholm lassen sich Rad, Türfolie und Einsatzzweck kombinieren. Die
Folie sitzt auf beiden Türen. Bei einem Dienstfahrzeug bleibt die Mitte für
den Schriftzug frei. Die gewählte Folie ersetzt dann die beiden äußeren Muster.

| Dienst | Türen ohne zusätzliche Folie | Festes Dach |
| --- | --- | --- |
| 1 Privat | frei | frei |
| 2 Polizei | POLIZEI, zwei Segel über einer hellen Wasserlinie | blauer Lichtbalken |
| 3 Taxi | TAXI, gelb-schwarze Karos | leuchtendes Schild mit Schrift vorn und hinten |
| 4 Gewerbe | WERKDIENST, orange Warnstreifen | Leiter und verzurrter Werkzeugkoffer |

Cabrios behalten die Türmotive. Ihr bewegliches Verdeck trägt keine Aufbauten.
Alle Motive und Buchstaben entstehen aus eigener Geometrie.

## Auswahl

Die Reihenfolge in [rims.lua](../games/linden/vehicles/custom/rims.lua) und
[wraps.lua](../games/linden/vehicles/custom/wraps.lua) bestimmt die Nummern.
Neue Einträge hinten anfügen, damit die bisherige Auswahl erhalten bleibt.

| Nummern | Rad |
| --- | --- |
| 1–5 | Serienrad, Fünfstern, Doppelklinge, Gabelstern, Wirbel |
| 6–10 | Drahtkreuz, Sonnenstrahl, Turbine, Mondkappe, Weißwand |
| 11–15 | Stahlrad, Rallyekranz, Schwerlast, Geländering, Tiefbett |
| 16–20 | Blitz, Dreiflügel, Krone, Vierblatt, Farbfächer |

Nur das Serienrad trägt auf der Nabe das [Zeichen des Herstellers](reklame.md#autohersteller).

| Nummern | Türfolie |
| --- | --- |
| 1–4 | Ohne, Doppelspur, Startflagge, Fischgrät |
| 5–8 | Brandung, Blitzkante, Eisbruch, Waben |
| 9–12 | Köpergewebe, Sprintkeil, Klangband, Hafensilhouette |
| 13–16 | Sternennacht, Raumwürfel, Flammen, Blattwerk |

## Einbau in ein Fahrzeug

`require("games.linden.vehicles.custom")` liefert die Namenslisten `rims`,
`wraps` und `services` sowie drei Funktionen. Alle schreiben in die übergebene
Geometrie. Der Aufrufer lädt das fertige Netz einmal hoch und kann es
wiederverwenden. Als Farbe dient jeweils der RGB-Wert aus der Palette,
beispielsweise `0x146970` für Petrol.

- `wheel(g, radius, level, rim, colour)` baut ein ganzes Rad um die lokale
  X-Achse. Beide Stirnseiten haben denselben Aufbau. Das Rad ist
  `0.66 * radius` breit und sein Ursprung liegt in der Nabenmitte.
  Für die festen Räder in Stufe 1 und 2 setzt der Aufrufer die lokale
  Verschiebung auf `(±track, radius, ±axle)` und nutzt das Karosserienetz.
  Bei geschlossenen Radhäusern muss die Reifenflanke vor der Seitenwand
  liegen. Ihr Abstand zur Radmitte beträgt in Stufe 1 `0.305 * radius`
  und in Stufe 2 `0.322 * radius`.
- `finish(g, spec, level, wrap, service, colour)` belegt auf beiden Seiten
  ein 12 cm hohes Feld um `(±stripeX, stripeY, stripeZ)` mit der Gesamtlänge
  `stripeLength`. Grund und Muster liegen 4 und 4,9 mm vor der Fläche.
  Bei gewählter Folie zeichnet zusätzlich `spec.decal(g, level, colour)`
  den Schweller, falls das Modell ihn anbietet. Diesen Platz unter dem
  Türfeld freihalten. Dachaufbauten sitzen mittig bei `roofY` und `roofZ`,
  reichen höchstens 20 cm hoch und sind bis zu
  `min(1.16, halfWidth * 1.25)` Meter breit.
- `beacons(g, spec, phase)` liefert für die Polizei nur den leuchtenden
  Einsatz. Phase 1 liegt auf der linken Seite, Phase 2 rechts. Ohne festes
  Dach oder bei anderer Phase bleibt das Netz leer. Der feste Balken ist
  bereits Teil von `finish`. Beide Phasen lassen sich getrennt vorhalten.

| Stufe | Dreiecke pro Rad | Sichtbare Details |
| --- | ---: | --- |
| 0 nah | bis 3.104 | Reifenprofil, Felgenbett, Speichen oder geformte Scheibe, Nabe und bei offenen Rädern Bremsscheibe |
| 1 mittel und Schatten | bis 67 | zwölf Reifenseiten, Felge, Nabe und vereinfachte Öffnungen |
| 2 fern | bis 36 | acht Reifenseiten und farbige Felgenfläche |

Ab Stufe 1 ersetzen breite Farbbänder die kleinen Muster und die Schrift.
Ein einzelner aktiver Blaulichteinsatz hat 24 Dreiecke.

## Prüfung

`luajit tests/custom_wheels.lua` prüft unter anderem die Spiegelung der
Räder, ihre Maße, unterschiedliche Geometrien und die Dreiecksgrenzen.
Für jede Kombination aus Folie, Dienst und Stufe prüft der Test kurze
Cabriotüren, ein schmales Dach und einen langen Kofferaufbau. Er erkennt
überlappende Farben in derselben Ebene.

Nach Registrierung von [custom_wheels_graphics.lua](../tests/custom_wheels_graphics.lua)
im Grafiktest erzeugt `./build/roleplaycity check3d custom_wheels` drei
Bildtafeln unter `build/` mit den Namen `custom-wheels-felgen.png`,
`custom-wheels-folien.png` und `custom-wheels-dienste.png`. Der Test verwendet
ein unsichtbares Fenster und braucht weder Spielstand noch Server.
