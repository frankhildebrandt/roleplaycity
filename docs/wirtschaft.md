# Geld und Inventar in Lindenholm

Öffne mit **Tab** dein Inventar. An der Kasse, am Automaten und am Tresen öffnet auch **E** die Ansicht. **P** wechselt zur Garderobe. Im Spiel schaltest du mit **B** das Mikrofon um und hältst **V** zum Sprechen gedrückt. Der Wechsel zurück zur Garderobe erhält deine Anprobe. Mit **Tab** oder **Esc** schließt du die Ansicht. Abgeschlossene Käufe und Zahlungen bleiben dabei bestehen.

**Q** und **E** wechseln die Reiter. Du kannst klicken oder mit Pfeilen und Mausrad auswählen. **Eingabe** und **Leertaste** öffnen die Aktionen zum Artikel oder führen die Auswahl aus. **Esc** bricht zuerst eine laufende Aktion ab und führt sonst eine Ebene zurück.

## Erste Runde

1. Gehe vom Start am Lindenkai durch die grüne Café-Tür an die Kasse. Drücke **E**. Es öffnet sich **Vor Ort**. Ziehe ein Croissant in den Einkaufskorb, wähle **Zur Kasse**, prüfe die Summe und bezahle mit Spielgeld.
2. Unter **Taschen** siehst du die gekauften Waren und deinen ersten Proviant, ein Käsebrot und ein Mineralwasser. Öffne per Rechtsklick das Menü zum Essen oder Trinken. Ist der entsprechende Bedarf bereits gedeckt, behältst du den Artikel.
3. Schließe das Inventar. Über **M → Gebäude** erreichst du die weiteren Verkaufsstellen. Gehe jeweils vom Ankunftspunkt ins Gebäude. Außerhalb der Reichweite zeigt **Vor Ort** die Standorte und ihr Angebot.
4. Bei **Korn & Koje** bekommst du einen Rucksack. An der Rezeption des **Motels Strandläufer** kannst du einen Fachschlüssel kaufen. Öffne dort unter **Schlüssel** dein Fach oder wechsle direkt zu **Taschen**. Ziehe Artikel zwischen den Taschen und dem Fach hin und her.

## Einkaufen

- **Ziehen oder anklicken** legt ein Stück in den Korb. Die Angabe links oben auf der Artikelkarte zeigt Breite und Höhe in Feldern. Der Korb zeigt Stückpreis, Menge, Zwischensummen und Gesamtpreis.
- Ein **Klick auf die Korbzeile** nimmt ein Stück heraus. Ein **Rechtsklick** entfernt die ganze Zeile. **Leeren** oder **Esc** verwirft den Korb. Auch beim Schließen des Inventars verfällt ein unbezahlter Korb.
- **Zur Kasse** öffnet die Prüfung. **Zurück zum Korb** ist vorausgewählt, auch **Esc** kehrt zum Bearbeiten zurück. Erst die Wahl von **Bar bezahlen** oder **Mit Karte bezahlen** bestellt alle Waren zusammen. Eine Anzeige nennt den verbleibenden Saldo. Im Gängeviertel ist nur Barzahlung möglich.
- Der Server prüft Stockwerk, Sichtlinie und höchstens 2,4 Meter Abstand zum [Bedienpunkt](../games/linden/economy/places.lua). Rucksack und Fachschlüssel kannst du je einmal kaufen. Ein neuer Rucksack bietet schon beim selben Einkauf Platz. Der Server verteilt die Ware möglichst auf freie Felder der Hosentaschen, dann des Rucksacks. Von dir platzierte Dinge bleiben liegen. Passt der Korb nicht vollständig oder fehlt Geld, bleibt der ganze Einkauf ungebucht.

