# Gängeviertel

Vom Torbogen führen zwei Gassen um das Fachwerkhaus mit dem Wegweiser. Links geht es unter der Wäsche in den **Seilerhof**, rechts am Schlot vorbei in den **Zinkhof**. Zwei weitere Durchgänge beginnen an der Straße. Zwischen den Höfen kannst du vor der Remise hindurchgehen oder den längeren Weg hinter der Remise nehmen.

| Adresse | Spielbare Räume |
| --- | --- |
| Hof 1, Nr. 3 | Alte Seilerei „Zum letzten Knoten“ mit Theke, Stammtisch, WC und separatem Skatzimmer des Knotenklubs |
| Hof 1, Nr. 3a | Einliegerwohnung mit eigenem Eingang in der Seitengasse, Wohnküche, Schlafkammer und Duschbad |
| Hof 2, Nr. 8 | Blechwerk mit Spindelpresse, Walze, Werkbank, WC und Nietenzimmer mit Seekarte und Geschäftsbuch |
| Hof 2, Nr. 7 | Saniertes Wohnhaus am Hofbaum mit Wohnzimmer, Essplatz, Küche, Schlafzimmer und Duschbad |

Die vier Außentüren öffnen sich beim Herantreten. Mit **E** bedienst du die acht Schiebetüren, setzt dich, legst dich hin oder stehst wieder auf. Es gibt 29 Plätze einschließlich vier Plätzen auf den Hofbänken und vier WC-Sitzen. Beide Treffpunkte sind frei zugänglich. Karten, Werkstatt und Requisiten dienen dem Rollenspiel. Sie starten keine Aufgaben oder Delikte. Im Zinkhof steht Hinnerk Blech und [knackt Handschellen](polizeiarbeit.md#festnehmen). Alle spielbaren Flächen liegen im Erdgeschoss. Kontore, Nachbarhäuser, Remisen und Dachgeschosse sind Kulisse.

## Einbau

Das [Platzierungsmodul](../games/linden/placements/gaengeviertel/init.lua) übernimmt `objects, origin` für die Venue-ID `gaengeviertel`. Es gibt die Lichtfunktion von `Lamps.all` mit 47 Quellen zurück, davon 25 außen. [doors.lua](../games/linden/placements/gaengeviertel/doors.lua) liefert in `entrances` die drei Gebäudeschlüssel für die zentralen Eingangstüren. Die Einliegerwohnung ist der zweite Eingang von `ganghof_seilerei` im Feld `rear`. Die Schiebetüren laufen in Wandtaschen.

Der lokale Ursprung liegt am Tor. Die Straße liegt in Richtung +Z, die Höfe in Richtung −Z. Die gesamte Gruppe reicht in X von −22,74 bis +22,74 m und in Z von −39,79 bis +1,786 m. Ab Z = 2 m bleibt die Ankunft frei. Das Gelände muss eben sein. Bei Y = 0 liegt das Pflaster 12 mm darüber und der Innenboden 24 mm darüber.

| Bett | Modell | Lokales X / Z in m | Drehung | Kissenversatz in X |
| --- | --- | --- | --- | --- |
| Seilerei | `motel_einzelbett` | −11,17 / −29,17 | 0° | 0 m |
| Wohnhaus | `motel_doppelbett` | +3,28 / −37,94 | 0° | ±0,43 m |

Die [Inneneinrichtung](../games/linden/placements/gaengeviertel/homes.lua) setzt beide Betten auf den Innenboden. Kopfteile zeigen nach −Z. Beide Seiten nutzen die reguläre Liegefunktion. Beim Doppelbett bestimmt die Einstiegsseite, welches Kissen die Figur benutzt. Im Doppelbett kann jeweils eine Person liegen.

## Modelle bauen

Der [Generator](../examples/gaengeviertel/build.py) verwendet Python 3.11 oder neuer, NumPy und die [Paketversionen des Shops](../examples/shop/requirements.txt). Er erzeugt alle Grafiken lokal und nutzt den gemeinsamen Restaurant-Export und den Objektimport. Jede Quell-GLB enthält drei Detailstufen und bei festen Bauteilen die Kollisionsquader. Schilder, Wäsche und hoch montierte Leuchten bleiben ohne eigene Hindernisse.

```sh
python3 -B examples/gaengeviertel/build.py --work build-next-gaengeviertel/work
```

Der Aufruf schreibt je ID `model.glb` und `manifest.lua` in den Objektkatalog. Mit `--output build-next-gaengeviertel/objects` lässt sich der Import getrennt prüfen. Für einzelne Modelle gib die vollständigen IDs nach dem Skriptnamen an. Zu allen Namen in der Tabelle gehört das Präfix `ganghof_`.

| Gruppe | Modellnamen |
| --- | --- |
| Spielbare Gebäude | `seilerei`, `blechwerk`, `wohnhaus`, `tuer` |
| Straßenraum | `pflaster`, `torbogen`, `giebel`, `kontor`, `remise`, `schlot` |
| Beschilderung | `quartier`, `wegweiser`, `ausleger`, `seilerschild`, `werkstattschild`, `schilder`, `aushang` |
| Höfe | `hofbaum`, `zaun`, `rosen`, `briefkasten`, `fahrrad`, `ruder`, `waesche`, `lichterkette` |
| Wohnung und Klub | `kochzeile`, `vorhang`, `knotenbrett`, `skat`, `seekarte` |
| Handwerk | `haspel`, `presse`, `werkbank`, `walzbank` |

Die [Hausnummern und Raumschilder](../examples/gaengeviertel/plates.py) teilen eine Textur und den Ursprung des Viertels. Bei Grundrissänderungen müssen ihre Positionen zu [Wandöffnungen](../examples/gaengeviertel/houses.py) und Türblättern passen.

## Lokal prüfen

```sh
./build-public/roleplaycity test gaengeviertel
./build-public/roleplaycity check3d gaengeviertel build-next-gaengeviertel/views
```

Der [Spieltest](../tests/gaengeviertel.lua) prüft die Anreise, durchgehende Wege, Außenwände, Fenster, Möbel, Türbewegungen und Lichtquellen. Mit offenen Türen muss ein Lauf vom Tor jeden freien Punkt des 10-cm-Rasters erreichen. Der Test verwendet den Spielerradius von 32 cm und prüft die Bedienung auf beiden Bettseiten. Kein Platz darf sich von der falschen Seite einer Außenwand anwählen lassen.

Der [Grafiktest](../tests/gaengeviertel_graphics.lua) rendert 35 Ansichten in einem unsichtbaren Fenster, darunter die Höfe bei Tag und Nacht, besetzte Plätze und beide Betten. Er startet keine Audio- oder Netzwerksitzung.
