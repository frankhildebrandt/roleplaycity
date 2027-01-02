# Bewegung und Synchronisation

Der Spielserver gibt die Position vor. Er simuliert 60 Schritte pro Sekunde und prüft jeden zweiten Schritt, was sich für die einzelnen Spieler geändert hat. Der Sichtbereich bleibt 84 m groß. Bei Bewegung können so 30 vollständige Zustände pro Sekunde ankommen. Bei unverändertem, bestätigtem Stand reicht ein Lebenszeichen alle sechs Schritte. Eine Änderung beendet die Pause sofort.

Beim ersten Laden eines Viertels kann die Grafik den Client mehrere Sekunden aufhalten. Für ausbleibende Paketbestätigungen nutzt [ENet](../native/transport.cpp) deshalb eine Mindestfrist von acht und eine Höchstfrist von zwölf Sekunden. Der Server verwirft die letzte Bewegungsrichtung weiterhin nach 15 Schritten. Eine ausdrückliche Abmeldung wirkt sofort. Der [Ladetest](../tests/sync/resume.lua) hält einen der beiden lokalen Clients für 5,2 Sekunden an und prüft Stillstand, Sichtbarkeit und Aufholen.

## Von der Eingabe zum Bild

- Die [Sitzung](../engine/client/session.lua) schickt Anlaufen, Anhalten, starke Richtungswechsel und geänderte Lauftasten sofort. Sie wiederholt den aktuellen Stand zweimal im Abstand von mindestens einem Simulationsschritt. Kleine Lenkkorrekturen fasst sie pro Schritt zusammen. Bei gleichbleibender Bewegung folgen höchstens 15 Meldungen pro Sekunde. Nach 250 ms ohne neue Eingabe hält der Server die Figur an.
- [Protokoll 11](../engine/protocol.lua) verwendet für zwei Achsen in Tausendsteln und zwei Tasten drei Byte. Zwei weitere Byte bestätigen den jüngsten vollständigen Zustand. Im Stand kann die Bestätigung allein reisen. Der Server ordnet die unteren 16 Bit der Schrittnummer dem letzten passenden Eintrag der Verbindung zu. Bereits bestätigte und unbekannte Nummern verwirft er, auch beim Überlauf.
- [C++](../native/sync/audience.hpp) prüft den Abstand anhand der ungerundeten Koordinaten. [Lua](../engine/views.lua) kann eine kodierte Spielergruppe mehrfach verwenden, wenn sichtbare Plätze, frühere Plätze und bestätigter Schritt übereinstimmen. Offene Türen werden für jeden Beobachter getrennt ermittelt. Erst danach wird die Nachricht zusammengesetzt.
- Der Server prüft jede Person [vor dem Senden](../engine/outgoing.lua) mit denselben [Grenzen](../engine/bounds.lua) wie der Client beim Lesen. Winkel dreht er in den erlaubten Bereich, andere Werte begrenzt er, und ein unlesbares Feld des Zustands lässt er weg. Für Fahrzeuge und Möbel gelten [eigene Grenzen](../games/linden/replication/bounds.lua). Jede Korrektur steht einmal je Person oder Objekt und Feld [im Protokoll des Servers](../engine/corrections.lua), ohne Namen und Wert.
- Der Client [puffert](../engine/client/playback.lua) bei 30 neuen Zuständen pro Sekunde rund 40 ms plus eine halbe Bilddauer. Er bewegt Figuren bis zur letzten bestätigten Position. Bei schwankenden Laufzeiten regelt er die Wiedergabegeschwindigkeit nach. Der Puffer bei 20 Aktualisierungen pro Sekunde bleibt bei 75 ms.
- Sprachdaten, Fahrzeuge, bewegliche Möbel und zuverlässige Nachrichten wie Aktionen oder Profile behalten ihre eigenen Übertragungswege. Client und Server brauchen denselben Protokollstand.

## Format und Paketverlust

