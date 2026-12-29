# Gesten der Figuren

Mit **J** öffnest du die Auswahl. Jede Einzelgeste dauert zwei Sekunden, einschließlich Anlauf und Ausklang. Erneutes Winken und Klatschen verlängert die laufende Bewegung im selben Takt. Bei einem Wechsel nehmen Arme, Kopf und Oberkörper ihren Schwung kurz mit und gehen in die nächste Geste über.

| ID | Geste | Ablauf |
| --- | --- | --- |
| 1 | Winken | Die linke Hand öffnet sich beim Heben. Das Handgelenk folgt den Schwenks des Unterarms etwas später und sinkt seitlich ab. |
| 2 | Nicken | Das Kinn hebt sich kurz. Drei zunehmend kleinere Nickbewegungen ziehen Schultern und Oberkörper leicht mit. |
| 3 | Kopf schütteln | Der Kopf senkt sich leicht, dreht sich abwechselnd zu beiden Seiten und pendelt zur Mitte aus. |
| 4 | Daumen hoch | Die Finger schließen sich vor dem Aufstellen des Daumens. Die Faust bewegt sich zweimal vor und lockert sich beim Senken. |
| 5 | Zeigen | Der Blick geht voraus. Der Arm streckt sich, gibt einmal etwas nach und zieht die Hand zum Körper zurück. |
| 6 | Schulterzucken | Die Schultern steigen leicht versetzt, die Handflächen drehen nach oben. Der Kopf neigt sich und die Arme fallen wieder locker. |
| 7 | Verbeugen | Die Figur richtet sich auf, führt die Hand vor den Oberkörper und verbeugt sich. Die Hand löst sich beim Aufrichten. |
| 8 | Salutieren | Die Finger strecken sich früh. Die Hand erreicht die Schläfe, der Ellenbogen hebt sich noch etwas und führt die Hand wieder weg. |
| 9 | Klatschen | Die Hände kommen vor der Brust zusammen. Eine Hand schlägt im Takt auf die andere, danach lösen sich beide Arme. |
| 10 | Hände hoch | Die Finger spreizen sich. Die Arme steigen leicht versetzt über den Kopf, federn nach und sinken seitlich ab. |
| 11 | Augen abschirmen | Die flache Hand steigt zur Stirn. Die Figur kneift die Augen zusammen, sucht den Horizont ab und senkt die Hand. |
| 12 | Herz | Die Figur blickt kurz auf die Hände. Zeigefinger und Daumen bilden ein Herz, das sich nach vorn bewegt und dann öffnet. |

## Zu zweit

1. Stellt euch mit freien Händen auf dieselbe Ebene. Lasst zwischen euch etwa einen Meter Platz. Der [Server](../games/linden/partners/access.lua) prüft 0,60 bis 1,15 m Abstand, höchstens 12 cm Höhenunterschied und einen freien Weg zwischen den Figuren. Zum Tanzen braucht ihr auch seitlich Platz für die Schritte.
2. Öffne **J → Z · Zu zweit**. Mit **↑ ↓** wählst du die Person, mit **← →** die Geste. Du siehst bekannte Kontakte mit Namen, andere Personen mit Richtung und Abstand zu deiner Figur. „Auf 1 Uhr“ bedeutet schräg vorne rechts. **Z** aktualisiert die Auswahl.
3. Drücke **Eingabe** oder klicke auf die Geste. Die andere Person hat zwölf Sekunden Zeit, mit **Eingabe** anzunehmen oder mit **Esc** abzulehnen. Bis zur Zustimmung bleibt ihr stehen, wie ihr euch hingestellt habt.
4. Mit **Esc** könnt ihr die Anfrage zurückziehen oder die Bewegung abbrechen. Auch Losgehen, ein Hindernis zwischen euch oder eine getrennte Verbindung beendet den Ablauf.

Verdeckt eine Figur die Hände, schwenkt die Außenansicht nach der Zustimmung zur Seite, sofern genug Platz ist. Mit der rechten Maustaste oder den Pfeiltasten übernimmst du jederzeit die Kamera. Die Egoperspektive bleibt unverändert.

