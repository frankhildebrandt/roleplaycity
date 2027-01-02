# Gärten und Garagen auf Lindenholm

Im Kapitänshof am Oststrand führt der Klinkerweg zwischen einer niedrigen Mauer,
zwei Vorgärten und einer Birke zum Speicher. In der Altstadt stehen Linden an
den breiteren Straßen und kleine Pflanzbeete zwischen den Hintertüren. Am
Nordkap schützen längere Hecken die Höfe. Am Tannenpass folgen kurze Holzriegel
der Böschung. Die Zugänge vom Reisepunkt zu den Berghäusern bleiben offen.

## Standorte und Durchgänge

Die [Altstadt](../games/linden/island/gardens/town.lua), ihre
[Hinterhöfe](../games/linden/island/gardens/courts.lua), die
[Küste](../games/linden/island/gardens/coast.lua) und das
[Inselinnere](../games/linden/island/gardens/country.lua) haben eigene
Standortlisten. Die 193 zusätzlichen Laubbäume umfassen 123 im Stadtgebiet
zwischen −260 und +260 m auf beiden Achsen. Baumscheiben mit Gitter oder
bepflanztem Rand bleiben begehbar. Der Stamm hat einen eigenen Kollisionskörper.

| Einfassung | Abschnitte |
| --- | ---: |
| Geschnittene Hecken | 122 |
| Rosenhecken | 87 |
| Klinkerbeete | 34 |
| Niedrige Mauern mit Pfeilern | 98 |
| Lattenzäune | 71 |
| Holzzäune mit Querriegeln | 47 |

Im [Grundstücksplan](../games/linden/island/gardens/plan.lua) bezeichnet
`front(x, z, setback, left, right, turn)` das Haus an X/Z. Der Abstand zur
Tormitte zählt ab der Hausmitte. Das Vorzeichen von `turn` bestimmt die Seite
für den abknickenden Zaun, sein Betrag die Länge in Metern. Die 124 Gartentore
liegen auf der jeweiligen Türachse. Ihre beiden Flügel stehen nach innen und
lassen 2,40 m frei. Die sechs [Hoftore](../games/linden/island/gardens/edges.lua)
haben 5,02 m lichte Weite. Alle Flügel bleiben offen.

## Parken

An 29 Standorten stehen 21 Einzelgaragen und acht Garagenzeilen. Die 32 offenen
Boxen und acht markierten Außenplätze sind befahrbar. Acht weitere Boxen haben
dauerhaft geschlossene Tore. 20 der offenen Boxen [vermietet die Stadt](lager.md).
Ihre Tore bewegen sich.

Der [Garagenplan](../games/linden/island/gardens/garages.lua) beginnt jede
Zeile in der Mitte der ersten Schwelle. Die lokale Z-Achse zeigt zur Straße.
Der Abstand der Boxen beträgt 4,20 m, die Tiefe 6,50 m. Die Einfahrt unter dem
Sturz ist mindestens 2,39 m hoch. Die [Zufahrten](../games/linden/scenery/gardens/drive.lua)
reichen je nach Lage 3,38 bis 8,88 m bis zum Gehweg oder Fahrbahnrand.
An 13 Standorten senkt der Straßenplan den Bord über die ganze Einfahrt ab.
Dafür liest er nur die Garagendaten. Die [Fundamente](../games/linden/island/gardens/yards.lua)
und die Höhen der Zufahrten folgen erst danach aus dem Gelände.

## Lokal prüfen

Nach dem Bauen im Ressourcenverzeichnis ausführen.

```sh
./build-public/roleplaycity test gardens
./build-public/roleplaycity test gardens fleet
./build-public/roleplaycity test gardens cost
./build-public/roleplaycity check3d gardens build/gaerten
./build-public/roleplaycity check3d gardens build/gaerten kapitaenshof
```

Der [Abstandstest](../tests/gardens/clearance.lua) prüft Wege einschließlich
ihrer Einfassungen, Straßen, Fahrzeugplätze, Sitzplätze, Türen und Objekte.
Um jeden der sieben Tankstellenmittelpunkte bleiben mindestens 25 m bis zum
nächsten neuen Grundstück einschließlich seiner Zufahrt frei. Der
[Zugangstest](../tests/gardens/access.lua) prüft 1 653 Türvorbereiche, drei
Gehlinien pro Tor, vier Landmarkenzugänge und die Motelzufahrt. An 84
[Kreuzungen und Einmündungen](../tests/gardens/junctions.lua) werden Sichtlinien
zwischen den je zehn Meter entfernten Zufahrten geprüft.

Der [Fahrtest](../tests/gardens/driving.lua) belegt freie Nachbarplätze mit
Pickups. Er fährt mit Stadtwagen und Pickup aus beiden Straßenrichtungen auf
den Zielplatz. Der Fahrer steigt an seiner Tür aus, geht zur Straße, kehrt
zurück und parkt rückwärts aus. Das ergibt 160 Fahrten.
Mit `fleet` laufen alle neun Pkw-Modelle und damit 720 Fahrten. Lkw und Bus
sind für diese Garagen zu groß.

Der [Geometrietest](../tests/gardens/geometry.lua) misst Kronen samt Windreserve
und zählt Dreiecke und Kacheln in drei Detailstufen. Mit `cost` baut er die
146 Kacheln der Nahansicht abwechselnd mit und ohne die sechs zwischengespeicherten
Blattgruppen auf. Er meldet den Median aus jeweils neun vollständigen Durchläufen
und prüft dabei die gleiche Dreieckszahl.

Der [Bildtest](../tests/gardens_graphics.lua) rendert 20 feste Blickwinkel im
verdeckten Fenster. Für einen direkten Vergleich beide Kartenstände jeweils
mit derselben Testdatei, denselben Wegen und Höhen in eigene Ordner rendern.
`kapitaenshof` blickt von X/Z = 3189,7/−2064 nach Osten. `hinterhof`,
`rosenhof`, `holzgarage`, `westermarsch` und `abend` zeigen weitere Beispiele.
In `eingeparkt` prüft der Test die sichtbare Bildänderung für Pickup und
Stadtwagen einzeln. Dazu versetzt er die Fahrzeuge nur in der lokalen Testwelt.
