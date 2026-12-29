# Geld und Inventar in Lindenholm

Öffne mit **I** die Garderobe und wähle **B · Taschen & Geld**. Außerhalb der Garderobe bleibt **B** die Mikrofontaste. Der Wechsel zurück zur Garderobe erhält deine Anprobe. Mit **I** schließt du die Ansicht. Abgeschlossene Käufe und Zahlungen bleiben dabei bestehen.

**Q** und **E** wechseln die Reiter, **Tab** geht einen Reiter weiter. Du kannst direkt auf eine Zeile klicken oder mit Pfeilen und Mausrad auswählen. **Eingabe** und **Leertaste** führen die Auswahl aus, **Esc** führt eine Ebene zurück.

## Erste Runde

1. Gehe vom Start am Lindenkai durch die grüne Café-Tür an die Kasse. Öffne **I → B**. In Reichweite öffnet sich **Vor Ort**. Wähle zum Beispiel ein Croissant und bezahle bar oder mit Karte.
2. Unter **Taschen → Hosentaschen** siehst du die gekauften Waren und deinen ersten Proviant, ein Käsebrot und ein Mineralwasser. Wähle ein Lebensmittel zum Essen oder Trinken. Ist der entsprechende Bedarf bereits gedeckt, behältst du den Artikel.
3. Schließe das Inventar. Über **Tab → Gebäude** erreichst du die weiteren Verkaufsstellen. Gehe jeweils vom Ankunftspunkt ins Gebäude. Außerhalb der Reichweite zeigt **Vor Ort** die Standorte und ihr Angebot.
4. Bei **Korn & Koje** bekommst du einen Rucksack. An der Rezeption des **Motels Strandläufer** kannst du ein persönliches Schließfach erwerben. Öffne dort unter **Schlüssel** eine Tasche, wähle einen Gegenstand und dann **Einlagern**. Über den Fachschlüssel öffnest du das Fach zur Entnahme.

| Standort | Weg zur Bedienung | Angebot |
| --- | --- | --- |
| Café Linde | Kasse am Lindenkai | Croissant, Cappuccino und Wasser |
| Korn & Koje | Nach dem Eingang rechts an die Kasse | Wasser, Apfel, Käsebrot, Rucksack und Bankservice |
| Kutter & Klee | Links am Empfang | Küsteneintopf, Wasser und Cappuccino |
| Kuttermond | Zapfhahn am Tresen | Kaigold, Roter Priel und Wasser |
| Gängeviertel | Hinter dem Torbogen links zur alten Seilerei, dann an den Tresen | Fiktive RP-Rauschmittel, nur Barzahlung |
| Motel Strandläufer | Geradeaus bis zur Rezeption | Fachschlüssel und persönliches Schließfach |

Der Server prüft Stockwerk, Sichtlinie und höchstens 2,4 Meter Abstand zum jeweiligen [Bedienpunkt](../games/linden/economy/places.lua). Rucksack und Fachschlüssel kannst du je einmal kaufen. Gegenstände werden einzeln umgepackt. Pro Art passen höchstens acht Stück in einen Stapel. Das Spiel prüft Platz und Gewicht gemeinsam. Beim Kauf probiert es zuerst die Hosentaschen, dann den Rucksack. Sind beide voll, bleibt das Geld bei dir.

| Stauraum | Verschiedene Artikel | Höchstgewicht | Anschaffung |
| --- | ---: | ---: | ---: |
| Hosentaschen | 4 | 2 kg | Vorhanden |
| Rucksack | 6 | 6 kg | 25 € |
| Schließfach | 8 | 12 kg | 15 € |

## Gegenstände übergeben