[Zustandsbilder](../engine/snapshots.lua) beziehen sich nur auf eine bestätigte, noch vorhandene Referenz. Beide Seiten behalten je Verbindung 16 Bilder. Fehlt die Referenz, sendet der Server wieder einen vollständigen Stand. Pro Teil stehen 1.152 Byte Nutzlast zur Verfügung. Mit Kopf bleibt jede Teilnachricht unter 1.200 Byte.

Für ein mehrteiliges Bild ohne Referenz nutzt der Server einmalig den zuverlässigen Kanal der Begrüßung. So trifft es erst nach der Spielerkennung ein. ENet kann einzelne fehlende Teile nachliefern. Sobald alle Teile da sind, bestätigt der Client den vollständigen Stand zuverlässig. Fehlt diese Bestätigung nach einer Sekunde, bietet der Server den aktuellen Stand erneut an. Spätere Bewegungen bleiben auf dem eigenen Kanal und dürfen verspätete Nachrichten überholen.

| Kennung | Inhalt |
| --- | --- |
| `S` | Textkopf, offene Türen, vollständige Spielerzeilen und Abgänge |
| `B` | Wie `S`, dazu ein mit Null abgetrennter Block mit kompakten Änderungen |
| `M` | Bei unveränderter Gruppe, Anzahl und Türliste genügen fünf Byte Schrittnummer, ein Byte Referenzabstand und die Anzahl der Änderungen nach der Kennung |
| `F` | Ein Teil eines längeren Zustandsbildes. Der Empfänger übernimmt erst das vollständig zusammengesetzte Bild |

Bei normaler Bewegung reichen dem [Encoder](../native/sync/delta.hpp) vier Byte pro geänderter Figur. Das erste Byte benennt den Platz, die folgenden drei enthalten zwei vorzeichenbehaftete Differenzen in Millimetern. Das oberste Bit des ersten Bytes kündigt bei Bedarf weitere Felder für größere Schritte, Drehung, Tempo und Figurenmerkmale an. Bei einer geänderten Geste bleiben gleiche Teile des Aussehens erhalten. Der [Decoder](../engine/delta.lua) rekonstruiert immer aus der bestätigten Referenz. Bei einem Wechsel des Namens oder einem großen Positionssprung kommt eine vollständige Zeile.

## Offline-Vergleich mit 2026.12.5

Auf dem Mac liefen der veröffentlichte Server aus `6cd768c` und der neue Release-Build im Wechsel. Für die ältere Version wurden nur der Testeinstieg und die neuen Messskripte in eine Testkopie übernommen. Folgende Aufrufe laufen vom Projektverzeichnis aus ohne Netzwerkverbindung.

```sh
./build/roleplaycity-server test synchrony
./build/roleplaycity-server test sync.fanout
./build/roleplaycity-server test capacity
```

[128 simulierte Spieler](../tests/sync/crowd.lua) folgen vorgegebenen geraden und gebogenen Wegen mit vier Geschwindigkeiten, Pausen und Kehrtwenden. Der [Test](../tests/synchrony.lua) verfolgt aus einer Sitzung 30 Sekunden nach zwei Sekunden Vorlauf. Die [Übertragung im Speicher](../tests/sync/wire.lua) benötigt pro Richtung zwei bis drei Schritte, bei 4 % der Sendezeitpunkte drei weitere. Ein neuerer Eingang verdrängt Nachzügler. Die Verlustwahrscheinlichkeit beträgt je Nachricht 5 %, außer beim ausdrücklich verlustfreien Lauf.

