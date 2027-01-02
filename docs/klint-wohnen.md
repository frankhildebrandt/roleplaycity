# Wohnen auf Klint

Klint hat **938 abgeschlossene Wohnungen in 98 Häusern**. Jede hat eine Küche mit Spüle und Herd, ein Bad mit WC, Waschbecken und Dusche oder Wanne, einen bis acht Wohn- und Schlafräume und genau eine Wohnungstür. Alle Räume liegen an ihrem tatsächlichen Platz im Haus und sind von der Straße aus zu Fuß erreichbar. Die Häuser gehören der Stadt. Sie vermietet jede Wohnung [für 30 Tage](#wohnung-mieten), kaufen kann man noch keine.

Die vollständige Liste mit allen Kennungen, Räumen und Türen steht maschinenlesbar in [klint-wohnungen.json](klint-wohnungen.json).

## Bestand

| Viertel | Häuser | Wohnungen | Prägung |
| --- | ---: | ---: | --- |
| Slate Row | 10 | 211 | Tenements mit Feuerleitern, Souterrain und Läden im Erdgeschoss |
| Ashbank | 29 | 205 | Etagenhäuser mit Aufzug, ein Studiohaus, Reihenhäuser, Doppelhäuser und freistehende Häuser |
| Press Lane | 4 | 129 | Fabriklofts und ein Apartmenthotel |
| Gilt Terrace | 4 | 104 | gehobene Etagenhäuser, zwei davon über Läden |
| The Breakers | 24 | 40 | 17 Villen am Wasser, dazu 23 Etagenresidenzen in sieben vorhandenen Häusern |
| Mist Wharf | 2 | 70 | Kaihaus und Tidewater Motor Lodge |
| Spindle Yard | 3 | 60 | umgebaute Fabriken |
| Cinder Works | 2 | 38 | Laubenganghäuser |
| Crown Point | 2 | 31 | Wohnturm und Ateliers über einem Tonstudio |
| Ironhook | 18 | 50 | das Hotel The Layover am Flughafen, sieben Reihenhäuser und zehn Mobilheime |

| Kategorie | Plan | Bestand | Anteil |
| --- | ---: | ---: | ---: |
| Reich | 6 % | 49 | 5,2 % |
| Gehobener Mittelstand | 19 % | 214 | 22,8 % |
| Mittelstand | 50 % | 448 | 47,8 % |
| Arm | 21 % | 191 | 20,4 % |
| Slum | 4 % | 36 | 3,8 % |

Der Plan gilt für die Stadt ohne The Layover, dessen 33 Suiten alle zum gehobenen Mittelstand zählen. Die Kategorie gehört zur Wohnung, nicht zum Haus. In Slate Row wohnen vier der fünf Kategorien, teils im selben Treppenhaus.

| Wohn- und Schlafräume | 1 | 2 | 3 | 4 | 5 | 7 | 8 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Wohnungen | 199 | 529 | 157 | 39 | 4 | 8 | 2 |

| Gebäudetyp | Häuser | Wohnungen |
| --- | ---: | ---: |
| Etagenhaus (`apartments`) | 10 | 308 |
| Tenement (`tenement`) | 10 | 211 |
| Loft (`loft`) | 6 | 119 |
| Haus in The Breakers (`villa`) | 7 | 23 |
| Apartmenthotel (`hotel`) | 2 | 103 |
| Laubengang (`gallery`) | 2 | 38 |
| Motel (`motel`) | 1 | 38 |
| Wohnturm (`tower`) | 3 | 36 |
| Reihenhaus (`row`) | 19 | 19 |
| Villa (`mansion`) | 17 | 17 |
| Doppelhaushälfte (`semi`) | 5 Paare | 10 |
| Mobilheim (`trailer`) | 10 | 10 |
| Freistehendes Haus (`detached`) | 6 | 6 |

22 Häuser haben einen fahrenden Aufzug, 27 eine begehbare Dachterrasse und zwei einen Keller. Fünf Wohnungen liegen im Souterrain, 59 gehen über mehrere Ebenen. Dazu kommen 293 begehbare Balkone, 17 Waschküchen, 24 Räume für Müll und Fahrräder und 26 Gemeinschaftsräume. 821 Wohnungen sind möbliert, 117 stehen bis auf Küche und Bad leer.

**The Breakers** ist nicht dichter geworden. In den sieben Apartmenthäusern, die dort schon standen, gehört jede Etage einer einzigen Residenz mit 190 bis 246 m². Gärten, Grundstücke und Abstände sind unverändert.

Jede Residenz hat einen offenen Wohnraum mit Kamin, Tafel und Kücheninsel hinter der Terrasse, eine Eigentümersuite mit Ankleide und Bad sowie einen eigenen Bereich für Gäste. In den vier tiefen Häusern kommt ein Eckzimmer dazu, abwechselnd Arbeits- und Gästezimmer. Aufzug und Treppe enden vor einer einzigen Wohnungstür. Im Erdgeschoss wohnt niemand, dort liegen Lobby, Salons und Nebenräume. Der Grundriss steht in [`residence`](../games/linden/klint/homes/residence), `suite` im Bauplan zählt die Fensterachsen links vom Treppenhaus.

**Die Villen am Crown Walk** in erster und zweiter Reihe zum Wasser gehören je einer Familie: 4, 8, 10 und 12 Crown Walk, alle sieben Häuser am Beacon Point und die ungeraden Nummern 1 bis 9 am Belmont Drive. Garage, Eingangshalle und Kamin liegen unten, oben öffnen sich die Zimmer auf die Sonnendecks. Form und Glasfronten der Häuser sind geblieben. 2 und 6 Crown Walk waren schon vorher begehbar und zählen hier nicht mit.

Jedes Haus in The Breakers trägt die Handschrift eines von neun gedachten Architekten, zum Beispiel heller Werkstein mit hohen Fenstern, dunkle Zedernlamellen oder tiefroter Backstein mit hellen Bändern. Zur Straße und zu den Nachbarn stehen ruhige Wände, zum Garten öffnen sich die geschlossenen Villen mit breiten Schiebetüren. Die fensterlosen Seiten der Apartmenthäuser tragen Fugen oder Gesimse und ein hohes Feld aus Lamellen, Lisenen oder Kletterpflanzen. Mauerwerk, Kanten, Holz, Öffnungen, Geländer und Dach gehören jeweils zusammen und stehen in [`breakers/finishes.lua`](../games/linden/klint/breakers/finishes.lua). Bei den Villen wählt das Spiel die Handschrift, deren nächstes Beispiel am weitesten entfernt steht. Die 20 Apartmenthäuser sind in [`breakers/homes.lua`](../games/linden/klint/breakers/homes.lua) einzeln festgelegt, mit Geländer, Schiebeläden und Markisen. Vor bewohnten Etagen schließt eine Wand nur dort, wo der Grundriss kein Fenster hat.

**15 Net Loft Road** ist das größte Grundstück von The Breakers und schließt die Reihe im Südosten ab. Unten liegen Halle, Kino, Wellnessbad, Garage und der offene Wohnraum mit Küche, oben die Schlafzimmer, darüber die Dachterrasse. Im Garten stehen Pool, Whirlpool, Sauna, Feuerstelle und eine überdachte Fanlounge mit Leinwand. Jeder Raum ist begehbar, jeder Sitz und jeder Liegeplatz lässt sich benutzen. Grundriss und Möbel stehen in [`villa/estate.lua`](../games/linden/klint/homes/villa/estate.lua) und [`villa/estate_decor.lua`](../games/linden/klint/homes/villa/estate_decor.lua), der Garten in [`breakers/estate`](../games/linden/klint/breakers/estate), die Modelle entstehen in [`examples/suedkap`](../examples/suedkap).

**The Layover** in 5 Approach Road liegt gegenüber vom Terminal. Über der Lobby mit Rezeption, Sitzgruppen und Frühstücksräumen folgen fünf Etagen mit zusammen 33 Suiten von 74 bis 111 m², darüber eine Dachterrasse mit zwei beschatteten Lounges, Tischen und Liegestühlen. Der Aufzug hält auf allen Ebenen. Im [Bauplan](../games/linden/klint/homes/sites/gateway.lua) setzt `glazed` die Breite und Höhe der Scheiben und verglast auch das Erdgeschoss, `form` nennt die Wohnungen Suite.

**Über Läden** wohnt man in 27 Chain Street über Seradine und in 29 Civic Avenue über Thimble & Tweed. Beide Geschäfte behalten ihre Räume und ihren eigenen Eingang. Die Ladenfronten in 4 und 14 Chain Street sowie 6 East Cut Lane sind ebenfalls geblieben, das Treppenhaus hat dort eine eigene Haustür.

**Foghorn Sound** in 10 Ravenmere Drive ist ein Studiohaus. Über Empfang, Briefkästen und drei leeren Ladenlokalen liegen drei Etagen Tonstudio mit eigener Treppe, darüber die Ateliers 8A, 8B, 9A und 9B auf zwei Etagen, ebenfalls mit eigener Treppe. Ganz oben liegt das Penthouse 12A mit Dachterrasse zum Park. Zwei Aufzüge und das zentrale Treppenhaus führen vom Erdgeschoss bis nach oben. Im Treppenhaus geht es an den verschlossenen Türen der freien Etagen vorbei, der Aufzug hält dort nicht. Der Bauplan steht in [`sites/studios.lua`](../games/linden/klint/homes/sites/studios.lua), `near` und `far` nennen die Höhen der beiden Podeste je Ebene. Das Treppenhaus entsteht in [`studio/ascent.lua`](../games/linden/klint/homes/studio/ascent.lua), die Fassade in [`studio/shell.lua`](../games/linden/klint/homes/studio/shell.lua), Grundriss und Einrichtung in [`studio/foghorn`](../games/linden/klint/homes/studio/foghorn).

**Dredgeline** in 26 East Cut Avenue folgt demselben Aufbau mit eigenem Grundriss. Neben Malik Foods liegen der Empfang und zwei leere Ladenlokale, darüber drei Etagen Tonstudio. Die Ateliers 7A, 7B, 8A und 8B gehören einem Wandmaler, einer Schweißerin, einem Turnschuhdesigner und einer Tänzerin. Das Loft 11A nimmt das Ostende des Daches ein, seine Terrasse das Westende. Den Bauplan enthält [`studio/dredgeline`](../games/linden/klint/homes/studio/dredgeline).

## Kennungen und Nummern

Eine Wohnung heißt intern `<Haus>/<Wohnung>`, zum Beispiel `slate-chain-8/3d`. Die Hauskennung steht fest im Bauplan unter [`homes/sites`](../games/linden/klint/homes/sites). Die Wohnung ergibt sich aus Etage und Platz auf dem Flur. Reihenfolge beim Laden und Neustarts haben keinen Einfluss.

Hausnummern hängen klein am Eingang, passende Schilder neben jeder Wohnungstür. Sie dürfen sich ändern, die Kennung nicht. Reicht die Wand neben der Klinke nicht, wechselt das Schild auf die Seite der Bänder. `klint_homes.plates` prüft, dass jede Nummer frei auf einer Wand liegt.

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
| Grundriss je Etage | [`block.lua`](../games/linden/klint/homes/block.lua), [`gallery.lua`](../games/linden/klint/homes/gallery.lua), [`cottage.lua`](../games/linden/klint/homes/cottage.lua), [`villa`](../games/linden/klint/homes/villa), [`flats.lua`](../games/linden/klint/homes/flats.lua) |
| Fenster passend zur Fassade | [`openings.lua`](../games/linden/klint/homes/openings.lua) |
| Wände, Decken, Treppen, Kollision | [`level.lua`](../games/linden/klint/homes/level.lua), [`walls.lua`](../games/linden/klint/homes/walls.lua), [`stairs.lua`](../games/linden/klint/homes/stairs.lua) |
| Platz zwischen Tür und Querwand | [`clearance.lua`](../games/linden/klint/homes/clearance.lua) |
| Türrahmen, bei Außentüren nur innen, an Glastüren schlanke Profile auf beiden Seiten | [`frames.lua`](../games/linden/klint/homes/frames.lua), [`glassframes.lua`](../games/linden/klint/homes/glassframes.lua) |
| Einbauschränke und Abstellkammern unter der untersten Treppe | [`understair.lua`](../games/linden/klint/homes/understair.lua), [`understair`](../games/linden/klint/homes/understair) |
| Schiebetüren für kleine Bäder | [`pocket.lua`](../games/linden/klint/homes/pocket.lua) |
| Küche und Bad, immer vollständig | [`outfit.lua`](../games/linden/klint/homes/outfit.lua) |
| Möbel nach Raum und Kategorie | [`furnish.lua`](../games/linden/klint/homes/furnish.lua), [`pieces.lua`](../games/linden/klint/homes/pieces.lua), [`ensembles.lua`](../games/linden/klint/homes/ensembles.lua) |
| Bilder an freier Wand | [`hanging.lua`](../games/linden/klint/homes/hanging.lua) |
| Wandflächen, Decken, Vorhänge, Teppiche und Spuren der Bewohner | [`dressing`](../games/linden/klint/homes/dressing) |
| Platz zum Gehen | [`placing.lua`](../games/linden/klint/homes/placing.lua), [`room.lua`](../games/linden/klint/homes/room.lua), [`walkable.lua`](../games/linden/klint/homes/walkable.lua) |
| Fassade, Eingang, Dach | [`facade`](../games/linden/klint/homes/facade) |
| Aufbauten und Möbel auf den Dächern | [Dächer](klint-daecher.md) |
| Türen und Aufzug | [`access.lua`](../games/linden/klint/homes/access.lua), [`lift.lua`](../games/linden/klint/homes/lift.lua), Kabine und Portal in [`cabin.lua`](../games/linden/klint/homes/cabin.lua) |

Mit `spacious=true` bekommt ein Haus breite Fensterachsen von gut vier Metern, einen 2,2 m breiten Hausflur und größere Dielen. Wohn- und Schlafräume sind dann mindestens 4,2 m breit. Kleine Wohnungen haben einen offenen Schlafbereich am Wohnzimmer, in Einzimmerwohnungen liegt er 2,5 m breit neben der Küche. `d` gibt die Tiefe des Hauses an, die Straßenfront bleibt stehen. Musterhaus ist 2 Mason Street mit 24 statt 18 m Tiefe.

Ein Möbel bleibt nur stehen, wenn danach noch jede Tür des Raums und jedes andere benutzte Stück erreichbar ist: eine Bettseite, die Front von Schrank, Küche, WC, Waschbecken, Dusche und Wanne. Offene Türblätter zählen dabei als Hindernis. Passt die gewünschte Küche oder das gewünschte Bad nicht, kommt die nächstkleinere Ausstattung. Passt auch die kleinste nicht, bricht der Aufbau mit einer Fehlermeldung ab.

Die Ausstattung in `dressing` entsteht nur im Client und hat keine Kollision. Kennung, Kategorie und Raum bestimmen Muster, Farben und Gegenstände, deshalb sehen alle Spieler dieselbe Wohnung. Wer selbst eingerichtet hat oder leer gemietet hat, behält Wände, Decken und Vorhänge, bekommt aber keine fremden Sachen. `klint_homes.dressing` prüft alle Etagen auf freie Türen und gleiche Ergebnisse, dazu Briefkästen in jedem Haus und Spuren der Bewohner in Eingängen und ärmeren Schlafzimmern.

In den ärmeren Vierteln wohnt in jedem Schlafzimmer jemand Bestimmtes, etwa eine Familie, ein Schichtarbeiter oder ein Durchreisender. Die Listen dafür stehen in [`tenants.lua`](../games/linden/klint/homes/dressing/tenants.lua). Was in Eingängen, Fluren und neben Wohnungstüren steht, legt [`hallways.lua`](../games/linden/klint/homes/dressing/hallways.lua) je Kategorie fest. The Layover hat mit `hotel` eine eigene Kategorie, seine Stücke stehen in [`lodge.lua`](../games/linden/klint/homes/dressing/things/lodge.lua). Findet ein Gegenstand keinen freien Platz, entfällt er.

Grundrisse stehen beim Start fest. Kollision und Möbel eines Erdgeschosses entstehen mit der Stadtzelle, obere Etagen erst, wenn jemand sie betritt. Der Client zeichnet Innenräume nur in der Nähe, in Häusern mit Glasfronten ab 85 m. [`ahead.lua`](../games/linden/klint/homes/ahead.lua) richtet Erdgeschosse auf dem Weg dorthin ein, höchstens eines pro Bild.

## Wohnung mieten

Eine freie Wohnung steht allen offen. Geh hinein und sieh sie dir an. Vor der Tür nennt ein Hinweis Größe und Miete. Die App **Wohnen** auf Telefon und Tablet zeigt unter **Wohnungen** alle Häuser mit freien Wohnungen, das nächste zuerst. Unter **Lager** stehen [Garagen und Container](lager.md).

**Mieten.** Stell dich vor die Wohnungstür oder in die Wohnung und öffne **Wohnen**. Prüfe Miete, Enddatum und Kontostand und bestätige. Die Miete geht einmalig vom Bankkonto ab, Bargeld nimmt die Stadt nicht. Sie fließt in die [Stadtkasse](geldkreislauf.md#stadtkasse). Jede Figur kann bis zu sechs Verträge gleichzeitig haben, zum Beispiel eine zweite Wohnung als Lager. **Gemietet** zeigt sie alle, der nächste Ablauf steht oben. Bestätigen zwei gleichzeitig, bekommt sie die erste Person. Die zweite zahlt nichts.

**Preis.** Die Projektleitung kann die Preise [ändern](geldkreislauf.md#einen-betrag-ändern). Zu Beginn besteht die Miete aus 60 EUR Grundbetrag und einem Preis je Quadratmeter, gerundet auf 5 EUR.

| Kategorie | In der App | Je m² für 30 Tage |
| --- | --- | ---: |
| Slum | Einfachst | 4,00 EUR |
| Arm | Einfach | 5,50 EUR |
| Mittelstand | Solide | 8,00 EUR |
| Gehobener Mittelstand | Gehoben | 12,00 EUR |
| Reich | Luxus | 16,00 EUR |

Die günstigste Wohnung kostet 155 EUR, die größte Villa 11.565 EUR.

**Abschließen.** Nach dem Vertrag ist die Tür abgeschlossen. **E** öffnet sie mit Schlüssel, **F** schließt auf oder ab. Die Tür fällt von selbst zu und bleibt dann verschlossen. Von innen öffnet sie jeder, auch ohne Schlüssel. Niemand ist eingesperrt. Liegt vor dir eine verletzte Person oder eine Tasche, gilt **F** zuerst ihr.

**Schlüssel.** In der App gibst du Kontakten, die neben dir stehen, einen Schlüssel, höchstens acht. Zurückholen geht von überall, auch wenn die Person nicht da ist. Die Liste zeigt die Namen aus deinem Kontaktbuch. Ist die Datenbank des Servers gerade gestört, lehnt die App Schlüssel und Auszug ab. Abschließen geht weiter. Wer einen Schlüssel hat, darf die Tür auf- und abschließen, Besuch einlassen und die Schränke benutzen.

**Klingel.** An einer verschlossenen fremden Tür klingelst du mit **E**. Alle mit Schlüssel bekommen eine Meldung und können dich 30 Sekunden lang von überall einlassen oder ablehnen. Sie sehen deinen Namen aus ihrem Kontaktbuch, sonst „Unbekannt“. Bleib so lange an der Tür. Ob gerade jemand erreichbar ist, erfährst du nicht.

**Schränke.** Jeder Kleiderschrank und die Küchenzeile sind eigene [Schränke](wirtschaft.md#schränke-und-regale) mit je 128 Feldern und 96 kg. **E** öffnet den, vor dem du stehst. Sie gehören zur Wohnung: Was im Schlafzimmer liegt, findest du nur dort.

**Verlängern und Ende.** 72 Stunden, 24 Stunden und eine Stunde vor Ablauf kommt eine Erinnerung, sonst bei der nächsten Anmeldung. Verlängern geht von überall um weitere 30 Tage, höchstens einmal im Voraus. Von selbst wird nie etwas abgebucht. Ohne Verlängerung fällt die Wohnung an die Stadt zurück, und alle Schlüssel verlieren ihre Gültigkeit. Dasselbe passiert bei **Ausziehen**. Geld zurück gibt es dafür nicht.

Deine Sachen bleiben erhalten. Du holst sie am Schalter der **Klint City Hall** ab, 14 Civic Avenue im Erdgeschoss. Dort stehen sie noch nach Schränken getrennt in der Liste, höchstens fünf auf einmal. Die App zeigt den Weg. Die Stadt gibt dort nur heraus. Wer die Wohnung als Nächstes mietet, findet leere Schränke vor. Mietest du sie selbst wieder, liegt alles, was du nicht abgeholt hast, an seinem alten Platz.

Stirbt eine Figur, [enden auch ihre Mietverträge](charaktertod.md#was-bleibt-und-wie-es-weitergeht). Ihre Sachen bekommt dann niemand mehr.

Wer sich in einer Wohnung abmeldet, die inzwischen jemand anderes gemietet hat, steht beim nächsten Mal vor ihrer Tür.

### Regeln im Code

- [`leases.lua`](../games/linden/klint/homes/leases.lua) führt die Verträge und schreibt sie in die Tabellen `rentals` und `rental_keys`. Ein Vertrag nennt die Wohnung mit ihrer Kennung aus Haus und Lage, etwa `slate-mason-6/2a`. Neue Häuser und andere Hausnummern ändern daran nichts. Die Kennung eines Hauses darf deshalb nie wechseln.
- [`rent.lua`](../games/linden/tenancy/rent.lua) rechnet die Miete aus Kategorie und Fläche. Neue Wohnungen sind ohne weiteren Eintrag mietbar. Eine unbekannte Kategorie kostet so viel wie Mittelstand.
- [`access.lua`](../games/linden/klint/homes/access.lua) entscheidet über jede Wohnungstür, [`service.lua`](../games/linden/tenancy/service.lua) über Miete, Schlüssel und Ablauf, [`bell.lua`](../games/linden/tenancy/bell.lua) über die Klingel. `charge` bucht die Miete vom Konto der Figur in die [Stadtkasse](geldkreislauf.md#stadtkasse).
- [`cupboard.lua`](../games/linden/tenancy/cupboard.lua) benennt jeden Schrank nach Raumart und laufender Nummer im Grundriss, etwa `bed2`. Neue Möbel ändern daran nichts. Wird ein Raum umgewidmet, wartet sein Inhalt an der City Hall. [`cupboards.lua`](../games/linden/tenancy/cupboards.lua) bewahrt den Inhalt auf.
- Polizei und Brecheisen öffnen keine Wohnungstür. Der Einbruch folgt später.

## Vorbereitet, noch nicht angeschlossen

**Einrichten.** [`layouts.lua`](../games/linden/klint/homes/layouts.lua) stellt Möbel frei auf, dreht und verschiebt sie, prüft Wände, Türen und andere Möbel und speichert je Wohnung eine Datei. Beim Laden ersetzt sie die losen Möbel, Küche und Bad bleiben. Es fehlen der Editor im Spiel, die Übertragung an andere Clients und das Laden beim Serverstart.

## Bekannte Grenzen

- Hinlegen geht nur in 15 Net Loft Road. In allen anderen Wohnungen sind Betten Möbel, weil die freien Bettnummern im Netzprotokoll nur für ein Haus reichen. `rest=true` im Bauplan vergibt sie. Sitzen funktioniert überall.
- Eine Figur kann höchstens sechs Ebenen über oder unter dem Erdgeschoss stehen. Im Wohnturm und in den Studiohäusern hält der Aufzug deshalb nur an ausgewählten Etagen, die übrigen sind von außen sichtbar und zählen nicht mit.
- In den sieben Mehrfamilienhäusern in The Breakers bleibt das oberste Geschoss geschlossen.
- Feuerleitern sind Fassade und nicht begehbar.
- Fenster lassen sich nicht öffnen. Balkontüren schon.
- Hinter den Fenstern nicht betretener Etagen malt die Fassade die Art des Zimmers, das dort wirklich liegt, aber nicht dessen Möbel ([`pictures.lua`](../games/linden/klint/homes/pictures.lua)). Häuser mit Glasfronten zeigen ihre echten Räume, weiter als 85 m entfernt nur schlichtes Glas.

## Prüfen

| Befehl | Prüft |
| --- | --- |
| `./build/roleplaycity test klint_homes.stock` | Anzahl, Kennungen, Küche und Bad, Überlappungen, Fenster, Treppen, Aufzugschächte, Verteilung, The Breakers, eingecheckte Liste |
| `./build/roleplaycity test klint_homes.estate` | geht 15 Net Loft Road samt Garten ab, setzt sich auf jeden Platz, legt sich auf jede Liege und steht wieder auf |
| `./build/roleplaycity test klint_homes.studios` | steigt im zentralen Treppenhaus bis unter das Dach und zurück, fährt mit beiden Aufzügen zugleich und benutzt jeden Sitz in beiden Studiohäusern |
| `./build/roleplaycity test klint_homes.pictures` | jedes gemalte Fenster zeigt die Art des Zimmers dahinter |
| `./build/roleplaycity test klint_homes.spacious` | Mindestbreiten und offene Schlafbereiche in den breiten Häusern |
| `./build/roleplaycity test klint_homes.frames` | jede Tür außer Aufzügen hat Futter und Bekleidung auf jeder Raumseite, keine Bekleidung steckt in einer Querwand, Glastüren haben innen und außen Pfosten und Sturz, der Durchgang bleibt frei und kein Türblatt schlägt an einen Rahmen |
| `./build/roleplaycity test klint_homes.understair` | Einbauten unter der Treppe schließen ohne Lücke und Flimmern, die Treppe bleibt in beide Richtungen begehbar |
| `./build/roleplaycity test klint_homes.flanks` | Wände neben jeder Treppe halten bis zur letzten Stufe |
| `./build/roleplaycity test klint_homes.living` | Wohnungstüren, Mietrechte, alle Aufzüge, jedes Geländer, Möbel speichern und laden |
| `./build/roleplaycity test tenancy` | Miete, gleichzeitige Zusagen, Speicherfehler, Schlüssel, Klingel, Schrank, Ablauf und Abholung |
| `./build/roleplaycity test storage` | jeder Schrank jeder Wohnung für sich, mehrere Verträge, [Garagen und Container](lager.md) |
| `./build/roleplaycity test tenancy_flats` | jede Wohnung: Mieten an der Tür, erreichbarer Schrank, Rückkehr vor die Tür |
| `./build/roleplaycity-server test database` | mit `RPC_TEST_DATABASE`: Vertrag, Schlüssel und Restzeit über Neustart und Abwesenheit |
| `./build/roleplaycity check3d tenancy` | Bilder der App, der Hinweise und des Schranks unter `build/wohnen-*.png` |
| `./build/roleplaycity test klint_homes.fitted` | Spüle und Herd, WC, Waschbecken, Dusche oder Wanne in jeder Wohnung, Betten in möblierten Wohnungen, freier Weg in jeden Aufzug, Briefkästen an einer Wand mit freiem Platz davor |
| `./build/roleplaycity test klint_homes.hangings` | jedes Bild hängt vollständig an einer Wand, mit Platz für Türrahmen und ohne Fenster oder hohe Möbel davor, und jede Tür außer den Schiebetüren kleiner Bäder ist frei von Möbeln |
| `./build/roleplaycity test klint_homes.together` | Server und zwei Clients: offene Wohnungstür, Etage und Aufzugfahrt kommen bei beiden an |
| `./build/roleplaycity test klint_homes.walk_slate` und `walk_ashbank`, `walk_mills`, `walk_uptown` | geht mit dem Körper der Spielfigur vom Gehweg in jeden Raum jedes Hauses, dort neben jedes Bett und vor Schränke, Küche und Bad |
| `./build/roleplaycity test klint_collision` | Türen, Hauswände und Läden der ganzen Stadt |
