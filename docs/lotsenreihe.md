# Lotsenreihe und Zwillingshaus

Auf Lindenholm führen fünf eigene Haustüren in fünf ebenerdige Wohnungen. Von der Straße aus liegt der Zugang zur Lotsenreihe vor der blauen Nummer 3. Am Zwillingshaus kommst du vor der Nummer 7a an. Die Haus- und Gartentüren öffnen sich beim Zugehen. Mit **E** schiebst du die Innentüren auf und zu, setzt dich, legst dich ins Bett oder stehst wieder auf.

| Haus | Breite × Tiefe | Einrichtung und Garten | Plätze |
| --- | --- | --- | ---: |
| 1 Kutter | 8 × 10,6 m | Kleine Kombüse, Musikecke mit Gitarre und Verstärker, Einzelbett, Wäscheleine hinter dem Holzdeck | 9 |
| 3 Boje | 8,8 × 11,6 m | Frühstück am Sprossenfenster, Lesesofa, Doppelbett und ein Hof mit Pflanztisch | 9 |
| 5 Brise | 9,6 × 13,2 m | Schreibplatz unter der Markise, Bücherecke, Gartenausgang an der Wohnküche, Doppelbett | 13 |
| 7a Fjord | 13,8 × 14,6 m | Fischgrätparkett, verglaste Sitzecke, Kücheninsel und Essplatz unter dem Segeldach | 24 |
| 7b Sund | 13,8 × 15,6 m | Musiknische, Schlafzimmer zur Straße, Arbeitszimmer und Gartensalon mit eigener Terrasse | 21 |

Jede Wohnung hat einen Wohnbereich, eine Küche mit Herd, Spüle und Kühlschrank sowie ein eigenes Duschbad mit WC. Jede Doppelhaushälfte hat zusätzlich eine freistehende Wanne sowie zwei Schlafräume, einen mit Doppelbett und einen mit Einzelbett. Die Materialien, Grundrisse und Möbel zeigen die verschiedenen Preissegmente. Die Häuser sind frei zugänglich.

## Einbau und Koordinaten

Das [Platzierungsmodul](../games/linden/placements/lotsenreihe/init.lua) stellt `lotsenreihe(objects, origin)` und `zwillingshaus(objects, origin)` bereit. Beide Funktionen geben die Lichtfunktion von `Lamps.all` zurück. Die Gruppe dreht sich um die Hauptschwelle bei X = 0 und Z = 0. Die Straße liegt in Richtung +Z, die Gärten in Richtung −Z. Das Baugelände ist eben. Der sichtbare Innenboden liegt 12 mm darüber.

| Gruppe | X einschließlich Dekoration | Z einschließlich Dekoration | Lichter, davon außen |
| --- | --- | --- | --- |
| `lotsenreihe` | −12,476 bis +14,076 m | −19,997 bis +1,762 m | 25, davon 6 |
| `zwillingshaus` | −11,930 bis +16,730 m | −22,900 bis +1,762 m | 28, davon 4 |

Die Hausmitten liegen entlang der Straße bei X = −8,4, 0 und 9,2 m beziehungsweise −4,5 und 9,3 m. [Reihenhäuser](../games/linden/placements/lotsenreihe/row.lua), [Doppelhaushälften](../games/linden/placements/lotsenreihe/twins.lua) und [Gärten](../games/linden/placements/lotsenreihe/gardens.lua) verwenden pro Haus die Mitte der vorderen Außenwand als Ursprung. [Home](../games/linden/placements/lotsenreihe/home.lua) legt Geschirr, Kissen, Lampen und andere Aufsätze im lokalen Bezugssystem ihres Möbelstücks ab.

Die Tabelle `entrances` in [doors.lua](../games/linden/placements/lotsenreihe/doors.lua) ordnet jeder Hülle ein vorderes Blatt und einen Gartenausgang zu. Die 1,56 m breiten Haustüren schwenken ins Haus. Die Gartentüren öffnen nach außen. Der Durchgang ist bei den Reihenhäusern 1,30 m und beim Doppelhaus 2,08 m breit. Die zwölf 1,18 m breiten Schiebetüren laufen 1,24 m in die Wand. Änderungen an den Öffnungen brauchen passende Positionen in [houses.py](../examples/lotsenreihe/houses.py) und [doors.lua](../games/linden/placements/lotsenreihe/doors.lua). Die Deckenhalter der Duschstangen gehören zur jeweiligen Hülle.

### Betten