Beim Beitritt in die dichte Gruppe brauchte der Server bis zur ersten Bestätigung 10 Nachrichten mit 10.587 Byte. Die vorherige Version schickte den vollständigen Stand zweimal und brauchte 20 Nachrichten mit 21.179 Byte. In beiden Durchläufen war die erste Ansicht nach 33 ms verfügbar und nach 67 ms bestätigt. Im [zusätzlichen Beitrittstest](../tests/sync/acquire.lua) mit 25 % simuliertem Verlust verzögert jede nötige Wiederholung die Zustellung um 100 ms. Der Test prüft, dass die Gruppe erst vollständig erscheint und dass danach die laufenden Änderungen ankommen. Die 100 ms sind eine Modellannahme. Die tatsächliche Wiederholungszeit von ENet hängt von der Verbindung ab.

In jeder Zelle steht zuerst der alte und dann der neue Wert. Nachrichten und Bytes umfassen beide Richtungen. Der Positionsfehler ist der Abstand der gezeichneten Figur von der gleichzeitigen Serverposition in der Bodenebene. Das Alter misst die Zeit seit der Erzeugung des zuletzt vollständig empfangenen Zustands, vor dem Wiedergabepuffer.

| Szene | Nachrichten | Bytes | Mittleres Alter in ms | Fehler in cm | 95. Perzentil in cm |
| --- | ---: | ---: | ---: | ---: | ---: |
| 128 im Stand | 1.957 → 646 | 19.977 → 4.340 | 62,89 → 88,93 | 0,02 → 0,02 | 0,06 → 0,06 |
| 8 in Sichtweite | 1.957 → 1.375 | 129.835 → 43.007 | 62,89 → 53,02 | 43,53 → 33,08 | 91,63 → 71,62 |
| 128, jede dritte Figur steht | 2.525 → 1.375 | 1.224.730 → 364.876 | 66,31 → 53,02 | 30,76 → 21,99 | 94,06 → 68,38 |
| 128 in Bewegung | 3.099 → 1.375 | 1.928.934 → 556.960 | 68,75 → 53,02 | 47,40 → 33,09 | 100,31 → 71,44 |
| 128 in Bewegung, verlustfrei | 3.183 → 1.378 | 1.921.886 → 554.095 | 60,28 → 51,09 | 40,48 → 30,10 | 84,61 → 62,97 |

Im dichten Lauf mit Verlust stieg die Zahl vollständiger Bilder von 495 auf 827. Das maximale Alter des letzten vollständig empfangenen Zustands sank von 233 auf 133 ms. In kleineren Gruppen sendet der Server häufiger einzelne, deutlich kleinere Nachrichten. Bei acht sichtbaren Spielern waren es 900 statt 600 in Richtung Client. Im Stand sinkt die Sendefrequenz, deshalb ist der letzte empfangene Stand dann im Mittel 26 ms älter.

Ein zweiter [Parcours](../tests/sync/controls.lua) führt 60 Anläufe, Wendungen und Stopps durch die tatsächliche Spielsimulation bis zur sichtbaren Figurenposition bei simulierten 60 Hz. Die mittlere Reaktionszeit sank von 160 auf 136 ms, das 95. Perzentil von 217 auf 167 ms und das Maximum von 217 auf 183 ms. Einschließlich Vorlauf fielen 1.868 statt 3.059 Nachrichten und 16.741 statt 42.842 Byte an.

Die [Zeitmessung für alle Empfänger](../tests/sync/fanout.lua) umfasst nur die Erzeugung der Zustandsnachrichten. Je zehn Sekunden Messdauer und zwei Durchläufe ergaben in der dichten Gruppe 18,7–20,1 gegenüber 4,8–5,1 ms Rechenzeit pro simulierter Sekunde. Bei teilweise überlappenden Sichtbereichen und verschiedenen Bestätigungszeiten waren es 23,1–24,3 gegenüber 12,7–13,5 ms.

Alle Angaben zählen Nachrichten der Bewegungslogik vor ENet. Transport- und Verschlüsselungsaufwand, Sprache, weitere Objekte und die Warteschlange des öffentlichen WebSockets kommen hinzu. Die Messung erlaubt keine Zusage zur Zahl gleichzeitiger Online-Spieler.
