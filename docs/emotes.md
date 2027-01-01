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

## Tänze

Jeder Stil hat eine eigene Datei mit seinem Tempo und seinen Bewegungen. Das Tempo steht in Schlägen pro Minute in `tempo` und lässt sich später an Musik angleichen. Die Länge ist die Schleife in Schlägen.

| Stil | Tempo | ID | Tanz | Länge | Ablauf |
| --- | --- | --- | --- | --- | --- |
| [Rock](../games/linden/character/animation/dances/rock.lua) | 126 | 14 | Headbangen | 4 | Kopf und Oberkörper fliegen auf jeden Schlag nach vorn. Eine Hand hält die Hörner hoch. |
| | | 15 | Luftgitarre | 8 | Die rechte Hand schlägt an, die linke greift am Hals. Auf das Solo folgt die Rücklage. |
| | | 16 | Pogo | 4 | Springen auf der Stelle, mit beiden Füßen auf jeden Schlag. Die Fäuste gehen mit. |
| [Klassik](../games/linden/character/animation/dances/klassik.lua) | 90 | 17 | Walzer | 6 | Grundschritt im Dreivierteltakt, allein und in Tanzhaltung. |
| | | 18 | Port de bras | 12 | Die Arme steigen rund vor dem Körper auf und öffnen sich über die Seite. |
| | | 19 | Menuett | 12 | Zierliche Schritte zur Seite mit erhobener Hand, danach eine Verbeugung. |
| [Hip-Hop](../games/linden/character/animation/dances/hiphop.lua) | 96 | 20 | Two-Step | 4 | Tief in den Knien, raus und ran. Die Unterarme schwingen vor dem Körper. |
| | | 21 | Armwelle | 8 | Eine Welle läuft durch beide Arme und wieder zurück. |
| | | 22 | Rocking | 4 | Schritt über Kreuz und zurück. Die Arme öffnen und kreuzen sich. |
| [Techno](../games/linden/character/animation/dances/techno.lua) | 132 | 23 | Stampfen | 2 | Knie hoch und flach aufsetzen, auf jeden Schlag ein Fuß. Die Fäuste arbeiten gegen. |
| | | 24 | Shuffle | 2 | Laufen auf der Stelle. Ein Knie kommt hoch, der andere Fuß huscht nach hinten. |
| | | 25 | Hände in der Luft | 8 | Beide Arme oben, erst wiegend, dann im Takt pumpend. |
| [Schlager](../games/linden/character/animation/dances/schlager.lua) | 120 | 13 | Wechselschritt | 4 | Seitschritt, antippen, zurück. Die Arme schwingen mit. |
| | | 26 | Discofox | 6 | Zwei Schritte vor, antippen, zwei zurück, antippen. Die Hände führen vor dem Körper. |
| | | 27 | Schunkeln | 8 | Wiegen wie eingehakt auf der Bank, danach viermal klatschen. |
| | | 28 | Polonaise | 8 | Im Gleichschritt, die Hände auf den Schultern vor dir. Zum Schluss winkt ein Arm. |
| [Poledance](../games/linden/character/animation/dances/pole.lua) | 90 | 38 | Umrunden | 12 | Mit langem Arm um die Stange gehen und sich nach außen lehnen. |
| | | 39 | Drehschwung | 12 | Anlauf, das Schienbein an die Stange legen und im Schwung um sie kreisen. |
| | | 40 | Klettern | 12 | In drei Zügen hinauf, oben einen Arm öffnen und wieder hinuntergleiten. |
| [Gogo](../games/linden/character/animation/dances/gogo.lua) | 128 | 29 | Hüftschwung | 4 | Breiter Stand, die Hüfte weit zur Seite. Der Arm gegenüber zieht in die Länge. |
| | | 30 | Kickschritt | 4 | Schritt und Kick im Wechsel, die Arme weit offen. |
| | | 31 | Große Kreise | 8 | Ausfallschritte zur Seite mit großen Armkreisen, dann zweimal nach oben strecken. |
| [Unbeholfen](../games/linden/character/animation/dances/awkward.lua) | 112 | 32 | Papa-Tanz | 4 | Daumen hoch, Ellenbogen raus, und der Kopf nickt etwas zu spät. |
| | | 33 | Neben dem Takt | 8 | Klatscht daneben, schaut auf die Füße, verbessert sich und strahlt. |
| | | 34 | Rasensprenger | 8 | Eine Hand am Hinterkopf, der andere Arm ruckt nach außen und schnurrt zurück. |
| [Wippen](../games/linden/character/animation/dances/groove.lua) | 104 | 35 | Fußwippen | 8 | Die Fußspitze tippt mit, sonst bleibt alles ruhig. |
| | | 36 | Kopfnicken | 8 | Der Kopf nickt im Takt, die Knie geben leicht nach. |
| | | 37 | Schulterwippen | 4 | Die Schultern heben sich abwechselnd, das Gewicht wandert mit. |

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

