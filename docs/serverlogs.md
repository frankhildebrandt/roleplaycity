# Serverlogs und Support-Tickets

Das Team liest auf Discord nach, was auf dem Server passiert ist. Spieler rufen mit **F9** um Hilfe.

## Kanäle

Alle Kanäle liegen in der Kategorie **Serverlogs · intern**. Lesen können nur **Serverleitung**, **Projektleitung** und Mitglieder mit der Rolle **Logzugriff**. Schreiben kann nur der Lindenbote. Wer auf Discord Administrator ist, sieht die Kanäle immer.

| Kanal | Inhalt | Aufbewahrung |
| --- | --- | --- |
| `log-anmeldungen` | Figur, Konto, Zeit und Spielversion | 30 Tage |
| `log-abmeldungen` | dazu Dauer der Sitzung und Grund | 30 Tage |
| `log-tode` | Bewusstlosigkeit und endgültiger Tod mit Ursache, Ort und Verursacher | 30 Tage |
| `log-rdm-vdm` | Angriffe mit Waffen und Fahrzeugen als Verdacht | 30 Tage |
| `log-überfälle-zustecken` | Überfälle und heimlich Zugestecktes mit allen Gegenständen | 30 Tage |
| `log-support-tickets` | Hilferufe mit Bild, Ort und Umstehenden, dazu Freistellungen | 90 Tage |

Der Bot löscht abgelaufene eigene Meldungen stündlich. IP-Adressen, Chats und Sprache stehen nirgends.

### Gründe einer Abmeldung

| Meldung | Bedeutung |
| --- | --- |
| Selbst beendet | Das Spiel wurde regulär geschlossen |
| Zeitüberschreitung | Spiel oder Launcher haben nicht mehr geantwortet |
| Verbindung verloren | Die Verbindung brach ohne Abmeldung ab. Ein Absturz und eine gestörte Leitung sehen gleich aus |
| Vom Server getrennt | Mit Ursache, etwa Freigabe entzogen oder Anmeldung abgelaufen |
| Neustart des Servers | Gilt für alle, die beim Neustart im Spiel waren |

### Verdacht auf RDM und VDM

Der Server kennt nur Tatsachen: wer wen womit getroffen hat, wie oft, aus welcher Entfernung und wie schnell ein Fahrzeug war. Absicht kennt er nicht, und er bestraft niemanden. Treffer derselben Auseinandersetzung stehen in einer Meldung. Sie endet nach 30 Sekunden ohne Treffer, spätestens nach drei Minuten. Ein Fahrzeug erscheint ab 30 km/h, bei mehreren Opfern, ab drei Treffern oder wenn jemand bewusstlos wird.

## Ticket im Spiel

**F9** nimmt sofort ein Bild der Szene auf und öffnet ein Fenster. Auf Macs mit Medienbelegung hältst du gegebenenfalls **fn** gedrückt. Der Text ist freiwillig. Erst **Ans Team senden** verschickt das Ticket. Das geht auch bewusstlos.

Zeit, Ort und alle Figuren im Umkreis von 25 Metern hält der [Server](../games/linden/tickets/server.lua) beim Tastendruck selbst fest. Die Entfernung zählt auch die Höhe. Das Spiel des Absenders kann diese Angaben nicht ändern und zeigt die Umstehenden nicht an. Nach einem Ticket ist das nächste in zwei Minuten möglich.

Jedes abgeschickte Ticket kommt auf Discord an, auch wenn gerade niemand vom Team da ist. Ist Discord gestört, bewahrt der Bot es mit Bild auf der Festplatte auf und stellt es danach zu. Fehlt der Bot, hält das Gateway es bis dahin im Arbeitsspeicher. Nur wenn das Gateway genau in dieser Zeit neu startet, geht es verloren.

### Freistellung

Ist das Ticket angekommen, bietet das Spiel 30 Sekunden lang an, eine festsitzende Figur zu befreien. **F9** setzt sie auf ihrem eigenen Weg ein Stück zurück, höchstens rund 30 Meter. Jedes Ticket erlaubt einen Versuch. Das Team liest jeden Versuch in `log-support-tickets`, mit Ort, Strecke und der Zahl der Versuche.

[Zurück geht es nur dorthin](../games/linden/tickets/rescue.lua), wo die Figur eben noch zu Fuß war. Handschellen, Bewusstlosigkeit, Autos und Wasser löschen diesen Weg. Aus einer Zelle kommt so niemand, und durch die Flughafenkontrolle auch nicht. In den fünf Minuten nach einem Kampf ist die Freistellung gesperrt.

## Einrichten

1. Den neuen [Lindenboten](../cmd/lindenbote/) [installieren](betrieb.md#installation-und-schlüssel). Das ältere Programm startet mit dem neuen Socket nicht.
2. `lindenbote logs` einmal mit seiner Dienstkonfiguration aufrufen. Die Rollen **Serverleitung** und **Projektleitung** müssen eindeutig vorhanden sein, sonst bricht der Befehl vor der ersten Änderung ab. Er legt Kategorie, Kanäle und die Rolle **Logzugriff** ohne Serverrechte an. Ein zweiter Aufruf ändert nichts.
3. `lindenbote check-logs` prüft Kanäle und Rechte, ohne etwas zu ändern.
4. Den [Socket](../deploy/systemd/roleplaycity-journal.socket) und die [Dienstdatei](../deploy/systemd/roleplaycity-lindenbote.service) nach `/etc/systemd/system` kopieren, `systemctl daemon-reload` aufrufen und den Boten neu starten.
5. Das Spielupdate veröffentlichen. Gateway und Spielserver brauchen keine neuen Variablen.
6. **Logzugriff** in Discord von Hand vergeben.

Andere Fristen stehen als `RPC_LOG_DAYS` und `RPC_TICKET_DAYS` mit 1 bis 365 Tagen in `/etc/roleplaycity/discord.env`. Die Datenschutzseite und der Hinweis im Ticketfenster nennen die Fristen ebenfalls und müssen dann angepasst werden.

## Technik

Der Spielserver gibt [Meldungen](../engine/journal.lua) über einen lokalen Socket an das [Gateway](../internal/access/journal.go). Er kennt nur Pseudonyme. Das Gateway setzt die Discord-Konten, die Version und den Grund ein, aus dem es eine Verbindung beendet hat, und reicht alles an den [Lindenboten](../cmd/lindenbote/logs.go) weiter. Nur er hat den Schlüssel für Discord.

Das Spiel wartet nie auf Discord. Bei einem Ausfall halten Spielserver und Bot eine begrenzte Zahl von Meldungen zurück. Was nicht mehr hineinpasst, zählen sie und melden danach, wie viele fehlen. Ging nur die Bestätigung verloren, kann eine Meldung oder ein Ticket doppelt erscheinen.

Spielmechaniken melden über `exchange.reports` aus [reports](../games/linden/reports/init.lua):

```lua
exchange.reports:death(player, "consent")
exchange.reports:transfer({deed = "robbery", by = robber, of = victim, taken = packages})
exchange.reports:transfer({deed = "slip", by = giver, of = receiver, given = packages})
exchange.reports:transfer({deed = "robbery", by = robber, of = victim, failed = "far"})
```

`taken` ging an `by`, `given` an `of`. Übergib die Pakete erst, nachdem sie wirklich gebucht sind. Ein Fehler in einer Meldung landet im Journal des Servers und stört das Spiel nicht.
