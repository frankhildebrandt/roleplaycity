# Speicher 7 am Westhafen

Wähle auf der Inselkarte **Speicher 7** am Fischerweg. Vom Ankunftspunkt sind
es acht Meter bis zur blauen Doppeltür unter dem alten Lastenhaken. Sie öffnet
sich beim Herantreten und schließt hinter dir. Mit **E** bedienst du die Türen
von beiden Seiten, setzt dich hin und stehst wieder auf.

Direkt hinter dem Eingang liegen rechts der Empfang mit dem Tagesplan und
links die Wartebank unter den goldenen Schallplatten. Alle Räume sind ebenerdig.

| Vom Eingang aus | Links | Rechts |
| --- | --- | --- |
| Querflur, zur Straße hin | 01 Leitung und 02 Booking | 03 und 04 Einzel-WCs |
| Querflur, zum Studio hin | 05 Vocalbooth und 06 Regie | 07 Mix und 08 Lager |
| Hinterer Gang | 09 Aufnahme mit Bandaufbau | 10 Video mit Hohlkehle und Schnittplatz |

Der Gang verbindet den Empfang (11) mit der Lounge (12) und ihrer Kaffeeküche.
Durch drei gerahmte Sichtfenster können sich die Leute in Regie, Vocalbooth und
Aufnahme gegenseitig sehen. Brüstungen und Stürze begrenzen die Öffnungen.
Es gibt 21 benutzbare Sitzplätze einschließlich der beiden WCs. Instrumente,
Mikrofone, Kameras und Bildschirme sind Requisiten. Das Studio spielt keine
Musik ab und nimmt weder Ton noch Bild auf.

## Einbau

Die [Inselkarte](../games/linden/island/venues.lua) führt das Ziel als
`speicher` mit Türmitte bei X = −3490, Z = −680 und 180° Drehung.
Der [Builder](../games/linden/placements/speicher/init.lua) erwartet
`(objects, origin)` und liefert die Lichtfunktion für den Standort zurück.
Lokal liegt die Türmitte bei X = 0, Z = 0. Die Hülle reicht einschließlich
Dachüberstand und Lastenhaken bis X = ±12,78 m und von Z = +1,72 bis −21,94 m.
Der Weg entlang X = 0 führt geradeaus durch die Tür bis zum Querflur bei Z = −6 m.

Die [Türdefinition](../games/linden/placements/speicher/doors.lua) liefert
`entrance` für die 2,40 × 2,70 m große Öffnung von `speicher_haus`.
`place` setzt zehn einzeln animierte Schiebetüren mit je 1,27 m Fahrweg in
die Wandtaschen. [Modellplan](../examples/speicher/plan.py) und Türdefinition
verwenden dieselben Maße. Positive Tiefe im Modellplan entspricht negativem
Z im Spiel. Der Dielenboden liegt 12 mm über dem ebenen Gelände.

[Publikumsräume](../games/linden/placements/speicher/public.lua) und
[Produktion](../games/linden/placements/speicher/production.lua) kombinieren
vorhandenes Mobiliar mit den zehn Modellen der [Studioausrüstung](tontechnik.md).
Die [Beleuchtung](../games/linden/placements/speicher/lights.lua) folgt den
montierten Leuchten. Zu den 30 Lichtquellen gehören je vier farbige Strahler
an den Traversen der Aufnahme und des Filmsets.

## Modelle neu bauen

Der [Generator](../examples/speicher/build.py) benötigt Python ab 3.11 mit
NumPy und den Paketen aus [examples/shop/requirements.txt](../examples/shop/requirements.txt).
Er erzeugt Geometrie, Materialfarben, Schriftzüge und Texturen lokal.

| Teil | Objekt-IDs |
| --- | --- |
| Gebäude und Türen | `speicher_haus`, `speicher_ausbau`, `speicher_tuer` |
| Beschriftung und Auszeichnungen | `speicher_schild`, `speicher_schilder`, `speicher_tagesplan`, `speicher_platten` |
| Akustik und Licht | `speicher_absorber`, `speicher_diffusor`, `speicher_lichtsegel`, `speicher_traverse` |
| Aufnahme, Video und Lager | `speicher_teppich`, `speicher_hohlkehle`, `speicher_klappe`, `speicher_case` |
| Arbeitsplätze | `speicher_laptop`, `speicher_dispo`, `speicher_monitor` |

```sh
python3 examples/speicher/build.py --work build-next-speicher/work
```

Jede Quell-GLB im Arbeitsverzeichnis lässt sich in Blender öffnen. Sie enthält
die drei sichtbaren Detailstufen und bei sperrenden Bauteilen die separaten
`COL_`-Knoten. Der Import aktualisiert pro ID `model.glb` und `manifest.lua`
im Objektkatalog. Für einen getrennten Probeimport einzelner Modelle genügt
ein eigener Ausgabeordner.

```sh
python3 examples/speicher/build.py speicher_haus speicher_ausbau --work build-next-speicher/work --output build-next-speicher/objects
```

## Lokal prüfen

```sh
./build-public/roleplaycity test speicher
./build-public/roleplaycity test doors
./build-public/roleplaycity test venues
./build-public/roleplaycity check3d speicher build-next-speicher/views
```

Der [Spieltest](../tests/speicher.lua) läuft vom Ankunftspunkt durch die
automatische Tür, prüft die Sichtfenster und überquert jede Schiebetür.
Er kontrolliert mit Spielerradius auf einem 10-cm-Raster die Erreichbarkeit
der freien Flächen und prüft Sitzen, Belegung und Aufstehen an allen Plätzen.
Der [verdeckte Grafiktest](../tests/speicher_graphics.lua) speichert 21
Ansichten bei Tag und am Abend, darunter die offene Tür und einen Gast am
Regiepult. Ohne Pfadangabe schreibt er nach `build/speicher`. Er startet
weder eine Netzwerksitzung noch Audiogeräte.
