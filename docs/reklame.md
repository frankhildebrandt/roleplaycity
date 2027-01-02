# Firmen und Reklame in Lindenholm

Wer in der Seestraße ein Buch sucht, sieht zuerst das offene Buch am Ausleger,
dann die Auslage und beim Näherkommen den Namen Wellenbrecher. Der Laden
braucht keine weitere Tafel. Auf einer freien Werkstattwand dagegen darf ein
einziges großes Plakat für einen Betrieb aus der Nachbarschaft hängen.

## Beim Bauen

- Zeige den Zweck über Architektur, Licht, Ware und Arbeitsgerät. Prüfe vor jedem
  Schild, wem der Hinweis an genau dieser Stelle hilft. Wegweiser gehören an
  Entscheidungen, Preise an die Kasse, Bedientasten ins HUD.
- Wähle zuerst eine vorhandene Firma. Gib einem neuen Betrieb einen Namen,
  ein Zeichen, zwei Hausfarben und eine Schrift. Halte die Gestaltung über
  Fassade, Verpackung, Fahrzeug und Plakat hinweg erkennbar. Trage die Firma
  hier ein und ergänze den [Katalog](../games/linden/brands/stores.lua).
- An den 236 benannten Fassaden der [Nachbarn](../games/linden/island/neighbours.lua)
  und [Häuserzeilen](../games/linden/island/rows) steht der Name jeweils einmal.
  21 Häuser haben zusätzlich ein beidseitiges Bildzeichen ohne wiederholten Namen.
  Fünf Verkaufsstände tragen ein kleines Zeichen direkt neben dem Namen.
  Unbenannte Häuser bleiben frei. Die Schilder machen keinen Laden begehbar.
- Lass die Reklame in die Szene passen. Ein klares Motiv und wenige Worte
  reichen. Die Vorderseite der Wartehäuschen bleibt für die Fahrgäste frei.
  Auf dem Rückweg ist die Reklame von der Straße aus sichtbar.
- In Klint sind Möbel und Auslagen englisch bedruckt. Modelle mit der Endung `_en`
  haben dieselben Maße wie ihr Lindenholmer Vorbild und kommen aus demselben
  Rezept, zum Beispiel [Brotregal und Theke](../examples/baudi/markt/english.py).
  Produkte der Inselmarken behalten ihre deutsche Verpackung. Ständer und Tische
  in den Modeläden nennen Größen statt Preise, weil sich mehrere Läden ein Modell teilen.
  Büros außerhalb der Polizei nutzen `klint_laptop`, `klint_files` und `klint_form`.
  `klint_laptop` steht auch in den Wohnungen und am Empfang von The Layover.
  Fußmatte und Gästebuch kommen aus [examples/motel/english.py](../examples/motel/english.py).
  Das East Cut Medical Center druckt sein Kreuz auf Bildschirme und Formulare, in den Wartezonen
  liegt der Ledger aus ([examples/krankenhaus/english.py](../examples/krankenhaus/english.py)).

## Ladenfarben und Zeichen

Die Nummer ist der feste Platz auf dem [Emaillebogen](../assets/brands/emblems.png).
Die Fassade nutzt den ersten Farbwert als Grundton, den zweiten als Akzent
und ein warmes Weiß für den Schriftzug. Die vier Brillenmarken kommen aus
[Optik](../games/linden/brands/optics.lua), Fleetleder aus dem
[Schuhkatalog](../games/linden/brands/footwear.lua).

| Nr. | Betrieb | Bildzeichen oder Handwerk | Grundton | Akzent | Schrift |
| ---: | --- | --- | --- | --- | --- |
| 1 | Kaimetrik | Optik am Werftlauf | #183a50 | #e58938 | Grotesk |
| 2 | Bogenkoje | Optik im Seilerhof | #7d293b | #efab61 | Grotesk |
| 3 | Flutlauf | Sportbrillen | #073f55 | #00bca3 | Grotesk |
| 4 | Faltlicht | Bühnenbrillen | #421f54 | #e44c86 | Grotesk |
| 5 | Fleetleder | Geflügeltes F | #762d47 | #b18a20 | Antiqua |
| 6 | Tiedje | Tasse mit Dampf | #183747 | #bd5328 | Antiqua |
| 7 | Friedas Eis | Eistüte | #04706e | #d54c5e | Antiqua |
| 8 | Hafenbrot | Ofenbrot | #592b22 | #db8429 | Grotesk |
| 9 | Velten | Fahrrad | #103e46 | #e65625 | Grotesk |
| 10 | Wellenbrecher | Offenes Buch | #183849 | #008985 | Antiqua |
| 11 | Fisch Kühl | Fisch | #16394a | #db4726 | Grotesk |
| 12 | Wollstube Tilly | Garnspule | #852f3c | #204e45 | Antiqua |
| 13 | Hof Reese | Apfel | #315339 | #bd3f2a | Antiqua |
| 14 | Anker & Lot | Anker | #1c3e55 | #bf7f29 | Antiqua |
| 15 | Blumen Voss | Blüte | #592a47 | #d9555e | Antiqua |
| 16 | Flimmerkorn | Kinostand | #832839 | #df972b | Grotesk |

## Begehbare Läden mit eigener Gestaltung