Jeder Tanz ist eine Beschreibung aus Schritten, Armzielen und einer Funktion für den Körper. [Routine](../games/linden/character/animation/dances/routine.lua) macht daraus eine Schleife im Tempo des Stils. [Footwork](../games/linden/character/animation/footwork.lua) setzt die Füße für alle Tänze. Ein belasteter Ballen bleibt auf seiner Stelle, auch wenn sich der Fuß darüber dreht oder die Ferse hebt. Beim Einstieg, beim Wechsel und beim Beenden gehen die Füße nacheinander aus ihrem letzten Abdruck weiter. An Kanten tanzt die Figur auf den alten Abdrücken und hebt immer nur einen Fuß knapp an. Unter Rock oder Kleid geht ein hoher Fuß nach hinten, damit das Knie den Stoff nicht durchstößt. Die IDs 1 bis 12 gehören den kurzen Gesten, 13 bis 96 den Tänzen. Die [Übertragung](../games/linden/posture.lua) nutzt dafür Handzeiten, die während einer Geste nie vorkommen. Ältere Clients lesen sie als kurze Geste. Der Tanz wird beim Ausloggen nicht gespeichert.

Alle Tänze folgen der Uhr der Welt. `state.wave` zählt bei ihnen nicht die Restzeit einer Geste, sondern von 2 bis 0 einen Durchlauf der Schleife. Wer denselben Tanz später beginnt, steigt im selben Takt ein.

Ein neuer Tanz ist ein Eintrag in der Datei seines Stils mit der nächsten freien ID. Eine vergebene ID ändert sich nie. `Routine.new` beschreibt die Felder. Gemeinsame Armziele stehen in [arms.lua](../games/linden/character/animation/dances/arms.lua).

## An der Stange

Poledance geht nur an einer Stange in Reichweite, derzeit an den beiden auf der Bühne der Ruby Rooms. [Poles](../games/linden/poles.lua) kennt ihre Plätze. Jede Stange trägt eine Person. Das Menü nennt den Weg dorthin oder sagt, dass die Stange besetzt ist. Der Server prüft beides noch einmal.

Auf dem Server bleibt die Figur auf ihrem Platz neben der Stange stehen. Nur das sichtbare Skelett geht, kreist und klettert. Kollision und Position ändern sich nicht, und nach dem Tanz kehrt die Figur an ihren Platz zurück. Die Schleife beginnt mit dem nächstgelegenen Schlag der Weltuhr statt mitten im Ablauf. Zwei Personen an zwei Stangen tanzen deshalb auf demselben Schlag, aber nicht unbedingt an derselben Stelle der Schleife.

[Path](../games/linden/character/animation/pole/path.lua) beschreibt Weg, Griffe und Tritte. [Pole](../games/linden/character/animation/pole/init.lua) legt sie über die stehende Figur und führt den Hin- und Rückweg. [Hand](../games/linden/character/animation/pole/hand.lua) schließt die Hand um die Stange.

Für jede Armbewegung gibt es [eigene Ziele](../games/linden/character/animation/emote_poses.lua) für Anlauf, Hauptbewegung und Rückweg. Der [Armverlauf](../games/linden/character/animation/emote_path.lua) berücksichtigt die Handlänge und den zusätzlichen Bauchüberstand `frame.belly` in Metern. Die Ziele werden für beide Skelette vorberechnet. Die Anpassung an die Figur ersetzt keine Kollisionserkennung für einzelne Kleidungsstücke.

## Prüfen

- `test crossing` prüft Regel, Übergang und Speicherung der Sitzhaltung. `check3d skirts` misst den Rock über den gekreuzten Beinen.
- `test gestures` prüft die Auswahl, die [Netzwerkzeit](../tests/emote_clock.lua), [Gelenkwege und Fingerkontakt](../tests/emote_motion.lua) und [Abbrüche und Wechsel](../tests/emote_transitions.lua). Der [Posentest](../tests/dance_pose.lua) misst den Tanz auf beiden Skeletten bei 30, 60 und 120 Bildern pro Sekunde.
- `test dances` misst jeden Tanz auf beiden Körpern, in drei Größen, flach und auf Absätzen: rutschende Füße, Bodenkontakt, Gleichgewicht, Hände im Körper, Sprünge, Wechsel, später Einstieg, Kanten und Weggehen.
- `test pole_dance` prüft Belegung, Takt, Griff, Abstand zur Stange und alle Übergänge.
- `check3d dances` zeichnet für jeden Tanz einen Bogen unter `build/dances/`, `check3d dances rock` oder `check3d dances 20` nur einen Teil davon.
- `luajit tests/dance.lua` prüft Gesten-IDs, Übertragung, Sperren und die Spielstände der Versionen 1 bis 8.
- `check3d gestures emotes` rendert ohne sichtbares Fenster unter `build/emotes/` für jede Geste zwölf Zeitpunkte aus vier Perspektiven und Körperformen. `check3d gestures emotes 7` beschränkt die Ausgabe auf die Verbeugung.
- `check3d gestures emotes wechsel` zeigt nach dem fünften Bild von oben nach unten den Wechsel vom Winken zum Zeigen, den Abbruch von „Hände hoch“, den Wechsel vom Klatschen zum Herz und den Griff zum Telefon beim Abschirmen der Augen.