| Standort | Weg zur Bedienung | Angebot |
| --- | --- | --- |
| Café Linde | Kasse am Lindenkai | Croissant, Cappuccino und Wasser |
| Korn & Koje | Nach dem Eingang rechts an die Kasse | Wasser, Apfel, Käsebrot, Rucksack und Bankservice |
| Kutter & Klee | Links am Empfang | Küsteneintopf, Wasser und Cappuccino |
| [Glutmöwe](pizzeria.md) | Theke vor dem Holzofen | Vier Pizzen zum Mitnehmen |
| [Lindwurm-Apotheke](lindwurm.md) | Theke vor der Schubladenwand, [nachts](lindwurm.md#nachtklappe) die Klappe in der Marktgasse | Verband, Wundsalbe, Wasser, auf [Rezept](erste-hilfe.md#rezepte) vier Schmerzmittel und Antibiotikum |
| Kuttermond | Zapfhahn am Tresen | Kaigold, Roter Priel und Wasser |
| Gängeviertel | Hinter dem Torbogen links zur alten Seilerei, dann an den Tresen | Fiktive RP-Rauschmittel, nur Barzahlung |
| [Thornvane](waffen.md), 17 Chain Street auf Klint | Nach dem Eingang rechts an die Kasse | Arbeitsmesser, Baseballschläger, Brechstange, Pistole und Rucksack |
| Hopper's gegenüber vom Terminal auf Klint | Geradeaus an den Tresen, linke Kasse | Hopper Classic, Pommes, Cola und Wasser |
| Tansy Drugs, 23 Civic Avenue auf Klint | Geradeaus, dann rechts an die Rezepttheke, [nachts](lindwurm.md#nachtklappe) die Klappe links im Schaufenster | Verband, Wundsalbe, Cola, Wasser, auf [Rezept](erste-hilfe.md#rezepte) vier Schmerzmittel und Antibiotikum |
| Krankenhaus in Lindenholm und East Cut Medical Center auf Klint | Am Empfang | [Verband und Defibrillator](erste-hilfe.md) |
| Motel Strandläufer | Geradeaus bis zur Rezeption | Fachschlüssel und persönliches Schließfach |

## Packen und Tauschen

Ein **Apfel** braucht ein Feld. Eine **Flasche** braucht zwei Felder direkt übereinander. Ein **Käsebrot** braucht zwei nebeneinander. In einen leeren Rucksack passen so sechs Flaschen Mineralwasser oder acht Äpfel. Zusätzlich zum [Raster](../games/linden/economy/space.lua) gelten die Grenzen für Gewicht und Sorten sowie höchstens acht Stück je Sorte und Behälter.

| Stauraum | Raster | Sorten | Höchstgewicht | Anschaffung |
| --- | ---: | ---: | ---: | ---: |
| Hosentaschen | 4 × 2 | 4 | 2 kg | Vorhanden |
| Rucksack | 6 × 2 | 6 | 6 kg | 25 € |
| Schließfach | 8 × 2 | 8 | 12 kg | 15 € |

| Größe | Artikel |
| --- | --- |
| 1 × 1 | Apfel, Croissant, Cappuccino, Pommes, Cola |
| 1 × 2 | Mineralwasser, Kaigold, Roter Priel, Baseballschläger, Brechstange |
| 2 × 1 | Käsebrot, Küsteneintopf, Hopper Classic, Arbeitsmesser, Pistole, Defibrillator |
| 1 × 1 pro Stapel | Hafennebel, Leuchtstaub, Mondflut, Verband, Wundsalbe, Schmerztabletten, Seeruh, Windstille, Tiefblau, Antibiotikum, Rezepte |

Halte die **linke Maustaste** auf einem Artikel und ziehe ihn auf freie Felder oder auf einen anderen Artikel zum Tauschen. Grün zeigt ein passendes Ziel, Rot eine blockierte Fläche. Bei einem Tausch müssen beide Artikel an ihren neuen Platz passen. Beim Ziehen eines Stapels wandert der ganze Stapel. Gleichartige Stapel aus zwei Behältern lassen sich durch Ablegen aufeinander zusammenfassen. Über **Rechtsklick** kannst du ein einzelnes Stück umpacken. **Esc**, Rechtsklick während des Ziehens und Loslassen außerhalb eines gültigen Ziels brechen ab.

**Altbestand** kennzeichnet Taschen aus früheren Spielständen, deren Inhalt mehr Platz braucht, als im neuen Raster verfügbar ist. Alle Stücke bleiben im ursprünglichen Behälter. Über Rechtsklick kannst du sie nutzen oder einzeln entnehmen. Sobald der Rest hineinpasst, erscheint automatisch das normale Raster.

Bei einer Jacke mit Verschluss erscheint im Taschenreiter über den Statuswerten
**V · Jacke öffnen** oder **V · Jacke schließen**. Klick oder **V** ändern
die Vorschau. Mit **P** kommst du zur Garderobe und mit **Eingabe** übernimmst du
den Entwurf. Außerhalb des Inventars bleibt **V** die Sprechtaste.

## Beim Pfandleiher

**Three Tides Pawn** in 45 East Cut Avenue auf Klint kauft einzelne Gegenstände aus Hosentaschen und Rucksack. Stell dich
an die Kasse, öffne mit **Tab** das Inventar und wähle per Rechtsklick **Verkaufen**. Der Preis steht im Menü und beträgt
rund 40 Prozent des Ladenpreises. Rezepte nimmt der Laden nicht an. Das Geld kommt bar in die Geldbörse. Zurückkaufen lässt sich nur, was ohnehin im
Laden liegt: Baseballschläger, Brechstange und Rucksack.

## Schnellleiste

Ziehe einen mitgeführten Artikel auf **1 bis 8** oder nutze den Rechtsklick für die nächste freie Taste. Ziehen innerhalb der Leiste verschiebt oder tauscht die Belegung. Mit **Rechtsklick → Taste lösen** entfernst du sie. Die Leiste verweist auf die Artikelart. Du behältst die Zuordnung beim Umpacken, nach dem letzten Verbrauch und beim nächsten Anmelden mit der Figur. Eine ausgegraute Null bedeutet, dass du den Artikel gerade nicht bei dir hast. Das Schließfach ist nur an der Rezeption zugänglich.

Drücke im Spiel eine belegte Ziffer, um **ein Stück** aus den Hosentaschen oder dem Rucksack zu verwenden. Gedrückthalten wiederholt den Verbrauch nicht. Die Leiste zeigt kurz das Ergebnis. Eine [Waffe](waffen.md) wird gezogen oder weggesteckt und nicht verbraucht. In Menüs, beim Schreiben, bei Telefonaten, Gesten und Fahrzeugfahrten sowie bei Bewusstlosigkeit bleiben die Ziffern für das Inventar gesperrt. Die Leiste kann keinen riskanten weiteren Konsum bestätigen.

## Geld und Zahlungen

Neue und bestehende Profile bekommen einmalig **500 € Bargeld** und **5.000 € Bankguthaben**. Für jeweils **30 volle Minuten Onlinezeit** gehen **100 € Grundgehalt** auf das Konto. Wer einen [Job](jobs.md#gehalt) hat, bekommt den Zuschlag des Rangs obendrauf. Auch angebrochene Minuten und Sekunden bleiben beim Abmelden erhalten. Die Zeit läuft während der aktiven Spielsitzung ab der abgeschlossenen Registrierung. Es gibt keine Offline-Zahlung. Die Anzeige unter **Gehalt** schätzt die verbleibende Zeit. Verbindlich ist die Gutschrift des Servers.

- **Bar bezahlen** nutzt die Geldbörse, **Mit Karte bezahlen** das Bankkonto. [Kleidung](kleidung.md) kostet Geld, im Laden weniger als beim Schneider.
- **Einzahlen** und **Abheben** verschieben Geld zwischen Geldbörse und Bankkonto. Stell dich vor einen Automaten der Inselbank oder geh bei Korn & Koje an die Kasse. Öffne **Tab → Geld**. Außerhalb der Reichweite zeigt dir die Auswahl **Standorte** den Weg.
- Für eine Zahlung an eine andere Figur tauscht ihr zuerst über **P → Kontakte** eure Telefonnummern aus. Für **Bargeld geben** braucht ihr Sichtkontakt auf derselben Ebene und höchstens 3,25 Meter Abstand. **Überweisen** geht von überall, im Inventar oder in der App **Langford Pay** auf dem [Telefon](geraete.md). Der Empfänger muss in deinem Kontaktbuch stehen und online sein.
- Wähle die Person, gib zum Beispiel `12,50` ein und drücke **Prüfen**. Kontrolliere Name, Telefonnummer und Betrag. Erst **Bestätigen** sendet die Zahlung. Bei einem Verbindungsabbruch prüfe nach dem Wiederbeitritt zuerst deinen Bestand. Die App wiederholt eine Zahlung ohne Antwort nicht von selbst.
- Ein **Bußgeld** der [Polizei](dienst.md#dienstakten-auf-dem-tablet) steht in **Langford Pay** über den Bewegungen. **Bezahlen** und danach **Sicher?** bucht den Betrag vom Konto ab. Bargeld nimmt die Polizei dafür nicht an, und bezahlte Bescheide kommen nicht zurück.
- Jede Geldbörse und jedes Konto kann bis zu 999.999,99 € enthalten. Passt das Gehalt nicht vollständig aufs Konto, bleibt es fällig. Schaffe Platz, zum Beispiel durch eine Abhebung. Der Server holt die Gutschrift automatisch nach.

### Geldautomaten der Inselbank

Wähle das Ziel auf der Inselkarte mit **M**. Wenn du auf den Eingang schaust, steht der Automat am **Café Linde** am Lindenkai und bei **Baudi** links. Beim **Kuttermond** und bei **Fundstück** steht er rechts. Im **Motel Strandläufer** findest du ihn im Hof rechts vor der Rezeption, neben der ersten Außentreppe. Du erkennst ihn am türkisfarbenen Gehäuse mit dem Leuchtturm. Der Spielserver prüft für jede Buchung, ob du vor dem Automaten stehst und ihn ohne Hindernisse erreichst.

## Bedürfnisse und Wirkung

Hunger und Durst steigen ausschließlich online. Bei 0 % ist die Figur versorgt. Ohne Nachschub erreicht Hunger nach 100 Minuten 100 %, Durst nach 66 Minuten und 40 Sekunden. Bei 75 % warnt das Spiel und begrenzt das Lauftempo auf 3,25 m/s. Ab 95 % folgt eine dringende Warnung und die Figur kann noch gehen. Essen und Getränke senken die angezeigten Werte.

Oben rechts erscheinen nur aktive Hinweise. Hunger und Durst bekommen ab 75 % ein Symbol mit Text, ab 95 % zusätzlich eine rote Warnfarbe und den Hinweis „Starker Hunger“ oder „Starker Durst“. Die Wirkung von Alkohol oder anderen RP-Gegenständen zeigt eine Restzeit. Wenn sie endet, verschwindet die Anzeige. Nach einem erneuten Beitritt stellt der Server aktive Hinweise für dich wieder her.

Kaigold und Roter Priel sind alkoholische Getränke. Hafennebel, Leuchtstaub und Mondflut sind frei erfundene RP-Artikel. Die [Artikelliste](../games/linden/economy/goods.lua) legt Preise, Platzbedarf, Zeit und die jeweilige Geschwindigkeitsgrenze fest. Gewicht zählt nur für den Transport. Ein Rausch dauert je nach Artikel zwei bis dreieinhalb Minuten Spielzeit. **Wirkung** zeigt die Restzeit. Ein weiterer Konsum erfordert eine zusätzliche Bestätigung mit vorausgewähltem **Abbrechen**. Wer trotzdem fortfährt, erhält eine Warnung und wird nach zehn Sekunden bewusstlos. [Gang und Sicht](rausch.md) verändern sich je nach Artikel. Den Gang sehen auch andere.

Bei 100 % Hunger oder Durst tritt ebenfalls Bewusstlosigkeit ein. Die Figur fällt sichtbar zu Boden. Ein Auto hält an, der Sitz wird frei, getragene Gegenstände werden losgelassen und ein Telefonat endet. Während der Erholung kannst du dich weder bewegen noch handeln oder sprechen. Nach **zwei Minuten Onlinezeit** wachst du automatisch auf. Ist die Klinik im Dienst, bleibt ihr [bis zu zehn Minuten](erste-hilfe.md#bewusstlos) Zeit zu helfen, und nach zwei Minuten stehst du mit **E** selbst auf. Die Wirkung endet und beide Bedürfnisse liegen bei höchstens 65 %. Bei einer Unterbrechung pausieren der Rausch, eine laufende Warnfrist und die Erholung. Meldest du dich nach einer Minute ab, zeigt der Countdown beim Wiederbeitritt noch **1:00 min**.

## Server und Spielstände

- [Geldbeträge und Intervall](../games/linden/economy/money.lua) sind in ganzen Cent und Online-Sekunden konfiguriert. [Bedürfnisse und Erholungsdauer](../games/linden/economy/needs.lua) verwenden dieselbe Zeitbasis. 60 Simulationsschritte ergeben eine Sekunde.
- [Profilversion 5](../games/linden/character/save.lua) liest die Stände `linden1` bis `linden4` und ergänzt beim ersten Speichern den [Wirtschaftsdatensatz](../games/linden/economy/record.lua). Die bisherigen Mengen und der Garagenteil `:G` bleiben erhalten. Bei eigener Anordnung oder belegten Tasten steht vor der Garage optional [`:S`](../games/linden/economy/slots.lua) mit den 36 möglichen Startfeldern und acht Tastenzuordnungen. Ohne eigene Anordnung ergibt sich das Raster aus dem Inhalt. Ein ungültiger Datensatz verhindert das Laden. Das Profillimit beträgt 4.096 Byte. Ein freigegebener [Neuanfang](charaktere.md#einmaliger-neuanfang) behält beide Salden und die Gehaltszeit. Taschen, Belegungen, Gegenstände und Schlüssel der bisherigen Figur entfallen.
- Im [öffentlichen Spielzustand](../engine/protocol.lua) bleiben Kontostand, Besitz, Tasten, Bedürfnisse, Wirkung und Fristen privat. Der [Server](../games/linden/economy/service.lua) liefert den Bestand nur der betroffenen Figur auf Anfrage und nach Aktionen. Bei belegten Tasten sendet er ihr die aktuelle Revision auch nach Wiederanmeldung, Aufwachen und Gutschriften. Das offene Menü schätzt die Zeit lokal. Ziehen, Vorschau und Änderungen am Korb erzeugen keine laufenden Netzwerkanfragen. [Gang und Sicht](rausch.md) verändern sich je nach Artikel. Den Gang sehen auch andere.
- Der Server prüft Artikel, Preise, Reichweite, Empfänger, Platz, Betrag und den letzten bestätigten Stand. Jede erfolgreiche Änderung von Geld oder Besitz verbraucht eine Revisionsnummer. Ein erneuter Versuch mit derselben Revision kann die Buchung nicht wiederholen. Eine ausbleibende Antwort führt zu keiner automatischen Zahlungswiederholung.
- Änderungen einzelner Profile werden vor der Bestätigung gespeichert. Für eine Zahlung zwischen zwei Figuren veröffentlicht der [Profilspeicher](../engine/profiles.lua) zuerst beide vollständigen Zielstände gemeinsam in `profile-pair.txn`. Vor der Veröffentlichung bleibt bei Fehlern alles beim alten Stand. Danach ist die Buchung verbindlich. Nach einer Unterbrechung schreibt der Server beide Zielstände vor weiteren Lese- oder Schreibzugriffen erneut. Ein verbliebenes Journal gehört zum Profilbestand und muss bei Sicherungen erhalten bleiben.
- Pro Profilverzeichnis darf genau ein Server schreiben. Der Speicher setzt atomaren Dateiaustausch im selben Dateisystem voraus. Die Lua-Dateischnittstelle garantiert kein physisches Synchronisieren bei Stromausfall. Die regelmäßigen Sicherungen der laufenden Zeit können bei einem Prozessabsturz einige Sekunden zurückliegen.
- Bei einem LAN-Server ohne `RPC_PROFILES` bleiben bis zu 1.024 unterschiedliche Anmeldenamen samt Profil im Arbeitsspeicher. Ist die Liste voll, sind nur Wiederanmeldungen möglich. Ein Serverneustart beendet die Runde und löscht diese flüchtigen Profile. Dauerhafte LAN-Profile brauchen ein separates Verzeichnis in `RPC_PROFILES`. Im LAN kann sich jeder unter einem frei gewählten Namen anmelden. Nutzt diese Betriebsart nur mit vertrauten Mitspielern. Im öffentlichen Betrieb übernimmt das Gateway die Zuordnung zu Konten.

## Prüfung

Die Suite `roleplaycity-server test economy` prüft alte Profile, Raster, Überlappungen, volle Taschen, Stapel, wiederholte Eingaben, Korbpreise, Profilgröße, Speicherfehler, unterbrochene Zahlungen, Sitzungswechsel, Gehalt und Erholung. Sie läuft sämtliche Verkaufsstellen mit normaler Spielbewegung ab und nutzt für den Verbindungstest ausschließlich Loopback und temporäre Profile. `roleplaycity test economy` ergänzt Schnellleiste, Fokus, Maus, Betragseingabe und Zahlungsfreigabe. `roleplaycity check3d economy retina` erzeugt unter `build/economy-*.png` Kontrollbilder für 1.280 × 800 und 560 × 420 logische Punkte. Bei einfacher Pixeldichte zeichnet der Test das Inventar zusätzlich mit doppelter Auflösung.
