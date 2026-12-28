# Möwenhof auf Lindenholm

Hinter dem weißen Lattenzaun mit Strandrosen liegt das Vorderhaus mit der Nummer 28. Die Doppeltür unter dem Möwenschild öffnet beim Zugehen. Links hängt die Wohnungsübersicht, rechts sind die farblich passenden Briefkästen. Folge dem Flur über den gedeckten Laubengang zu den beiden größeren Wohnungen im Gartenhaus. Der Klinkerweg kreuzt den Gang und führt auf beiden Seiten ins Freie.

Alle vier Wohnungen sind frei zugänglich und fest eingerichtet. Jede hat ein Wohnzimmer mit Küchenzeile, ein eigenes Schlafzimmer und ein separates Bad mit Dusche, Waschtisch und WC. Die Preise auf dem Aushang dienen dem Rollenspiel. Es gibt keine Abbuchung oder Schlüsselvergabe.

| Wohnung | Vom Eingang aus | Fläche | Kaltmiete im Monat | Einrichtung |
| --- | --- | ---: | ---: | --- |
| 01 Backbord | vorne links | 53 m² | 465 € | Blaue Kajüte mit Einzelbett, Rettungsring und Frühstücksecke |
| 02 Bernstein | vorne rechts | 60 m² | 645 € | Apricot, rotes Sofa, Bücherregal und Tee am Fenster |
| 03 Schilf | hinten links | 78 m² | 940 € | Salbeigrüne Musikecke mit Gitarre, Platten und Lesesessel |
| 04 Weitblick | hinten rechts | 89 m² | 1.380 € | Vier gedeckte Plätze, Sitzecke und Schreibtisch mit Seekarte und Kompass |

Mit **E** öffnest und schließt du die Schiebetüren, setzt dich oder legst dich hin. Noch einmal **E** lässt dich aufstehen. Von 33 Sitzplätzen liegen sechs auf den Bänken in Hof und Flur. Die vier WC-Sitze zählen mit. Die Fahrräder, Klingeln und der Plattenspieler sind Dekoration.

## Einbau und Maße

Die feste [Gebäudegruppe](../games/linden/placements/moewenhof/init.lua) übernimmt unter der Venue-ID `moewenhof` die Parameter `objects, origin` und liefert die Lichtfunktion für 38 Leuchten, davon fünf außen. Als Eingang für `moewenhof_haus` dient [doors.lua](../games/linden/placements/moewenhof/doors.lua) mit dem Feld `entrance`. Zwölf eigene Türblätter gleiten jeweils 1,26 m in eine Wandtasche. Die Öffnungen sind 1,20 m breit und 2,35 m hoch. Fenster lassen Licht und Ausblicke zu. Die Kollision schließt sie auf voller Wandhöhe, damit sich dahinter keine Möbel von draußen benutzen lassen.

Der Nullpunkt liegt an der Vorderkante des Eingangs auf ebenem Gelände. Bei 0° liegt die Straße in Richtung +Z, der Hausflur führt entlang −Z. Das Grundstück braucht mit Bepflanzung und Überständen X von −14,24 bis +14,24 m und Z von −24,52 bis +1,72 m. Der fertige Fußboden liegt 12 mm über dem Gelände. Bei der zentralen Registrierung bleibt die gesamte Gruppe von der beweglichen Einrichtung ausgenommen.

Die [Vorderhaus-](../games/linden/placements/moewenhof/front.lua) und [Gartenhausmöbel](../games/linden/placements/moewenhof/rear.lua) nutzen zwei vorhandene Bettmodelle in Originalgröße. Der [Bettenkatalog](../games/linden/rest/beds.lua) belegt pro Bett eine ID in Platzierungsreihenfolge. Die Positionen sind lokal in Metern mit jeweils 0,012 m Anhebung angegeben.

| Wohnung | Modell | X | Z | Drehung |
| --- | --- | ---: | ---: | ---: |
| 01 | `motel_einzelbett` | −8,34 | −6,48 | 90° |
| 02 | `motel_doppelbett` | 8,70 | −6,98 | 0° |
| 03 | `motel_doppelbett` | −9,60 | −22,39 | 0° |
| 04 | `motel_doppelbett` | 11,42 | −21,62 | −90° |

## Modelle

Der [Builder](../examples/moewenhof/build.py) erzeugt alle 22 Modelle, ihre Texturen und die Kollisionsquader für feste Hindernisse lokal. Er benötigt Python ab 3.11, NumPy und die [Greenware- und Pillow-Versionen des Projekts](../examples/shop/requirements.txt). Für die Beschriftung greift er auf die Systemschriften des [Café-Moduls](../examples/cafe/schrift.py) zurück. Die Fenster, Vorhänge und Schilder verwenden denselben [Grundriss](../examples/moewenhof/plan.py). Das Haus, die Nummern und die Gardinen teilen sich den Nullpunkt.

| Bauteil | IDs |
| --- | --- |
| Gebäude | `moewenhof_haus`, `moewenhof_tuer`, `moewenhof_gardinen` |
| Orientierung | `moewenhof_schild`, `moewenhof_nummern`, `moewenhof_post`, `moewenhof_aushang` |
| Garten | `moewenhof_zaun`, `moewenhof_rosen`, `moewenhof_spalier`, `moewenhof_fahrrad` |
| Beleuchtung | `moewenhof_leuchte`, `moewenhof_stehlampe` |
| Möbel | `moewenhof_kueche`, `moewenhof_sofa`, `moewenhof_schrank`, `moewenhof_kommode`, `moewenhof_regal` |
| Ausstattung | `moewenhof_druck`, `moewenhof_teppich`, `moewenhof_plattenspieler`, `moewenhof_seekarte` |

```sh
python3 -B examples/moewenhof/build.py --work build-next-moewenhof/work
```

Der Aufruf legt die Quell-GLBs mit drei Detailstufen im Arbeitsordner ab und importiert pro ID `model.glb` und `manifest.lua` unter `assets/objects/`. Für einen Probeimport in einen getrennten Katalog ergänze `--output build-next-moewenhof/objects`. Einzelne IDs können direkt hinter dem Skriptnamen stehen.

## Spiel und Grafik prüfen

```sh
./build-public/roleplaycity test moewenhof
./build-public/roleplaycity check3d moewenhof build-next-moewenhof/views
```

Der [Spieltest](../tests/moewenhof.lua) kontrolliert Anreise, Außenwände und Raumtrennung, Licht, feste Ausstattung und alle Türbewegungen. Er überquert jede Türschwelle, prüft den Schließschutz und sucht vom Hausflur auf einem 10-cm-Raster jeden freien Punkt in den vier Wohnungen und den Höfen. Er testet alle Sitzplätze und beide Seiten der Betten samt Belegung und Aufstehen.

Der [Grafiktest](../tests/moewenhof_graphics.lua) schreibt 29 Ansichten aus Augenhöhe, darunter Hof und Räume bei Tag und am Abend, die offene Wohnungstür und zwei Figurenproben auf Sofa und Bett. Er läuft mit unsichtbarem Fenster ohne Netzwerk oder Audiogerät.
