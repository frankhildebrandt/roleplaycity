# Teamrollen im Spiel

**Nur die Serverleitung kann das [Adminmenü](admin.md) für die eigene Figur öffnen.** Eine Rolle vererbt keine anderen Rollen. Die [einmalige Charakterzurücksetzung](betrieb.md#anmeldung-und-spielbetrieb) bleibt an `RPC_DISCORD_RESET_ROLE` gebunden. Die Fraktionsliste und die Ränge von Polizei und Klinik bleiben unabhängig.

## Zuordnung im Gateway

Die [systemd-Unit des Gateways](../deploy/systemd/roleplaycity-gate.service) liest die Variablen aus `/etc/roleplaycity/discord.env`. Jede Variable ist optional und bezeichnet genau eine Rolle der eingestellten Discord-Gemeinschaft. Eine fehlende oder leere Variable deaktiviert diese Zuordnung.

| Discord-Rolle | Variable | Schlüssel im Spielserver |
| --- | --- | --- |
| Team | `RPC_DISCORD_TEAM_ROLE` | `team` |
| Support | `RPC_DISCORD_SUPPORT_ROLE` | `support` |
| Moderation | `RPC_DISCORD_MODERATION_ROLE` | `moderation` |
| Entwicklung | `RPC_DISCORD_DEVELOPMENT_ROLE` | `development` |
| Serverleitung | `RPC_DISCORD_LEADERSHIP_ROLE` | `leadership` |

Geänderte IDs gelten ab dem nächsten Start des [Gateways](../cmd/gateway/main.go). Jede gesetzte ID muss eine positive Dezimalzahl im Bereich von `uint64` ohne führende Nullen sein. Ungültige oder doppelte IDs verhindern den Start. Auch die IDs von App, Gemeinschaft (`@everyone`) und Reset-Rolle sind für Teamrollen ausgeschlossen. Anzeigenamen und Rollenhierarchie haben keinen Einfluss.

## Ablauf einer Sitzung

Bei der Anmeldung, unmittelbar vor dem Beitritt und im Spiel etwa alle zwei Minuten prüft das Gateway die Mitgliedschaft. Es übernimmt nur konfigurierte IDs aus der [verifizierten Antwort](../internal/access/discord.go). Jede erfolgreiche Prüfung ersetzt die bisherige Auswahl vollständig. Schlägt die Prüfung während des Spiels fehl, endet die Verbindung.

Die interne Datei zum lokalen UDP-Port enthält die Spielerkennung, optional die Zeile `reset` und danach je eine Zeile pro bestätigtem Rollenschlüssel. Ohne Teamrollen bleibt das bisherige Format unverändert. Discord-IDs und Zugangsdaten stehen nie in dieser Datei.

[`Admissions:name(host, id)`](../engine/admissions.lua) liefert `name, resetGranted, roles`. Bei ausschließlich zugewiesenem Support ist `roles` beispielsweise `{support = true}`, ohne Zuordnung `{}`. Der Spielserver liest die Datei beim Beitritt, bei Charakteranfragen und während der Sitzung alle 250 ms. Änderungen und Entzüge erreichen so auch laufende Sitzungen nach der nächsten Discord-Prüfung. Bei einer fehlenden oder ungültigen Datei trennt der Server die Verbindung.

Die Rollen liegen nur am serverseitigen Spielerobjekt unter `player.teamRoles`. Sie gelangen weder ins gespeicherte Profil noch in Clientpakete. Vor jeder Menüaktion liest der Server die aktuelle Zuordnung und prüft [`Permissions.allows(player, "adminMenu")`](../engine/permissions.lua). Nur `leadership` ist dafür eingetragen. Der eigene Client erhält den Menüzustand über seinen privaten Kanal. Ohne ausdrückliche Zuordnung liefert die Funktion immer `false`.

## Lokal prüfen

Die Tests verwenden eine simulierte Discord-API, lokale Testverbindungen und künstliche Profile. Der Admission-Test setzt einen gebauten Spielserver voraus.

```sh
go test -race -count=1 ./internal/access ./cmd/gateway
luajit tests/permissions.lua
ctest --test-dir build -C Release -R '^server-admissions$' --output-on-failure
```
