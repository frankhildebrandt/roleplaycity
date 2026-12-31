# Wohnen auf Klint

Klint hat **931 abgeschlossene Wohnungen in 78 Häusern**. Jede hat eine Küche, ein Bad, einen bis fünf Wohn- und Schlafräume und genau eine Wohnungstür. Alle Räume liegen an ihrem tatsächlichen Platz im Haus und sind von der Straße aus zu Fuß erreichbar. Die Häuser gehören der Stadt, gemietet oder gekauft wird noch nichts.

Die vollständige Liste mit allen Kennungen, Räumen und Türen steht maschinenlesbar in [klint-wohnungen.json](klint-wohnungen.json).

## Bestand

| Viertel | Häuser | Wohnungen | Prägung |
| --- | ---: | ---: | --- |
| Slate Row | 10 | 213 | Tenements mit Feuerleitern, Souterrain und Läden im Erdgeschoss |
| Ashbank | 28 | 200 | Etagenhäuser mit Aufzug, Reihenhäuser, Doppelhäuser und freistehende Häuser |
| Press Lane | 4 | 129 | Fabriklofts und ein Apartmenthotel |
| Gilt Terrace | 4 | 104 | gehobene Etagenhäuser, zwei davon über Läden |
| The Breakers | 7 | 74 | große Wohnungen in den vorhandenen Häusern |
| Mist Wharf | 2 | 70 | Kaihaus und Tidewater Motor Lodge |
| Spindle Yard | 3 | 60 | umgebaute Fabriken |
| Cinder Works | 2 | 38 | Laubenganghäuser |
| Crown Point | 1 | 26 | Wohnturm |
| Ironhook | 17 | 17 | sieben Reihenhäuser und zehn Mobilheime |

| Kategorie | Plan | Bestand | Anteil |
| --- | ---: | ---: | ---: |
| Reich | 8 % | 81 | 8,7 % |
| Gehobener Mittelstand | 19 % | 173 | 18,6 % |
| Mittelstand | 48 % | 448 | 48,1 % |
| Arm | 21 % | 193 | 20,7 % |
| Slum | 4 % | 36 | 3,9 % |

Die Kategorie gehört zur Wohnung, nicht zum Haus. In Slate Row wohnen vier der fünf Kategorien, teils im selben Treppenhaus.

| Wohn- und Schlafräume | 1 | 2 | 3 | 4 | 5 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Wohnungen | 229 | 438 | 176 | 62 | 26 |

| Gebäudetyp | Häuser | Wohnungen |
| --- | ---: | ---: |
| Etagenhaus (`apartments`) | 10 | 308 |
| Tenement (`tenement`) | 10 | 213 |
| Loft (`loft`) | 6 | 119 |
| Haus in The Breakers (`villa`) | 7 | 74 |
| Apartmenthotel (`hotel`) | 1 | 70 |
| Laubengang (`gallery`) | 2 | 38 |
| Motel (`motel`) | 1 | 38 |
| Wohnturm (`tower`) | 1 | 26 |
| Reihenhaus (`row`) | 19 | 19 |
| Doppelhaushälfte (`semi`) | 5 Paare | 10 |
| Mobilheim (`trailer`) | 10 | 10 |
| Freistehendes Haus (`detached`) | 6 | 6 |

19 Häuser haben einen fahrenden Aufzug, 23 eine begehbare Dachterrasse und zwei einen Keller. Fünf Wohnungen liegen im Souterrain, 43 gehen über mehrere Ebenen. Dazu kommen 269 begehbare Balkone, 15 Waschküchen, 17 Räume für Müll und Fahrräder und neun Gemeinschaftsräume. 805 Wohnungen sind möbliert, 126 stehen bis auf Küche und Bad leer.

**The Breakers** ist nicht dichter geworden. Die 74 Wohnungen liegen in sieben Häusern, die dort schon standen. Gärten, Grundstücke und Abstände sind unverändert.

**Über Läden** wohnt man in 27 Chain Street über Seradine und in 29 Civic Avenue über Thimble & Tweed. Beide Geschäfte behalten ihre Räume und ihren eigenen Eingang. Die Ladenfronten in 4 und 14 Chain Street sowie 6 East Cut Lane sind ebenfalls geblieben, das Treppenhaus hat dort eine eigene Haustür.

## Kennungen und Nummern

Eine Wohnung heißt intern `<Haus>/<Wohnung>`, zum Beispiel `slate-chain-8/3d`. Die Hauskennung steht fest im Bauplan unter [`homes/sites`](../games/linden/klint/homes/sites). Die Wohnung ergibt sich aus Etage und Platz auf dem Flur. Reihenfolge beim Laden und Neustarts haben keinen Einfluss.

Hausnummern hängen klein am Eingang, passende Schilder neben jeder Wohnungstür. Sie dürfen sich ändern, die Kennung nicht.

Wer eine Wohnung **vor** einer anderen auf demselben Flur einfügt, verschiebt die Buchstaben dahinter. Der Test `klint_homes.stock` vergleicht deshalb den Bauplan mit der eingecheckten Liste. Weicht er ab, liegt die neue Fassung unter `build/klint-wohnungen.json`. Erst vergleichen, dann bewusst übernehmen.

