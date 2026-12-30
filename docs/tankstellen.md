# Fjordfunke auf Lindenholm

Auf der [Inselkarte](insel.md) markiert eine goldene Zapfsäule mit türkisfarbenem
Schlauch die Stationen. Ab dreifachem Zoom erscheint der Standortname, wenn
genug Platz bleibt. Die Karte hält Schnellreiseziele und die eigene Position
frei. Die Stationen sind Wegmarken zum Anfahren.

Fahre an einem Ende des Vorplatzes ein und stelle das Fahrzeug vollständig
zwischen die weißen Seitenlinien und die farbigen Querlinien. Beide
Fahrtrichtungen sind möglich. Auf der anderen Seite kannst du vorwärts
ausfahren. Jede Bucht ist 4,60 m breit und 12 m lang. Unter dem Dach bleiben
4,40 m Höhe frei.

| Spur | Erkennbar an | Angebot |
| --- | --- | --- |
| 1 · Tanken | Orange, zwei Zapfsäulen mit Pistolen | Super 95 für 175 ct/l, Diesel für 161 ct/l |
| 2 · Laden | Türkis, zwei Lader mit Spitzbogen und Blitz | Strom für 49 ct/kWh |
| 3 · Service | Korallenrot, Luft und Wasser, Reifen am Tor | Werkstattbereich unter dem Vordach |

Der Werkstattbereich liegt vor dem geschlossenen Rolltor. Auch mit Bus oder
Lkw hast du hier Platz zum Aussteigen.

## Bezahlen und Pannenhilfe

Drücke **F** auf dem Fahrersitz im Stand. Links wählst du Bargeld, rechts dein
Konto. Mit einem Klick auf **Bezahlen** oder mit **Eingabe** bestätigst du
den angezeigten Spielgeldbetrag. **F** oder **Esc** schließt die Kasse.
Außerhalb einer Station zeigt F bei einem fahrbereiten Fahrzeug die nächste
Station mit Luftlinie an. **Tab** öffnet die Karte.

Die passende Spur füllt Tank oder Akku auf. Abgerechnet wird auf Grundlage
des Füllstands in Tausendsteln der Kapazität, auf Cent gerundet. Ein Promille
Toleranz vermeidet eine neue Rechnung für die ersten Sekunden im Leerlauf.
Für die Reparatur gelten 12,50 EUR Grundpreis plus 0,12 EUR je Kilogramm
Fahrzeugmasse multipliziert mit dem Schadensanteil.

Bei einem schweren Unfall steht das Fahrzeug bis zur Pannenhilfe. **F**
bietet vor Ort die Reparatur für den angezeigten Preis zuzüglich 85 EUR
Anfahrt an. Bei leerem Tank oder Akku bringt die Pannenhilfe 15 % der
Kapazität zum regulären Preis mit. Teilbeschädigungen bleiben bei reiner
Energielieferung erhalten. Wer mit leerem Tank bereits an der passenden
Säule steht und keinen Totalschaden hat, füllt dort direkt auf.

Die Probefahrt selbst ist kostenlos. Schäden und Füllstand bleiben beim
Fahrzeug, auch beim Fahrerwechsel. Beim Neustart der Welt startet die
Testflotte wieder in ihren Buchten. Die Bezahlung wird mit dem
Charakter gespeichert. Der Server prüft Platz, Fahrersitz, Preis und Saldo
beim Bestätigen und ändert den Wagen erst nach erfolgreicher Buchung.

## Standorte und Haltepunkte

Die Koordinaten geben jeweils die Mitte der Bucht als **X, Z** in Metern an.
Von der Fahrbahn aus liegt Spur 1 vorn, Spur 3 am weitesten hinten.

| Station | Straße | ID | Tanken | Laden | Service |
| --- | --- | --- | --- | --- | --- |
| Nordwall | Stadtring West am Mühlenweg | `fjord_nordwall` | −90, −264 | −84, −264 | −78, −264 |
| Westbogen | Westbogen westlich von Baudi | `fjord_westbogen` | −346, −6 | −346, −12 | −346, −18 |
| Südhafen | Deichstraße vor dem Fährkai | `fjord_suedhafen` | 438, 3284 | 444, 3284 | 450, 3284 |
| Kammstraße | Abzweig Hochwald an der Kapstraße | `fjord_kamm` | −1482, −5190 | −1476, −5190 | −1470, −5190 |
| Tannengrund | Alte Forststraße südlich der Siedlung | `fjord_forst` | −2882, −2512 | −2876, −2512 | −2870, −2512 |
| Silbersee | Seestraße am Tannenpass | `fjord_silbersee` | 510, −2868 | 510, −2874 | 510, −2880 |
| Oststrand | Seestraße westlich des Motels | `fjord_oststrand` | 2960, −2108 | 2960, −2114 | 2960, −2120 |

## Marke und Außenwerbung

Fjordfunke ist eine fiktive Marke für Lindenholm. Zwei türkisfarbene
Landspitzen umschließen einen bernsteinfarbenen Blitz. Das Zeichen sitzt am
gefalteten Dach, an den Geräten, und am Preismast. Der
8,60 m hohe Mast zeigt auf beiden Seiten die drei Preise als Leuchtziffern.
Abends beleuchten sechs Deckenleuchten die Spuren und zwei weitere Leuchten
die Pflanzkästen am Mast.