Beim **Händedruck** treffen sich die rechten Hände für zwei kurze Bewegungen (2,5 s). Für die **Umarmung** gehen die Figuren aufeinander zu und legen die Arme um Schultern und Rücken (3,5 s). Beim **Paartanz** halten sie beide Hände und folgen einander mit seitlichen Schritten (9 s). Eine [Übergabe von Hand zu Hand](wirtschaft.md#gegenstände-übergeben) startet in der Tasche.

Die [gemeinsame Pose](../games/linden/partners/pose/init.lua) folgt dem Startzeitpunkt des Servers. Die Darstellung berechnet die Handziele aus beiden Skeletten, einschließlich Körpergröße und Schuhen. Die Schritte verändern nur die sichtbare Pose. Die Positionen auf dem Server bleiben erhalten. Wer später dazukommt, sieht sofort die laufende Phase. Nur die beiden Beteiligten sehen die Anfrage und die Bestätigung.

## Zusammenspiel

Ein Handy belegt die rechte Hand. Einhändige Gesten wechseln nach links. Beim Schulterzucken und bei „Hände hoch“ bewegt sich nur der freie Arm. Für Herz und Klatschen müssen beide Hände frei sein. Beim Tablet oder beim Tragen bleiben Kopf und Mimik aktiv. Im Sitzen und beim Gehen fällt die Verbeugung kleiner aus.

Die [Gesten](../games/linden/character/animation/emotes.lua) verwenden weiter die Reihenfolge der Netzwerk-IDs und die Restzeit in `state.wave`. Die [lokale Uhr](../games/linden/character/animation/performance.lua) läuft zwischen den Nachrichten weiter. Ein neu sichtbarer Spieler zeigt sofort die aktuelle Phase. Trifft eine Geste bei einer bereits sichtbaren Figur spät ein, überlappen sich Anheben und Absenken.

Für jede Armbewegung gibt es [eigene Ziele](../games/linden/character/animation/emote_poses.lua) für Anlauf, Hauptbewegung und Rückweg. Der [Armverlauf](../games/linden/character/animation/emote_path.lua) berücksichtigt die Handlänge und den zusätzlichen Bauchüberstand `frame.belly` in Metern. Die Ziele werden für beide Skelette vorberechnet. Die Anpassung an die Figur ersetzt keine Kollisionserkennung für einzelne Kleidungsstücke.

## Prüfen

- `test partners` prüft Zustimmung und Abbruch, freie Wege, die Wiedervergabe einer Spieler-ID nach einer Trennung, Besitzwechsel und Speicherfehler. Eine volle Simulation führt 64 Übergaben gleichzeitig aus. Drei lokale Netzwerkclients prüfen die öffentliche Pose und private Nachrichten. Der Spielclient misst zusätzlich Handkontakte und Stand beider Figuren.
- `check3d partners` speichert die vier Abläufe, alle sichtbaren Artikel und die Bedienung bei 560 × 420 unter `build/partners/`. `check3d partners details` ergänzt Nahaufnahmen, verschiedene Körperformen und eine Draufsicht. Das Fenster bleibt verdeckt.
- `test gestures` prüft die Auswahl, die [Netzwerkzeit](../tests/emote_clock.lua) bei 30, 60 und 120 Bildern pro Sekunde, [Gelenkwege und Fingerkontakt](../tests/emote_motion.lua) und [Abbrüche und Wechsel](../tests/emote_transitions.lua). Die Messungen am Skelett laufen mit 60 Bildern pro Sekunde.
- `check3d gestures emotes` rendert ohne sichtbares Fenster unter `build/emotes/` für jede Geste zwölf Zeitpunkte aus vier Perspektiven und Körperformen. `check3d gestures emotes 7` beschränkt die Ausgabe auf die Verbeugung.
- `check3d gestures emotes wechsel` zeigt nach dem fünften Bild von oben nach unten den Wechsel vom Winken zum Zeigen, den Abbruch von „Hände hoch“, den Wechsel vom Klatschen zum Herz und den Griff zum Telefon beim Abschirmen der Augen.
