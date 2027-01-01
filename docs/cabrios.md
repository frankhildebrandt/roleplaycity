# Cabrios in Lindenholm

Der **Sielbrand** ist ein tiefer Sportroadster mit schmalen Lichtkanten,
Haubenschlitzen, Schalensitzen und zwei Überrollbügeln. Beim **Strandhafer**
ziehen sich die hellen Zierleisten über die gewölbten Kotflügel. Ovale
Leuchten, umlaufende Chromstoßfänger und ein Radio mit Senderskala prägen
das Küstencabrio. Der Sielbrand trägt das Zeichen von Sielwerk, der Strandhafer das
der Reetwerft, siehe [Autohersteller](reklame.md#autohersteller). Beide Modelle
entstehen vollständig aus Lua-Geometrie.

## Das Verdeck

Die [Dachmechanik](../games/linden/vehicles/convertibles/roof.lua) bekommt
den linearen Fortschritt einer dreisekündigen Bewegung. Bei `t = 0` sitzt die
Dachhaut am Windschutzscheibenrahmen. Der hintere Bügel schwenkt nach hinten
und führt die Dachhaut über die Kopfstützen. Im letzten Teil der Bewegung
sinkt das Paket mit der Ablage um 15,7 cm ins Heck. Bei `t = 1` ist das
Verdeck verstaut. Für den Rückweg läuft derselbe Wert abwärts.

| Modell | Länge × Breite mit Spiegeln | Höhe geschlossen | Platz nach oben beim Öffnen, ab Boden |
| --- | --- | --- | --- |
| Sielbrand | 4,12 × 2,14 m | 1,53 m | 1,88 m |
| Strandhafer | 4,48 × 2,12 m | 1,61 m | 2,11 m |

Die Höhen gelten auf ebener Straße. Die Kollisionshöhe `height` beschreibt
den geschlossenen Wagen. Dachaufbauten können den Schwenkweg versperren.

## Modell und Anbauteile

`require("games.linden.vehicles.convertibles")` liefert die Modelle
[`roadster`](../games/linden/vehicles/convertibles/roadster.lua) und
[`cabrio`](../games/linden/vehicles/convertibles/cabrio.lua).
Alle Maße sind in Metern. Vorne liegt bei negativem Z. Die Radmitten liegen
bei `±track, radius, ±axle`. `seatY` verschiebt die ganze Figur.

- `spec.build(g, level, paint, accent)` baut Karosserie, Leuchten, Spiegel,
  Sitze und Armaturenbrett. Direkt danach glättet der Fahrzeugrenderer mit
  `g:smooth(spec.smooth)` die gemeinsamen Kanten. Die Winkelgrenzen betragen
  33° beim Sielbrand und 42° beim Strandhafer. Räder, Lenkrad, Anzeigen,
  Kennzeichen und aktive Lichtquellen kommen aus der gemeinsamen Darstellung.
- `spec.decal(g, level, colour)` setzt den optionalen Akzent am Schweller.
  Für Folien und Kennungen bleiben die zwölf Zentimeter um `stripeY` frei.
- `spec.roof(renderer, cache, car, pitch, roll, level, t, paint, accent)`
  nutzt einen Cache je Modell, Farbkombination und Detailstufe. Nur beim
  ersten Aufruf werden die Dachsegmente erzeugt, geglättet und hochgeladen.
  Danach ändern sich allein ihre Position und Drehung. In der Fernansicht
  verdeckt das feste Heck die Ablage, die beiden Gelenkteile bewegen sich weiter.

| Dreiecke für Karosserie und Dach | Nah | Mittel und Schatten | Fern |
| --- | ---: | ---: | ---: |
| Sielbrand | 5 274 | 1 282 | 236 |
| Strandhafer | 5 932 | 1 414 | 236 |

## Prüfen

`luajit tests/convertibles.lua` prüft die Montageflächen, freie Sicht von
beiden Sitzen, Reifenabstände, Rundungen, Dreieckszahlen und die Verbindung
der beiden Dachgelenke beim Öffnen und Schließen auf geneigtem Untergrund.

Der [Grafiktest](../tests/convertibles_graphics.lua) läuft mit dem
`check3d`-Eintrag `convertibles` im unsichtbaren Fenster. Die Aufrufe
`./build/roleplaycity check3d convertibles 0 decal`, `check3d convertibles 1`
und `check3d convertibles 2` zeigen die drei Stufen mit Standardrädern und
neutralen Kennzeichen. Die Bilder unter `build/` zeigen unter anderem
Cockpit, Dachbewegung, Seitenlicht und die Silhouette aus der Entfernung.