Türen haben die Nummer `20000000 + Haus × 10000 + Etage × 1000 + Tür`, ihr Schloss liegt 500 darüber.

## Aufbau

Ein Haus ist eine Zeile Daten. Für ein Etagenhaus reicht eine Folge kurzer Codes je Seite des Flurs:

```lua
ground={"R2 H1 R3 F2 F3","F3 S1 E1 H1 W1 F2 F2"}, floors=5, roof=true
```

`F3` ist eine Wohnung über drei Fensterachsen, `S1` das Treppenhaus, `E1` der Aufzug. Ein angehängter Buchstabe wählt eine andere Kategorie. Alles Weitere entsteht daraus:

| Schritt | Modul |
| --- | --- |
| Bauplan und Bestand | [`sites`](../games/linden/klint/homes/sites), [`stock.lua`](../games/linden/klint/homes/stock.lua) |
| Grundriss je Etage | [`block.lua`](../games/linden/klint/homes/block.lua), [`gallery.lua`](../games/linden/klint/homes/gallery.lua), [`cottage.lua`](../games/linden/klint/homes/cottage.lua), [`flats.lua`](../games/linden/klint/homes/flats.lua) |
| Fenster passend zur Fassade | [`openings.lua`](../games/linden/klint/homes/openings.lua) |
| Wände, Decken, Treppen, Kollision | [`level.lua`](../games/linden/klint/homes/level.lua), [`walls.lua`](../games/linden/klint/homes/walls.lua), [`stairs.lua`](../games/linden/klint/homes/stairs.lua) |
| Möbel nach Raum und Kategorie | [`furnish.lua`](../games/linden/klint/homes/furnish.lua), [`pieces.lua`](../games/linden/klint/homes/pieces.lua) |
| Fassade, Eingang, Dach | [`facade`](../games/linden/klint/homes/facade) |
| Türen und Aufzug | [`access.lua`](../games/linden/klint/homes/access.lua), [`lift.lua`](../games/linden/klint/homes/lift.lua) |

Grundrisse stehen beim Start fest. Kollision und Möbel eines Erdgeschosses entstehen mit der Stadtzelle, obere Etagen erst, wenn jemand sie betritt. Der Client zeichnet Innenräume nur in der Nähe. [`ahead.lua`](../games/linden/klint/homes/ahead.lua) richtet Erdgeschosse auf dem Weg dorthin ein, höchstens eines pro Bild.

## Vorbereitet, noch nicht angeschlossen

**Mieten.** [`leases.lua`](../games/linden/klint/homes/leases.lua) kennt Mieter, weitere Schlüssel und Besucher je Wohnung. Die Türen fragen diese Rechte bereits ab. Ohne Vertrag ist eine Wohnung für alle offen. Es fehlen Vertragsabschluss, Miete, Speicherung und Bedienung.

**Einrichten.** [`layouts.lua`](../games/linden/klint/homes/layouts.lua) stellt Möbel frei auf, dreht und verschiebt sie, prüft Wände, Türen und andere Möbel und speichert je Wohnung eine Datei. Beim Laden ersetzt sie die losen Möbel, Küche und Bad bleiben. Es fehlen der Editor im Spiel, die Übertragung an andere Clients und das Laden beim Serverstart.

## Bekannte Grenzen

- Betten sind Möbel. Hinlegen geht dort nicht, weil im Netzprotokoll keine Bettplätze mehr frei sind. Sitzen funktioniert.
- Eine Figur kann höchstens sechs Ebenen über oder unter dem Erdgeschoss stehen. Im Wohnturm hält der Aufzug deshalb nur an ausgewählten Etagen, die übrigen sind von außen sichtbar und zählen nicht mit.
- In The Breakers bleibt das oberste Geschoss der Häuser geschlossen.
- Feuerleitern sind Fassade und nicht begehbar.
- Fenster lassen sich nicht öffnen. Balkontüren schon.
- Hinter den Fenstern nicht betretener Etagen zeigt die Fassade nur angedeutete Zimmer.

## Prüfen

| Befehl | Prüft |
| --- | --- |
| `./build/roleplaycity test klint_homes.stock` | Anzahl, Kennungen, Küche und Bad, Überlappungen, Fenster, Treppen, Aufzugschächte, Verteilung, The Breakers, eingecheckte Liste |
| `./build/roleplaycity test klint_homes.living` | Wohnungstüren, Mietrechte, alle Aufzüge, jedes Geländer, Möbel speichern und laden |
| `./build/roleplaycity test klint_homes.together` | Server und zwei Clients: offene Wohnungstür, Etage und Aufzugfahrt kommen bei beiden an |
| `./build/roleplaycity test klint_homes.walk_slate` und `walk_ashbank`, `walk_mills`, `walk_uptown` | geht mit dem Körper der Spielfigur vom Gehweg in jeden Raum jedes Hauses |
| `./build/roleplaycity test klint_collision` | Türen, Hauswände und Läden der ganzen Stadt |
