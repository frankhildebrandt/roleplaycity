# Gesten der Figuren

Mit **J** oder **RB** am Controller öffnest du die Auswahl. Die ersten zwölf Gesten dauern jeweils zwei Sekunden, einschließlich Anlauf und Ausklang. Erneutes Winken und Klatschen verlängert die laufende Bewegung im selben Takt. Bei einem Wechsel nehmen Arme, Kopf und Oberkörper ihren Schwung kurz mit und gehen in die nächste Geste über.

**Tanzen** öffnet eine eigene Seite. Links stehen die Stile, rechts ihre Tänze. **↑ ↓** wählt aus, **← →** wechselt die Spalte, **Enter** oder **A** startet. **Esc**, **B** oder der Pfeil oben führen zurück zu den Gesten, **J** oder **RB** schließt das Menü. Bleib zum Tanzen mit freien Händen stehen. Die Figur tanzt auf der Stelle, bis du losgehst, **X** drückst oder eine andere Aktion beginnst. Während des Tanzens öffnet **J** direkt den laufenden Tanz. **Enter** beendet ihn, jeder andere Eintrag löst ihn ab.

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
| 13 | Wechselschritt | Ein Schritt nach rechts, links antippen, ein Schritt nach links, rechts antippen. Die Knie federn bei jedem Aufsetzen, die Arme schwingen abwechselnd hoch. |

## Beine im Sitzen

Unter **Sitzen** gibt es im selben Menü drei Haltungen. Die Wahl gilt sofort und bleibt mit der Figur gespeichert.

| Haltung | Wirkung |
| --- | --- |
| Automatisch | Vorgabe. Endet Rock oder Kleid über dem Knie, schlägt die Figur die Beine übereinander. Sonst sitzt sie aufrecht. |
| Aufrecht | Beide Füße bleiben am Boden. |
| Übereinander | Das rechte Bein liegt über dem linken, auch in Hosen. |

Die Regel gilt für beide Körpertypen gleich. Im Auto, bei Tätigkeiten und ohne freien Platz vor dem Stuhl, etwa dicht am Tisch, sitzt die Figur aufrecht. [Crossing](../games/linden/character/animation/crossing.lua) entscheidet das und führt den Übergang. [Gait](../games/linden/character/gait.lua) stellt die Beine, [LapFit](../native/graphics/lap_fit.hpp) legt den [Rock](kleider.md) darüber.

## Bereiche im Menü

Ein [Bereich](../games/linden/gestures/area/init.lua) ist eine Seite hinter einer Schaltfläche der Gesten. Er trägt bis zu neun Gruppen mit je sieben Einträgen. Mehrere Bereiche teilen sich eine Zeile. Ein neuer Bereich ist eine Tabelle wie [Tanzen](../games/linden/gestures/dances.lua) und ein Eintrag in `areas` im [Katalog](../games/linden/gestures/catalog.lua), dazu ein Symbol am Ende von [icons.lua](../games/linden/gestures/icons.lua). Der Kopf von `Area` beschreibt alle Felder. Mit `current` markiert ein Bereich, was gerade gilt, mit `refuse` nennt er den Grund, warum etwas hier nicht geht.

## Zusammenspiel

Ein Handy belegt die rechte Hand. Einhändige Gesten wechseln nach links. Beim Schulterzucken und bei „Hände hoch“ bewegt sich nur der freie Arm. Für Herz und Klatschen müssen beide Hände frei sein. Beim Tablet oder beim Tragen bleiben Kopf und Mimik aktiv. Im Sitzen und beim Gehen fällt die Verbeugung kleiner aus.

Die [Gesten](../games/linden/character/animation/emotes.lua) verwenden die Restzeit in `state.wave`. Die [lokale Uhr](../games/linden/character/animation/performance.lua) läuft zwischen den Nachrichten weiter. Ein neu sichtbarer Spieler zeigt sofort die aktuelle Phase. Trifft eine kurze Geste bei einer bereits sichtbaren Figur spät ein, überlappen sich Anheben und Absenken.

Jeder Tanz ist eine Beschreibung aus Schritten, Armzielen und einer Funktion für den Körper. [Routine](../games/linden/character/animation/dances/routine.lua) macht daraus eine Schleife im Tempo des Stils. [Footwork](../games/linden/character/animation/footwork.lua) setzt die Füße für alle Tänze. Ein belasteter Ballen bleibt auf seiner Stelle, auch wenn sich der Fuß darüber dreht oder die Ferse hebt. Beim Einstieg, beim Wechsel und beim Beenden gehen die Füße nacheinander aus ihrem letzten Abdruck weiter. An Kanten tanzt die Figur auf den alten Abdrücken und hebt immer nur einen Fuß knapp an. Die IDs 1 bis 12 gehören den kurzen Gesten, 13 bis 96 den Tänzen. Die [Übertragung](../games/linden/posture.lua) nutzt dafür Handzeiten, die während einer Geste nie vorkommen. Ältere Clients lesen sie als kurze Geste. Der Tanz wird beim Ausloggen nicht gespeichert.

Alle Tänze folgen der Uhr der Welt. `state.wave` zählt bei ihnen nicht die Restzeit einer Geste, sondern von 2 bis 0 einen Durchlauf der Schleife. Wer denselben Tanz später beginnt, steigt im selben Takt ein.

Für jede Armbewegung gibt es [eigene Ziele](../games/linden/character/animation/emote_poses.lua) für Anlauf, Hauptbewegung und Rückweg. Der [Armverlauf](../games/linden/character/animation/emote_path.lua) berücksichtigt die Handlänge und den zusätzlichen Bauchüberstand `frame.belly` in Metern. Die Ziele werden für beide Skelette vorberechnet. Die Anpassung an die Figur ersetzt keine Kollisionserkennung für einzelne Kleidungsstücke.

## Prüfen

- `test crossing` prüft Regel, Übergang und Speicherung der Sitzhaltung. `check3d skirts` misst den Rock über den gekreuzten Beinen.
- `test gestures` prüft die Auswahl, die [Netzwerkzeit](../tests/emote_clock.lua), [Gelenkwege und Fingerkontakt](../tests/emote_motion.lua) und [Abbrüche und Wechsel](../tests/emote_transitions.lua). Der [Posentest](../tests/dance_pose.lua) misst den Tanz auf beiden Skeletten bei 30, 60 und 120 Bildern pro Sekunde.
- `luajit tests/dance.lua` prüft Gesten-IDs, Übertragung, Sperren und die Spielstände der Versionen 1 bis 8.
- `check3d gestures emotes` rendert ohne sichtbares Fenster unter `build/emotes/` für jede Geste zwölf Zeitpunkte aus vier Perspektiven und Körperformen. `check3d gestures emotes 7` beschränkt die Ausgabe auf die Verbeugung.
- `check3d gestures emotes wechsel` zeigt nach dem fünften Bild von oben nach unten den Wechsel vom Winken zum Zeigen, den Abbruch von „Hände hoch“, den Wechsel vom Klatschen zum Herz und den Griff zum Telefon beim Abschirmen der Augen.
