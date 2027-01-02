# Lindenholm betreiben

[Download](https://roleplaycity.hildebrandt.io/) · [Laufende Version](https://roleplaycity.hildebrandt.io/healthz) · [Builds](https://github.com/frankhildebrandt/roleplaycity/actions/workflows/build.yml)

## Wie kommt meine Änderung ins Spiel?

Ändere beispielsweise eine Platzierung in `games/linden/` und lege ein zugehöriges Modell unter `assets/` ab. Probiere den Stand zuerst in der [Bauansicht](bauen.md) aus. Nimm die fertigen Laufzeitdateien in Git auf. Arbeitsdateien aus Blender, lokale Entwürfe und unversionierte Änderungen bleiben auf deinem Rechner.

Der [Workflow](../.github/workflows/build.yml) prüft Pull Requests und Änderungen auf `main` sowie `checks/lindenholm`. Auf `checks/lindenholm` lassen sich alle drei Plattformen mit demselben Commit vorab testen. Der Veröffentlichungsschritt läuft ausschließlich auf `main` und nur mit bestandenen Tests. Hat genau dieser Commit den Lauf auf `checks/lindenholm` bestanden, übernimmt `main` dessen geprüfte Pakete ohne neuen Build. Dafür den Prüfzweig ohne Merge-Commit nach `main` vorspulen, höchstens drei Tage nach dem Lauf. Sonst baut und testet `main` selbst, das dauert rund eine halbe Stunde. **Ein Versionswechsel beendet die laufenden Sitzungen.** Der jetzige Server hält die Welt im Arbeitsspeicher. Eine laufende Szene sollte deshalb vor dem Push abgeschlossen sein.

| Ergebnis | Ziel |
| --- | --- |
| Launcher mit eigenem Fenster | macOS auf Apple Silicon, Windows x64 und Linux x64, als ZIP auf der Downloadseite |
| Spielclient und Bibliotheken | Passende Plattform, nach Discord-Anmeldung über den Launcher |
| Lua, Shader und Modelle | Ein gemeinsamer Stand aus `engine/`, `games/`, `shaders/` und `assets/` |
| Eigenständiger Server | Je ein GitHub-Artefakt für macOS, Windows und Linux x64 mit `START.txt` |
| Laufender Dienst | Linux x64 mit Spielserver und Zugangsdienst |

Der Launcher prüft die Ed25519-Signatur des Dateiverzeichnisses, die Versionsfolge und die SHA-256-Prüfsummen nach der Anmeldung und direkt vor **Spielen**. Er lädt nur fehlende und veränderte Dateien, prüft den vollständigen neuen Ordner und schaltet dann um. Er verwendet bei reinen Inhaltsänderungen die bisherigen nativen Dateien, wenn Quellstand und Bibliotheksversionen des nativen Teils gleich geblieben sind. Die Quellenangabe ändert sich bei jedem Build.

Die lokalen Spieldateien liegen unter `~/Library/Application Support/RoleplayCity/Game` oder `%LOCALAPPDATA%\RoleplayCity\Game`, unter Linux in `~/.local/share/RoleplayCity/Game` oder dem Ordner aus `XDG_DATA_HOME`. Die [Figur](charaktere.md#lokale-profile) wird online unter dem unveränderten Kontopseudonym auf dem Spielserver gespeichert, jede [weitere Figur](figuren.md) unter einer eigenen Kennung. Für Änderungen am Launcher selbst das neue ZIP holen und vollständig entpacken. Die Paketprüfung im Launcher ersetzt keine Apple-Notarisierung oder Windows-Herausgebersignatur.

## Anmeldung und Spielbetrieb

1. Im Discord Developer Portal ist `https://roleplaycity.hildebrandt.io/auth/discord/callback` als Rücksprungadresse eingetragen. Der Browser bestätigt `identify` und `guilds.members.read`. Der Zugangsdienst verwendet den Autorisierungscode mit PKCE und prüft die abgeschlossene Mitgliedschaft auf dem eingestellten Server.
2. Der Browser gibt dem Launcher über einen kurzlebigen lokalen Listener eine einmalige, an diesen Launcher gebundene Kennung. Der Launcher löst sie innerhalb einer Minute ein. Die Spielsitzung läuft höchstens vier Stunden. Das Spiel kennt nur eine beständige Spielerkennung und den lokalen Port.
3. Der Zugangsdienst prüft die Mitgliedschaft vor dem Beitritt und während des Spiels etwa alle 15 Sekunden. Kurze Ausfälle von Discord überbrückt er bis zu zwei Minuten. Er lässt pro Konto eine gleichzeitige Verbindung zu. Der Spielserver hat 128 Plätze. Eine neue Anmeldung kann nach einem Neustart erforderlich sein.

Das [Adminmenü für die eigene Figur](admin.md) verwendet die [Teamrolle Serverleitung](teamrechte.md). Ohne `RPC_DISCORD_LEADERSHIP_ROLE` im Gateway bleibt das Menü für alle gesperrt.

Die [Werkzeuge für die Spielleitung](spielleitung.md) brauchen eine eigene Rolle:

1. In Discord die Rolle **Spielleitung** ohne Serverrechte anlegen und den Personen geben, die Szenen leiten. Die Serverleitung erbt sie nicht.
2. Die ID der Rolle als `RPC_DISCORD_GAMEMASTER_ROLE=…` in `/etc/roleplaycity/discord.env` eintragen.
3. Das Gateway mit `systemctl restart roleplaycity-gate.service` neu starten. Dabei werden alle Verbindungen getrennt.

Fehlt die Variable, bleibt das Menü für alle gesperrt. Eine ungültige oder schon für eine andere Rolle verwendete ID verhindert den Start des Gateways. Den Eintrag zurücknehmen und neu starten stellt den alten Stand her. Ein Entzug der Rolle wirkt im Spiel nach der nächsten Mitgliedsprüfung und beendet eine laufende Gastrolle.

**Zum Verlassen von Ironhook Field** braucht eine Figur die Discord-Rolle aus `RPC_DISCORD_WHITELIST_ROLE`. Ohne diese Variable bleiben neue und zurückgesetzte Figuren im Terminal. Vor der ersten Aktivierung die [Schritte zur Einführung](teamrechte.md#whitelist-einführen) beachten. Bestehende Figuren behalten ihren gespeicherten Standort. Wird die Rolle entzogen, wacht die Figur in einer Flughafenzelle auf.

Die [systemd-Unit für den Spielserver](../deploy/systemd/roleplaycity-game.service) verwendet `StateDirectory=roleplaycity-game` mit Modus 0700 und `RPC_PROFILES=/var/lib/roleplaycity-game`. Dieses Verzeichnis überlebt die Freigabe und den Rollback eines Builds. Das Gateway benötigt keinen Lesezugriff auf Profile. Vor dem Umzug sowohl den Bestand als auch den separaten Identitätsschlüssel erhalten. Geht der Schlüssel verloren, lässt sich die Discord-ID nicht mehr derselben Figur zuordnen.

Für eine Sicherung den Spielserver sauber beenden und das vollständige Profilverzeichnis zusammen sichern. Zu einer Figur kann eine gleichnamige Datei mit dem Zusatz `.ink` gehören. Darin liegen die neuen [Tattoo-Schichten](tattoo-studios.md). Im Profil stehen Länge und Prüfsumme. Beim Wiederherstellen müssen beide Dateien aus demselben Stand stammen. Der Server lehnt die Anmeldung bei fehlenden oder beschädigten Schichten ab. Ältere Builds, die den Profilverweis noch nicht lesen können, benötigen eine passende Sicherung.

Zum Bestand gehören seit dem neuen Inventar auch diese Dateien im selben Verzeichnis:

- `ground-….txt`: [abgelegte Taschen](wirtschaft.md#server-und-spielstände), eine Datei je 50 × 50 Meter.
- `cupboard-….txt`: alle [Schränke und Regale](wirtschaft.md#schränke-und-regale) in Wohnungen, Garagen und Containern, eine Datei je Figur. Die Schränke einer [toten Figur](charaktertod.md) legt der Server mit dem Zusatz `.dead-` beiseite.
- `profile-….txt.2027.01.2`: der unveränderte Stand einer Figur vor ihrer ersten Anmeldung mit dem neuen Inventar.
- `account-….txt`: das Konto einer Organisation. `account-city.txt` ist die [Stadtkasse](geldkreislauf.md#stadtkasse) mit Kassenbuch und dem verdienten, noch nicht ausgezahlten [Lohn](jobs.md#gehalt).
- `account-flows.txt`: die [Bücher](geldkreislauf.md#technik) über entstandenes und verschwundenes Geld. Fehlt oder zerbricht die Datei, beginnen sie mit dem vorhandenen Bestand neu.
- `profile-pair.txn`: eine noch offene Buchung zwischen mehreren Dateien. Der Server schreibt sie beim nächsten Zugriff zu Ende.
- `car-sales.txt`: [verkaufte Autos](autos.md#an-andere-spieler-verkaufen), deren Halterwechsel noch nicht in der Datenbank steht. Nach einem Absturz trägt der nächste Start sie nach. Im normalen Betrieb gibt es die Datei nur für einen Augenblick. Lassen sich dabei die Profile beider Seiten nicht lesen, startet der Server nicht und nennt die Datei. Dann zuerst die Profile wieder lesbar machen und die Datei nicht löschen, sie ist der einzige Beleg. Liegt sie vor einem Rollback noch da, erst den neuen Server einmal starten.

2027.01.2 und ältere Versionen können die neuen Stände nicht lesen. Ein Rollback des Builds reicht deshalb nicht. Der [Rückweg auf 2027.01.2](wirtschaft.md#server-und-spielstände) steht Schritt für Schritt beim Inventar. Er kostet jede Figur alles seit ihrer ersten Anmeldung mit der neuen Version.

### Datenbank

Nummern, Namen aus den Handyprofilen, Kontaktbücher, Anruflisten, Nachrichten, Mails, Rooftalk, Kleinanzeigen und die [Dienstakten](dienst.md#dienstakten-auf-dem-tablet) mit Bescheiden und Protokoll liegen in PostgreSQL. Dort stehen auch die [Umbauten der Autos](autos.md#umbauten-durch-die-werkstatt) in `car_fits` und deren Protokoll in `car_log`, die [eigenen Autos](autos.md#eigenes-auto) in `cars`, ihre verliehenen Schlüssel in `car_keys` und ihre Halterwechsel in `car_sales`, die [Mietverträge](klint-wohnen.md#wohnung-mieten) für Wohnungen, [Garagen und Container](lager.md) in `rentals` und deren Schlüssel in `rental_keys`, die [Jobs](jobs.md) mit Rängen, Leuten, Türen, Wagen und Protokoll in den Tabellen mit `job` am Anfang, [Permadeath-Flags und Todesfälle](charaktertod.md) in `fates`, die [eigenen Gegenstände der Projektleitung](gegenstaende.md) in `created_goods` und deren Protokoll in `created_goods_log`. Die [Beträge der Wirtschaft](geldkreislauf.md#technik) stehen in `economy_rates`, ihr Protokoll in `economy_log`. Dazu kommt, welches Konto den [Regeln zugestimmt](charaktere.md#zustimmung-zu-den-regeln) hat, und in den Tabellen mit `gamemaster` am Anfang die Szenen und das Protokoll der [Spielleitung](spielleitung.md). Die Tabelle `characters` ordnet einem Konto seine [weiteren Figuren](figuren.md) zu. Ohne die Einrichtung läuft der Server ebenfalls, vergisst diese Daten aber bei jedem Neustart. Die Anmeldung geschieht über den lokalen Socket mit dem Systemkonto, ein Kennwort gibt es nicht.

```sh
sudo apt install postgresql
sudo -u postgres createuser rpcity-play
sudo -u postgres createdb --owner=rpcity-play roleplaycity
echo 'RPC_DATABASE="host=/run/postgresql dbname=roleplaycity user=rpcity-play"' | sudo tee /etc/roleplaycity/game.env
```

Diese Befehle gelten für einen neuen Server mit Standardport. Auf dem bestehenden Spielhost ist bereits ein eigener Cluster `16/roleplaycity` eingerichtet. Er nimmt nur lokale Verbindungen über `/run/postgresql` am Port `55464` an. Dort die bestehende `game.env` beibehalten. Bei allen folgenden Befehlen den tatsächlichen Port aus `RPC_DATABASE` benutzen. Vor dem ersten Spielwechsel müssen Datenbankname, Rolle, Cluster und Socket stimmen.

```sh
pgport=55464
sudo -u rpcity-play -g rpcity-world psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT current_database(), current_user, current_setting('cluster_name'), inet_server_addr() IS NULL"
```

Die [Unit](../deploy/systemd/roleplaycity-game.service) beim freigegebenen Wechsel nach `/etc/systemd/system` kopieren und `sudo systemctl daemon-reload` ausführen. Beim nächsten Start legt der Spielserver die Tabellen und die Spalte `job_members.shift_desk` für Dienste in Zivil selbst an. `job_members` führt je Figur einen Job, alle weiteren stehen in `job_extras`. Nach einem Rollback arbeitet der vorige Server mit dem ersten Job weiter und lässt die anderen unberührt. Nach der nächsten Aktualisierung sind sie wieder da. Wurde jemand auf dem vorigen Server entlassen, rückt dabei ein weiterer Job an die erste Stelle. Wer ihn dort auch nicht behalten soll, muss deshalb vorher aus `job_extras` entfernt werden. Den noch nicht ausgezahlten Lohn liest er nicht, auch der bleibt liegen. Lief zwischendurch ein Server ohne Geldkreislauf, meldet der nächste Start alles, was dort entstanden oder verschwunden ist, als [Geld ohne Quelle](geldkreislauf.md#hinweise). Liegt nach einem Absturz eine `profile-pair.txn` da, muss vor dem Rollback der neue Server einmal starten, denn der vorige kann sie vielleicht nicht zu Ende schreiben. Bei gesetztem `RPC_DATABASE` und fehlender Verbindung bricht der Start ab. Fällt die Datenbank im Betrieb aus, spielt der Server weiter und schreibt die Änderungen nach. Das Journal meldet dann **Database offline**.

Eine Sicherung im laufenden Betrieb erstellen und ihr Inhaltsverzeichnis prüfen.

```sh
sudo -u postgres pg_dump -h /run/postgresql -p "$pgport" --format=custom roleplaycity > roleplaycity.dump
pg_restore --list roleplaycity.dump
```

Profile, Schränke und Taschen am Boden nennen eigene Gegenstände nur mit ihrer Nummer. Sichere Datenbank und Profilverzeichnis deshalb zum selben Zeitpunkt und spiele beide zusammen zurück. Fehlen die Zeilen in `created_goods`, bleiben die Stücke als **Unbekannter Gegenstand** erhalten. Die nächste freie Nummer leitet der Server aus `created_goods` und `created_goods_log` ab. Lösche deshalb in beiden Tabellen nie eine Zeile von Hand, sonst bekommt womöglich ein anderer Gegenstand ihre Nummer.

Nach einem [Tod](charaktertod.md) hat ein Konto weitere Figuren mit höheren Nummern. Die folgenden Befehle erfassen deshalb alle. Ersetze in `'^PSEUDONYM:'` nur den Namen. Das Profilverzeichnis enthält für jede tote Figur eigene Dateien mit den Zusätzen `.dead-` und `.ink.dead-`, auch für ihre Schränke. Sie müssen bei einer Löschung ebenfalls weg.

Beim Löschen eines Spielstands auch die Jobzuordnung, die eigenen Autos samt Halterwechseln, die Mietverträge, die geliehenen Schlüssel, die Schrankdatei, die Flags und Todesfälle und die Nummer entfernen. Ein alter Todesfall würde sonst für die nächste Figur gelten. An der Nummer hängen Handyprofil, Kontaktbuch, Nachrichten, Mails, Anrufliste, Beiträge, Herzen, Bescheide und alle Akten, die diese Figur betreffen. Den Spielserver vorher beenden, sonst schreibt er aus dem Arbeitsspeicher weiter.

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM job_members WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM job_extras WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM car_sales USING cars WHERE cars.plate = car_sales.plate AND owner ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM cars WHERE owner ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM car_keys WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM rentals WHERE tenant ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM rental_keys WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM phones WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM fates WHERE figure ~ '^PSEUDONYM:'"
```

In `account-city.txt` und den Dateien `account-NUMMER.txt` stehen Zeilen mit `wage` und dem Pseudonym des Kontos. Auch sie entfernen, sonst bekommt ein neuer Spielstand den restlichen Lohn. Zeilen mit `entry` nennen die Figur, bei der Stadt mit Namen und in den [Betrieben](#konten-der-betriebe) mit ihrer Rufnummer. In den Dateien der Betriebe stehen außerdem Zeilen mit `bill`. Offene Rechnungen an die Figur löschen. In allen übrigen Zeilen `PSEUDONYM:` mit der Zahl dahinter, den Namen und die Rufnummer durch `Gelöscht` ersetzen, auch in einem selbst getippten Zweck. Zahl und Reihenfolge der Felder müssen dabei gleich bleiben, sonst liest der Server die Datei nicht mehr. Hat die Person Beträge der Wirtschaft geändert, stehen Name und Konto auch in `economy_log`. Das Geld des gelöschten Spielstands meldet der nächste Start als [Geld ohne Quelle](geldkreislauf.md#hinweise).

Die Datenbank sperrt jede gelöschte Nummer von selbst, auch beim Löschen von Hand. In `retired_numbers` steht nur die Nummer, ohne Figur und Konto. Andere haben sie vielleicht noch im Kontaktbuch oder in einer Unterhaltung, deshalb bekommt sie niemand ein zweites Mal. Die Tabelle nicht leeren. Nur ein Stand von vor dieser Tabelle kennt die Sperre nicht. Nach einer Rückkehr dorthin kann er eine alte Nummer noch einmal vergeben.

Bei den Gesprächspartnern bleiben deren Kopien der Nachrichten und Mails stehen, und die Mailadresse bleibt ohne Besitzer vergeben. Soll auch das weg, diese Befehle **vor** dem Löschen aus `phones` ausführen. Danach ist die Nummer nicht mehr zuzuordnen.

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM messages WHERE peer IN (SELECT number FROM phones WHERE figure ~ '^PSEUDONYM:')"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mails WHERE address IN (SELECT address FROM mail_accounts JOIN phones USING (number) WHERE figure ~ '^PSEUDONYM:')"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mail_blocks WHERE address IN (SELECT address FROM mail_accounts JOIN phones USING (number) WHERE figure ~ '^PSEUDONYM:')"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mail_accounts WHERE number IN (SELECT number FROM phones WHERE figure ~ '^PSEUDONYM:')"
```

Nach einem Neuanfang ordnet die Datenbank die alte Nummer und Mailadresse niemandem mehr zu. Wer dann noch Kopien bei anderen löschen lassen möchte, muss beides nennen. Die Adresse steht in der Datenbank ohne `@packetrow.klint`:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM messages WHERE peer = ALTE_NUMMER"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mails WHERE address = 'ALTE_ADRESSE'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mail_blocks WHERE address = 'ALTE_ADRESSE'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM mail_accounts WHERE address = 'ALTE_ADRESSE'"
```

Die Zustimmung zu den Regeln und die Jobhistorie bleiben bei einem Neuanfang bestehen. Bei einer Kontolöschung auch die Zustimmung entfernen und die Namen im Jobprotokoll und im Protokoll der Flags und Todesfälle ersetzen.

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM consents WHERE account = 'PSEUDONYM'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE job_log SET name = 'Gelöscht', account = 'Gelöscht' WHERE account = 'PSEUDONYM'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE job_log SET subject = 'Gelöscht', figure = '' WHERE figure ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE fates SET author = 'Gelöscht', account = 'Gelöscht' WHERE account = 'PSEUDONYM'"
```

Das Protokoll der Werkstatt soll Missbrauch nachweisen und bleibt deshalb auch bei einem Neuanfang stehen. Bei einer Löschung des Kontos den Namen darin ersetzen:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE car_log SET name = 'Gelöscht', account = 'Gelöscht' WHERE account = 'PSEUDONYM'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE car_log SET driver = 'Gelöscht' WHERE driver = 'NAME'"
```

Die Halterwechsel verkaufter Autos nennen beide Seiten und bleiben bei einem Neuanfang ebenfalls stehen. Bei einer Löschung des Kontos auch hier den Namen ersetzen:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE car_sales SET seller = 'Gelöscht', seller_name = 'Gelöscht' WHERE seller ~ '^PSEUDONYM:'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE car_sales SET buyer = 'Gelöscht', buyer_name = 'Gelöscht' WHERE buyer ~ '^PSEUDONYM:'"
```

Ohne das Spiel lässt sich das Protokoll der Werkstatt so auslesen, die neuesten 50 Einträge zuerst:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT at, name, account, role, car, plate, action, before, after FROM car_log ORDER BY id DESC LIMIT 50"
```

Auch das Protokoll der [Spielleitung](spielleitung.md#ende-und-protokoll) bleibt bei einem Neuanfang stehen. Bei einer Kontolöschung den Namen ersetzen, die neuesten 50 Einträge zeigt der zweite Befehl:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE gamemaster_log SET name = 'Gelöscht', account = 'Gelöscht' WHERE account = 'PSEUDONYM'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT at, name, account, deed FROM gamemaster_log ORDER BY id DESC LIMIT 50"
```

Konten aus dem Team können [weitere Figuren](figuren.md) haben. Jede hat eine eigene Kennung und ein eigenes Profil. Der erste Befehl zeigt sie. Für jede Kennung die Schritte oben mit `KENNUNG` statt `PSEUDONYM` wiederholen, soweit sie Figuren betreffen, auch für Profil, `.ink` und Schrankdatei. Danach die Zuordnung löschen:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT number, key, name, main FROM characters WHERE account = 'PSEUDONYM' ORDER BY number"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM characters WHERE account = 'PSEUDONYM'"
```

#### Eigene Gegenstände auslesen

Die Liste der [eigenen Gegenstände](gegenstaende.md) mit Notiz, Stand und ausgegebener Menge, offene zuerst. `open` heißt offen, `planned` Modell geplant, `done` umgesetzt und `bare` bleibt ohne Modell:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT code, name, text, grams, w, h, stack, state, note, retired, issued, author, at FROM created_goods ORDER BY state <> 'open', id DESC"
```

Das Protokoll, die neuesten 50 Einträge zuerst. `created` heißt angelegt, `changed` geändert, `issued` ausgegeben, `retired` zurückgezogen und `restored` wieder freigegeben:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT l.at, g.code, g.name, l.deed, l.amount, l.detail, l.author, l.account FROM created_goods_log l JOIN created_goods g ON g.id = l.good ORDER BY l.id DESC LIMIT 50"
```

Bei einer Löschung des Kontos den Namen der Person in beiden Tabellen ersetzen. `KONTO` ist der Wert der Spalte `account`:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE created_goods SET author = 'Gelöscht', account = 'Gelöscht' WHERE account = 'KONTO'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE created_goods_log SET author = 'Gelöscht', account = 'Gelöscht' WHERE account = 'KONTO'"
```

#### Namen in freien Texten

Im Protokoll, als Verfasser und in freien Texten kann der Rollenspielname weiter vorkommen. Verlangt jemand die vollständige Löschung, auch danach suchen:

```sh
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "DELETE FROM record_log WHERE name = 'NAME' OR subject LIKE '%NAME%'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE records SET author = replace(author, 'NAME', 'Gelöscht'), editor = replace(editor, 'NAME', 'Gelöscht')"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "UPDATE tickets SET officer = 'Gelöscht' WHERE officer = 'NAME'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT id, title FROM records WHERE title || body LIKE '%NAME%'"
sudo -u postgres psql -X -h /run/postgresql -p "$pgport" -d roleplaycity -c "SELECT department, person FROM persons WHERE notes LIKE '%NAME%'"
```

Für einen einmaligen Neuanfang eine normale Discord-Rolle `characterzurücksetzung` ohne Serverrechte anlegen. Ihre ID als `RPC_DISCORD_RESET_ROLE` in `/etc/roleplaycity/discord.env` hinterlegen. Ohne ID bleibt der Neuanfang aus. Nach Zuweisung ist die Rolle beim nächsten Beitritt oder nach der nächsten Mitgliedsprüfung sichtbar. Im Spiel **P → N → Neu erstellen** wählen. Nur **Figur ersetzen** verbraucht die Freigabe. Die Rolle kann danach entfernt werden. Die Verbrauchsmarke bleibt auch bei erneuter Vergabe im Profil.

Der [Caddy-Eintrag](../deploy/caddy-route.json) leitet ausschließlich die Domain von RoleplayCity weiter. HTTPS und WebSocket verwenden Port 443. Nur `/deploy` landet beim Auslieferungsdienst auf `127.0.0.1:27781`. Die anderen Pfade gehen zum Zugangsdienst auf `127.0.0.1:27780`. UDP 27180 bleibt auf dem Server lokal. Ein direkt gestarteter LAN-Server bietet diese Zugangskontrolle nicht. Weitere Details zur Sprache stehen in der [Architektur](architektur.md#öffentlicher-zugang).

### Konten der Betriebe

Jeder [Betrieb](betriebe.md) hat neben den Profilen eine Datei `account-NUMMER.txt` mit der Nummer seines Jobs. Darin stehen Kontostand, Läden, Lager, offene Rechnungen, offene Löhne und das Kassenbuch. Ein Verkauf ändert Profil, Konto und die [Stadtkasse](geldkreislauf.md#stadtkasse) gemeinsam über `profile-pair.txn`. Lässt sich `account-city.txt` nicht lesen, lehnt der Server Verkäufe der Betriebe und das Bezahlen ihrer Rechnungen ab, solange eine Abgabe eingestellt ist. Die Rechte der Ränge liegen in der Datenbank in der Spalte `job_ranks.business`.

Profile, Konten und Datenbank gehören zusammen und werden zusammen gesichert. Eine Nummer, unter der noch ein Betrieb geführt wird, vergibt der Server nicht an einen neuen Job, auch wenn die Datenbank verloren ging.

Eine beschädigte Datei überschreibt der Server nie. Geld und Ware darin bleiben erhalten. Bis sie wieder lesbar ist, zeigt die App den Betrieb nicht, seine Läden verkaufen wie Läden ohne Betrieb, und Dienstzeit zählt dort nicht für den Lohn. Dieser Job lässt sich so lange nicht auflösen, und niemand kann Läden übergeben. Der Server versucht das Lesen jede Minute erneut und meldet im Journal **Could not load an account**.

Ein Server von vor den Betrieben kennt diese Konten nicht. Er verkauft in allen Läden wie früher und lässt Konten und Rechte liegen. Nach der nächsten Aktualisierung sind sie wieder da.

## Veröffentlichen und Fehler eingrenzen

Der [Upload](../deploy/publish.py) bindet das GitHub-OIDC-Token an die Prüfsumme des Pakets. Der [Empfänger](../cmd/publisher/oidc.go) prüft unter anderem Repository, Besitzer-ID, Workflow, Ereignis, Branch und Commit. Es liegt kein SSH-Schlüssel für den Server in GitHub Actions. Wer auf `main` schreiben darf, kann ausführbaren Code verteilen. Schütze diesen Zugriff entsprechend.

Die Spielwelt geht nur mit ihren Änderungen zum Server. `GET /deploy` nennt die Weltdateien des laufenden Stands mit ihren Prüfsummen. Der Upload lässt gleiche Dateien weg und führt sie in `reused.json` auf. Der [Empfänger](../cmd/publisher/reuse.go) verlinkt sie aus dem laufenden Stand und prüft vorher jede Prüfsumme. Weicht eine ab, bricht er ab und der laufende Stand bleibt aktiv. Programme und Launcher sind immer vollständig dabei. Kennt ein älterer Empfänger die Abfrage nicht oder gibt es noch keinen Stand, schickt das Skript alles.

Das gemeinsame Paket der Spielwelt, aller Clients, aller Launcher und des Servers darf komprimiert 2048 MiB und entpackt 4096 MiB umfassen. Pro Datei gelten weiterhin 512 MiB. Der Upload wird direkt auf die Festplatte geschrieben. Der Empfänger prüft vor dem Entpacken die Größen und Pfade aller Einträge. Bei Änderungen der Paketgrenzen oder einer neuen Plattform muss der Empfänger vor dem ersten passenden Upload separat aktualisiert werden. Ein älterer Empfänger lehnt das Paket ab, der laufende Stand bleibt dabei aktiv.

Der Empfänger entpackt in ein neues Verzeichnis unter `/srv/roleplaycity/releases`, signiert die Plattformverzeichnisse und prüft sie vor dem Wechsel. Der Link `current` und die Datei `activate` veranlassen systemd, genau die beiden Spieldienste neu zu starten. Erst ein passender Commit und die Buildnummer unter `/healthz` bestätigen den Start. Bei ausbleibender Bestätigung wird der vorherige Stand wieder ausgewählt. Nach einem erfolgreichen Start bleiben der aktuelle und der vorherige Stand erhalten.

```sh
curl -fsS https://roleplaycity.hildebrandt.io/healthz
systemctl is-active roleplaycity-publish roleplaycity-activate.path roleplaycity-game roleplaycity-gate roleplaycity-lindenbote
journalctl -u roleplaycity-publish -u roleplaycity-activate -u roleplaycity-game -u roleplaycity-gate --since '15 minutes ago'
```

**Lua error** im Journal des Spielservers nennt Datei und Zeile, aber keine Namen und keine Inhalte. Kam der Fehler aus einer Nachricht, trennt der Server nur diese Verbindung und behält den zuletzt gespeicherten Stand der Figur. Beim zweiten Fehler derselben Person wartet sie 30 Sekunden auf die nächste Anmeldung, danach doppelt so lange bis höchstens zehn Minuten. Ein Fehler in der Simulation beendet den Server mit einem Fehlercode. Vorher speichert er alle Figuren, die Autos auf der Straße und die offenen Änderungen an der Datenbank. Danach startet systemd ihn neu.

Vergleiche `revision` mit dem Commit des grünen Builds. Bei einem Fehler in der Spielwelt veröffentliche die Korrektur oder den Revert als **neuen Commit**. Bereits aktualisierte Launcher lehnen eine ältere Versionsnummer ab. Eine serverseitige Rückkehr zum Vorgänger stellt verlorene Spielsitzungen nicht wieder her.

## Installation und Schlüssel

Für einen eigenen Betrieb müssen Domain, Repository- und Workflow-Identität, Discord-App und Zielserver an die eigene Installation angepasst werden. Die [systemd-Dateien](../deploy/systemd/) beschreiben die Pfade und Rechte für Ubuntu 24.04. Benötigt werden die Laufzeitbibliotheken für LuaJIT und Opus, Python mit `cryptography` für die Ersteinrichtung sowie ein HTTPS-Reverse-Proxy mit WebSocket-Unterstützung.

- [accounts.sh](../deploy/accounts.sh) legt getrennte Dienstkonten und das Release-Verzeichnis an. [init-keys.py](../deploy/init-keys.py) erzeugt auf dem Server die fehlenden Schlüssel. Nur der ausgegebene öffentliche Schlüssel gehört nach [deploy/update.pub](../deploy/update.pub). Vor dem ersten Build muss er zur Installation passen.
- Unter `/etc/roleplaycity/` liegen `signing.key`, `identity.key`, `discord.env` mit `RPC_DISCORD_APP` und `RPC_DISCORD_GUILD` sowie der Bot-Schlüssel `lindenbote`. Verzeichnis nur für root, Dateien mit Modus 0600. Die Schlüssel getrennt vom Projekt geschützt sichern. Eine Änderung des Signaturschlüssels erfordert neue Launcher. Eine Änderung von `identity.key` ändert die Zuordnung zu den lokalen Figuren.
- Die eigenständigen Programme aus [cmd/publisher](../cmd/publisher/) und [cmd/lindenbote](../cmd/lindenbote/) werden mit Go 1.26 für Linux x64 gebaut und unter `/usr/local/lib/roleplaycity/` installiert. Diese beiden Dienste und die systemd-Konfiguration werden bei einem Spielupdate nicht ersetzt.
- Der Bot verwendet nur seinen eigenen Schlüssel. `serve` antwortet auf `/insel` und `/idee`, übernimmt freigegebene Bilder und vergibt die Whitelist. Dafür gehören beide Sockets, [Bilder](../deploy/systemd/roleplaycity-pictures.socket) und [Rollen](../deploy/systemd/roleplaycity-roles.socket), nach `/etc/systemd/system`. Zuerst das neue Programm installieren, dann die Units laden und den Bot neu starten. Das ältere Programm startet mit zwei Sockets nicht. Die separaten Befehle `setup` und `posts` ändern Serverstruktur bzw. die angehefteten Einführungstexte. Sie laufen bei einem Spielupdate nicht automatisch.

## Fortlaufendes Versionsarchiv

Spieler sehen `Jahr.Monat.Release`, etwa `2026.12.2`. Der Deployment-Dienst nimmt die Zeit in `Europe/Berlin` beim Aktivieren und zählt ab 1. Er speichert die Nummer mit dem Commit in `release.json`. Nur der aktive Stand zählt für die nächste Nummer. Ein abgelehnter Upload oder eine fehlgeschlagene Aktivierung mit automatischem Rollback verbraucht keine Nummer. Nach `2026.12.9` folgt im Dezember `2026.12.10`, im Januar beginnt die Zählung mit `2027.01.1`.

`/healthz` gibt `version` als Text zurück. Die interne `sequence` bleibt für Updates und Rückrollschutz unverändert. Die beiden älteren Stände vom 27. Dezember 2026 werden beim Lesen den Versionen `2026.12.1` und `2026.12.2` zugeordnet. Der Lindenbote passt die Überschrift und Fußzeile der vorhandenen Discord-Beiträge einmalig an. Links und Text bleiben bestehen.

Vor dem nächsten Push auf `main` die [Spielhinweise](../cmd/gateway/web/neu.md) durch die Änderungen dieses Builds ersetzen. Die erste Zeile ist eine Markdown-Überschrift mit höchstens 90 Zeichen. Danach folgen bis zu 3.900 Zeichen zu Neuerungen, Bedienung und bekannten Einschränkungen. Der Text ist öffentlich. Keine Erwähnungen, privaten Daten oder administrativen Details eintragen.

Der veröffentlichte Zugangsdienst liefert diese Datei an `/changelog` mit der zugehörigen Git-Revision aus. Mit `RPC_RELEASE_ACTIVE=1` in der [Bot-Unit](../deploy/systemd/roleplaycity-lindenbote.service) wartet der Lindenbote auf zwei übereinstimmende Bereitschaftsmeldungen im Abstand von 30 Sekunden. Er ruft nur den lokalen Zugangsdienst auf. Bei einer abweichenden Revision oder einem fehlgeschlagenen Abruf wartet er auf den nächsten Abgleich. Ein Fehler im Discord ändert den Spielbetrieb nicht.

Jeder neue Build erhält im [Archiv](../CHANGELOG.md) einen eigenen Beitrag mit Link zum Commit. Ein unverändert übernommener Text ergibt einen kurzen technischen Eintrag. Der Bot aktualisiert den angehefteten Index, behält die alten Einzelbeiträge und erkennt sie über Autor, Versionsnummer und Commit wieder. Ein Rollback auf eine bekannte Version ändert nur den Index. Die beiden ersten Veröffentlichungen sind als [historische Texte](../cmd/lindenbote/history/) im Bot enthalten. Für einen manuellen Abgleich gibt es den Befehl `lindenbote changelog` mit derselben Dienstkonfiguration.

## Lokal prüfen

Nach dem [nativen Release-Build](../README.md#aus-dem-quellcode-starten) unter macOS oder Linux mit Go 1.26 und Python 3.12 im Projektverzeichnis ausführen. Die Integrationstests verwenden einen simulierten Discord-Dienst, den echten Spielserver und synthetische Sprachpakete.

```sh
ctest --test-dir build -C Release --parallel 3 --output-on-failure
RPC_TEST_SERVER="$PWD/build/roleplaycity-server" go test -count=1 -race ./...
python3 -B -m unittest discover -s scripts/package
python3 -B -m unittest discover -s scripts/objects
```

Welche Suiten allein laufen und wie die Zeitlimits gewählt sind, steht unter [Testläufe](testlaeufe.md). Die plattformspezifischen Bau- und Paketschritte stehen im [Workflow](../.github/workflows/build.yml). Die eigenständigen Serverpakete eignen sich für den lokalen Test im vertrauenswürdigen Netz. Der separate Auslieferungsdienst benötigt das atomare Ersetzen von Verzeichnislinks unter Unix. Diese Tests laufen auf Linux und macOS.

Der Go-Teil des Launchers steuert Anmeldung, Updates und den Spielprozess. Das native Fenster verwendet AppKit auf macOS, GDI+ unter Windows und GTK 3 unter Linux. Es braucht keinen OpenGL-Kontext. Schlägt der Start des Fensters selbst fehl, meldet der Launcher den Fehler über einen Systemdialog.

Nach einem Spielabbruch wertet der Launcher den Exit-Code und die letzten 16 KiB der Standardfehlerausgabe im Arbeitsspeicher aus. Er übersetzt bekannte Fehler der Videoausgabe, der Grafikgeräte, des Netzwerks und der Spielskripte in kurze Hinweise. Bei unbekannten Fehlern zeigt er den vorhandenen Exit-Code. Ungefilterte Protokolle, lokale Pfade und Zugangsdaten gelangen dabei nicht ins Fenster.

Die Paketprüfung `RoleplayCity --check` prüft das Zusammenspiel der beiden Programme und das verpackte Bildmaterial. `--preview` speichert die sechs Zustände als PNG-Dateien. Beide Befehle laufen ohne sichtbares Fenster oder Browser. Die CI prüft die Vorschauen auf allen drei Plattformen. Der getrennte Test mit zwei Spielclients auf dem Mac setzt ein Metal-Gerät voraus. Die CI prüft die Shader-Dateien vor dem Packen auf allen drei Plattformen.

```sh
build/app/RoleplayCity.app/Contents/MacOS/RoleplayCity --preview "$PWD/build/preview"
./build/roleplaycity check --port 27244
```

### Fehlercodes im Launcher

| Code | Bedeutung |
| --- | --- |
| S1 | Die Verbindung ist abgerissen, nachdem das Spiel gestartet war |
| H und Zahl | Der Server hat mit diesem HTTP-Status geantwortet, etwa H503 |
| N1 | Kein Netz, keine Namensauflösung oder die Verbindung wurde abgelehnt |
| N2 | Zeitüberschreitung |
| N3 | Eine Anfrage oder ein Download ist mittendrin abgebrochen |
| N4 | Das Zertifikat passt nicht, oft durch eine falsche Uhrzeit, einen Virenscanner oder Proxy |

Der Launcher schreibt kein Protokoll auf die Platte. Ältere Launcher zeigen für all diese Fälle „Lindenholm ist gerade nicht erreichbar“.

### Lebenszeichen beim Laden

Launcher und Gateway beenden eine Verbindung, wenn 45 Sekunden lang kein erstes und danach 20 Sekunden lang kein weiteres Datagramm ankommt. Der Launcher zählt dabei nur Datagramme vom Server. Mit leerem Shader-Cache lädt ein PC länger. Der Client reserviert deshalb seinen Port vor dem Laden und schickt alle fünf Sekunden ein einzelnes Byte. Das Gateway schickt es zurück und gibt es nicht an den Spielserver weiter. Das wirkt auch mit älteren Launchern. Ein Client mit Lebenszeichen an einem älteren Gateway verhält sich wie zuvor, denn ENet verwirft so kurze Datagramme.

Der Client behält diesen Port für jede weitere Sitzung, weil der Launcher nur den ersten weiterleitet. Ein Download darf beliebig lange dauern, solange das Gateway alle zwei Minuten ein Stück loswird. Der Launcher gibt auf, wenn eine Minute lang nichts ankommt. Ältere Launcher brechen eine einzelne Datei nach fünf Minuten ab.

## Team und Support auf Discord

`lindenbote support` verwendet dieselben Dienstvariablen und denselben Schlüssel wie `lindenbote setup`. Der Befehl aktualisiert gezielt die Kategorie Support, den gemeinsamen Teambereich und die darin enthaltenen Supportkanäle. Die Hilfe und die Fehlerberichte behalten ihre Kanal-IDs. Diese Einrichtung vergibt keine Rollen an Mitglieder. Im Betrieb vergibt der Bot nur die [Whitelist](teamrechte.md#whitelist-und-einreise), wenn ein Teammitglied sie am Flughafen erteilt. Die [Rollenzuordnung](../cmd/lindenbote/layout.go) ist unabhängig von den Fraktionen im Spiel.

| Rolle | Zuständigkeit |
| --- | --- |
| Team | Interner Teamchat und Teambesprechung |
| Support | Teamräume, interner Supportchat, Bearbeiten von Themen im Supportforum und bei den Fehlerberichten, Sprachsupport |
| Moderation | Zusätzlich eigener Moderationsbereich und Sicherheitsmeldungen |
| Entwicklung | Entwicklungs- und Ideenbereich, Fehlerberichte und Teamräume |
| Serverleitung | Alle internen Bereiche und Sprachsupport |

Im öffentlichen Supportforum wählt der Verfasser eines von sieben Themen. Das zuständige Team kann Beiträge mit **In Betreuung**, **Rückfrage** oder **Gelöst** kennzeichnen. Vertrauliches gehört ins Gespräch. Der öffentliche Warteraum ist für Hilfesuchende stumm. Support, Moderation und Serverleitung ziehen die wartende Person in einen freien Raum **Support 1** bis **Support 3**. Andere Mitglieder können die Räume sehen, aber selbst nicht beitreten. Textchat, Soundboard und Kamera sind dort deaktiviert. Die Rollen erhalten keine globalen Verwaltungsrechte.

Nach dem Einrichten mit einer normalen Mitgliedschaft und einem Supportkonto den Wechsel aus dem Warteraum prüfen. Ein Administrator umgeht die Kanalbeschränkungen. Für neue Teammitglieder die benötigte Rolle in Discord einzeln vergeben.

## Fragen an die Spieler

Das Forum [testfragen](https://discord.com/channels/1586801568580243590/1587780563996119064) liegt unter **Inselgemeinschaft**. Alle Mitglieder können antworten. Serverleitung und Entwicklung dürfen neue Fragen stellen. Die Moderation kann Beiträge verwalten. Discord-Administratoren umgehen Kanalbeschränkungen.

Die ersten beiden Beiträge betreffen [HDR-Bildschirme](https://discord.com/channels/1586801568580243590/1587780570660868146) und [die Bildrate unter Windows](https://discord.com/channels/1586801568580243590/1587780574490267678). Wenn genug Antworten vorliegen, setzt das Team den Tag **Beantwortet**.

Der Befehl `lindenbote feedback` richtet nur das Forum ein und stellt die vorbereiteten Fragen. Er braucht dieselben Dienstvariablen und denselben Schlüssel wie `lindenbote setup`. Die Kategorie sowie die Rollen Serverleitung, Entwicklung und Moderation müssen bereits eindeutig vorhanden sein. Er legt keine Rollen an und ändert keine anderen Kanäle.

Für weitere Fragen [questions.go](../cmd/lindenbote/questions.go) ergänzen, den Hinweis zur Urheberschaft prüfen, den Bot neu bauen und den Befehl einmal ausführen. Der Lindenbote erkennt seine aktiven und archivierten Beiträge am Titel. Bei gleichem Titel bleiben der ursprüngliche Text, die Antworten und der Link erhalten. Bei mehr als 100 archivierten Beiträgen stoppt der Befehl vor dem Posten.
