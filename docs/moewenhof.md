# Möwenhof auf Lindenholm

Hinter dem weißen Lattenzaun mit Strandrosen liegt das Vorderhaus mit der Nummer 28. Die Doppeltür unter dem Möwenschild öffnet beim Zugehen. Links hängt die Wohnungsübersicht, rechts sind die farblich passenden Briefkästen. Folge dem Flur über den gedeckten Laubengang zu den beiden größeren Wohnungen im Gartenhaus. Der Klinkerweg kreuzt den Gang und führt auf beiden Seiten ins Freie.

Jede Wohnung hat ein Wohnzimmer mit Küchenzeile, ein eigenes Schlafzimmer und ein separates Bad mit Dusche, Waschtisch und WC. Freie Wohnungen kannst du besichtigen. Eingang, Hausflur, Laubengang, Hof und Garten bleiben auch bei voller Belegung für alle offen.

| Wohnung | Vom Eingang aus | Fläche | Miete für 30 Tage | Grundausstattung |
| --- | --- | ---: | ---: | --- |
| 01 Backbord | vorne links | 53 m² | 465 € | Blaue Kajüte mit Einzelbett, Rettungsring und Frühstücksecke |
| 02 Bernstein | vorne rechts | 60 m² | 645 € | Apricot, rotes Sofa, Bücherregal und Tee am Fenster |
| 03 Schilf | hinten links | 78 m² | 940 € | Salbeigrüne Musikecke mit Gitarre, Platten und Lesesessel |
| 04 Weitblick | hinten rechts | 89 m² | 1.380 € | Vier gedeckte Plätze, Sitzecke und Schreibtisch mit Seekarte und Kompass |

## Mieten und ausziehen

1. Öffne mit **T** oder **F4** das Tablet. Über die Punkte unten wechselst du die Seite. **Wohnen** zeigt freie und vermietete Wohnungen, deine Schlüssel und die Grundrisse. **Anreisen** bringt dich zum Eingang.
2. Wähle eine freie Wohnung. **Für 30 Tage mieten** erscheint am Aushang im Eingangsbereich, im Flur vor der gewählten Tür und in der Wohnung selbst. Prüfe den Preis und bestätige. Du kannst einen eigenen Mietvertrag und zusätzlich Schlüssel für andere Wohnungen haben.
3. Die Miete geht sofort vom Bankkonto ab. Die 30 Tage laufen in Echtzeit weiter, auch wenn du offline bist. Unter **Vertrag** siehst du das Ende in deiner Ortszeit. **30 Tage verlängern** hängt die Zeit an das bisherige Mietende an. Es gibt keine automatische Abbuchung.
4. **Ausziehen** beendet den Vertrag nach Bestätigung sofort. Resttage werden nicht erstattet. Bei Auszug und Ablauf entfallen alle Schlüssel, Besuche und zusätzlich aufgestellten Möbel. Wer sich noch in der Wohnung befindet, kommt auf einen freien Platz im Flur oder vor dem Haus. Bei der nächsten Anmeldung prüft der Server auch gespeicherte Sitz- und Schlafpositionen.

## Schlüssel und Besuch

Mit **E** öffnest und schließt du die Schiebetüren, setzt dich oder legst dich hin. Noch einmal **E** lässt dich aufstehen. Eine vermietete Wohnung darfst du nur als Mieter, mit Schlüssel oder nach Einlass betreten. Die Wohnungstür schließt nach etwa fünf Sekunden, sobald die Öffnung frei ist.

- **Schlüssel geben** – Tauscht in der Kontakte-App eure Nummern. Wähle unter **Wohnen → Schlüssel → Online-Kontakte** einen bestätigten Kontakt aus und bestätige **Übergeben**. Bis zu acht Personen können je einen Schlüssel haben. Damit ist der Zutritt auch bei abwesendem Mieter möglich.
- **Schlüssel entziehen** – Unter **Schlüssel → Vergeben** steht jeder Schlüssel mit eigener Nummer. **Entziehen** funktioniert auch offline. Wer den Zugang verliert, kommt gegebenenfalls aus der Wohnung in den Flur. Eine neu erstellte Ersatzfigur übernimmt keine Verträge oder Schlüssel.
- **Klingeln** – Stell dich im Hausflur vor die Wohnungstür und drücke **E** oder wähle **Klingeln** in der App. Bleib vor der Tür. Der Mieter bekommt bei aktivierten Hinweisen eine kurze Handy-Vorschau. Die Anfrage steht auch direkt unter **Wohnen → Klingel**. Nur der Mieter kann innerhalb von 45 Sekunden **Einlassen** oder **Ablehnen** wählen.
- **Eintreten** – Beim Einlass öffnet sich die Tür. Du hast 45 Sekunden zum Eintreten. Fällt die Tür vorher zu, öffne sie mit **E**. Dein Besuch endet, sobald du die Wohnung verlässt oder die Verbindung trennst.

## Einrichten

