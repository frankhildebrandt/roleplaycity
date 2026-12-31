# Fünf Treffpunkte im südlichen Weideland

Die [Reiseziele](../games/linden/places/marsh.lua) geben die Blickrichtung in Radiant an. In den [Ortsmodulen](../games/linden/places/marsh) liegt der Ursprung am Ankunftspunkt. Wer von dort geradeaus läuft, geht in Richtung des lokalen −Z.

| Ort | ID | Sitzplätze | Wege und Spielideen |
| --- | --- | ---: | --- |
| Hof Windhuf | `windhuf` | 8 | Durch die Stallgasse zu fünf Boxen und zur Sattelkammer. Der Zugang zur Koppel liegt rechts vor dem Stall. |
| Goldrenette | `renette` | 6 | Unter den Apfelbäumen Erntekisten abholen, am Pressplatz die Lieferung annehmen und durch den Seitendurchgang in den Hofladen gehen. |
| Farbenrain | `farbenrain` | 6 | Zwischen den Blumenreihen Sträuße zusammenstellen, im Gewächshaus binden und am Stand mit der Vertrauenskasse anbieten. |
| Lüttentanz | `luettentanz` | 12 | Auf der Bühne proben, auf der Diele tanzen oder eine der drei Buden durch den hinteren Zugang übernehmen. |
| Klinkensiel | `klinkensiel` | 6 | Vom Sielpfad durchs Pumpenhaus gehen, auf dem Steg beide Pegel vergleichen und auf der Bank die Wache ablösen. |

Mit **E** öffnest du die Sattelkammer, setzt dich hin oder stehst auf. Die Außentüren am Laden und am Pumpenhaus öffnen sich beim Herantreten. Pferde, Maschinen, Waren und Kassen sind Requisiten fürs Rollenspiel. Die geschlossenen Sieltore tragen einen begehbaren Übergang. Der [Sielgraben](../games/linden/places/marsh/inlet.lua) verbindet das Binnenbecken über die Schleuse mit der Ostküste.

## Modelle und Prüfungen

Der [Generator](../examples/marsh/build.py) verwendet Python 3.11 oder neuer, NumPy und die [Pakete des Shops](../examples/shop/requirements.txt). Er schreibt drei Detailstufen je Modell und importiert die GLBs samt Kollisionsquadern in den Objektkatalog. Mit `--output build-marsh/objects` lässt sich der Import getrennt prüfen. Der Generator akzeptiert einzelne Namen mit und ohne das gemeinsame Präfix `marsch_`.

| Bereich | Modellnamen ohne Präfix |
| --- | --- |
| Reiterhof | `windhuf`, `stall`, `box`, `kammer`, `sattel`, `zaumzeug`, `koppel`, `sprung`, `heu`, `fuchs`, `trog` |
| Mosterei | `renette`, `kelterei`, `laden`, `presse`, `lesekiste`, `fass` |
| Blumenfeld | `farbenrain`, `glashaus`, `hofkasse`, `mohn`, `malven`, `sonnen` |
| Festwiese | `luettentanz`, `buehne`, `tanzdiele`, `festmast`, `bude`, `wurf`, `dosen`, `waffeln`, `eisen`, `schank` |
| Schleuse | `klinkensiel`, `pumpenhaus`, `pumpe`, `sieltor`, `steg`, `kaimauer`, `pegel` |

In den fünf Boxen von Windhuf zeigen die Torbretter Abrieb am Riegel und auf Hufhöhe. Im 1,431 m breiten Durchgang sinkt das Stroh von 13 auf 3 mm über dem Stallboden ab. Die einzelnen Halme und der blanke Griff gehören zur Nahansicht. Die Bewegungsfläche bleibt frei.

In Klinkensiel liegen die Ursprünge von Steg, Pegeln, beiden Toren und den zehn Mauersegmenten 1,55 m über dem ruhigen Wasser. Die [Oberflächen](../examples/marsh/finishes.py) legen diesen Pegel genau zwischen die beiden mittleren Texturzeilen. Die Algen steigen unterschiedlich weit darüber. Der [GLB-Test](../examples/marsh/test_waterline.py) schneidet die Dreiecke von Torblech, Rippen, Klinker und Pfählen mit der Ebene bei lokal y = −1,55 m und prüft dort den Farbwechsel in allen drei Detailstufen. Box, Tor und Kaimauer benötigen jeweils drei Materialgruppen pro Stufe.

```sh
python3 -B examples/marsh/build.py
python3 -B examples/marsh/test_waterline.py
LUA_PATH='./?.lua;./?/init.lua;;' luajit tests/run.lua test marsh
./build-marsh/roleplaycity test marsh
./build-marsh/roleplaycity check3d marsh build-marsh/views
```

Der [Spieltest](../tests/marsh.lua) prüft die Ankunft bei voller Spielerzahl, die Grundflächen, 41 Lichtquellen und die Modelle. Er läuft [Wege und Eingänge](../tests/marsh_routes.lua) mit dem Spielerradius ab und prüft [Erreichbarkeit, Belegung und Aufstehen](../tests/marsh_seats.lua) für alle 38 Plätze. Der [Grafiktest](../tests/marsh_graphics.lua) rendert 41 Ansichten im versteckten Spielfenster und meldet die tatsächlich gezeichneten Objektinstanzen, Materialgruppen, Dreiecke und Detailstufen. Ein letztes Argument wie `windhuf` oder `klinkensiel-pegel` beschränkt den Lauf auf einen Ort oder ein Bild.
