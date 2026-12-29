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
- An den 237 benannten Fassaden der [Nachbarn](../games/linden/island/neighbours.lua)
  und [Häuserzeilen](../games/linden/island/rows) steht der Name jeweils einmal.
  21 Häuser haben zusätzlich ein beidseitiges Bildzeichen ohne wiederholten Namen.
  Fünf Verkaufsstände tragen ein kleines Zeichen direkt neben dem Namen.
  Unbenannte Häuser bleiben frei. Die Schilder machen keinen Laden begehbar.
- Lass die Reklame in die Szene passen. Ein klares Motiv und wenige Worte
  reichen. Die Vorderseite der Wartehäuschen bleibt für die Fahrgäste frei.
  Auf dem Rückweg ist die Reklame von der Straße aus sichtbar.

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
In der Mitte steht einmal der Name. Schaufenster und Eingang sind Kulisse.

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
Eingänge zur Straße mit beidseitigen Auslegern. Der fünfte Betrieb liegt
im Hinterhof. Die roten Leuchtröhren und die Eingangslichter schalten bei Dämmerung
ein. Die Türen sind Kulissen.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Lowell Bar | Stielglas | #32322a | #e6b77c | Antiqua |
| Ruby Rooms | Geschliffener Rubin | #471920 | #ff9a86 | Antiqua |
| The Revue | Fächer | #27232a | #e9bf91 | Grotesk |
| Brass Pole Club | Stange im Ring | #33262b | #dfad66 | Grotesk |
| Harlan Peep Show | Auge | #382629 | #ea8f79 | Grotesk |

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

Am Airport stehen zwei Straßenbetriebe an der öffentlichen Vorfahrt. Klint Transit
verwendet dunkelblaue Haltestellenschilder mit einer ockerfarbenen Linie und
denselben Streifen an den Bussen. Die Liniennummer steht immer vor dem Ziel.

| Betrieb | Zeichen | Grundton | Schrift und Zeichen | Schriftart |
| --- | --- | --- | --- | --- |
| Marsh Motel | Neon-M | #803b2f | #ffdfa7 | Grotesk |
| Conway Car Rental | Schlüssel | #9d672f | #ffedcb | Grotesk |
| Klint Transit | Ockerstreifen | #193342 | #ffbb4e | Grotesk |

Die [sechs Druckmotive](../examples/klint_ads/README.md) verwenden Klinter Marken.
In den Wartehallen und am ZOB hängen Hochformate von Signal, Morrow’s, Langford
und Vega. Mercer Marine und Cutler & Pike nutzen Querformate auf beleuchteten
[Dachträgern und Wandflächen](../games/linden/klint/transit/boards.lua).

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
