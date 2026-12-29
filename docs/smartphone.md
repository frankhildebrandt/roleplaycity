# Rufnummern, SMS und Gruppen auf Lindenholm

**P** öffnet dein Smartphone, **T** dein Tablet. Beide zeigen dasselbe Adressbuch
und dieselben Nachrichten. Deine Nummer steht unter **Kontakte**. Sie gehört zu
deiner erstellten Figur auf diesem Server.

## Nummern tauschen und SMS schreiben

1. Stell dich in Sichtweite höchstens 3,25 Meter vor die andere Person. Wähle
   **Kontakte → Nummer anbieten** und prüfe Richtung und Entfernung.
2. Dein Gegenüber sieht deinen Rollenspielnamen und kann innerhalb von
   30 Sekunden annehmen oder ablehnen. Beim Annehmen prüft der Server die
   Entfernung und den Sichtkontakt erneut. Erst dann erhalten beide die Nummer
   des anderen. Bis dahin kannst du die Anfrage zurückziehen.
3. Öffne den Kontakt oder wähle **Nachrichten → SMS**. Tippe deinen Text und
   drücke **Eingabe** oder den Pfeil. Nach der Bestätigung durch den Server wird
   das Eingabefeld leer. Bei einem Speicherfehler kannst du den Entwurf erneut
   abschicken, solange du verbunden bleibst.

Auch an einen als **Offline** markierten Kontakt kannst du schreiben. Beim
nächsten Anmelden erscheinen die Nachrichten mit der Spielzeit vom Versand.
Wenn du die Unterhaltung öffnest, werden sie für dich als gelesen markiert. Anrufe,
Standortfreigaben und [Zahlungen](wirtschaft.md) setzen einen anwesenden
Kontakt voraus. [Anrufe und Standortmarkierungen](geraete.md) bleiben in der
laufenden Sitzung.

## Mit mehreren Personen schreiben

1. Unter **Nachrichten → Gruppen → + Neue Gruppe** vergibst du einen Namen
   und wählst **Gruppe erstellen**.
2. Wähle **Kontakte einladen**. Jedes Mitglied kann eigene bestätigte Kontakte
   einladen, auch wenn sie offline sind. Bis zur Antwort kannst du deine
   Einladung dort zurückziehen.
3. Eingeladene sehen den Gruppennamen und den Namen der einladenden Person.
   Unter **Nachrichten → Gruppen** können sie annehmen oder ablehnen. Erst nach
   dem Beitritt sehen sie die Mitglieder und lesen neue Beiträge mit.
4. Im Chat führt das Gruppensymbol oben rechts zur Mitgliederliste. Dort
   kannst du weitere Personen einladen oder **Gruppe verlassen** wählen und
   bestätigen. Deine offenen Einladungen verfallen dadurch. Für einen erneuten
   Beitritt brauchst du eine neue Einladung. Du liest ab diesem Beitritt mit.

Gruppen zeigen Rollenspielnamen. Die Gruppe gibt keine Rufnummern an fremde
Mitglieder weiter. Eine gemeinsame Gruppe macht euch auch nicht automatisch zu
Kontakten. Wenn das letzte Mitglied austritt, wird die Gruppe geschlossen.

## Einen Kontakt sperren

Öffne die SMS-Unterhaltung und bestätige im Menü **…** die Aktion
**Kontakt sperren**. Der Server beendet einen gemeinsamen Anruf und entfernt
den Kontakt und den SMS-Verlauf auf beiden Geräten. Offene Gruppeneinladungen
zwischen euch verfallen. Bereits gemeinsame Gruppen bleiben für euch beide
sichtbar. Du kannst sie einzeln verlassen.

Unter **Kontakte → Gesperrte → Freigeben** hebst du eine Sperre auf. Danach
könnt ihr vor Ort erneut Nummern tauschen. Der alte SMS-Verlauf ist gelöscht.

## Was der Server aufbewahrt

| Bereich | Grenze |
| --- | --- |
| Adressbuch und Sperrliste | je 32 Einträge |
| Gruppen pro Figur | 8 einschließlich offener Einladungen |
| Personen pro Gruppe | 12 einschließlich reservierter Plätze |
| Gruppenname | 32 Zeichen |
| SMS oder Gruppenbeitrag | 180 druckbare Zeichen aus ASCII und Latin-1 |
| Verlauf | die jüngsten 64 Nachrichten je Unterhaltung |

Wenn ein Verlauf voll ist, fällt bei jedem neuen Beitrag der älteste weg.
Das gilt auch für ungelesene Nachrichten. Die letzte Nachricht und der
Ungelesen-Zähler erscheinen zuerst. Ältere Einträge lädt der Server nach.
Bei zu vielen Aktionen in kurzer Zeit erscheint **Bitte kurz warten**.

Der lokale Spielserver mit Profilverzeichnis und der authentifizierte Server
bewahren Nummer, Kontakte, Sperren, Gruppen, Einladungen, Nachrichten und
Lesestand über Neustarts hinweg im [Serverarchiv](../engine/archive.lua) auf.
Eine LAN-Runde ohne Profilverzeichnis hält diese Daten bis zum Serverende im
Arbeitsspeicher. Im Testbetrieb ganz ohne Profile gelten die bisherigen
Nummern und Direktchats für die jeweilige Verbindung.

Ein anderer Spieler auf demselben Verbindungsplatz übernimmt keine Daten.
Nach dem Zurücksetzen der Figur erhältst du eine neue Nummer und ein leeres
Adressbuch. Die alte Figur verlässt ihre Gruppen. Frühere Beiträge bleiben
für die bisherigen Mitglieder im jeweiligen Gruppenverlauf sichtbar.

Der Server speichert Nachrichten lesbar. Verwende im unverschlüsselten LAN
nur Testdaten. Sichere das gesamte Profilverzeichnis einschließlich der
Telefondateien `world-phone-*.dat` und stelle es immer als Ganzes wieder her.

Die [Tests](../tests/smartphone/init.lua) simulieren unter anderem Neustarts,
Wechsel des Verbindungsplatzes und abgebrochene Schreibvorgänge.
Die [Bedienprobe](../tests/smartphone/graphics.lua) klickt sich in einem
verdeckten Fenster durch beide Geräte.