Stellt euch wie für eine [gemeinsame Geste](emotes.md#zu-zweit) etwa einen Meter auseinander. Öffne **I → B → Taschen**, wähle in den **Hosentaschen** oder im **Rucksack** einen Artikel und dann **Übergeben**. Wähle die Person aus. Ihr braucht zwei gespeicherte Figuren. Ihr könnt euch auch ohne ausgetauschte Telefonnummern etwas geben.

Die andere Person sieht den Artikel und die Menge **1 Stück**. Sie kann innerhalb von zwölf Sekunden mit **Eingabe** annehmen oder mit **Esc** ablehnen. Bei Zustimmung holt deine Figur den Gegenstand hervor. Wenn beide Hände ihn halten, prüft der [Server](../games/linden/partners/handover.lua) erneut den Bestand und den Platz beim Gegenüber. Er versucht zuerst die Hosentaschen und dann den Rucksack. Für einen Artikel aus dem Schließfach musst du ihn vorher in eine Tasche umpacken.

**Beim Speichern beider Profile wechselt der Besitz.** Das geschieht während des Handkontakts nach etwa 1,4 Sekunden. Beide bekommen eine kurze Bestätigung. Bis dahin könnt ihr mit **Esc** oder durch Weggehen abbrechen. Auch bei fehlendem Platz, einem veränderten Ausgangsbestand oder einem Speicherfehler bleibt die Übergabe aus. Nach erfolgreicher Buchung beendet ein Abbruch oder eine Trennung nur noch die Bewegung. Andere Anwesende sehen die Übergabe. Die drei fiktiven RP-Rauschmittel sehen für sie wie ein verschlossenes Päckchen aus.

## Geld und Zahlungen

Neue und bestehende Profile bekommen einmalig **500 € Bargeld** und **5.000 € Bankguthaben**. Für jeweils **30 volle Minuten Onlinezeit** gehen **100 € Grundgehalt** auf das Konto. Auch angebrochene Minuten und Sekunden bleiben beim Abmelden erhalten. Die Zeit läuft während der aktiven Spielsitzung ab der abgeschlossenen Registrierung. Es gibt keine Offline-Zahlung. Die Anzeige unter **Gehalt** schätzt die verbleibende Zeit. Verbindlich ist die Gutschrift des Servers.

- **Bar kaufen** nutzt die Geldbörse, **Mit Karte kaufen** das Bankkonto. Kleidung bleibt kostenlos.
- **Einzahlen** und **Abheben** verschieben Geld zwischen Geldbörse und Bankkonto. Stell dich vor einen Automaten der Inselbank oder geh bei Korn & Koje an die Kasse. Öffne **I → B → Geld**. Außerhalb der Reichweite zeigt dir die Auswahl **Standorte** den Weg.
- Für eine Zahlung an eine andere Figur tauscht ihr zuerst über **P → Kontakte** eure Telefonnummern aus. Für **Bargeld geben** braucht ihr Sichtkontakt auf derselben Ebene und höchstens 3,25 Meter Abstand. **Überweisen** geht am Automaten und an der Kasse von Korn & Koje auch an entfernte Kontakte. Der Empfänger muss online sein.
- Wähle die Person, gib zum Beispiel `12,50` ein und drücke **Prüfen**. Kontrolliere Name, Telefonnummer und Betrag. Erst **Bestätigen** sendet die Zahlung. Bei einem Verbindungsabbruch prüfe nach dem Wiederbeitritt zuerst deinen Bestand. Die [Rufnummer](smartphone.md) bleibt bei der Figur. Nach einem Neuanfang müsst ihr erneut Nummern tauschen.
- Jede Geldbörse und jedes Konto kann bis zu 999.999,99 € enthalten. Passt das Grundgehalt nicht vollständig aufs Konto, bleibt es fällig. Schaffe Platz, zum Beispiel durch eine Abhebung. Der Server holt die Gutschrift automatisch nach.

### Geldautomaten der Inselbank

Wähle das Ziel auf der Inselkarte mit **Tab**. Wenn du auf den Eingang schaust, steht der Automat am **Café Linde** am Lindenkai und bei **Baudi** links. Beim **Kuttermond** und bei **Fundstück** steht er rechts. Im **Motel Strandläufer** findest du ihn im Hof rechts vor der Rezeption, neben der ersten Außentreppe. Du erkennst ihn am türkisfarbenen Gehäuse mit dem Leuchtturm. Der Spielserver prüft für jede Buchung, ob du vor dem Automaten stehst und ihn ohne Hindernisse erreichst.

## Bedürfnisse und Wirkung

Hunger und Durst steigen ausschließlich online. Bei 0 % ist die Figur versorgt. Ohne Nachschub erreicht Hunger nach 100 Minuten 100 %, Durst nach 66 Minuten und 40 Sekunden. Bei 75 % warnt das Spiel und begrenzt das Lauftempo auf 3,25 m/s. Ab 95 % folgt eine dringende Warnung und die Figur kann noch gehen. Essen und Getränke senken die angezeigten Werte.

Kaigold und Roter Priel sind alkoholische Getränke. Hafennebel, Leuchtstaub und Mondflut sind frei erfundene RP-Artikel. Die [Artikelliste](../games/linden/economy/goods.lua) legt Preise, Platzbedarf, Zeit und die jeweilige Geschwindigkeitsgrenze fest. Gewicht zählt nur für den Transport. Ein Rausch dauert je nach Artikel zwei bis dreieinhalb Minuten Spielzeit. **Wirkung** zeigt die Restzeit. Ein weiterer Konsum erfordert eine zusätzliche Bestätigung mit vorausgewähltem **Abbrechen**. Wer trotzdem fortfährt, erhält eine Warnung und wird nach zehn Sekunden bewusstlos.

Bei 100 % Hunger oder Durst tritt ebenfalls Bewusstlosigkeit ein. Die Figur fällt sichtbar zu Boden. Ein Auto hält an, der Sitz wird frei, getragene Gegenstände werden losgelassen und ein Telefonat endet. Während der Erholung kannst du dich weder bewegen noch handeln oder sprechen. Nach **zwei Minuten Onlinezeit** wachst du automatisch auf. Die Wirkung endet und beide Bedürfnisse liegen bei höchstens 65 %. Bei einer Unterbrechung pausieren der Rausch, eine laufende Warnfrist und die Erholung. Meldest du dich nach einer Minute ab, zeigt der Countdown beim Wiederbeitritt noch **1:00 min**.

## Server und Spielstände

- [Geldbeträge und Intervall](../games/linden/economy/money.lua) sind in ganzen Cent und Online-Sekunden konfiguriert. [Bedürfnisse und Erholungsdauer](../games/linden/economy/needs.lua) verwenden dieselbe Zeitbasis. 60 Simulationsschritte ergeben eine Sekunde.
- [Profilversion 5](../games/linden/character/save.lua) liest die Stände `linden1` bis `linden4` und ergänzt beim ersten Speichern den [Wirtschaftsdatensatz](../games/linden/economy/record.lua). Ein ungültiger Datensatz verhindert das Laden. Das Limit bleibt bei 2.048 Byte. Ein freigegebener [Neuanfang](charaktere.md#einmaliger-neuanfang) behält beide Salden und die Gehaltszeit. Taschen, Gegenstände und Schlüssel der bisherigen Figur entfallen.
- [Protokoll 12](../engine/protocol.lua) verlangt eine Spielversion mit Zugang zu Lebensmitteln, Warnungen und Geldbörse. Die öffentliche Pose nutzt die vorhandene Falldarstellung. Kontostand, Besitz, Bedürfnisse, Wirkung und Fristen bleiben privat. Der [Server](../games/linden/economy/service.lua) liefert den Bestand auf Anfrage und nach Aktionen. Dazwischen verschickt er nur gezielte Hinweise zu Übergängen und Gutschriften. Ein offenes Menü schätzt die Zeit lokal.
- Der Server prüft Artikel, Preise, Reichweite, Empfänger, Platz, Betrag und den letzten bestätigten Stand. Jede erfolgreiche Änderung von Geld oder Besitz verbraucht eine Revisionsnummer. Ein erneuter Versuch mit derselben Revision kann die Buchung nicht wiederholen. Eine ausbleibende Antwort führt zu keiner automatischen Zahlungswiederholung.
- Änderungen einzelner Profile werden vor der Bestätigung gespeichert. Für eine Zahlung oder Gegenstandsübergabe zwischen zwei Figuren veröffentlicht der [Profilspeicher](../engine/profiles.lua) zuerst beide vollständigen Zielstände gemeinsam in `profile-pair.txn`. Vor der Veröffentlichung bleibt bei Fehlern alles beim alten Stand. Danach ist die Buchung verbindlich. Nach einer Unterbrechung schreibt der Server beide Zielstände vor weiteren Lese- oder Schreibzugriffen erneut. Ein verbliebenes Journal gehört zum Profilbestand und muss bei Sicherungen erhalten bleiben.
- Pro Profilverzeichnis darf genau ein Server schreiben. Der Speicher setzt atomaren Dateiaustausch im selben Dateisystem voraus. Die Lua-Dateischnittstelle garantiert kein physisches Synchronisieren bei Stromausfall. Die regelmäßigen Sicherungen der laufenden Zeit können bei einem Prozessabsturz einige Sekunden zurückliegen.
- Bei einem LAN-Server ohne `RPC_PROFILES` bleiben bis zu 1.024 unterschiedliche Anmeldenamen samt Profil im Arbeitsspeicher. Ist die Liste voll, sind nur Wiederanmeldungen möglich. Ein Serverneustart beendet die Runde und löscht diese flüchtigen Profile. Dauerhafte LAN-Profile brauchen ein separates Verzeichnis in `RPC_PROFILES`. Im LAN kann sich jeder unter einem frei gewählten Namen anmelden. Nutzt diese Betriebsart nur mit vertrauten Mitspielern. Im öffentlichen Betrieb übernimmt das Gateway die Zuordnung zu Konten.

## Prüfung

Die Suite `roleplaycity-server test economy` prüft alte Profile, Größenlimit, Fehler beim Speichern, unterbrochene Zahlungen, Sitzungswechsel, Gehalt, Erholung, Fahrzeug, Sitz, Bett, Leiter und Lasten. Sie läuft sämtliche Verkaufsstellen mit normaler Spielbewegung ab und nutzt für den Verbindungstest ausschließlich Loopback und temporäre Profile. `roleplaycity test economy` ergänzt Tastatur, Maus, Betragseingabe und Zahlungsfreigabe. `roleplaycity check3d economy` erzeugt Kontrollbilder in 1.280 × 800 und 560 × 420 Pixeln.
