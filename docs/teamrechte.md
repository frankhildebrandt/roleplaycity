# Teamrollen im Spiel

**Nur die Serverleitung kann das [Adminmenü](admin.md) für die eigene Figur öffnen und alle [Jobs](jobs.md) verwalten.** Wo eine Anleitung von der Projektleitung spricht, ist dasselbe Recht gemeint. Eine Rolle vererbt keine anderen Rollen. Die [einmalige Charakterzurücksetzung](betrieb.md#anmeldung-und-spielbetrieb) bleibt an `RPC_DISCORD_RESET_ROLE` gebunden. Die Ränge der Jobs im Spiel geben umgekehrt keine Teamrechte.

## Zuordnung im Gateway

Die [systemd-Unit des Gateways](../deploy/systemd/roleplaycity-gate.service) liest die Variablen aus `/etc/roleplaycity/discord.env`. Jede Variable ist optional und bezeichnet genau eine Rolle der eingestellten Discord-Gemeinschaft. Eine fehlende oder leere Variable deaktiviert diese Zuordnung.

| Discord-Rolle | Variable | Schlüssel im Spielserver |
| --- | --- | --- |
| Team | `RPC_DISCORD_TEAM_ROLE` | `team` |
| Support | `RPC_DISCORD_SUPPORT_ROLE` | `support` |
| Moderation | `RPC_DISCORD_MODERATION_ROLE` | `moderation` |
| Entwicklung | `RPC_DISCORD_DEVELOPMENT_ROLE` | `development` |
| Serverleitung | `RPC_DISCORD_LEADERSHIP_ROLE` | `leadership` |
| Whitelist | `RPC_DISCORD_WHITELIST_ROLE` | `whitelist` |
| Spielleitung | `RPC_DISCORD_GAMEMASTER_ROLE` | `gamemaster` |

Die Whitelist ist keine Teamrolle. Sie erlaubt einer Figur, den [Flughafen zu verlassen](#whitelist-und-einreise). Die Spielleitung schaltet nur die [Werkzeuge für die Spielleitung](spielleitung.md) frei. Sie vergibt keine Whitelist und öffnet das Adminmenü nicht. Nur die Rolle Team darf [weitere Figuren](figuren.md) anlegen.

Geänderte IDs gelten ab dem nächsten Start des [Gateways](../cmd/gateway/main.go). Jede gesetzte ID muss eine positive Dezimalzahl im Bereich von `uint64` ohne führende Nullen sein. Ungültige oder doppelte IDs verhindern den Start. Auch die IDs von App, Gemeinschaft (`@everyone`) und Reset-Rolle sind für diese Zuordnungen ausgeschlossen. Anzeigenamen und Rollenhierarchie haben keinen Einfluss.

## Ablauf einer Sitzung

Bei der Anmeldung, unmittelbar vor dem Beitritt und im Spiel etwa alle 15 Sekunden prüft das Gateway die Mitgliedschaft. Es übernimmt nur konfigurierte IDs aus der [verifizierten Antwort](../internal/access/discord.go). Jede erfolgreiche Prüfung ersetzt die bisherige Auswahl vollständig. Ist Discord kurz nicht erreichbar oder begrenzt die Anfragen, gilt die letzte Auswahl weiter. Liegt die letzte erfolgreiche Prüfung mehr als zwei Minuten zurück, endet die Verbindung. Bei beendeter Mitgliedschaft oder widerrufener Discord-Freigabe endet sie sofort.

Die interne Datei zum lokalen UDP-Port enthält die Spielerkennung, optional die Zeile `reset` und danach je eine Zeile pro bestätigtem Rollenschlüssel. Ohne bestätigte Rollen bleibt das bisherige Format unverändert. Discord-IDs und Zugangsdaten stehen nie in dieser Datei.

[`Admissions:name(host, id)`](../engine/admissions.lua) liefert `name, resetGranted, roles`. Bei ausschließlich zugewiesenem Support ist `roles` beispielsweise `{support = true}`, ohne Zuordnung `{}`. Der Spielserver liest die Datei beim Beitritt, bei Charakteranfragen und während der Sitzung alle 250 ms. Änderungen und Entzüge erreichen so auch laufende Sitzungen nach der nächsten Discord-Prüfung. Bei einer fehlenden oder ungültigen Datei trennt der Server die Verbindung.

Die Rollen liegen nur am serverseitigen Spielerobjekt unter `player.teamRoles`. Sie gelangen nicht in Clientpakete. Das Profil speichert nur, ob die Whitelist zuletzt bestätigt war. Vor jeder Menüaktion liest der Server die aktuelle Zuordnung und prüft [`Permissions.allows(player, "adminMenu")`](../engine/permissions.lua). Nur `leadership` ist dafür eingetragen. Dasselbe Recht öffnet ohne Dienst die App [Tiefgang 12](autos.md#umbauten-durch-die-werkstatt) zum Umbau von Autos samt Protokoll. Es gilt ebenso für das Anlegen und Ausgeben [eigener Gegenstände](gegenstaende.md) und für deren Protokoll. Der eigene Client erhält den Menüzustand über seinen privaten Kanal. Das [Permadeath-Flag](charaktertod.md) hat mit `permadeath` ein eigenes Recht, das ebenfalls nur `leadership` besitzt. Ohne ausdrückliche Zuordnung liefert die Funktion immer `false`.

## Whitelist und Einreise

Vom Flugzeug führt der markierte Weg durch die automatische Vorfeldtür in die Ankunftshalle. Durch **Immigration** geht es weiter zu den Gesprächsräumen. Das Team öffnet die beiden Einzelbüros und den Gruppenraum mit **E**.

Allein die Discord-Rolle entscheidet, wer den Flughafen verlassen darf. Das Team vergibt sie direkt in Discord oder im Spiel:

1. Genau eine Person stellt sich auf die grünen Fußabdrücke vor **Clearance**.
2. Ein Teammitglied sieht hinter dem Schreibtisch, ob sie eine Whitelist hat. Fehlt sie, vergibt **E** die Rolle. Das geht im Stehen und im Sitzen und mit jeder der fünf Teamrollen. Sonst dient **E** zum Hinsetzen und Aufstehen.
3. Der Lindenbote trägt die Rolle in Discord ein. Das Teammitglied liest das Ergebnis, und die Türen öffnen sich für die Person sofort. Im Audit-Log von Discord steht, wer sie vergeben hat.

Wer nicht zum Team gehört, bekommt zu Whitelist, Kontrolle und Zelle keinen Text angezeigt. Entzogen wird die Rolle in Discord.

- **Mit Rolle:** **Security** und der Hauptausgang öffnen sich automatisch. Nach einer Vergabe direkt in Discord dauert das bis zur nächsten Prüfung.
- **Ohne Rolle:** Beim Durchgehen löst der [Sicherheitsscanner](../games/linden/klint/airport/scanner.lua) Alarm aus. Er blinkt rot und ertönt für alle in der Nähe. Die Tür bleibt zu. Auch durch eine bereits geöffnete Tür kommt die Figur nicht. Die [Zutrittsprüfung](../games/linden/klint/airport/clearance.lua) gilt für jede Person einzeln. Nur die Vorfeldtür steht allen in beide Richtungen offen. Vom Vorfeld führt kein Weg nach draußen, der Zaun ist ringsum geschlossen.
- **Rolle entziehen:** Nach der nächsten Prüfung bricht die Figur zusammen und wacht in einer der fünf [Flughafenzellen](../games/linden/klint/airport/custody.lua) auf, auch aus einem Fahrzeug oder dem Dienst heraus. War sie abgemeldet, geschieht das bei der nächsten Anmeldung. Im Spiel vergehen bis dahin höchstens etwa 15 Sekunden, bei einer Störung von Discord entsprechend mehr.

Alle fünf Teamrollen sehen über jeder Figur ohne Whitelist eine durchgestrichene Ausweiskarte. Der Server schickt die [Liste](../games/linden/klint/airport/whitelist.lua) nur an sie.

Die Rolle `team` darf die Kontrolle auch ohne Whitelist passieren. Die anderen Teamrollen brauchen dafür die Whitelist.

### Whitelist einführen

1. Dem Lindenboten in Discord das Recht **Rollen verwalten** geben.
2. Den neuen [Lindenboten](../cmd/lindenbote/) [installieren](betrieb.md#installation-und-schlüssel) und einmal `lindenbote whitelist` mit seiner Dienstkonfiguration aufrufen. Der Befehl legt die Rolle **Whitelist** ohne Serverrechte an oder übernimmt sie, wenn es sie schon gibt. Mitglieder erhalten sie dadurch nicht.
3. Die ausgegebene Zeile `RPC_DISCORD_WHITELIST_ROLE=…` in `/etc/roleplaycity/discord.env` eintragen und das Gateway neu starten.
4. Die Rolle vor dem Update in Discord allen geben, die weiterhin ein- und ausreisen dürfen.
5. Für die Vergabe im Spiel die [Dienstdatei](../deploy/systemd/roleplaycity-lindenbote.service) und den [Socket](../deploy/systemd/roleplaycity-roles.socket) installieren und den Boten neu starten. `lindenbote check-whitelist` prüft Rolle und Rechte, ohne etwas zu ändern. Die Rolle des Boten muss über der Whitelist-Rolle stehen.

Ohne Schritt 5 funktioniert die Whitelist weiterhin über Discord. Am Schalter erscheint dann eine Fehlermeldung.

Das Spiel nennt dem Gateway nur zwei verbundene Figuren. Das [Gateway](../internal/access/grant.go) prüft die Teamrolle direkt bei Discord und gibt die beiden Discord-IDs an den [Boten](../cmd/lindenbote/whitelist.go) weiter. Nur er kann Mitglieder ändern. Er vergibt ausschließlich die konfigurierte Rolle und lehnt sie ab, wenn sie mehr Serverrechte hat als `@everyone`.

Frühere Freigaben vom Schalter gelten nicht mehr. Figuren, die damit schon in der Stadt sind, bleiben dort. Ohne die Rolle tragen sie die Markierung und kommen nicht mehr durch die Kontrolle. Ohne die Variable kann außer der Rolle `team` niemand den Flughafen verlassen. Wird sie nachträglich entfernt oder auf eine andere Rolle umgestellt, gilt das für alle ohne die neue Rolle als Entzug. Ältere Builds können Profile mit bestätigter Whitelist nicht laden. Für einen Rückbau eine Sicherung aufheben.

**Airport Police** hat einen Schalter in der öffentlichen Halle und eigene Dienstwege zur Abfertigung und zum Zellentrakt. Polizei im aktiven Dienst mit Whitelist und Team können durch die Diensttüren, die Kontrolle und die Außentüren gehen. Beide bedienen mit **E** den Zugang zum Zellentrakt, die Verbindung zum Verhörzimmer und die fünf Zellentüren. Die kontrollierte Schranke am Polizeitresen öffnet für sie automatisch. Angehörige der Polizei mit Whitelist erreichen vor Dienstbeginn über **Staff Only** die [Umkleide](dienst.md). Mit dem Entzug der Whitelist verliert auch eine Polizistin oder ein Polizist diese Zugänge.

Hinter dem Zaun sind Schnellreise, Start des Adminflugs und Bereitstellen von Fahrzeugen gesperrt. Der Flug von außen kann im gesicherten Bereich nicht beendet werden, ohne an den Ausgangsort zurückzukehren. Die gespeicherte Position bleibt bei der Anmeldung im selben Bereich, auch wenn ein Platz belegt ist.

## Bilder teilen

Alle Spieler können mit **F12** lokal speichern und mit **F6** den [Fotomodus](fotomodus.md) öffnen. Der Flugradius beträgt zehn Meter mit Wandkollision. Die Serverleitung und das lokale Labor haben eine freie Kamera. Für die Aktion `postPhoto` braucht die Figur die Discord-Rolle **Serverleitung**. Der Spielserver prüft diese Rolle vor dem Empfang und unmittelbar vor der Übergabe an den Lindenboten. Die Rolle **Team** allein schaltet den Versand nicht frei.

## Lokal prüfen

Die Tests verwenden eine simulierte Discord-API, lokale Testverbindungen und künstliche Profile. Der Admission-Test setzt einen gebauten Spielserver voraus.

```sh
go test -race -count=1 ./internal/access ./cmd/gateway
luajit tests/permissions.lua
ctest --test-dir build -C Release -R '^server-admissions$' --output-on-failure
```
