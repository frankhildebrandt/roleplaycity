# Geldkreislauf

Geld kommt über Gehalt, Aufträge und Verkäufe beim Pfandleiher ins Spiel und verschwindet beim Einkaufen. In einem Laden, den ein [Betrieb](betriebe.md) von Spielern führt, geht es an diesen Betrieb. Bußgelder, Gebühren, Mieten und die Abgabe der Betriebe gehen an die **Stadtkasse**. Aus ihr bezahlt die Stadt ihre Löhne. Die Projektleitung sieht den ganzen Kreislauf im [Adminmenü](admin.md) unter **Wirtschaft** und stellt dort die Beträge ein.

## Was Spieler davon merken

- Alle bekommen je halbe Stunde Onlinezeit das [Grundgehalt](wirtschaft.md#geld-und-zahlungen), auch ohne Arbeit.
- Wer im Dienst ist, verdient dazu den [Lohn seines Rangs](jobs.md#gehalt). Auf einem neuen Server sind das bei Polizei, Klinik und Werkstatt 150 € je halbe Stunde.
- Der Lohn kommt aus der Stadtkasse, in einem [Betrieb](betriebe.md#löhne) ohne Mindestlohn vom Firmenkonto. Reicht die Stadtkasse nicht, gibt es am Zahltag trotzdem einen Mindestlohn von 100 €, höchstens aber den verdienten Betrag. Der Rest bleibt offen. An jedem weiteren Zahltag kommt davon wieder mindestens der Mindestlohn, auch wenn die Kasse leer ist und du seitdem nicht im Dienst warst. Ist genug Geld da, kommt alles auf einmal. Bruchteile eines Cents verfallen.
- Ändert die Projektleitung einen Betrag, gilt er sofort. Menüs und Aushänge zeigen immer den Wert des Servers.

## Die Seite Wirtschaft

Öffne **F5** und wähle **Wirtschaft**. Die Seite gibt es nur mit der Rolle der [Projektleitung](teamrechte.md). Der Server prüft das Recht bei jeder Anfrage neu. Offen aktualisiert sie sich alle fünf Sekunden.

| Bereich | Inhalt |
| --- | --- |
| Übersicht | Geld im Umlauf, die Bewegung des Tages, der Abgleich, Hinweise und ein Diagramm der letzten 30 Tage. Die Maus auf einem Tag zeigt die genauen Zahlen. |
| Quellen | Was je Quelle entstanden und verschwunden ist: heute, in 7 oder 30 Tagen oder seit Beginn |
| Beträge | Grundgehalt, Startgeld, Auslieferungen, Mindestlohn, Abgabe, Telefonzelle, Überführung, Mieten für Wohnungen, Garagen und Container, Abschlepphof und Bußgelder |
| Stadtkasse | Guthaben, offene Löhne, Fehlbetrag und Kassenbuch, dazu Zuschuss und Entnahme |
| Protokoll | Jede Änderung eines Betrags mit Person, Zeit, altem und neuem Wert |
| Telefonzellen | Wer von welchem [öffentlichen Telefon](telefonzellen.md) wen angerufen hat, mit Zeit und Dauer |

Übersicht und Quellen nennen keine Figuren und keine Konten. Namen stehen nur im Kassenbuch, im Protokoll und unter Telefonzellen.

### Einen Betrag ändern

1. Unter **Beträge** eine Zeile wählen und den neuen Wert tippen, zum Beispiel `45` oder `12,50`. Die Zeile über dem Feld nennt den erlaubten Bereich.
2. **Ändern** oder **Enter** drücken. Ist der neue Wert mehr als doppelt oder weniger als halb so groß wie der alte, fragt die Seite nach. Erst **Ja, wirklich** sendet ihn.
3. Der Wert gilt sofort für alle und übersteht einen Neustart. Was schon verdient, verhängt oder bezahlt ist, bleibt unverändert. Ein Bußgeld behält den Betrag, mit dem es ausgestellt wurde.

Zum **Zurücknehmen** unter **Protokoll** die Änderung wählen und die Rückfrage bestätigen. Das geht für die letzte noch gültige Änderung dieses Betrags, danach für die davor. Eine Rücknahme selbst lässt sich nicht zurücknehmen, dafür den Betrag neu eingeben. Auch Rücknahmen stehen im Protokoll.

Den Lohn eines Rangs stellst du weiterhin in der App [Jobs](jobs.md#gehalt) ein. Die **Abgabe** ist der Prozentsatz, den ein [Betrieb](betriebe.md#abgabe-an-die-stadt) von jedem Verkauf und jeder bezahlten Rechnung an die Stadt zahlt.

### Stadtkasse

Auf dieses Konto gehen Bußgelder, Überführungen, Auslösungen am Abschlepphof, Mieten und die Abgabe der Betriebe. Daraus kommen alle Löhne von Jobs ohne eigenes Konto, auch die der Werkstatt und selbst angelegter Jobs. Im Kassenbuch steht bei einer Abgabe der Name des Betriebs, nicht der Kundschaft. Schließt ein Betrieb, übernimmt die Stadt seine offenen Löhne samt dem Geld dafür.

Einkäufe in Läden ohne Betrieb, Autos vom Händler, Kleidung, Tanken, Mietwagen und Anrufe aus [Telefonzellen](telefonzellen.md) sind Verkäufe. Ihr Geld verschwindet. Bestellt ein Betrieb Ware, verschwindet das Geld unter **Großhandel der Betriebe**. Gibt er Ware zurück, kommt es dort wieder herein. Auch das Geld einer [toten Figur](charaktertod.md) verschwindet als **Nachlass**, sobald die nächste beginnt.

Ein Betrag und **Zuschuss** geben der Stadt neues Geld, mit einem Minus davor nimmt **Entnahme** welches heraus. Beides geht bis 100.000 € je Buchung, erscheint im Kassenbuch und zählt unter **Zuschuss an die Stadt**.

Der **Fehlbetrag** zeigt, wie viel für die schon verdienten Löhne fehlt. Bleibt er über Tage stehen, helfen ein Zuschuss, höhere Gebühren oder niedrigere Löhne.

### Hinweise

- **Geld ohne Quelle:** Der Umlauf hat sich geändert, ohne dass eine Buchung es erklärt. Das ist ein Fehler, ein Eingriff in die Dateien oder Betrug. Wer von der Projektleitung online ist, bekommt sofort eine Nachricht. Auf dem Server steht **Money without a source** im Journal.
- **Sprünge:** Eine Quelle bringt oder nimmt heute mindestens dreimal so viel wie im Mittel der letzten Tage und mindestens 500 € mehr. Der Vergleich beginnt nach drei Tagen.
- **Stadtkasse:** Das Guthaben reicht nicht für die offenen Löhne.

Nach einer bewussten Änderung an Profildateien ist **Geld ohne Quelle** zu erwarten, zum Beispiel nach dem Löschen eines Spielstands.

## Startwerte

Alle Startwerte stehen in der Liste [rates.lua](../games/linden/treasury/rates.lua) mit ihren Grenzen. Ein Paket bringt 36 €, die Abgabe beträgt 10 %. Den Lohn von 150 € tragen nur Server ein, auf denen noch niemand gespielt hat. Auf einem laufenden Server bleibt jeder Rang, wie er ist. Dort stellt ihn die Serverleitung in der App **Jobs** beim jeweiligen Rang unter **Gehalt** ein. Vorhandene Guthaben ändert die Umstellung nicht.

## Technik

- **Quellen:** Geld entsteht und verschwindet nur über `Flows.change` oder `Flows.during` in [flows.lua](../games/linden/treasury/flows.lua) mit einer Quelle aus der Liste dort. Wechselt es nur den Besitzer, auch zwischen Figur und Organisation, braucht es keine. `test treasury.sources` durchsucht den Code und schlägt an, wenn jemand eine Buchung ohne Quelle einbaut.
- **Bücher:** [ledger.lua](../games/linden/treasury/ledger.lua) liegt um den Profilspeicher. Ändert ein Schreibvorgang Geld, kommen die Bücher `account-flows.txt` in derselben Buchung auf die Platte, notfalls über `profile-pair.txn`. Was keine Quelle erklärt, zählt als **Ohne Quelle**.
- **Abgleich:** Beim Start zählt der Server alle Profile und Konten, auch die abgemeldeter Figuren, und vergleicht die Summe mit den Büchern. Beim allerersten Start übernimmt er den Bestand. Kann er eine Datei nicht lesen, zeigt die Übersicht beim Abgleich **Offen**, bis auch diese gelesen ist. Im Betrieb liest er jede halbe Sekunde einen Datensatz nach.
- **Beträge:** Jeder Eintrag nennt Tabelle und Feld, aus denen das Spiel ihn ohnehin liest. Der Server schickt alle Werte beim Beitritt und nach jeder Änderung. In der Datenbank stehen sie in `economy_rates`, das Protokoll in `economy_log`. Ohne Datenbank gelten Änderungen bis zum Neustart. Ist sie gerade nicht erreichbar, lehnt der Server Änderungen ab.
- **Stadtkasse:** [`City.charge`](../games/linden/treasury/city.lua) bucht eine Zahlung vom Bankkonto einer Figur an die Stadt, beide Seiten gemeinsam. Stürzt der Server zwischen Zahlung und Datenbank ab, erkennt er ein bezahltes Bußgeld am Kassenbuch. Ist die Datenbank nicht erreichbar oder die Stadtkasse noch nicht lesbar, nimmt der Server keine Bußgelder an.

`build/roleplaycity test treasury.ledger` prüft Bücher, Abgleich und Absturz an jeder Stelle einer Buchung, `test treasury.rates` Beträge, Rechte, Protokoll und Zahltag, `test treasury.ui` die Bedienung. `build/roleplaycity-server test database` prüft mit `RPC_TEST_DATABASE` den Neustart. `build/roleplaycity check3d wirtschaft` legt Bilder der Seite unter `build/wirtschaft` ab.
