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

## Haltungen im Sitzen

Setz dich zuerst mit **E**. Danach wechselst du die Haltung, ohne aufzustehen:

- **Leertaste** oder **A** am Controller nimmt die nächste Haltung, die hier passt. Mit der **Umschalttaste** oder **RT** geht es zurück.
- **J** oder **RB** und dann **Haltung** zeigt alle zur Auswahl. Gesperrte Einträge sind blass und nennen den Grund.

Mit **E** oder **X** stehst du aus jeder Haltung auf. Beim nächsten Hinsetzen beginnst du wieder normal. Im Bett bietet dieselbe Seite die [Haltungen im Liegen](liegen.md#haltungen-im-liegen).

| ID | Haltung | Braucht | Sonst |
| --- | --- | --- | --- |
| 4 | Zurückgelehnt, Beine ausgestreckt | Lehne und viel Platz nach vorn | 7 |
| 5 | Vorgebeugt, Unterarme auf den Knien | Platz nach vorn | 13 |
| 6 | Breitbeinig | Hose | 7 |
| 7 | Knöchel überkreuzt | nichts | |
| 8 | Fuß auf dem Knie | Platz nach vorn, Hose | 7 |
| 9 | Beine zur Seite | Platz nach vorn | 7 |
| 10 | Arm über der Lehne | freie Lehne neben dem Platz | 4 |
| 11 | Schneidersitz | tiefe, breite Sitzfläche, Hose | 7 |
| 12 | Knie angezogen | sehr tiefe Sitzfläche, Hose | 11 |
| 13 | Zusammengesunken | nichts | |
| 14 | Auf der Kante | nichts | |

„Sonst“ nennt die Haltung, die die Figur zeigt, wenn etwas fehlt. So bleibt der Rock über den Beinen, auch wenn du dich im Sitzen umziehst. Kurze Röcke halten die Knie in allen übrigen Haltungen zusammen. Im Auto, an Arbeitsplätzen und bei Tätigkeiten gilt die vorhandene Haltung.

Der [Katalog](../games/linden/postures/catalog.lua) beschreibt Namen und Bedarf. Die [Möbelmaße](../games/linden/postures/furniture.lua) und der freie Raum um den Platz ergeben, [was ein Sitz trägt](../games/linden/postures/support.lua). Die [Ziele für Rumpf, Beine und Hände](../games/linden/character/animation/settled/seats.lua) sind Daten. Eine [gemeinsame Überblendung](../games/linden/character/animation/settled/init.lua) führt von jeder Haltung in jede andere. Die Hände lösen sich zuerst und kommen zuletzt an, die Füße folgen nacheinander. Ein neuer Sitz braucht einen Eintrag in den Möbelmaßen, sonst schlägt `test postures` fehl.

Die Nummer der Haltung reist im letzten Zeichen der [Übertragung](../games/linden/posture.lua), neben den drei gespeicherten Vorlieben 1 bis 3. Sitze verwenden 4 bis 31, Betten 32 bis 63. Im Spielstand steht sie nicht.

Diese Aufnahmen dienten als Bewegungsreferenz. Im Spiel werden daraus keine Bilder oder Animationsdaten verwendet.

- [Vorbeugen auf der Parkbank](https://mixkit.co/free-stock-video/a-man-sitting-in-a-park-bench-16087/): Kopf und Rumpf gehen ab etwa 12 s voraus, der Rücken rundet sich, die Unterarme landen auf den Oberschenkeln.
- [Arm über die Lehne](https://mixkit.co/free-stock-video/man-sitting-alone-on-a-bench-25896/): Bei 6,1 s steigt zuerst der Ellbogen. Die Hand führt bei 6,5 s über die Lehne und liegt ab 7,6 s.
- [Zurückfallen auf dem Sofa](https://mixkit.co/free-stock-video/man-sitting-on-the-sofa-and-looking-at-the-camera-41328/): Die Hände lösen sich bei 3,2 s, der Rumpf erreicht die Lehne bei 4,7 s, zuletzt landen die Hände.
- [Knöchel auf dem Knie](https://mixkit.co/free-stock-video/exhausted-young-woman-sitting-in-the-subway-listening-music-46712/): Die Hand liegt auf dem Schienbein.
- [Ausgestreckte Beine im Sessel](https://mixkit.co/free-stock-video/elderly-woman-sitting-in-a-chair-staring-out-the-window-48751/): Die Knöchel liegen übereinander, der Rumpf ruht an der Lehne.
- [Schneidersitz](https://mixkit.co/free-stock-video/young-man-does-yoga-stretches-sitting-on-his-bed-48400/) und [Beine zur Seite](https://mixkit.co/free-stock-video/two-young-women-gossip-in-pajamas-on-sofa-12822/): Die Hände liegen auf Knien und Schienbeinen, rechts auf dem Sofa neigen sich beide Unterschenkel gemeinsam.
- [Angezogene Knie](https://mixkit.co/free-stock-video/upset-woman-sitting-on-the-floor-4500/): Beide Arme umfassen die Schienbeine, der Rücken ist rund.
- [Zusammengesunken](https://mixkit.co/free-stock-video/upset-girl-sitting-on-her-bed-11645/) und [auf der Kante](https://mixkit.co/free-stock-video/nervous-man-sits-on-park-bench-waiting-12837/): Der Kopf hängt vor den Schultern. Auf der Kante bleibt der Rücken frei, die Hände liegen zusammen.

Für die Wechsel in den Schneidersitz, zu angezogenen Knien und zu seitlich geneigten Beinen fand sich keine Aufnahme mit ganzem Körper. Diese Wege sind aus den Endhaltungen abgeleitet.

## Bereiche im Menü

Ein [Bereich](../games/linden/gestures/area/init.lua) ist eine Seite hinter einer Schaltfläche der Gesten. Er trägt bis zu neun Gruppen mit je sieben Einträgen. Mehrere Bereiche teilen sich eine Zeile. Ein neuer Bereich ist eine Tabelle wie [Tanzen](../games/linden/gestures/dances.lua) und ein Eintrag in `areas` im [Katalog](../games/linden/gestures/catalog.lua), dazu ein Symbol am Ende von [icons.lua](../games/linden/gestures/icons.lua). Der Kopf von `Area` beschreibt alle Felder. Mit `current` markiert ein Bereich, was gerade gilt, mit `refuse` nennt er den Grund, warum etwas hier nicht geht. Mit `view` zeigt er je nach Lage der Figur eine andere Seite, wie bei den [Haltungen](../games/linden/gestures/poses.lua).

## Zusammenspiel

Ein Handy belegt die rechte Hand. Einhändige Gesten wechseln nach links. Beim Schulterzucken und bei „Hände hoch“ bewegt sich nur der freie Arm. Für Herz und Klatschen müssen beide Hände frei sein. Beim Tablet oder beim Tragen bleiben Kopf und Mimik aktiv. Im Sitzen und beim Gehen fällt die Verbeugung kleiner aus.

Die [Gesten](../games/linden/character/animation/emotes.lua) verwenden die Restzeit in `state.wave`. Die [lokale Uhr](../games/linden/character/animation/performance.lua) läuft zwischen den Nachrichten weiter. Ein neu sichtbarer Spieler zeigt sofort die aktuelle Phase. Trifft eine kurze Geste bei einer bereits sichtbaren Figur spät ein, überlappen sich Anheben und Absenken.

Der [Step-Touch](../games/linden/character/animation/step_touch.lua) wiederholt vier Schläge in zwei Sekunden, also 120 BPM. Ein Fuß bleibt immer am Boden. Beim Beenden im Stand kehren die Füße nacheinander an ihre Ausgangspunkte zurück. Die IDs 1 bis 12 gehören den kurzen Gesten, 13 bis 96 den Tänzen. Die [Übertragung](../games/linden/posture.lua) nutzt dafür Handzeiten, die während einer Geste nie vorkommen. Ältere Clients lesen sie als kurze Geste. Der Tanz wird beim Ausloggen nicht gespeichert.

Alle Tänze folgen der Uhr der Welt. `state.wave` zählt bei ihnen nicht die Restzeit einer Geste, sondern von 2 bis 0 einen Durchlauf der Schleife. Wer denselben Tanz später beginnt, steigt im selben Takt ein.

Für jede Armbewegung gibt es [eigene Ziele](../games/linden/character/animation/emote_poses.lua) für Anlauf, Hauptbewegung und Rückweg. Der [Armverlauf](../games/linden/character/animation/emote_path.lua) berücksichtigt die Handlänge und den zusätzlichen Bauchüberstand `frame.belly` in Metern. Die Ziele werden für beide Skelette vorberechnet. Die Anpassung an die Figur ersetzt keine Kollisionserkennung für einzelne Kleidungsstücke.

## Prüfen

- `test crossing` prüft Regel, Übergang und Speicherung der Sitzhaltung. `check3d skirts` misst den Rock über den gekreuzten Beinen.
- `test postures` prüft Möbel, Ausweichhaltungen, Übertragung und Aufstehen. `test postures_motion` und `test postures_lying` messen auf beiden Skeletten Wege, Sohlen, Spätbeitritt und Röcke. `check3d gestures` rendert auch die Seite **Haltung**.
- `test gestures` prüft die Auswahl, die [Netzwerkzeit](../tests/emote_clock.lua), [Gelenkwege und Fingerkontakt](../tests/emote_motion.lua) und [Abbrüche und Wechsel](../tests/emote_transitions.lua). Der [Posentest](../tests/dance_pose.lua) misst den Tanz auf beiden Skeletten bei 30, 60 und 120 Bildern pro Sekunde.
- `luajit tests/dance.lua` prüft Gesten-IDs, Übertragung, Sperren und die Spielstände der Versionen 1 bis 8.
- `check3d gestures emotes` rendert ohne sichtbares Fenster unter `build/emotes/` für jede Geste zwölf Zeitpunkte aus vier Perspektiven und Körperformen. `check3d gestures emotes 7` beschränkt die Ausgabe auf die Verbeugung.
- `check3d gestures emotes wechsel` zeigt nach dem fünften Bild von oben nach unten den Wechsel vom Winken zum Zeigen, den Abbruch von „Hände hoch“, den Wechsel vom Klatschen zum Herz und den Griff zum Telefon beim Abschirmen der Augen.
