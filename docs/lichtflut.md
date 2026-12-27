# Lichtflut am Oststrand

Das Musik- und Filmstudio liegt an der Seestraße gegenüber dem Motel. Wähle **Tab → Gebäude → Lichtflut** und geh auf die Doppeltür unter dem Wellenschild zu. Sie öffnet sich automatisch. Die Raumübersicht hängt links am Empfang. Mit **E** bedienst du die elf Schiebetüren von beiden Seiten, setzt dich auf einen der 25 Plätze oder stehst wieder auf.

| Weg vom Empfang | Räume |
| --- | --- |
| Links im Querflur | 01 Büro Booking, 02 Büro Leitung, 04 Regie |
| Rechts im Querflur | 03 Künstlerlounge mit Maske, 09 Lager, 07 Mixraum |
| Geradeaus links | Kaffeeküche, 05 Vocalbooth, 06 Aufnahme |
| Geradeaus rechts | 10 und 11 WC, 08 Videoproduktion |

Drei Sichtfenster verbinden die Regie, die Gesangskabine und den Aufnahmeraum. In der Aufnahme stehen Schlagzeug, Keyboard, Gitarren, Verstärker und zwei Mikrofone. Die Videobühne hat ein 5,18 m hohes Dach, Oberlichter, ein seitliches Fensterband, eine 6,70 m breite Hohlkehle, Kamera, zwei Softboxen und einen Schnittplatz.

Die Geräte sind Kulisse fürs Rollenspiel. Sie nehmen nichts auf und spielen keine Musik ab. Die Filzabsorber, Holzlamellen und Deckensegel stellen den akustischen Ausbau dar. Die Sprachübertragung bleibt unverändert.

## Platzierung

Die [Gebäudegruppe](../games/linden/placements/lichtflut/init.lua) übernimmt den Ursprung der Inselkarte und gibt die Lichtfunktion zurück. Die Türmitte liegt bei X = 3112, Z = −2070 und 180° Drehung. Lokal blickst du vom Eingang entlang −Z ins Haus. Die Hülle misst 26 × 22,8 m. Mit Überständen reicht die Gruppe von X = −13,6 bis +13,6 und Z = −23,42 bis +1,78 m. Der Fußboden liegt 12 mm über dem Gelände.

[doors.lua](../games/linden/placements/lichtflut/doors.lua) liefert den Eingang als `entrance` für `lichtflut_haus` und setzt die manuellen Blätter in die Wandtaschen. Die [Gemeinschaftsräume](../games/linden/placements/lichtflut/rooms.lua) und [Produktionsräume](../games/linden/placements/lichtflut/production.lua) nutzen die zehn gemeinsamen `ton_*`-Modelle und vorhandenes Inventar der Insel. Die Gruppe übergibt 31 Lichtquellen an `Lamps.all`, darunter zwei außen am Portal.

## Modelle neu bauen

Der [Builder](../examples/lichtflut/build.py) verwendet Python ab 3.11 mit NumPy sowie den Versionen von Greenware und Pillow aus [examples/shop/requirements.txt](../examples/shop/requirements.txt). Das Skript erzeugt die Texturen lokal und nutzt den gemeinsamen Restaurant-Export. Die Quell-GLBs lassen sich in Blender öffnen und enthalten drei Detailstufen sowie die Kollisionsquader der festen Teile.

```sh
python3 examples/lichtflut/build.py --work build-next-lichtflut/work
```

Der Aufruf aktualisiert je ID die Dateien `model.glb` und `manifest.lua` im Objektkatalog. Für einen getrennten Probeimport ergänze `--output build-next-lichtflut/objects`. Einzelne IDs können direkt nach dem Skriptnamen stehen.

| Bauteil | IDs im Workshop |
| --- | --- |
| Hülle und Schiebetür | `lichtflut_haus`, `lichtflut_tuer` |
| Fassade und Orientierung | `lichtflut_schriftzug`, `lichtflut_schilder`, `lichtflut_wegweiser` |
| Einrichtung | `lichtflut_empfang`, `lichtflut_sofa`, `lichtflut_maske`, `lichtflut_teppich` |
| Akustik und Licht | `lichtflut_absorber`, `lichtflut_segel`, `lichtflut_lichtband` |
| Film und Lager | `lichtflut_hohlkehle`, `lichtflut_flightcase` |

Das Schildermodell fasst alle elf Türschilder auf einem Texturatlas zusammen und teilt den Ursprung mit der Hülle. Bei Grundrissänderungen müssen die Öffnungen in [shell.py](../examples/lichtflut/shell.py), die Tafeln in [identity.py](../examples/lichtflut/identity.py) und die Blattpositionen in [doors.lua](../games/linden/placements/lichtflut/doors.lua) zusammenpassen.

## Lokal prüfen

```sh
./build-public/roleplaycity test lichtflut
./build-public/roleplaycity check3d lichtflut build-next-lichtflut/views
```

Der [Spieltest](../tests/lichtflut.lua) prüft die Anreise, die geschlossene Außenhülle, Türbewegungen, Sichtlinien, Studiogeräte, Beleuchtung und Sitzplätze. Mit geöffneten Innentüren muss jeder freie Punkt des 10-cm-Rasters vom Empfang aus erreichbar sein. Der [Grafiktest](../tests/lichtflut_graphics.lua) rendert 21 Ansichten in einem unsichtbaren Fenster, darunter die besetzte Regie und das Sofa der Lounge. Ohne Pfadangabe landen die Bilder in `build/lichtflut`. Der Test öffnet keine Netzwerksitzung und startet kein Audiogerät.
