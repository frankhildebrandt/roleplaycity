# Adminmenü in Lindenholm

Für Durchsagen, Wetter, Uhrzeit, Gastrollen und Szenen gibt es ein eigenes Menü, die [Werkzeuge für die Spielleitung](spielleitung.md). Weitere Figuren desselben Kontos verwaltet das [Team](figuren.md).

**F5** öffnet das Menü für die eigene angemeldete Figur. **F5**, **Esc** oder **Schließen** bringen dich ins Spiel zurück. Schließe vorher offene Geräte und Editoren. Die Sitzungsschalter bleiben beim Schließen des Menüs aktiv.

## Bedienung

Klicke einen Reiter an oder wechsle mit **Tab** oder **← / →**. Wähle eine Zeile per Mausrad oder **↑ / ↓**. **Enter** löst die ausgewählte Aktion aus. Im Reiter **Sitzung** genügt auch ein Klick auf den jeweiligen Schalter. Bei Artikeln und Fahrzeugen bestätigst du die Auswahl über die Schaltfläche unten rechts.

| Reiter | Wirkung auf die eigene Figur |
| --- | --- |
| Sitzung | Unsterblichkeit, Fliegen, Noclip und Debuganzeige umschalten oder Position und Kamera kopieren |
| Inventar | Einen Katalogartikel hinzufügen. Die regulären Gewichts-, Platz- und Besitzgrenzen gelten auch hier. Den Fachschlüssel gibt es einmal. Taschen landen an ihrem Trageort oder in einer freien Hand. |
| Geld | Betrag in EUR ohne Tausenderpunkte tippen oder eine Vorgabe wählen. Ein Klick ins Eingabefeld leert es. Den neuen Bargeldbestand prüfen und **Gutschreiben** drücken. Pro Buchung sind 0,01 bis 10.000,00 EUR erlaubt. |
| Fahrzeuge | Zu Fuß auf einer freien Fläche **Bereitstellen** wählen. An der Fahrertür mit **E** einsteigen. Am Steuer erscheint stattdessen die **Drosselung bei 280 km/h** für diesen Wagen. |
| Lua | In der [Werkstatt](lua-pakete.md) mit **M** den lokalen MCP verbinden. Mit **R** eine Vorschau verwerfen oder die getestete Fassung in zwei Schritten für alle freigeben. |
| Figuren | Das [Permadeath-Flag](charaktertod.md#für-die-projektleitung) einer Figur mit Begründung setzen oder entfernen und das Protokoll lesen. Betrifft andere Figuren. |
| Wirtschaft | [Geldkreislauf](geldkreislauf.md#die-seite-wirtschaft) des ganzen Servers überwachen, Beträge einstellen und die Stadtkasse verwalten. Dieser Reiter wirkt auf alle. |
| Gegenstände | [Eigene Gegenstände](gegenstaende.md) für alle anlegen, ändern, ausgeben und zurückziehen, dazu Liste und Protokoll. Das braucht die Datenbank. |

Gegenstände und Bargeld werden im Profil gespeichert. Bei veraltetem Bestand prüfe den aktualisierten Wert und bestätige erneut. Nach ausbleibender Antwort das Menü erneut öffnen und erst den Bestand prüfen.

Ein Fahrzeug gehört nur zur aktuellen Sitzung. Der Server prüft Platz, Untergrund, Hindernisse, Türen und Personen in der Nähe. Nur die anfordernde Figur kann einsteigen. Ein neues Fahrzeug ersetzt das vorige erst, wenn es sicher platziert werden kann. Sind alle Exemplare des Modells in Benutzung, wähle ein anderes. Normale Stellplätze und Zugangsrechte bleiben bestehen.

Eine aufgehobene Drosselung bleibt an diesem Auto, auch wenn danach jemand anderes fährt. Sie endet, sobald die Serverleitung sie wieder einschaltet oder der Server neu startet.

## Fliegen und Schutz

Starte im Stehen mit freien Händen. **Fliegen** berücksichtigt Kollisionen. **Noclip** lässt dich durch Hindernisse fliegen. Ein Wechsel zu Fliegen gelingt erst außerhalb von Hindernissen. Beide Modi bleiben innerhalb der Karte und höchstens 40 m über dem Gelände.

| Steuerung | Bewegung |
| --- | --- |
| W, A, S, D | In Blickrichtung, seitwärts oder zurück |
| Leertaste / Strg | Steigen / Sinken |
| Umschalt halten | Schneller fliegen |

Schalte den aktiven Modus wieder aus, um auf einer sicheren Fläche zu landen. Fehlt dort eine geeignete Fläche, kehrst du zum Start zurück. Während des Flugs speichert der Server den Startpunkt. Bei einer Trennung bleibt die Figur dadurch am Boden.

**Unsterblichkeit** verhindert harte Stürze und pausiert Hunger, Durst und laufende Konsumrisiken. Die Werte laufen nach dem Ausschalten weiter. Die Onlinezeit für das Gehalt zählt wie gewohnt. Flug, Schutz, Debuganzeige und temporäres Fahrzeug enden bei Trennung, Figurenwechsel oder Entzug der Berechtigung.

## Daten für Fehlerberichte

Aktiviere **Debuganzeige** und schließe das Menü. Links oben stehen Ort und Straße in der Nähe, Kartenkennung und Ebene, XYZ für Figur und Kamera in Metern, Blickrichtung und Neigung, Bodenart, Geländehöhe und Höhenabstand. Dazu kommen Spielzeit, Laufzeit der Welt, lokale Uhrzeit, FPS, mittlere Framezeit und die Serverversion mit Protokollstand. Ohne Release-Metadaten steht dort *lokal*.

**Ziel** folgt der Bildmitte bis 96 m ab Kamera. Es zeigt den ersten Treffer auf Kollisionsflächen, zum Beispiel die Tür-, Haus- oder Fahrzeugkennung, und die Entfernung. Dekoration ohne Kollision wird übersprungen. **Boden** nennt denselben Belag, den die [Schritte](klang.md) hören lassen. Gehwege, Pflaster und Beton heißen dort gemeinsam *Pflaster/Beton*.

Nach der Version folgt die Verbindung zum Server. Die Werte stammen aus Zählern des Clients, sie verursachen keinen Netzverkehr und beginnen mit jeder Verbindung neu. Die Raten sind Mittelwerte der letzten Sekunde und erneuern sich viermal pro Sekunde.

| Zeile | Bedeutung |
| --- | --- |
| Netzwerk | Gesendete und empfangene Daten in KB/s zu je 1024 Byte, dann gesendete und empfangene Pakete pro Sekunde. Gezählt werden die Spielpakete mit Sprache. Der Aufwand von UDP, WebSocket und TLS kommt im Tunnel noch dazu |
| Ping | Geglättete Laufzeit vom Client zum Spielserver und zurück, auch durch Launcher und Gateway. Mindestens zweimal pro Sekunde trifft eine neue Messung ein. Die Wartezeit auf das nächste Bild und den nächsten Servertakt zählt mit, deshalb stehen auch lokal etwa 15 bis 20 ms dort. Kleine Änderungen unter 8 ms übernimmt ENet nicht. *Schwankung* ist die mittlere Abweichung |
| Spieler | Andere Figuren, die der Server gerade an diesen Client überträgt, alle auf dem Server einschließlich der eigenen und angewendete Snapshots pro Sekunde. Bei Bewegung in der Nähe sind es etwa 30, in Ruhe etwa 10 |

Paketverlust steht nicht dort. Im Livebetrieb laufen die Pakete über TCP. Verlorenes sendet TCP selbst nach, und ENet würde nur verspätete Bestätigungen als Verlust zählen.

Darunter steht viermal pro Sekunde neu, was im Hintergrund läuft und was für die Umgebung schon bereitliegt. Ohne Arbeit steht dort *ruht*.

| Zeile | Bedeutung |
| --- | --- |
| Hintergrund | Summe der begonnenen und der wartenden Arbeiten aus den folgenden vier Zeilen, ohne Upload |
| Aufbau | Offene Geländekacheln und Landschaftsstücke, dazu das Gras der Kachel in Arbeit |
| Laden | Modelle, die für die Laufrichtung noch geladen werden, alte Modelle vor der Freigabe und der Datenstrom von Netzen und Texturen zur Grafikkarte |
| Figuren | Aufträge der Näherei, Hautfotos, vereinfachte Kleidung für die Ferne und Seiten mit Tattoos |
| Licht | Offene Schichten des Himmelslichts und Lampen ohne ersten Schattenwurf |
| Kacheln | Fertige Kacheln von allen im Umkreis der Figur. *Offen* fehlt ganz, *gröber* zeigt noch eine einfachere Stufe. Eine feinere als nötig zählt als bereit |
| Landschaft | Fertige Stücke der fernen Landschaft |
| Objekte | Gruppen gleicher Objekte vor der Kamera und ihre Anzahl in naher, mittlerer und ferner Stufe. Türen und bewegliche Möbel zählen nicht mit |
| Cache | Abgelegte Netze von Gelände und Landschaft für die Rückkehr, belegter und erlaubter Speicher. Jedes Netz zählt mit mindestens 32 KB |
| Geladen | Modelle, Hautfotos und genähte Schnitte im Speicher |

Objekte im Bild lädt der Client sofort vollständig, deshalb gibt es dort keine offenen. Bilder der Anzeige beim Laden und in Ruhe erzeugt `./build/roleplaycity check3d activity` in `build/activity`.

**Position & Kamera → Kopieren** schreibt nach Serverbestätigung die Daten samt Kameraziel und Winkeln in die lokale Zwischenablage. Dafür kann die Debuganzeige ausgeschaltet bleiben.

## Freigabe im Betrieb

Das Gateway verwendet ausschließlich die bestehende [Zuordnung der Serverleitung](teamrechte.md). Trage dafür in `/etc/roleplaycity/discord.env` die numerische Rollen-ID als `RPC_DISCORD_LEADERSHIP_ROLE` ein und starte nach Konfigurationsänderungen den Gateway-Dienst neu. Bei leerer oder fehlender Zuordnung erhält niemand Zugriff. Jede angemeldete Person mit genau dieser verifizierten Rolle darf das Menü für die eigene Figur nutzen. Für eine Einzelperson muss die Rolle entsprechend exklusiv vergeben sein.

Der lokale Spielserver ohne Gateway, frei gewählte Namen, andere Teamrollen, die Reset-Rolle und Dienstränge berechtigen nicht zum Zugriff. Das Gateway prüft Rollen vor dem Beitritt und im Spiel etwa alle 15 Sekunden. Der Spielserver liest die zum Verbindungsport gehörende Freigabe alle 250 ms sowie unmittelbar vor jeder Menüaktion. Nur der Reiter **Figuren** kann eine andere Figur als Ziel angeben. Client und Spielserver müssen denselben Fahrzeugkatalog und dieselben Stellplätze verwenden.

## Lokal prüfen

Die Tests verwenden simulierte Mitgliedschaften und temporäre Profile. Für die Bilder ist ein lokaler Grafiktreiber erforderlich.

```sh
ctest --test-dir build -R '^(server-admin|server-admissions|server-creations|admin.ui|creations|permissions)$' --output-on-failure
RPC_TEST_SERVER="$PWD/build/roleplaycity-server" go test -race -count=1 ./internal/access ./cmd/gateway
./build/roleplaycity check3d admin
./build/roleplaycity check3d creations
```

Der Grafiktest speichert die Ansichten in `build/admin-*.png` für 1280 × 800 und 560 × 420, den Reiter **Gegenstände** in `build/creations/`.
