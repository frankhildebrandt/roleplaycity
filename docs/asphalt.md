# Asphalt und Subkultur auf Lindenholm

Die vier Höfe liegen am Osttor. Zum Club führt ein gepflasterter Weg von der Uferallee. Mit **E** setzt du dich und stehst wieder auf. Die Doppeltür am Trafohaus öffnet automatisch. Für die Schiebetür rechts neben der Bühne nutzt du **E** auf beiden Seiten.

| Ort | Ankunft X / Z | Plätze | Spielbereich |
| --- | --- | ---: | --- |
| Gleishaken | 664 / −120 | 9 | Betriebshof mit überdachtem Ring, offener Seilpartie, Boxsäcken, Bänken und Zeitnehmertisch |
| Betonbucht | 972 / 18 | 24 | Zwei gegenüberliegende Rampen, Funbox, Grindstange und drei überdachte Sitzreihen |
| Tiefgang 12 | 1184 / 0 | 4 | Drei Parkbuchten, Fotokreis vor der Hafenwand, Reifensitze und eine 1,44 m tiefe Grube mit Treppe |
| Sprühwerft | 826 / −56 | 7 | Legale Wand mit dem Motiv „Krake / 05“, Farbtisch und begehbares Gerüst an der Übungswand |
| Reststrom | 1836 / −440 | 11 | Alte Trafostation mit Bühne, Tresen, Sitzgruppe und Backstage mit Garderobe, Schminkplatz und Ablaufplan |

Die Kulissen bringen keine Fahrzeuge, Musik, Handelsfunktionen oder eigenen Spielmodi mit. Bei Tiefgang 12 bleibt der Weg von der Straße zur Fotowand für vorhandene Fahrzeuge frei. Die Grube ist zu Fuß über die gelb markierten Stufen zugänglich.

## Einbau

Die [Ankunftsliste](../games/linden/places/asphalt.lua) enthält fünf Einträge mit Blickwinkel im Bogenmaß. Karte und Reiseregister verwenden diese Liste separat. Der [Lageplan](../games/linden/places/asphalt/plan.lua) setzt die Schwelle hinter den Ankunftspunkt, ebnet den Baugrund und definiert das Pflaster. Lokales X wächst nach rechts, die Tiefe von der Straße ins Gelände. Die fünf Gruppen unter [asphalt](../games/linden/places/asphalt/) liegen fest in der Spielwelt. Die einzelnen Modelle bleiben im Objektkatalog verfügbar.

[Die Höhenprofile](../games/linden/places/asphalt/floors.lua) folgen den begehbaren Flächen und Treppen. Bei Maßänderungen müssen Profil, Modell und Kollisionsgrenzen zusammenpassen. Unter der ausgesparten Werkstattplatte wird das sichtbare Gelände abgesenkt. Die Lauffläche in der Grube folgt den Stufen, die Umgebung bleibt auf Plattenhöhe.

## Modelle und Prüfung

Der [Generator](../examples/asphalt/build.py) verwendet NumPy und die [Paketversionen des Shops](../examples/shop/requirements.txt). Er erzeugt alle Motive lokal. Zu jedem Modellnamen in der Tabelle gehört das Präfix `asphalt_`.

| Bereich | Modelle |
| --- | --- |
| Außenlicht | `fluter` |
| Gleishaken | `remise`, `gleishaken`, `ring`, `boxsack`, `gong` |
| Betonbucht | `rollfeld`, `rampe`, `funbox`, `rail`, `tribuene`, `sitzreihe` |
| Tiefgang 12 | `treff`, `fotowand`, `grube`, `schrauberdach`, `werkzeugwagen`, `reifensitz` |
| Sprühwerft | `spruehhof`, `werfttor`, `krake`, `geruest`, `spraydosen`, `farbtisch` |
| Reststrom | `trafohaus`, `trafoturm`, `reststrom`, `plakate`, `kulisse`, `buehne`, `schaltkasten`, `werklicht`, `ablauf` |

```sh
python3 -B examples/asphalt/build.py --output build/asphalt/objects
./build/asphalt/client/roleplaycity test asphalt
./build/asphalt/client/roleplaycity check3d asphalt build/asphalt/views
```

Der erste Aufruf erzeugt die Quell-GLBs unter `build/asphalt/work` und einen getrennten Probeimport. Ohne `--output` schreibt er in `assets/objects`. Einzelne Modelle lassen sich über ihre vollständige ID auswählen. Die beiden Prüfungen verwenden den aus diesem Checkout gebauten Spielclient und die Modelle im Spielkatalog.

Der [Spieltest](../tests/asphalt.lua) prüft 128 simulierte Ankünfte je Ort über die Inselkarte, Straßenanschluss, Beleuchtung und Modellstufen. Die [Routen](../tests/asphalt_routes.lua) prüfen Bewegungen mit 60 Schritten pro Sekunde, beide Clubtüren und den Platzbedarf eines Stadtwagens. Der [Zugangstest](../tests/asphalt_access.lua) erreicht im 10-cm-Raster alle freien Punkte und kontrolliert Hinsetzen, Doppelbelegung und Aufstehen an allen 55 Plätzen.

Der [Grafiktest](../tests/asphalt_graphics.lua) rendert 40 Ansichten mit Gelände, regulärer Sichtweite, Lichtern und Spielfiguren in einem unsichtbaren Fenster. Eine optionale ID hinter dem Ausgabeordner beschränkt den Lauf auf einen Ort, etwa `reststrom`.