Geh in deine Wohnung und öffne **Wohnen → Einrichten**. Wähle im Grundriss oder in der Liste **Küche**, **Wohnfenster** oder **Schlafzimmer** und dann ein Möbelstück. Die Auswahl ist im Mietpreis enthalten. **Entfernen** räumt nur den gewählten Platz. Zur Auswahl stehen Lesesessel, Polsterhocker, Blumentisch, Plattenspieler, Zimmerpflanze, Gitarre und Stehlampe.

Die Ergänzungen sind für alle sichtbar und haben Kollisionen. Sessel und Hocker bieten weitere Sitzplätze mit **E**. Steht jemand im Weg, sitzt auf dem Möbelstück oder braucht die Stelle zum Aufstehen, bleibt die bisherige Auswahl erhalten. Die Grundausstattung bleibt fest. Von 33 festen Sitzplätzen liegen sechs auf den Bänken in Hof und Flur. Die vier WC-Sitze zählen mit. Fahrräder, Gitarre und Plattenspieler sind Dekoration. Zusätzliche Stehlampen ändern die Raumbeleuchtung nicht.

## Weitere Häuser eintragen

Verwende [moewenhof.lua](../games/linden/housing/moewenhof.lua) als Vorlage und registriere das Haus in der Gebäudeliste von [homes.lua](../games/linden/housing/homes.lua). Die `venue` verweist auf den Ursprung und die Drehung im Inselatlas. Aushang, rechteckige Wohnungsgrenzen, Schwelle, freier Austrittspunkt im Flur sowie die drei Stellplätze liegen in lokalen Metern. Farben und Namen sind frei wählbar. `rent` ist der Preis in ganzen Cent. Wohnungs-ID und Reihenfolge der Stellplätze bleiben über Spielstände hinweg stabil.

Markiere nur das äußere Türblatt jeder Wohnung wie in [doors.lua](../games/linden/placements/moewenhof/doors.lua) mit `home = flat.id`. Die [Grundrissansicht](../games/linden/housing/plan.lua) zeichnet die Zimmerteilung des Möwenhofs anhand der Tür- und Wandachsen. Für einen abweichenden Grundriss braucht die Zeichnung eine passende Variante. Neue Möbel stehen in [furniture.lua](../games/linden/housing/furniture.lua). Prüfe jede Modellgröße an allen vorgesehenen Plätzen, einschließlich der Sitz- und Aufstehpositionen.

Der Server speichert die Verträge, Schlüssel und Modell-IDs gemeinsam im Archiv `housing/homes`. Bei Mietzahlungen schreibt er das belastete Profil in derselben Transaktion. Bei einem Lesefehler bleiben die Wohnungen gesperrt und die Daten unverändert. Klingelanfragen und einmalige Besuche gelten nur für die aktuelle Verbindung.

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
./build-public/roleplaycity test housing
./build-public/roleplaycity-server test housing
./build-public/roleplaycity-server test housing network
./build-public/roleplaycity check3d moewenhof build-next-moewenhof/views
SDL_AUDIO_DRIVER=dummy ./build-public/roleplaycity check3d housing build-next-moewenhof/wohnen
```

Der [Spieltest](../tests/moewenhof.lua) kontrolliert Anreise, Außenwände und Raumtrennung, Licht, feste Ausstattung und alle Türbewegungen. Er überquert jede Türschwelle, prüft den Schließschutz und sucht vom Hausflur auf einem 10-cm-Raster jeden freien Punkt in den vier Wohnungen und den Höfen. Er testet alle Sitzplätze und beide Seiten der Betten samt Belegung und Aufstehen.

Der [Grafiktest](../tests/moewenhof_graphics.lua) schreibt 29 Ansichten aus Augenhöhe, darunter Hof und Räume bei Tag und am Abend, die offene Wohnungstür und zwei Figurenproben auf Sofa und Bett. Er läuft mit unsichtbarem Fenster ohne Netzwerk oder Audiogerät.

Die [Wohnungstests](../tests/housing.lua) prüfen Mietzahlungen und Schreibfehler, Neustart und Ablauf, Kontaktbestätigung, Schlüsselentzug, Einlass, Zutritt bei offener Tür und Auszug. Sie laufen auf Desktop und Server. Für jede Wohnung prüfen sie bei sieben Möblierungen alle begehbaren Rasterpunkte, Sitzplätze und die Erreichbarkeit des Betts. Auch ein sofortiger Wiedereintritt, unterbrochene Türbewegungen und die vier Zweiradtypen sind abgedeckt.

Der separate [Netzwerktest](../tests/housing/network.lua) verbindet zwei lokale Spielclients über die Loopback-Adresse. Beide erstellen eine Figur, tauschen Nummern und prüfen unter anderem Einlass, Schlüssel und Wiederanmeldung. Die Testprofile bleiben im Arbeitsspeicher. Der [verdeckte Tablet-Test](../tests/housing/graphics.lua) klickt auf die gerenderten Schaltflächen und speichert Ansichten der App und der eingerichteten Räume.
