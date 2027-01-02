# Weitere Figuren für das Team

Wer die bestätigte Discord-Rolle [Team](teamrechte.md#zuordnung-im-gateway) hat, kann neben dem Hauptcharakter beliebig viele weitere Figuren anlegen und zwischen ihnen wechseln. Das Menü **Team** öffnet sich mit **F5**. Wer auch das [Adminmenü](admin.md) hat, nimmt **Umschalt + F5**. Mit der Rolle Spielleitung steht der Reiter **Figuren** im Menü [Spielleitung](spielleitung.md).

Jede Figur hat ein eigenes Leben: Name, Alter, Aussehen, Kleidung, Geld, Inventar, Papiere, Wohnung, Autos, Job, Telefonnummer, Kontakte, Akten und Position in der Welt. Nichts davon gilt für eine andere Figur desselben Kontos. Auch offene [Rechnungen und Löhne](betriebe.md#rechnungen) warten auf die Figur, für die sie gedacht sind. Andere Spieler sehen nicht, dass zwei Figuren zum selben Konto gehören, auch nicht in Protokollen der Jobs und der Werkstatt. Wechsle trotzdem, wo dir niemand zusieht: Wer beide Nummern kennt, sieht im selben Moment die eine Figur gehen und die andere kommen. Zwei Dinge gelten für alle Figuren gemeinsam: Die [drei Pakete je halbe Stunde](auslieferung.md#was-du-wissen-solltest) zählen für das Konto, und Notizen, Wecker und Aussehen des Telefons liegen auf deinem Rechner.

| Knopf | Wirkung |
| --- | --- |
| Anlegen | Beginnt eine neue Figur mit Name, Alter und Aussehen wie bei der ersten Anmeldung. Sie kommt am Flughafen an und hat **kein Startgeld**. Nur wer auf eine verstorbene Figur folgt, bekommt das normale |
| Wechseln | Meldet die jetzige Figur ab und die gewählte an ihrem letzten Ort an |
| Als Hauptcharakter | Mit dieser Figur beginnt ab jetzt jede Anmeldung. Die bisherige wird zur Nebenrolle |

Ein Wechsel ist wie eine Ab- und Anmeldung. Nummer, Handyprofil, Kontakte, Nachrichten, Mailadresse und Anrufliste gehören zur jeweiligen Figur. Was ihr andere schreiben, während du eine andere spielst, liest sie bei der Rückkehr. Der Server lehnt ab, wenn die jetzige Figur verletzt ist, sitzt, fährt, etwas trägt, Handschellen hat oder noch einen Miet-, Dienst- oder Adminwagen nutzt. Während einer [Gastrolle](spielleitung.md#gastrolle) oder [unsichtbar](spielleitung.md#unsichtbar) geht es ebenfalls nicht.

Keine Figur braucht eine andere. [Stirbt](charaktertod.md) der Hauptcharakter oder beginnt er neu, bleiben alle anderen bestehen. Nach einem Tod führt **Neue Figur anlegen** in die Registrierung, und dort geht es mit **Andere Figur** zu einer der übrigen. Bis zur neuen Registrierung steht in der Liste noch der alte Name. Ebenso verlässt man eine angefangene neue Figur.

Wer die Rolle Team verliert, spielt bis zur Abmeldung mit der jetzigen Figur weiter. Danach ist nur noch der Hauptcharakter erreichbar. Die anderen Figuren bleiben gespeichert und sind mit der Rolle wieder da.

## Aufbau

Der Server entscheidet mit dem Recht [`playCast`](../engine/permissions.lua). Ohne dieses Recht kommt keine Antwort.

| Datei | Aufgabe |
| --- | --- |
| [`service.lua`](../games/linden/cast/service.lua) | Liste der Figuren je Konto, Anlegen, Wechseln und Hauptcharakter |
| [`swap.lua`](../games/linden/cast/swap.lua) | Wechsel der Figur auf derselben Verbindung, auch für Gastrollen |
| [`alias.lua`](../games/linden/cast/alias.lua) | Kennungen für Gäste und weitere Figuren |
| [`schema.lua`](../games/linden/cast/schema.lua) | Tabelle `characters` |
| [`page.lua`](../games/linden/cast/page.lua), [`inbox.lua`](../games/linden/cast/inbox.lua) | Reiter und Zustand auf dem Client |

`player.account` ist das Konto aus dem Gateway, `player.name` die Kennung der Figur. Die erste Figur heißt wie das Konto, jede weitere `neben-` und zehn Zeichen. Alles, was einer Figur gehört, hängt an `player.name`, also Profil, Nummer, Job und Autos. Was für die Person gilt, hängt an `player.account`: Rollen, Zustimmung zu den Regeln und die Protokolle der Jobs, der Werkstatt und der Spielleitung. Ein Permadeath-Flag und ein [Tod](charaktertod.md) gelten deshalb nur für die Figur zu `player.name`.

Die Tabelle `characters` bekommt erst Zeilen, wenn ein Konto seine zweite Figur anlegt. Ohne [Datenbank](betrieb.md#datenbank) bleiben die Profile erhalten, aber der Server vergisst die Liste beim Neustart.

## Lokal prüfen

```sh
ctest --test-dir build -R '^(server-cast|server-database|server-admissions|cast.ui)$' --output-on-failure
```
