# Telefonzellen

An einem öffentlichen Telefon rufst du ohne eigenes Handy an. Stell dich davor und drücke **E**. Tippe eine Nummer und drücke **Enter** oder **Wählen**, oder klicke rechts auf eine Hotline. Zum Sprechen hältst du wie am Handy **V**. Ein weiteres **E** legt auf.

Öffentliche Telefone gibt es hier:

- **Lindenholm:** am Alten Markt, neben dem Kuttermond am Westhafen, vor dem Fundstück am Südhafen und im Hof des Motels Strandläufer am Oststrand.
- **Klint:** 21 Telefonzellen an den Straßen in Slate Row, Cinder Works und Mist Wharf. Dazu zwei Telefonpaare im Terminal von Ironhook Field und ein Wandtelefon im Gewahrsam des KCPD.

## Regeln

- **Preis:** Ein Anruf kostet 1 € in bar. Abgebucht wird erst, wenn jemand abnimmt. Besetzt, abgelehnt, nicht erreichbar oder keine Antwort kostet nichts. Die Notrufe von Polizei und Klinik sind frei, auch ohne Bargeld.
- **Wer abnimmt,** sieht nur **Telefonzelle**, keinen Namen und keine Nummer. Zurückrufen und speichern geht nicht. In deinem eigenen Handy taucht der Anruf gar nicht auf.
- **Hotlines:** Wer den Anruf an einer [Hotline](jobs.md#hotline) annimmt, sieht den Standort und kann ihn auf der Karte öffnen. Die anderen an der Hotline sehen ihn nicht.
- **Anrufliste:** Dort steht **Telefonzelle** ohne Ort und Namen, auch wenn die Polizei die Liste öffnet.
- **Ende:** Wer weggeht, gefesselt oder bewusstlos wird oder die Verbindung verliert, legt auf. Ein Telefon nutzt immer nur eine Person.
- **Umgefahren:** Eine Telefonzelle, die ein Auto umgeworfen hat, geht erst wieder, wenn sie steht.

Ohne fertige Figur funktioniert kein Telefon. An der Einreise am Flughafen ändert sich dadurch nichts.

## Anrufe abstellen

Einzelne Telefonzellen lassen sich nicht blockieren. Schalte deshalb unter **Telefon → Anrufe** ganz unten **Anrufe aus Telefonzellen** auf **Aus**. Wer es trotzdem versucht, hört nur, dass niemand erreichbar ist. Anrufe über eine Hotline kommen weiter an. Hast du die Nummer einer Figur blockiert, erreicht sie dich auch aus einer Telefonzelle nicht.

## Für die Projektleitung

Unter **F5 → Wirtschaft → Telefonzellen** steht, wer von welchem Telefon wen angerufen hat: Figur, Konto, eigene Nummer, gewählte Nummer, erreichte Figur, Zeit und Dauer. Versuche, bei denen nichts klingelte, fehlen. Der Server behält die letzten 2.000 Anrufe. Niemand sonst sieht diese Liste. Den Preis änderst du unter **Beträge → Anruf aus der Telefonzelle**. Die Einnahmen erscheinen unter **Quellen** als **Telefonzellen**.

## Technik

- **Standorte:** [sites.lua](../games/linden/payphone/sites.lua) führt die Wandtelefone in einer Liste. Ein weiteres Telefon ist eine Zeile mit Name, Ort und Blickrichtung. Zellen findet die Datei über ihre Hindernisse der Art `phone`. So fällt eine umgefahrene von selbst aus. Die Zellen auf Lindenholm stehen in [booths.lua](../games/linden/payphone/booths.lua) und verwenden das Modell aus Klint.
- **Preis:** Was ein Anruf kostet, entscheidet allein `Terms.cost` in [terms.lua](../games/linden/payphone/terms.lua).
- **Server:** [service.lua](../games/linden/payphone/service.lua) prüft Ort, Belegung und Geld und beendet den Anruf. Der Anruf selbst läuft über [calls.lua](../games/linden/social/calls.lua) wie jeder andere.
- **Datenbank:** Das Protokoll liegt in `payphone_calls`. Wer Telefonzellen abgestellt hat, bekommt in `contacts` einen blockierten Eintrag mit der Nummer 0. In `calls` steht 0 für eine Telefonzelle.

`build/roleplaycity test payphone` prüft Standorte, Geld, Verschwiegenheit und jedes Ende, `build/roleplaycity-server test database` mit `RPC_TEST_DATABASE` den Neustart. `build/roleplaycity check3d telefonzellen` legt Bilder unter `build/payphone` ab.