In der Tabelle beziehen sich X, Z und Drehung auf die **gesamte Gruppe**. Die Betten stehen in Originalgröße bei `lift = 0.012`. Das Spiel erkennt sie über [die vorhandenen Bettmodelle](../games/linden/rest/beds.lua). Zu jedem Liegeplatz gehören `motel_kissen` und `motel_zierkissen`. Die zwei Kissen des Doppelbetts teilen eine Belegungs-ID.

| Haus | Modell | X in m | Z in m | Drehung |
| --- | --- | ---: | ---: | ---: |
| Kutter | `motel_einzelbett` | −10,440 | −9,190 | 0° |
| Boje | `motel_doppelbett` | 2,285 | −10,140 | 0° |
| Brise | `motel_doppelbett` | 5,813 | −10,553 | 90° |
| Fjord | `motel_doppelbett` | −8,991 | −13,127 | 0° |
| Fjord | `motel_einzelbett` | 0,887 | −13,110 | 0° |
| Sund | `motel_doppelbett` | 14,768 | −3,121 | −90° |
| Sund | `motel_einzelbett` | 3,853 | −13,693 | 90° |

## 31 Modelle im Objektkatalog

| Bauteil | IDs |
| --- | --- |
| Hüllen | `lotsen_kutter`, `lotsen_boje`, `lotsen_brise`, `lotsen_fjord`, `lotsen_sund` |
| Türen, Hausnummern und Briefkästen | `lotsen_haustuer`, `lotsen_portal`, `lotsen_schiebetuer`, `lotsen_reihenpost`, `lotsen_villenpost` |
| Küche und Bad | `lotsen_kombuese`, `lotsen_einbaukueche`, `lotsen_insel`, `lotsen_wanne` |
| Wohnen | `lotsen_schrank`, `lotsen_buecher`, `lotsen_lowboard`, `lotsen_fernseher`, `lotsen_dreier`, `lotsen_webteppich`, `lotsen_regatta`, `lotsen_pendel` |
| Garten | `lotsen_klinker`, `lotsen_deck`, `lotsen_zaun`, `lotsen_sichtschutz`, `lotsen_rosen`, `lotsen_deckstuhl`, `lotsen_segeldach`, `lotsen_inselrad`, `lotsen_waesche` |

Die Postmodelle teilen jeweils den Ursprung ihrer gesamten Gruppe. Die übrigen Teile haben eigene Drehpunkte. Die Szenen ergänzen sie mit vorhandenem Inventar von Lindenholm.

## Bauen und prüfen

Der [Builder](../examples/lotsenreihe/build.py) braucht Python ab 3.11, NumPy und die Pakete aus [examples/shop/requirements.txt](../examples/shop/requirements.txt). Er erzeugt alle Texturen lokal und verwendet den gemeinsamen Restaurant-Export. Die Quell-GLBs enthalten drei Detailstufen und die Kollisionsquader der festen Teile. Der Import erzeugt pro Modell `model.glb` und `manifest.lua`.

```sh
python3 -B examples/lotsenreihe/build.py --work build-next-lotsenreihe/work
```

Für einen Probeimport ergänze `--output build-next-lotsenreihe/objects`. Einzelne Modell-IDs können direkt nach dem Skriptnamen stehen. Die zwei Tests laufen mit dem gemeinsamen Kennzeichen `lotsenreihe`.

```sh
./build-public/roleplaycity test lotsenreihe
./build-public/roleplaycity check3d lotsenreihe build-next-lotsenreihe/views
```

Der [Spieltest](../tests/lotsenreihe.lua) prüft beide Anreiseplätze, geschlossene Außenwände und Fensterbrüstungen, Lichtquellen, Ausstattung sowie alle zehn Außen- und zwölf Innentüren. Bei geöffneten Türen muss jedes freie Innenfeld im 10-cm-Raster vom eigenen Vorgarten aus erreichbar sein. An allen 76 Sitzplätzen und sieben Betten prüft der Test die Benutzung, Belegung und Rückkehr zum Ausgangspunkt.

Der [Grafiktest](../tests/lotsenreihe_graphics.lua) rendert 37 Ansichten aus Spielerhöhe in einem unsichtbaren Fenster. Die Aufnahmen zeigen die Fassaden bei Tag und Nacht, alle Wohnungen und Höfe, belegte Sitzmöbel und ein belegtes Doppelbett. Der Test öffnet keine Netzwerk- oder Audiositzung. Ohne Zielpfad schreibt er nach `build/lotsenreihe`.