An jeder Werkstatt hängt an einer der beiden Stirnseiten ein einzelnes
[Plakat](../games/linden/scenery/stations/posters.lua) unter dem Standortnamen.
Die gegenüberliegende Wand bleibt bis auf den Stationsnamen frei. Die
[Übersicht der Inselmarken](reklame.md#aushang) zeigt alle Motive,
Standorte und Farben. Die eigene Zeichnung jedes Plakats wird als Teil des
Spiels ausgeliefert.

## Anschluss an die Spielregeln

Das [Stationsmodul](../games/linden/island/stations.lua) liefert den Inselplan
und die Preise. `Atlas.stations` verweist auf dieselbe Liste wie `Stations.list`.
Die Koordinaten `site.x` und `site.z` bezeichnen die Tankbucht. Unter
`site.bays.fuel`, `site.bays.electric` und `site.bays.service` stehen die
jeweiligen Ziele mit `x`, `z` und `yaw` im Bogenmaß.

- `Stations.closest(x, z)` gibt die nächste Station und die Luftlinie zur
  Tankbucht in Metern zurück.
- `Stations.nearest(car)` gibt beim Stillstand die Station und den Spurtyp
  `fuel`, `electric` oder `service` zurück. Bei Bewegung oder außerhalb der
  Bucht kommt `nil` zurück. Für Fahrzeuge mit `car.spec` zählt der gesamte
  gedrehte Grundriss. Ohne Maße prüft die Funktion nur den Punkt.
- `Stations.prices` enthält `petrol`, `diesel` und `electric` in ganzen Cent
  pro Liter bzw. Kilowattstunde. Mast und Geräte lesen dieselben Werte.
  Antriebsart, benötigte Menge, Reparaturen und Bezahlung bestimmen die
  Spielregeln getrennt von der Standortprüfung.

Die [Vorplätze](../games/linden/island/forecourts.lua) folgen an der Straße dem
Gelände und laufen zur ebenen Standfläche aus. Die
[Kollisionskörper](../games/linden/island/station_parts.lua) liegen in allen
berührten Weltkacheln. Eine einzelne Kachel zeichnet die
[Station](../games/linden/scenery/stations/init.lua) samt Licht und Schildern.

## Prüfen

```sh
luajit tests/stations.lua
./build/roleplaycity test stations
./build/roleplaycity check3d stations build/tankstellen
./build/roleplaycity check3d stations build/tankstellen abend
```

Der [Fahrtest](../tests/stations_drive.lua) lenkt Pkw, Bus und Lkw aus beiden
Richtungen durch alle 21 Buchten. Er prüft die Radpositionen auf der Zufahrt,
Anhalten, Aussteigen, Wiedereinsteigen und Weiterfahrt. Der
[Standorttest](../tests/stations.lua) kontrolliert alle Fahrzeugmaße, die
Geländehöhen, Fahrbahn, Parkplätze und Kollisionen an Kachelgrenzen.

Der [Bildtest](../tests/stations_graphics.lua) rendert echte Spielkacheln
einschließlich der Anfahrt aus der Stadt, der Nachtbeleuchtung, dreier
Plakatflächen und des Südhafens mit gleichzeitig belegten Spuren. Acht leicht
versetzte Kamerapositionen pro 3D-Ansicht prüfen auf Flimmern. Die Ansicht
`karte` zeigt die beiden Stationen am Stadtrand.

## Klint und die Conway-Tankkarte

Fjordfunke hat in Klint sieben Stationen mit je einer Tank- und einer Ladespur.
Zwei liegen an der Vorfahrt von Ironhook Field und am Eastbank Depot. Die fünf
[Straßenstationen](../games/linden/klint/transit/fuel.lua) haben jeweils zwei
abgesenkte Zufahrten. Hinter der Ladespur steht rechts das Betriebsgebäude mit
separatem Büro und WC.

| Viertel | Zufahrt | Position der Tankspur (X, Z) |
|---|---|---|
| Cinder Works | 1 Civic Avenue | −235, 11954 |
| Press Lane | 9 Blackwater Boulevard | 149, 12050 |
| Gilt Terrace | 23 Chain Street | 571, 11762 |
| Crown Point | 3 Crown Street | 283, 12338 |
| Ashbank | 37 Civic Avenue | 1051, 11954 |

Für den [Conway-Mietwagen](fahrzeuge-touren.md#conway-car-rental-auf-klint) gilt die Tankkarte automatisch an allen passenden Säulen. Stelle den Wagen in die Spur, halte an und drücke **F**. Prüfe den Preis von 0,00 € und bestätige mit **Enter**. Der Luv S tankt Benzin, der Förde Diesel und der Vesper lädt Strom. Reparaturen und Pannenhilfe kosten den regulären Preis.

`./build/roleplaycity test klint` prüft die [Zufahrten und Betriebsräume](../tests/klint_fuel.lua).
`./build/roleplaycity test maintenance` prüft die [Abrechnung mit Tankkarte](../tests/rental_fuel.lua).