| Betrieb | Zeichen | Hausfarben | Schrift | Verwendung |
| --- | --- | --- | --- | --- |
| [Lindwurm-Apotheke](lindwurm.md), Nordwall Ecke Marktgasse | Seladongrüner Lindwurm, der sich um einen Mörser windet | Braunglas #5b3413, Seladon #a8cfc0, Messing | Antiqua | Name einmal über der Ecktür, Zeichen ohne Namen am Ausleger, beides auf Verbandschachteln und Salbendosen |
| [Saltlight](klint-orte.md#am-wasser-und-in-den-vierteln), Beach Club am Net Loft Road in Klint | Halbe Sonne über drei kürzer werdenden Linien, ihrem Licht auf dem Wasser | Kalkweiß #f0e7d6, Nachtblau #16283a, Messing #9a7a45 | Antiqua | Name einmal am niedrigen Stein vor der Vorfahrt. Zeichen ohne Namen über dem Torbogen, am Empfang, am DJ-Pult und leuchtend an der Bühnenwand. Blaue Säume an Schirmen und Cabanas |

## Kleidermarken ohne eigene Fassade

Beide Namen stehen nur an der Kleidung im Spiel: beim Kauf und im Kleiderschrank.
Ein Schild am Haus oder ein Plakat gibt es für sie nicht.

| Marke | Zeichen | Grundton | Akzent | Schrift |
| --- | --- | --- | --- | --- |
| Nadelöhr, Schneider im Nähzimmer des Zweitfadens | Nadelöhr, durch das ein Goldfaden läuft | #23323b | #c9a14a | Antiqua, kursiv |
| Grundton, Grundausstattung neuer Figuren | Ausgefüllter Kreis über einer Linie | #4b5a5e | #e9e2d3 | Grotesk |

## Taschen

Die [tragbaren Taschen](taschen.md) tragen die Zeichen vorhandener Betriebe, immer ohne Schriftzug. Sporttasche und
Tüten zeigen ihr Zeichen auf beiden Seiten, weil man sie links wie rechts trägt.

| Tasche | Betrieb | Zeichen an der Tasche |
| --- | --- | --- |
| Rucksack | Wind und Wetter | Sonne über drei Wellen auf einem kleinen Etikett an der Vortasche |
| Aktentasche | Fleetleder | Geflügeltes F, klein in Altgold auf der Klappe |
| Sporttasche | Ironhook Athletic | Laufbahn |
| Einkaufstüte | Rook Market | Schachturm |
| Lebensmitteltüte | Hopper's | Burger mit Hasenohren |
| Waffenholster | Thornvane | Zwei schmale Streifen in Ocker und Creme |
| Paket | Bulkhead Freight | Zwei Schottwände mit Pfeil auf dem weißen Etikett, weinrotes Klebeband |

Der Koffer ist das namenlose Stück aus dem Marsh Motel.

## Autohersteller

Jeder Hersteller hat ein Zeichen, das auch einfarbig und in der Größe einer Radnabe für sich steht. Es sitzt als
gewölbte Plakette mit Chromrand an Bug, Heck und Serienfelge. Lenkrad, Autohaus und Plakate bleiben frei davon.
Der Lindenkai 4 trägt das Blatt vorerst nur auf der Nabe.

| Hersteller | Modelle | Zeichen | Hausfarbe | Zweitfarbe | Schrift |
| --- | --- | --- | --- | --- | --- |
| Lindenkai | Lindenkai 4 | Geneigtes Lindenblatt | #2f6b45 | #e9e4cf | Grotesk |
| Reetwerft | Luv S, Strandhafer | Geschnürte Reetgarbe mit fünf Halmen | #c79a35 | #f4ead0 | Antiqua |
| Sielwerk | Vesper, Förde, Tide, Sielbrand | Bogen eines Deichsiels über zwei Wellen | #1f5f9a | #dfe7ea | Grotesk |
| Kliffwerk | Skar, Orkan | Rote Steilküste mit frei stehender Felsnadel | #c24a2c | #f4e2c8 | Grotesk |
| Riffwerft | Kapp | Heller Seestern mit orangem Kern | #e0601f | #f4efe2 | Grotesk |
| Boddengut | 72, 72 R | Frachter mit zwei Ladeblöcken | #2b83a6 | #f3b24a | Grotesk |
| Dünensprung | 86 | Sicheldüne mit Sonne | #07828a | #f1a536 | Grotesk |
| [Tordalk](#tordalk-sportwagen-aus-dem-westhafen) | Säbler, Sterntaucher, Skua | Gestutzter Schnabel mit heller Querlinie | #14181c | #f4f2ec | Grotesk, kursiv |

Der Koffer des Boddengut 72 zeigt weiter den Frachter vor der Sonne und den Namen der Spedition. Fahrräder, Roller
und Motorräder tragen kein Zeichen eines Autoherstellers.

Die Umrisse stehen in [signs.lua](../games/linden/vehicles/makers/signs.lua), die Plakette baut
[plaque.lua](../games/linden/vehicles/makers/plaque.lua). [makers](../games/linden/vehicles/makers/init.lua) ordnet
jeder Katalognummer ihren Hersteller zu. Ein Modell nennt unter `signs` nur die Stellen am Blech: X, Y, Z, halbe
Breite und bei schrägem Blech die Neigung. Die Plaketten gibt es nur in der Nahstufe, eine hat höchstens
300 Dreiecke. Zubehörfelgen behalten ihre eigene Nabe.

```sh
./build/roleplaycity test makers
./build/roleplaycity check3d marken build/marken.png
```

Der Test vergleicht alle Umrisse auf 24 mal 24 Feldern. Zwei Zeichen dürfen höchstens 60 Prozent ihrer Fläche teilen.
Vergleiche ein neues Zeichen außerdem mit den Logos echter Autohersteller. Rauten, Doppelwinkel, Flügel, Ringe,
Sterne mit Zacken und Schilde mit Tier sind dort vergeben.

### Tordalk, Sportwagen aus dem Westhafen

Tordalk baut Sportwagen. Halcyon Motors in Klint verkauft Säbler, Sterntaucher und Skua. Die Lumme ist erst geplant.

Der Tordalk brütet an der Steilküste und jagt tief unter Wasser mit kräftigen Flügelschlägen. Zwei Bootsbauer vom
Westhafen haben die Firma nach ihm benannt. Sie hatten Rennboote gebaut, bis der Hafen die Rennen verbot, und setzten
ihren letzten Bootsmotor in ein selbst geschweißtes Fahrgestell. Der Wagen fuhr beim ersten Versuch die Helling hinauf
statt hinunter. Bis heute prüft die Werkstatt jede Karosserie mit der Straklatte aus dem Bootsbau.

| Zeichen | Hausfarbe | Zweitfarbe | Akzent | Schrift |
| --- | --- | --- | --- | --- |
| Gestutzter Schnabel des Tordalks mit heller Querlinie | #14181c | #f4f2ec | Rachengelb #f2b632 für Bremssättel und Nähte | Grotesk, kursiv |

Alle Modelle heißen nach Seevögeln.

| Modell | Charakter | Vorbild der Bauform |
| --- | --- | --- |
| Lumme | Rundes 2+2-Coupé mit Heckmotor, alltagstauglich und im Grenzbereich eigenwillig | Porsche 911 |
| Säbler | Lange Haube, Motor vorn, Antrieb hinten, viel Drehmoment und ein leichtes Heck | Corvette, BMW M4 |
| Sterntaucher | Leichter Mittelmotorwagen, der seine Zeit in Kurven holt | Porsche Cayman GTS, Ferrari 488 Pista, Noble M600 |
| Skua | Kompromissloser Hypersportwagen mit viel Abtrieb, Einzelstücke auf Bestellung | McLaren Senna und F1, Koenigsegg Agera, Bugatti Chiron, Pagani Huayra |

Eine Websuche am 1. Januar 2027 fand weder einen Fahrzeughersteller namens Tordalk noch ein Automodell mit einem der
vier Namen. Die Markenregister sind nicht abgefragt.

## Dienste auf dem Telefon

Die Technik kommt aus Klint. Telefon und Tablet baut **Fordham**, bekannt vom Radiogeschäft unter dem
Crosscut Expressway. Das Telefon heißt Fordham One, das Tablet Fordham Slate. Der Funkimpuls sitzt in
Creme auf der Rückseite und unter **Anzeige**. Oberfläche und Rahmen verwenden Tintenblau
(#2f3d66) und Messing (#f0b95f).

Diese Dienste tragen in den [Apps](geraete.md#die-übrigen-apps) den Namen einer Firma. Darunter steht
auf Deutsch, was die App kann. Was Fordham selbst mitliefert, heißt schlicht Telefon, Nachrichten,
Kontakte, Karte, AirShare oder Rechner. Auch der Notruf bleibt ohne Marke, damit ihn jeder sofort findet.

| Dienst | Zeichen | Grundton | Zeichenfarbe | Schrift |
| --- | --- | --- | --- | --- |
| Langford Pay, Zahlungsdienst von Langford Trust für das Konto bei der Inselbank | Stufengiebel | #18272b | #d7b67f | Grotesk |
| Berth, Parkplätze und Schlüssel für eigene Autos | Wagen in einer Parkbucht | #1f4b57 | #f3c969 | Grotesk |
| Packet Row, E-Mail aus der gleichnamigen Gasse in Mist Wharf, in der früher die Postboote anlegten | Segel über dem gefalteten Umschlag als Rumpf | #8f2f2a | #f4e1c4 | Grotesk |
| Nash Lens, Kamera von Nash Opticians | Kamera mit runder Linse | #263e40 | #d6c6ab | Grotesk |
| Novak Time, Uhr von Novak Watch | Zifferblatt | #d9c38b | #213a39 | Grotesk |
| Marlow Notes, Notizen von Marlow Books | Buchrücken | #e8c5a1 | #493436 | Grotesk |
| Ledger, Kleinanzeigen der Ledger News | Gefaltete Zeitung | #462e32 | #e7d8b8 | Grotesk |
| Rookfold Files, Dienstakten von Rookfold Press für Polizei und Klinik, nur auf dem Tablet | Aktenmappe mit drei Buchrücken | #1e3032 | #e39c54 | Grotesk |
| Tiefgang 12, Umbau und Protokoll der gleichnamigen [Werkstatt](#klint--autohandel-und-werkstätten), nur auf dem Tablet | Drei Schrägstreifen | #212134 | #52ead2 | Grotesk |
| Rooftalk, Neuigkeiten aus der Stadt und von der Insel | Wassertank auf dem Dach | #3d2c5e | #ffb454 | Grotesk |
| Mistcast, Wetter aus Mist Wharf | Wolke über zwei Nebelstreifen | #4c6c8c | #eef3f6 | Grotesk |

Rooftalk, Mistcast und Packet Row gibt es nur auf den Geräten. Adressen enden auf `@packetrow.klint`. Eine Websuche
am 2. Januar 2027 fand keine Firma und keinen Maildienst mit dem Namen Packet Row. Die Markenregister sind nicht abgefragt. Berth betreibt außerdem die
[Parkplätze](autos.md#parken-bei-berth) auf beiden Inseln. Dort steht je ein
[Automat](../games/linden/berth/machine.lua) in Petrol mit goldener Kante. Oben leuchtet das
[Signet](../games/linden/berth/signet.lua), der Name erscheint erst auf dem Bildschirm. Die übrigen
Firmen haben ein Geschäft in [Klint](#klint). Novak Time und Marlow Notes tauschen Grundton und Zeichenfarbe, damit sich die
Kacheln auf dem Startbildschirm unterscheiden.

## Aushang

Die [acht Plakate](../assets/brands/posters.png) haben das Seitenverhältnis
3 zu 2. Die Nummern laufen getrennt vom Emaillebogen. Die [Werkstätten](../games/linden/scenery/stations/posters.lua)
und die [Wartehäuschen](../games/linden/scenery/city/harbour.lua) haben jeweils
nur die aufgeführten Flächen.

| Nr. | Firma | Motiv oder Zeile | Standort |
| ---: | --- | --- | --- |
| 1 | Fleetleder | Vom Kontor aufs Parkett. | Nordwall |
| 2 | Tiedje | Morgens um fünf. | Westbogen |
| 3 | Friedas Eis | Drei Kugeln! | Silbersee |
| 4 | Hafenbrot | Aus dem Steinofen | Tannengrund und Werfttor |
| 5 | Kaimetrik | Die Kimm im Blick. | Südhafen |
| 6 | Velten | Rennrad 68 | Kammstraße |
| 7 | Flutlauf | Gegen die Gischt. | Oststrand |
| 8 | Fisch Kühl | Westhafen / Südhafen | Kai 2 |

## Bauen und prüfen

Die Originalzeichnungen liegen unter [scripts/brands](../scripts/brands).
Die beiden PNGs sind eingecheckt. Zur Neuberechnung auf dem Mac braucht man
Pillow und die Systemschriften Georgia Bold und Bold Italic, Arial Bold,
Arial Black sowie DIN Condensed Bold. Das Spiel lädt nur die fertigen
Bildbögen. Es werden keine Schriften daraus installiert.

```sh
python3 scripts/brands/bake.py
./build/roleplaycity test reklame
./build/roleplaycity test stations
./build/roleplaycity test coastline
./build/roleplaycity check3d reklame build/reklame
```

Der [Auslagentyp](../games/linden/scenery/buildings/coastline/stock.lua)
steuert die Waren am Fenster und die Einrichtung in der Tiefe. Die reservierten
Glasfarben von `#3f5e60` bis `#3f5e71` geben die Warengruppe an
[showroom.glsl](../shaders/showroom.glsl) weiter. Ein anderes Sortiment
braucht einen dazu passenden Eintrag. Neue Auslagen an den Ecken und von
der anderen Straßenseite prüfen. Die [Bildprobe](../tests/reklame_graphics.lua)
zeigt 17 Standorte und Blickwinkel.

## Klint

Die 16 [Ladenfronten](../games/linden/klint/houses/shops.lua) auf Klint haben
je eine feste [Adresse](../games/linden/klint/city.lua). Auf der Blende über
den Schaufenstern sitzt links ein [Metallzeichen](../games/linden/klint/houses/marks.lua).
In der Mitte steht einmal der Name. Pier Coffee und Ninth St. Diner
haben begehbare Gasträume mit Blick durch die Schaufenster.

| Viertel | Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Mist Wharf | Mercer Marine | Ruder | #193143 | #f0cd91 | Antiqua |
| Mist Wharf | Pier Coffee | Tasse | #254244 | #f4cec0 | Grotesk |
| Slate Row | Union Grocery | Sonnenaufgang | #682f29 | #d9bf8c | Grotesk |
| Slate Row | Vega Cycle Repair | Speichenrad | #26373e | #cba365 | Grotesk |
| Slate Row | Bennett Bakery | Brotlaib | #533832 | #e7b175 | Antiqua |
| Cinder Works | Holt Structural Steel | Doppel-T-Träger | #303c40 | #e0b56d | Grotesk |
| Cinder Works | Kent Foundry | Schmelzofen | #60352c | #f4c59a | Grotesk |
| Gilt Terrace | Keene Footwear | Absatz | #332323 | #e4c3a0 | Antiqua |
| Gilt Terrace | Sterling Florist | Blüte | #28413b | #f2d5a5 | Antiqua |
| Press Lane | Benton Press | Druckpresse | #212531 | #d89677 | Grotesk |
| Press Lane | Signal Records | Pegelanzeige | #312f3d | #c4d2ba | Grotesk |
| Spindle Yard | Dyer Gallery | Bilderrahmen | #403934 | #ffe6c6 | Antiqua |
| Crown Point | Langford Trust | Stufengiebel | #18272b | #d7b67f | Antiqua |
| Crown Point | Ledger News | Zeitung | #462e32 | #e7d8b8 | Grotesk |
| Ashbank | Malik Foods | Obstkiste | #29433a | #eed3a0 | Grotesk |
| Ashbank | Ninth St. Diner | Suppenschale | #884431 | #fae8bd | Grotesk |

Die sechs [Geschäfte der Hafenstraßen](../games/linden/klint/oldtown/shops.lua)
folgen der jeweiligen Straßenkurve. Ihre Signets bestehen aus aufgesetzten
Metallstäben und lackierten Blechen. Das Schaufenster zeigt die jeweilige
Warengruppe. Auch diese Läden sind reine Fassaden.

| Straße | Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Shipwright Street | Atlas Rigging | Rollenblock | #323d42 | #e0b673 | Grotesk |
| Kiln Road | Dean Market | Marktwaage | #5a352c | #e1c7a2 | Grotesk |
| Rivet Street | Riley Hardware | Sechskantmutter | #3c4538 | #e9b870 | Grotesk |
| Anchor Street | Weston Fish Co. | Rückenflosse | #273b4c | #d6d2be | Antiqua |
| South Mill Road | Marlow Books | Buchrücken | #493436 | #e8c5a1 | Antiqua |
| Canal Avenue | Nash Opticians | Rundbrille | #263e40 | #d6c6ab | Grotesk |

Die [Läden unter dem Crosscut Expressway](../games/linden/klint/arcade.lua)
liegen paarweise zwischen den Querstraßen. Je eine offene Ausgabetheke und
eine verschlossene Werkstatt teilen sich eine Wand. Die Schrift steht nur
auf der Blende über der Theke.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Hale News | Satzspiegel | #4a3027 | #ecc88c | Grotesk |
| Grant Tire | Reifenquerschnitt | #293b40 | #e6ac5a | Grotesk |
| Ellis Keys | Bartschlüssel | #3e4032 | #e0c478 | Grotesk |
| West Cut Deli | Sandwich | #63302c | #e6d6aa | Grotesk |
| Fordham Radio | Funkimpuls | #343745 | #d5c8ae | Grotesk |
| Cutler Coffee | Kaffeebohne | #543829 | #e6ceaa | Grotesk |
| Bates Tool Co. | Schlosserhammer | #343b3c | #e5ae63 | Grotesk |
| Novak Watch | Zifferblatt | #213a39 | #d9c38b | Grotesk |

[**Ruby Alley**](../games/linden/klint/nightlife.lua) in Slate Row hat vier
Eingänge zur Straße. Die Lowell Bar und der Stripclub Ruby Rooms öffnen
sich zur East Cut Avenue. Die Gasse neben Ruby Rooms führt zu Harlan Peep
Show im Hinterhof. Die roten Leuchtröhren und die Eingangslichter schalten
bei Dämmerung ein.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Lowell Bar | Stielglas | #32322a | #e6b77c | Antiqua |
| Ruby Rooms | Geschliffener Rubin | #471920 | #ff9a86 | Antiqua |
| The Revue | Fächer | #27232a | #e9bf91 | Grotesk |
| Brass Pole Club | Stange im Ring | #33262b | #dfad66 | Grotesk |
| Harlan Peep Show | Auge | #382629 | #ea8f79 | Grotesk |

Die drei [Nachtclubs](../games/linden/klint/clubs/sites.lua) haben jeweils
eine Bar und ein DJ-Pult. In **Ruby Rooms**, 7 East Cut Avenue, führt
ein Laufsteg von der Bühne mit roten Vorhängen in die dunkle Halle. Die
Scheiben sind verhängt und die Türen getönt, nur Rubin, Name und rotes Licht
zeigen zur Straße. Der Rubin leuchtet wieder in der Lobby und über der Bühne. Im Tanzclub **Aftercut** in
Press Lane wiederholt die Tanzfläche die beiden versetzten Plattenhälften
vom Vordach. Türkis und Violett leuchten zwischen den Stahllamellen.
Am Salon **Velvet Finch** in Crown Point sitzt der goldene Fink über
dem Eingang westlich der Bushaltestelle. Die Messingfächer der Fenster
kehren in den Sitznischen rund ums Parkett wieder.

| Betrieb | Adresse | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Aftercut | 21 Civic Avenue | Versetzte Schallplattenhälften | #1c203c | #57f5d5 | Grotesk |
| Velvet Finch | 9 Crown Street | Fink auf einem Zweig | #143635 | #f5cc81 | Antiqua |

Die sieben [begehbaren Lokale](../games/linden/klint/hospitality/sites.lua)
haben jeweils einen Gastraum mit Sitzplätzen, ein Büro und ein WC.
Zu Pier Coffee am Beacon Drive, Lowell Bar und Ninth St. Diner kommen
zwei weitere Inselmarken. Cutler Coffee betreibt das Tagescafé in
13 Crown Street. Kuttermond übernimmt für 118 Anchor Street in Ironhook
das Hausschild mit Mondsichel und Segel aus dem Westhafen.

| Betrieb | Adresse | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Side B | 20 East Cut Avenue, Hinterhof | Schallplatte mit Tonarm | #292039 | #e79772 | Grotesk |
| Blue Hour | 5 Crown Street, Hotelbar | Sonne über zwei Wellen | #162d4d | #efc678 | Antiqua |

Das Tonstudio [**Foghorn Sound**](../games/linden/klint/homes/studio/foghorn) in Crown Point
trägt seinen Namen einmal, auf dem kupfergrünen Vordach. Das Nebelhorn mit drei Schallbögen sitzt ohne
Namen auf der Ziegelwand über den zugemauerten Fenstern der Aufnahmeräume. Dunkles Holz, Kupferlampen und
Stoffbahnen in Ochsenblut, Ocker und Moos führen die Hausfarben bis in die Regie. Die drei leeren Läden im
Erdgeschoss tragen nur „For lease“.

Das Tonstudio [**Dredgeline**](../games/linden/klint/homes/studio/dredgeline) in Ashbank sitzt neben und über
Malik Foods. Der Name steht einmal auf der Stahlkante des Eingangs. Die Baggerschaufel hängt ohne Namen an
den blinden Feldern des Videostudios. Ein Wandbild in Koralle, Seegrün, Sand und Tinte zieht sich an der
Kreuzung zwischen den Betonstützen entlang. Dieselben Farbbänder kehren im Empfang und im Aufnahmeraum wieder.

| Betrieb | Adresse | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Foghorn Sound | 10 Ravenmere Drive | Nebelhorn mit drei Schallbögen | #6a9a86 | #f6e6c4 | Antiqua |
| Dredgeline | 26 East Cut Avenue | Baggerschaufel am Seil | #22313a | #e06a4e | Grotesk |

Der Ausrüster **Thornvane** in 17 Chain Street verkauft Werkzeug, Sportgerät und
[Waffen](waffen.md). Sein Signet ist ein Windpfeil auf einem Ständer. Er sitzt links auf der Blende
und an der Messervitrine. Schläger und Brechstangen tragen zwei schmale Ringe in Ocker und Creme.
Eine Reklame auf dem Dach von 14 Mason Street zeigt den Windpfeil vor der Abendsonne.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Thornvane | Windpfeil | #5f4a1e | #f1e2b8 | Antiqua |

Acht [Modemarken](kleidung.md#einkaufen) hängen in fünf Läden auf Klint. Stoopline,
Offgrain und Seradine haben dort je eine eigene Fassade. Die übrigen Zeichen stehen auf den
Plakaten, gezeichnet in [marks.py](../examples/klint_ads/marks.py). Strobelles
Zeichen besteht aus drei versetzten Formen um eine Mitte. Vereinfache es nicht zu
parallelen Blitzen, das erinnert an Sigrunen.

| Marke | Laden | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- | --- |
| Seradine | 27 Chain Street | Collier mit Stein | #241a2e | #ecd2a8 | Didot |
| Strobelle | Stoopline | Versetzte Lichtformen | #14131f | #ff3f8e | Futura |
| Stoopline | Slate Row | Feuertreppe | #2b2f36 | #f15a29 | Impact |
| Plainfare | Cutler & Pike am Flughafen | Knopf | #e9dcc3 | #2f5d7c | Gill Sans |
| Ironhook Athletic | Offgrain | Laufbahn | #1c3f94 | #fff1d6 | Rockwell |
| Kilnhand | Offgrain | Arbeitshandschuh | #3a2a24 | #ff7a2f | DIN Condensed |
| Penny Loom | Stoopline | Gewebe im Kreis | #b3372f | #fbe6c2 | Super Clarendon |
| Offgrain | Spindle Yard | Schräg geteiltes Quadrat | #e7e6e1 | #141414 | Helvetica Neue |

Am Nordrand von Ravenmere Park liegen drei [begehbare Geschäfte](../games/linden/klint/stores.lua)
in den Erdgeschossen von Gilt Terrace. Ihre Eingänge zeigen zum Park.
Die Blende über jedem Eingang trägt links das Signet. Im Markt wiederholt
sich der Turm am Kassentresen. Das 24/7-Schild im Schaufenster steht für
die durchgehende Öffnung des Ladens.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Rook Market | Schachturm | #16433e | #ffc15e | Grotesk |
| Morrow's | Messer und Gabel | #52292a | #f2cc91 | Antiqua |
| Cutler & Pike | Revers | #20262b | #d4b583 | Antiqua |

Sechs weitere Rook Markets tragen denselben Schachturm und das orange
24/7-Zeichen. In Slate Row stehen Brot und Frühstück im Mittelpunkt,
in Mist Wharf Reiseproviant, Rucksäcke, Sporttaschen und Koffer. Press Lane hat eine Pizzatheke,
Crown Point ein Café, Ashbank Obst und Küsteneintopf und Spindle Yard
ein Getränkesortiment. Jede Filiale hat hinter dem Verkaufsraum ein Büro
und ein WC.

Am Strand South Sands in The Breakers steht die Bar [Sandglass](../games/linden/klint/beach/bar.lua).
Der Name steht einmal auf der Blende über der Theke, daneben das Zeichen. Zum
Steg hin zeigt die Seitenwand nur das große Stundenglas. Pappbecher und
Sonnenschirme haben den Sandton des Hauses.

| Betrieb | Zeichen | Grundton | Akzent | Schrift |
| --- | --- | --- | --- | --- |
| Sandglass | Stundenglas aus zwei Dreiecken | #1f4a4f | #e7d3ae | Antiqua |
| Tidebound | Zwei verschränkte Ringe | #1f3b45 | #b8925a | Antiqua |

Der Hochzeitsort [Tidebound](../games/linden/klint/tides/stele.lua) am Westkap trägt seinen
Namen nur einmal, auf dem Stein an der Breaker Street. Die verschränkten Ringe liegen
als Messingband in der Tanzfläche und kehren im Grundriss der beiden Decks wieder.
Servietten und Gästebuch haben das Blau des Hauses.

Am Airport stehen zwei Straßenbetriebe an der öffentlichen Vorfahrt. Klint Transit
verwendet dunkelblaue Haltestellenschilder mit einer ockerfarbenen Linie und
denselben Streifen an den Bussen. Die Liniennummer steht immer vor dem Ziel.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Marsh Motel | Neon-M | #803b2f | #ffdfa7 | Grotesk |
| Conway Car Rental | Schlüssel | #9d672f | #ffedcb | Grotesk |
| Klint Transit | Ockerstreifen | #193342 | #ffbb4e | Grotesk |

Gegenüber vom Terminal liegen drei Betriebe an der [Approach Road](../games/linden/klint/gateway).
Bei **The Layover** steht die Heckflosse neben dem Namen auf der Dachkante, das Petrol kehrt in den
Fluren wieder. Innen liegt das Zeichen ohne Namen im Boden der Lobby. Bronzelinien, runde Kabinenfenster,
ein Propeller und eine Karte der Flugrouten führen das Thema bis in die Suiten. Der Burger von **Hopper's**
leuchtet auf einem Mast neben der Terrasse. Tabletts, Becher und Pommestüten greifen das Rot auf. Das Zeichen von **Bulkhead Freight** steht ohne Namen auf der
Stele an der Hofeinfahrt, einer der beiden Lkw ist weinrot lackiert. Dasselbe
Zeichen sitzt auf dem [Auftragsbrett](auslieferung.md) vor dem Terminal und auf dem Etikett der Pakete.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| The Layover | Heckflosse in einer Mondsichel | #17474e | #ea7a5c | Antiqua |
| Hopper's | Burger mit Hasenohren | #b92d28 | #f6b73c | Grotesk |
| Bulkhead Freight | Zwei Schottwände mit Pfeil | #5b1f2a | #d8a032 | Grotesk |

Die [16 Druckmotive](../examples/klint_ads/README.md) verwenden Klinter Marken.
In den Wartehallen und am ZOB wechseln sich Hochformate von Signal, Morrow’s,
Langford, Vega und den acht Modemarken ab. Mercer Marine, Cutler & Pike, Thornvane und Tansy Drugs nutzen Querformate auf beleuchteten
[Dachträgern und Wandflächen](../games/linden/klint/transit/boards.lua).

Fünf Seitenwände von Fabriken und Lagerhäusern tragen verblasste [gemalte Reklame](../games/linden/klint/houses/industrial/murals.lua)
für Mercer Marine, Holt Structural Steel, Kent Foundry, Benton Press und Union Grocery. Die Farbe mischt sich mit dem
Ziegel darunter.

Auf sechs Bauzäunen sitzen acht [Plakate](../games/linden/placements/klint_ads.lua)
zwischen den Pfosten. Unter dem Crosscut Expressway wirbt Signal Records neben
Fordham Radio und Vega Cycle Repair neben Grant Tire.

Sieben [beidseitige Ausleger](../games/linden/klint/houses/blades.lua) zeigen
das Ladenzeichen entlang des Gehwegs. Bei Pier Coffee, Signal Records,
Ninth St. Diner und Nash Opticians leuchten die Röhren ab der Dämmerung und
färben die Wand daneben.
Vega Cycle Repair, Kent Foundry und Sterling Florist tragen lackierte Zeichen.

In der Ladenpassage von Ironhook Field zeigen die [runden Litfaßsäulen](../examples/klint_ads/README.md#runde-litfaßsäulen) je drei Motive. Das Neon-M des Marsh Motel und die Liniengrafik von Klint Transit führen die Marken der Vorfahrt in die Halle.

Der [Conway-Schalter](../games/linden/klint/transit/conway.lua) hat eine offene Durchreiche, eine Schlüsselwand und eine ockerfarbene Blende. Den hellen Schlüssel tragen auch die Ausleger über den [Rückgabebuchten](../games/linden/klint/rental/returns.lua). Die goldene Umrandung zeigt die Parkposition. Auf der Karte kennzeichnet derselbe Schlüssel alle sieben Stellen.

### Klint · Gewerbefassaden

An den [Straßen von Klint](../games/linden/klint/houses/plots/) tragen fünf
Adressen einen Firmennamen. Die übrigen Fassaden zeigen ihre Nutzung mit
Vordächern, Laderampen, Balkonen und Werkstatteinbauten.

| Betrieb | Adresse | Signet | Farben | Schrift |
| --- | --- | --- | --- | --- |
| Ashvault | 7 Crown Street | Drei steigende Balken | #182e36 und #c49962 | Grotesk |
| Hotel Orwyn | 23 Civic Avenue | Offene Raute | #452332 und #c49962 | Serif |
| Twinroll | 2 Terminal Avenue | Zwei Walzen | #512c26 und #e7b573 | Grotesk |
| Frostpin | 4 Terminal Avenue | Drei Eiszapfen | #203c43 und #c1dbd5 | Grotesk |
| Rookfold Press | 6 Terminal Avenue | Drei Buchrücken | #1e3032 und #e39c54 | Grotesk |

### Klint · Autohandel und Werkstätten

Die [acht Betriebe](../games/linden/klint/motors/sites.lua) tragen ihr
Firmenschild über dem Kundeneingang zwischen den beiden Hallentoren.
Das Autohaus übernimmt das Flügelzeichen aus Lindenholm. Bei Grant Tire
taucht das Reifenprofil der Plakate am Gebäude auf. Tiefgang 12 verwendet
die drei Schrägstreifen der Fotowand auch an den Werkstatttoren. Bei Highside
Cycles stehen die Motorräder unter einem Stahldach vor dem Schaufenster,
Halcyon Motors trägt sein Vordach auf schlanken Säulen.

[Highside Cycles](../games/linden/klint/motors/highside/init.lua) zeigt innen,
was der Betrieb tut. Links wird geschraubt, rechts verkauft. Das Signet sitzt
am Tresen und groß an der Wand über den Reifen, der Firmenname steht nur an der
Fassade. Ein Motorrad hängt auf dem Hinterrad unter der Decke. Die Tafel über
dem Sofa sammelt, was nach einem Highsider nach Hause kommt: Tank, verbogene
Hebel, Kniepads, Helm und Bremsscheibe. Orange sind Kanten, Gestelle und
Schubladen, Wandsockel und Möbel bleiben dunkel.

| Betrieb | Haupteingang | Signet | Farben | Schrift |
| --- | --- | --- | --- | --- |
| Cinder Salvage | 2 Blackwater Boulevard | Hufeisenmagnet | #523832 und #f4a647 | Grotesk |
| Hookline Recovery | 1 Blackwater Boulevard | Abschlepphaken | #182e47 und #ffbf3c | Grotesk |
| Autohaus Lindenholm | 20 Blackwater Boulevard | Flügelpaar | #173844 und #f2ce86 | Grotesk |
| Chain Street Motors | 11 Chain Street | Zwei Kettenglieder | #164f50 und #ffe09f | Grotesk |
| Grant Tire | 10 Blackwater Boulevard | Reifenquerschnitt | #293b40 und #e6ac5a | Grotesk |
| Tiefgang 12 | 23 Pilot Avenue | Drei Schrägstreifen | #212134, #52ead2 und #ff5478 | Grotesk |
| Highside Cycles | 5 Ravenmere Drive | Vorderrad in der Luft | #26323a und #ff6b2c | Grotesk |
| Halcyon Motors | 17 Ravenmere Drive | Sonne über der Straße | #7b1e2b und #f4dcb0 | Grotesk |

### Klint · Motorradclubs

Beide [Klubhäuser](../games/linden/klint/community/clubhouse.lua) teilen sich den
Grundriss mit Bar, Billard und Werkstattecke. Der Aufnäher hängt über der Bar und an
der Fassade. Beschreibe die Clubs als erfundene Gruppen und übernimm keine
Zeichen echter Motorradclubs.

| Club | Klubhaus | Signet | Farben | Schrift |
| --- | --- | --- | --- | --- |
| Rustjaws MC | 5 Blackwater Boulevard | Haigebiss beißt in einen Schraubenschlüssel | #191616, #c4562b und #eadfc8 | Grotesk |
| Night Herons MC | 19 Blackwater Boulevard | Reiher auf einem Kolben vor dem Vollmond | #16233d, #f2b84b und #cfd8e0 | Grotesk |

### Klint · Hotels, Geschäfte und Klinik

Die [Hotels](../games/linden/klint/hotels/shell.lua) greifen die Farben der
Vordächer an der Rezeption und in den Fluren auf. Bei [Friseuren und
Tattoostudios](../games/linden/klint/salons/frontage.lua) gehören die
Zeichen zur Fassade. Drypoint hat einen ebenerdigen Eingang zum Kelleratelier.

| Betrieb | Eingang | Signet | Farben | Schrift |
| --- | --- | --- | --- | --- |
| Porter Inn | 20 Pilot Avenue | Drei Balken auf einem Sockel | #9b412e und #ffce84 | Grotesk |
| The Ravel | 18 Ravenmere Drive | Drei Schrägstriche | #185155 und #bce7db | Grotesk |
| Hotel Vesper | 10 Pilot Avenue | Achtstrahliger Stern | #38243c und #f5cc81 | Antiqua |
| Tidewater Motor Lodge | 4 Admiralty Mews | Mond über zwei Tidenlinien | #2f6f70 und #f7dfae | Grotesk |
| Slate Cuts | 7 Chain Street | Schere | #15413b und #f4dfad | Grotesk |
| Brass Comb | 15 Pilot Avenue | Kamm | #362620 und #efc67a | Antiqua |
| Halftone | 33 Civic Avenue | Fünf kürzer werdende Linien | #243a5e und #ffb063 | Grotesk |
| Drypoint | 31 East Cut Avenue | Rautenfeder | #442939 und #f3b080 | Antiqua |
| Ironmark | 5 Civic Avenue | Amboss | #20262b und #ff8845 | Grotesk |
| Threadline | 23 Blackwater Boulevard | Nadel mit Faden | #30345a und #d3e9df | Antiqua |
| Vellum Bridal | 19 Chain Street | Gefaltetes V | #426456 und #ffefda | Antiqua |
| Alder & Vale | 21 Chain Street | Geschliffenes A | #163f43 und #dec18a | Grotesk |
| Corvane | 25 Chain Street | Drei Bögen einer Spitzenkante mit Perlen | #3b1f33 und #f0c6b4 | Antiqua |
| [Thornbuckle](thornbuckle.md) | 15 Chain Street | Runde Schnalle mit einem Rosendorn | #1b1a20, #c9764a und #cfd6dd, Neon in #ff3d68 | Grotesk |
| Seradine | 27 Chain Street | Collier mit Stein | #241a2e und #ecd2a8 | Antiqua |
| Pechdraht | 3 Civic Avenue | Geschnürte Naht mit Nadel | #15161a, #b95624 und #b5b6be | Grotesk |
| Klangbeton | 35 Civic Avenue | Lautsprecher im Betonblock | #24232b, #8340ff und #39e3fc | Grotesk |
| Thimble & Tweed | 29 Civic Avenue | Fingerhut | #2d3b2f und #e8c98b | Antiqua |
| Three Tides Pawn | 45 East Cut Avenue | Drei Kugeln in Gezeitenhöhe | #4f2019 und #ffcf5c | Grotesk |
| Tansy Drugs | 23 Civic Avenue | Schräge Kapsel in zwei Farben | #472443 und #f5cb45 | Grotesk |
| East Cut Medical Center | 41 East Cut Avenue | Helles Kreuz mit korallroter Linie | #125359 und #d95643 | Grotesk |
