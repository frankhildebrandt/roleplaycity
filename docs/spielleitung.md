# Werkzeuge für die Spielleitung

Mit dem Menü **Spielleitung** schickst du Durchsagen, stellst Wetter und Uhrzeit, spielst vorübergehend eine zweite Figur, siehst unsichtbar nach dem Rechten und bereitest Szenen vor. Es öffnet sich mit **F5**. Wer auch das [Adminmenü](admin.md) hat, nimmt **Umschalt + F5**. Freigeschaltet wird es mit der eigenen Discord-Rolle [Spielleitung](teamrechte.md#zuordnung-im-gateway). Sie gibt keinen Zugriff auf Geld, Gegenstände oder das Adminmenü, und die Serverleitung bekommt das Menü nicht automatisch.

| Reiter | Wirkung |
| --- | --- |
| Läuft | Alles, was gerade gilt, mit Restzeit und Namen. Jede Änderung lässt sich hier sofort zurücknehmen |
| Durchsage | Nachricht eines Absenders aus der Spielwelt an alle, eine Insel oder einen Umkreis |
| Himmel | Wetter und Uhrzeit mit Übergang und Dauer |
| Rolle | Eine zweite Figur mit eigenem Namen, Alter und Aussehen |
| Szenen | Vorbereitete Schritte, die du einzeln auslöst |
| Protokoll | Die letzten 60 Einträge mit Zeit und Name |

Wer auch die Rolle Team hat, findet daneben den Reiter [Figuren](figuren.md).

## Durchsagen

Eine Durchsage kommt als Mitteilung auf das Telefon. Ein Druck darauf zeigt den ganzen Text. Sie gilt zwischen einer Minute und vier Stunden. Wer erst später beitritt oder in das Gebiet kommt, bekommt sie in dieser Zeit ebenfalls, aber jede Person nur einmal. Nach dem Ablauf oder der Rücknahme verschwindet sie von allen Telefonen. Höchstens fünf gelten gleichzeitig.

Die Mitte eines Umkreises ist die Stelle, an der du beim Auslösen stehst. Das gilt auch für vorbereitete Schritte.

## Wetter und Uhrzeit

Wetter und Uhrzeit sind zwei getrennte Änderungen. Der Übergang dauert bis zu zehn Minuten. Danach gilt deine Wahl so lange wie eingestellt und geht ebenso sanft in die normale Folge zurück. Eine neue Wahl ersetzt die vorige. Nimmst du eine Änderung selbst zurück, dauert der Übergang höchstens 30 Sekunden, für einen weiten Weg der Uhr bis zu 48, nach mehreren Wechseln nacheinander bis zu 96.

Die Uhr springt nicht. Sie läuft auf dem kürzeren Weg zur gewählten Stunde, auch rückwärts, und behält danach ihr normales Tempo. Bei kurzen Übergängen läuft sie im Mittel höchstens 15 Spielminuten pro Sekunde. Zwölf Stunden dauern deshalb mindestens 48 Sekunden. Alle sehen denselben Himmel, auch wer später beitritt. Ein eingestelltes Wetter gilt auf allen Inseln, und die ziehenden Schauer lösen sich so lange auf.

## Gastrolle

Eine Gastrolle hat einen eigenen Namen, ein eigenes Aussehen und eine eigene Telefonnummer. Die Nummer gehört zum Namen der Rolle. Dieselbe Rolle ist also auch am nächsten Abend unter derselben Nummer erreichbar. Sie beginnt dort, wo du stehst. Mit **K** änderst du überall Körper, Gesicht, Haare und Kleidung ohne Kauf. Mit **In Szene merken** hebst du Name, Alter und Aussehen für später auf.

Der Server speichert deine eigene Figur, bevor die Rolle beginnt. Sie verlässt die Welt wie beim Abmelden und kommt aus genau diesem Stand zurück. Position, Besitz, Kontakte und Dienst bleiben gleich. Beendest du die Rolle, bist du auch wieder in der Leitstelle angemeldet und hast deinen Funkstatus zurück. Endet die Verbindung oder stürzt der Server ab, bist du nach der Anmeldung ebenfalls wieder du selbst. Leitstelle und Funkstatus wählst du dann neu, wie nach jeder Anmeldung.

Der Gast besitzt nichts:

- Er kann kein Geld und keine Gegenstände annehmen, weitergeben, kaufen oder aufheben. Betriebe können ihm keine Rechnung schreiben.
- Er bekommt keine Schlüssel für Autos oder Wohnungen, keinen Job, kein Gehalt, keine Tattoos und keine anderen Teamrechte. Hunger und Durst ruhen.
- Er bekommt keine Pakete von Bulkhead Freight und keine Angebote für Autos. Für [Pakete](auslieferung.md), die deine eigene Figur gerade austrägt, läuft die Frist weiter. Ihre offenen [Rechnungen und Löhne](betriebe.md#rechnungen) siehst du erst wieder nach der Rolle.
- Er hat keine deiner Schlüssel. Beginnt die Rolle hinter deinem geschlossenen [Garagentor](lager.md#garage), kann er es wie jeder Besuch nur von innen öffnen.
- Die [Polizei](dienst.md#dienstakten-auf-dem-tablet) kann ihm wie allen anderen einen Bescheid mit Haftzeit ausstellen. Bezahlen kann er nicht, deshalb verschwinden offene Bescheide mit dem Ende der Rolle. Berichte, Fahndungen und Merkmale bleiben in den Akten.
- Er kann nicht sterben und bekommt kein [Permadeath-Flag](charaktertod.md).
- Seine Kontakte, Nachrichten und Mails siehst du nur während der Rolle. Sie gehören zu ihr und sind beim nächsten Mal wieder da, auch wenn jemand anderes aus der Spielleitung sie spielt.

Vor dem Start muss deine Figur frei stehen. Der Server lehnt ab, wenn sie verletzt ist, sitzt, fährt, etwas trägt, Handschellen hat oder noch einen Miet-, Dienst- oder Adminwagen nutzt. Ein fremdes Stadtauto, das du gerade benutzt hast, gibst du wie beim Abmelden frei. Steht bei der Rückkehr jemand am letzten Ort deiner Figur, kommt sie direkt daneben an. Nur wenn auch dort alles besetzt ist, spielst du den Gast weiter. Beende die Rolle dann gleich noch einmal.

## Unsichtbar

Mit **Unsichtbar werden** im Reiter **Läuft** gehst du Meldungen und Regelverstößen nach, ohne das Spiel zu stören. Niemand sieht, hört oder berührt deine Figur, auch nicht andere aus der Spielleitung. Du siehst und hörst alles um dich herum wie sonst. Ein Hinweis am oberen Rand erinnert dich daran.

- Du gehst durch Türen, Fahrzeuge und Leute hindurch. Geschlossene und verschlossene Türen bleiben zu, automatische Türen und der Scanner am Flughafen reagieren nicht. Das Tor einer [Garage](lager.md#garage) schließt auch dann, wenn du darin stehst. Wände halten dich auf.
- Karte, Bus, Aufzug und Fähre funktionieren. Alles andere ruht: Du kannst nichts öffnen, aufheben, anziehen oder benutzen. Telefon, Tablet und Computer bleiben zu. Wer dich anruft, hört das Besetztzeichen. Auch das Adminmenü ruht, bis auf die Seiten [Wirtschaft](geldkreislauf.md) und [Gegenstände](gegenstaende.md). Ein Stück ausgeben kannst du dort erst wieder, wenn du sichtbar bist.
- Die Werkzeuge der Spielleitung funktionieren weiter.

Am Ende steht deine Figur wieder dort, wo du unsichtbar geworden bist. Hat inzwischen jemand anderes die Wohnung oder Garage dort gemietet oder das vorher offene Tor geschlossen, steht sie vor der Tür, außer sie hat einen Schlüssel. Das gilt auch, wenn die Verbindung abbricht, der Server abstürzt, du die Discord-Rolle verlierst oder deine Figur vor Hunger umfällt. Vorher musst du deinen Dienst beenden und frei stehen.

Beginn und Ende stehen im Protokoll. Solange du unsichtbar bist, sehen alle anderen mit der Rolle Spielleitung das unter **Läuft**.

## Szenen vorbereiten

Lege unter **Szenen** eine Szene an und wähle sie aus. In den anderen Reitern hängt **In Szene merken** den eingestellten Schritt an, ohne ihn auszulösen. Im Spiel löst du jeden Schritt einzeln aus. Eine Szene hat höchstens zehn Schritte, es gibt Platz für 40 Szenen. Alle mit der Rolle Spielleitung sehen und ändern dieselben Szenen.

## Ende und Protokoll

Jede Änderung endet mit ihrer Dauer oder unter **Läuft**. Nur die Gastrolle und die Unsichtbarkeit haben keine feste Dauer. Sie enden durch dich, mit der Verbindung oder mit dem Entzug der Discord-Rolle. Nach einem Neustart des Servers gelten wieder normales Wetter, normale Uhrzeit und keine Durchsage. Szenen und Protokoll bleiben erhalten.

Jede Nutzung steht mit Zeit, Name der eigenen Figur und Konto in der Tabelle `gamemaster_log` der [Datenbank](betrieb.md#datenbank). Dort bleiben die neuesten 10.000 Einträge. Das gilt auch für alles, was du in einer Gastrolle auslöst. Ohne Datenbank gelten Szenen und Protokoll bis zum Neustart.

## Aufbau

Der Server entscheidet, der Client zeigt an. Jede Anfrage prüft zuerst das Recht [`directScene`](../engine/permissions.lua). Ohne dieses Recht kommt keine Antwort.

| Datei | Aufgabe |
| --- | --- |
| [`orders.lua`](../games/linden/gamemaster/orders.lua) | Ein Auftrag als Textzeile. Menü, Server und Szenen nutzen dieselbe Zeile |
| [`service.lua`](../games/linden/gamemaster/service.lua) | Anfragen, Rechte, Protokoll und Ablauf |
| [`guest.lua`](../games/linden/gamemaster/guest.lua) | Wechsel in die Gastrolle und zurück |
| [`ghost.lua`](../games/linden/gamemaster/ghost.lua), [`badge.lua`](../games/linden/gamemaster/badge.lua) | Unsichtbare Figur und der Hinweis darauf |
| [`announcements.lua`](../games/linden/gamemaster/announcements.lua), [`sky.lua`](../games/linden/gamemaster/sky.lua) | Gültige Durchsagen, Wetter und Uhrzeit |
| [`scenes.lua`](../games/linden/gamemaster/scenes.lua), [`journal.lua`](../games/linden/gamemaster/journal.lua) | Szenen und Protokoll mit Datenbank |
| [`menu.lua`](../games/linden/gamemaster/menu.lua), [`inbox.lua`](../games/linden/gamemaster/inbox.lua) | Menü und Zustand auf dem Client |

Ein Gast trägt in `player.guest` die Angaben zur eigenen Figur. [`Sessions:save`](../engine/profile_sessions.lua) speichert einen Gast nie. Dadurch scheitert auch jede Buchung, die ein Profil braucht. Neue Funktionen, die Besitz außerhalb des Profils ablegen, müssen `player.guest` selbst ablehnen.

Eine unsichtbare Figur trägt `player.hidden` und fehlt in `sim.present`. Türen, Fahrzeuge, Waffen und Aktionen bekommen nur diese Liste, `sim.players` enthält weiter alle Verbindungen. Neue Funktionen, die auf Figuren in der Nähe reagieren, nehmen ebenfalls `sim.present` oder `sim.interest`.

## Lokal prüfen

```sh
ctest --test-dir build -R '^(server-gamemaster|server-admissions|server-database|gamemaster.ui|environment|permissions)$' --output-on-failure
./build/roleplaycity-server test gamemaster role
./build/roleplaycity check3d gamemaster
```

Mit `RPC_TEST_DATABASE` prüft `server-database` auch den Neustart mit PostgreSQL. Der Grafiktest speichert die Ansichten in `build/gamemaster-*.png` für 1280 × 800 und 560 × 420.
