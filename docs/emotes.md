# Gesten der Figuren

Mit **J** oder **RB** am Controller öffnest du die Auswahl. Die ersten zwölf Gesten dauern jeweils zwei Sekunden, einschließlich Anlauf und Ausklang. Nur **Hände hoch** hält an. Erneutes Winken und Klatschen verlängert die laufende Bewegung im selben Takt. Bei einem Wechsel nehmen Arme, Kopf und Oberkörper ihren Schwung kurz mit und gehen in die nächste Geste über.

**Tanzen** öffnet eine eigene Seite. Links stehen die Stile, rechts ihre Tänze. Passen nicht alle auf die Seite, blätterst du mit dem Mausrad, den Pfeiltasten, dem rechten Stick oder einem Klick auf den Balken. **↑ ↓** wählt aus, **← →** wechselt die Spalte, **Enter** oder **A** startet. **Esc**, **B** oder der Pfeil oben führen zurück zu den Gesten, **J** oder **RB** schließt das Menü. Zum Tanzen brauchst du freie Hände. Die Figur tanzt, bis du joggst, **X** drückst oder eine andere Aktion beginnst. Dabei kannst du gehen, Tänze mit einer Taste wechseln, andere antanzen und Choreografien bauen. Das beschreibt [Tanzen](tanzen.md). Während des Tanzens öffnet **J** direkt den laufenden Tanz. **Enter** beendet ihn, jeder andere Eintrag löst ihn auf den Schlag ab.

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
| 10 | Hände hoch | Die Finger spreizen sich. Die Arme steigen leicht versetzt über den Kopf und bleiben oben, bis die Figur rennt, etwas in die Hand nimmt oder **X** sie senkt. Damit [ergibt sie sich](ueberfaelle.md). |
| 11 | Augen abschirmen | Die flache Hand steigt zur Stirn. Die Figur kneift die Augen zusammen, sucht den Horizont ab und senkt die Hand. |
| 12 | Herz | Die Figur blickt kurz auf die Hände. Zeigefinger und Daumen bilden ein Herz, das sich nach vorn bewegt und dann öffnet. |

## Tänze

Jeder Stil hat eine eigene Datei mit seinem Tempo und seinen Bewegungen. Das Tempo steht in Schlägen pro Minute in `tempo`, der erlaubte Bereich in `range`. Die Länge ist die Schleife in Schlägen. Die IDs 41 bis 49 gehören den [Übergängen und Akzenten](tanzen.md#wie-ein-wechsel-abläuft).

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
| [Gogo](../games/linden/character/animation/dances/gogo.lua) | 128 | 29 | Hüftschwung | 4 | Breiter Stand, die Hüfte weit zur Seite. Der Arm gegenüber zieht in die Länge. |
| | | 30 | Kickschritt | 4 | Schritt und Kick im Wechsel, die Arme weit offen. |
| | | 31 | Große Kreise | 8 | Ausfallschritte zur Seite mit großen Armkreisen, dann zweimal nach oben strecken. |
| | | 74 | Podestwippe | 4 | Schnelles Hüftwippen auf den Ballen, die Arme ziehen rhythmisch seitlich hoch. |
| | | 75 | Kreuzschritt | 8 | Flotte Schritte im Wechsel vor und zurück mit weit geöffneten Armen. |
| | | 76 | Hochzug | 4 | Beide Arme im Takt nach oben pumpen, dazu federnde Knie und Fersenakzente. |
| | | 77 | Tiefpuls | 4 | Breiter, tiefer Stand mit sattem Wippen auf jedem Schlag und tief geführten Armen. |
| | | 78 | Armfächer | 8 | Abwechselnd große Armbögen über die Schultern zu kräftigen Ausfallschritten. |
| | | 79 | Bühnenkick | 8 | Schritt, lockerer Kick und hohe Seitenpose auf den Ballen im Wechsel. |
| [Unbeholfen](../games/linden/character/animation/dances/awkward.lua) | 112 | 32 | Papa-Tanz | 4 | Daumen hoch, Ellenbogen raus, und der Kopf nickt etwas zu spät. |
| | | 33 | Neben dem Takt | 8 | Klatscht daneben, schaut auf die Füße, verbessert sich und strahlt. |
| | | 34 | Rasensprenger | 8 | Eine Hand am Hinterkopf, der andere Arm ruckt nach außen und schnurrt zurück. |
| [Wippen](../games/linden/character/animation/dances/groove.lua) | 104 | 35 | Fußwippen | 8 | Die Fußspitze tippt mit, sonst bleibt alles ruhig. |
| | | 36 | Kopfnicken | 8 | Der Kopf nickt im Takt, die Knie geben leicht nach. |
| | | 37 | Schulterwippen | 4 | Die Schultern heben sich abwechselnd, das Gewicht wandert mit. |
| | | 80 | Tresenblick | 8 | Lockeres Hüftwiegen an der Bar mit sanftem Schulterrollen und wechselndem Fersentippen. |
| [Poledance](../games/linden/character/animation/dances/pole.lua) | 90 | 38 | Umrunden | 12 | Mit langem Arm um die Stange gehen und sich nach außen lehnen. |
| | | 39 | Drehschwung | 12 | Anlauf, das Schienbein an die Stange legen und im Schwung um sie kreisen. |
| | | 40 | Klettern | 12 | In drei Zügen hinauf, oben einen Arm öffnen und wieder hinuntergleiten. |
| | | 50 | Stangenwelle | 12 | Mit beiden Händen an der Stange tief in die Knie gehen und in einer Welle wieder aufrichten. |
| | | 51 | Feuerwehr | 12 | Mit beiden Händen hoch greifen, die Beine um die Stange kreuzen und tief hinunterkreisen. |
| | | 52 | Stangensitz | 12 | Hochziehen, die Stange mit den Beinen halten und sich freihändig mit offenen Armen drehen. |
| | | 53 | Bogenlauf | 12 | Auf langem Arm um die Stange schreiten, sich im Bogen weit zurücklehnen und weitergehen. |
| | | 61 | Karussell | 12 | Mit Schwung hoch an der Stange abheben, angewinkelt zweimal kreisen und weich landen. |
| | | 62 | Stangenlehne | 12 | Mit gestrecktem Arm weit von der Stange weglehnend wiegen und den freien Arm hochführen. |
| [Stripclub](../games/linden/character/animation/dances/stripclub.lua) | 96 | 54 | Hüftrolle | 4 | Breiter Stand, langsame runde Hüftkreise und weiche Armbögen seitlich am Körper. |
| | | 55 | Seidenwelle | 8 | Fließende Brust- und Hüftwelle mit zurückgelehntem Oberkörper und weit öffnenden Armen. |
| | | 56 | Nackenwurf | 8 | Beide Hände hoch über die Schultern, Kopf im Takt zurückwerfen und Gewicht auf die Ballen verlagern. |
| | | 57 | Tiefschwung | 8 | Tief in den Knien wippen, Hüften im Takt kreisen lassen und langsam wieder aufsteigen. |
| | | 58 | Catwalk | 8 | Selbstbewusste Schritte auf der Stelle mit markantem Hüftknick und kurzem Posenhalt. |
| | | 59 | Schulterspiel | 4 | Abwechselndes Schulterrollen und lockende Handbewegung vor dem Oberkörper. |
| | | 60 | Bühnenpose | 8 | Weiter Ausfallschritt, beide Arme hoch ins Licht strecken und die Pose auf den Spitzen halten. |
| | | 63 | Spiegelpose | 8 | Langsame Seitschritte auf den Ballen, die Arme rahmen im Wechsel hoch und tief. |
| | | 64 | Kniebogen | 8 | Tief in die Knie gehen, den Oberkörper aufspannen und weich auf die Ballen aufsteigen. |
| [Bühne](../games/linden/character/animation/dances/buehne.lua) | 96 | 97 | Körperwelle | 8 | Die Brust hebt sich, die Hüfte folgt. Dann die andere Seite. |
| | | 98 | Haarwurf | 8 | Auf einer Hüfte stehen, die Hand ins Haar, der Kopf wirft es zur Seite. |
| | | 99 | Tiefgang | 4 | Breiter Stand, tief in die Knie und mit der Hüfte wieder hoch. |
| | | 100 | Hüftkreis | 8 | Die Hüfte kreist langsam, die Füße bleiben stehen, die Hände an der Taille. |
| | | 101 | Bodenwelle | 8 | Tief in die Hocke sinken, eine Hand zum Boden, dann von der Hüfte aus Wirbel für Wirbel aufrollen. |
| | | 102 | Präsentieren | 8 | Beide Arme öffnen sich zum Raum, die Brust hebt sich, jede Hüfte kommt einmal vor. |
| | | 103 | Schulterblick | 8 | Eine Schulter dreht sich zurück, der Blick hält, dann kommt die andere Seite. |
| [Laufsteg](../games/linden/character/animation/dances/laufsteg.lua) | 96 | 104 | Laufschritt | 8 | Zwei Schritte vor auf einer Linie, Pose mit der Hand an der Hüfte, zwei Schritte zurück. |
| | | 105 | Kniegang | 4 | Eng in den Knien federn, die Hüfte bleibt in der Mitte, die Hände an den Oberschenkeln. |
| | | 106 | Aufrichten | 8 | Aus den Knien hoch, beide Arme steigen, die Brust öffnet sich zum Licht. |
| | | 107 | Drehstand | 8 | In vier kleinen Abstößen einmal um sich selbst drehen, dann auf einem Bein ankommen. |
| | | 108 | Pendel | 4 | Die Hüfte pendelt weit, auf jeden Schlag tippt die freie Ferse. |
| | | 109 | Auslage | 8 | Eine Hüfte und die Schulter dazu bieten die Seite an, dann übernimmt die andere. |
| | | 110 | Überkreuz | 4 | Die Arme kreuzen und öffnen sich im Takt, das Gewicht bleibt in einem engen Stand. |
| [Schein](../games/linden/character/animation/dances/schein.lua) | 96 | 124 | Streckung | 8 | Beide Arme steigen, die Brust hebt sich, die Figur streckt sich ins Licht. |
| | | 125 | Flügel | 8 | Die Arme öffnen sich weit, die Brust folgt, jede Hüfte kommt einmal. |
| | | 126 | Rücklage | 8 | Die Brust hebt sich, der Kopf legt sich zurück, die Figur lehnt ins Licht und kommt wieder. |
| [Rotlicht](../games/linden/character/animation/dances/rotlicht.lua) | 88 | 65 | Samtschritt | 8 | Langsamer Seitschritt mit weichem Hüftschwung und nachziehenden Armen. |
| | | 66 | Fächerarm | 8 | Beide Arme wie ein Fächer von unten weit über den Kopf aufspannen. |
| | | 67 | Hüftacht | 4 | Die Hüfte zeichnet auf den Ballen eine liegende Acht, die Hände fließen tief mit. |
| | | 68 | Rückschwung | 8 | Zurückgelehnter Schritt auf die Ballen mit hoch aufziehendem Gegenarm. |
| | | 69 | Tiefwelle | 8 | Langsam tief einsinken, die Wirbelsäule durchrollen und weich wieder aufrichten. |
| | | 70 | Spitzenstand | 8 | Auf den Spitzen schmale Schritte setzen und die Arme im Wechsel hochführen. |
| | | 71 | Schleierzug | 8 | Weiche Armzüge vor der Brust kreuzen lassen und weit zur Seite öffnen. |
| | | 72 | Seitenknick | 4 | Akzentuierter Hüftknick zu jeder Seite mit gehobener Ferse und schrägem Blick. |
| | | 73 | Schlusspose | 8 | Breiter Schritt, tiefer Bogen im Rücken und beide Arme weit oben im Scheinwerferlicht. |
| [Samt](../games/linden/character/animation/dances/samt.lua) | 96 | 111 | Hüftfedern | 4 | Die Hüfte federt auf jeden Schlag, die Knie geben nach, die Hände an der Taille. |
| | | 112 | Rückwelle | 8 | Die Welle beginnt in der Hüfte und rollt die Wirbelsäule hoch. Dann die andere Seite. |
| | | 113 | Tiefkreis | 8 | Enger Hüftkreis tief in den Knien, die Hände an den Oberschenkeln. |
| | | 114 | Blickfang | 8 | Der Blick sucht jemanden im Raum, hält, dann kommt die andere Seite. |
| | | 115 | Spirale | 8 | In die Knie winden, dann die andere Richtung wieder hoch. |
| | | 116 | Seitneige | 8 | Der Oberkörper neigt sich zur Seite und hält, dann kommt die andere. |
| | | 117 | Verneigung | 8 | Eine flache Verbeugung zum Raum, die Arme öffnen sich, dann wieder hoch. |
| [Nische](../games/linden/character/animation/dances/nische.lua) | 96 | 118 | Schulterkreis | 8 | Eine Schulter rollt nach hinten, dann die andere, das Gewicht bleibt eng. |
| | | 119 | Nacken | 8 | Eine Hand in den Nacken, der Kopf neigt sich, dann die andere Seite. |
| | | 120 | Acht | 8 | Die Hüfte zeichnet eine Acht, oben langsam, unten enger. |
| | | 121 | Halten | 8 | Fast still: eine Haltung, ein Atem, dann die andere Hüfte. |
| | | 122 | Seitblick | 8 | Der Blick geht über eine Schulter und bleibt, dann antwortet die andere Seite. |
| | | 123 | Kniepuls | 4 | Kleiner Impuls in den Knien, die Hüfte bleibt in der Mitte, die Hände hängen. |
| [Privat](../games/linden/character/animation/dances/privat.lua) | 84 | 81 | Vorlehnen | 8 | Langsam zum Sitzenden vorlehnen, den Blick senken und die Hüfte weich wiegen. |
| | | 82 | Hüftwiege | 4 | Enger Stand auf wechselnden Ballen, die Hüfte wiegt langsam vor dem Platz. |
| | | 83 | Augenspiel | 8 | Ruhiger Blick nach unten und eine langsame, lockende Handbewegung nach vorn. |
| | | 84 | Taillenzug | 8 | Die Hände fahren langsam an Taille und Schultern entlang, während die Hüfte eng kreist. |
| | | 85 | Tiefhalt | 8 | Tief vor der Couch einsinken, die tiefe Haltung ruhig wiegend halten und wieder aufsteigen. |
| | | 86 | Flüsterbogen | 8 | Mit geneigtem Kopf kurz nah heranlehnen und sich dann weich zurückbiegen. |
| | | 87 | Kniewippe | 4 | Tiefes, weiches Wippen in den Knien mit kleinen Fersenakzenten dicht vor dem Platz. |
| | | 88 | Aufstieg | 8 | Aus der tiefen Hocke Wirbel für Wirbel hochrollen, die Hände ziehen weich mit nach oben. |
| [Sofa](../games/linden/character/animation/dances/couch.lua) | 80 | 89 | Nähern | 8 | Ein kleiner Schritt näher zur Couch, ruhiges Wiegen mit Blick nach unten und sanft zurück. |
| | | 90 | Schmeicheln | 8 | Weiche, abwechselnde Handbewegungen nach vorn mit ruhigem Wiegen über den Knien. |
| | | 91 | Engkreis | 4 | Kleine, langsame Beckenkreise auf der Stelle mit tief ruhenden Händen an den Seiten. |
| | | 92 | Tiefblick | 8 | Tief in die Knie sinken, vorgebeugt den Blick halten und die Arme ruhig öffnen. |
| | | 93 | Schulterneige | 8 | Langsames Neigen von Schulter und Kopf zum Gast auf weichen Ballenschritten. |
| | | 94 | Haltemoment | 8 | Ruhiges Innehalten in halbtiefer Position mit leisem Atemwiegen und gehobenem Arm. |
| | | 95 | Gleitbogen | 8 | Tief absinken, beide Arme weich zur Seite öffnen und in einem Bogen wieder aufsteigen. |
| | | 96 | Abschiedsblick | 8 | Langsam einen Schritt zurücksetzen, über die Schulter blicken und den Arm ausklingen lassen. |
| [Kabine](../games/linden/character/animation/dances/kabine.lua) | 84 | 127 | Zuneigen | 8 | Nach vorn lehnen, halten, zurückkommen, die andere Hüfte anbieten. Geht auch allein. |
| | | 128 | Wiegen | 4 | Langsames Hüftwiegen auf engem Stand, fast auf der Stelle. Zum Üben im kleinen Raum. |
| | | 129 | Entlang | 8 | Beide Hände fahren die Seiten hinunter, als zögen sie die Figur nach, dann zurück an die Taille. |
| | | 130 | Tieflage | 8 | Tief gehen, ein paar Schläge halten, wieder hoch. Ohne Weg, nur Knie und Hüfte. |
| | | 131 | Senken | 8 | Der Blick sinkt zu dem, der sitzt, hält, hebt sich wieder. Das Gewicht bleibt fast stehen. |
| | | 132 | Nahkreis | 8 | Kleiner Hüftkreis zu einem Platz, dann zum anderen, ohne den Standort zu wechseln. |
| | | 133 | Empor | 8 | Aus der Tiefe hochkommen, die Brust öffnen, zum Platz stehen bleiben. |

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
| 12 | Knie angezogen | sehr tiefe Sitzfläche, Hose, freie Hände | 11 |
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

Ein [Bereich](../games/linden/gestures/area/init.lua) ist eine Seite hinter einer Schaltfläche der Gesten. Er trägt beliebig viele Gruppen und Einträge. Neun Gruppen und sieben Einträge sind zugleich zu sehen, der Rest [blättert](../games/linden/gestures/area/scroll.lua). Mehrere Bereiche teilen sich eine Zeile. Ein neuer Bereich ist eine Tabelle wie [Tanzen](../games/linden/gestures/dances.lua) und ein Eintrag in `areas` im [Katalog](../games/linden/gestures/catalog.lua), dazu ein Symbol am Ende von [icons.lua](../games/linden/gestures/icons.lua). Der Kopf von `Area` beschreibt alle Felder. Mit `current` markiert ein Bereich, was gerade gilt, mit `refuse` nennt er den Grund, warum etwas hier nicht geht. Mit `view` zeigt er je nach Lage der Figur eine andere Seite, wie bei den [Haltungen](../games/linden/gestures/poses.lua).

## Zusammenspiel

Ein Handy belegt die rechte Hand. Einhändige Gesten wechseln nach links. Beim Schulterzucken und bei „Hände hoch“ bewegt sich nur der freie Arm. Für Herz und Klatschen müssen beide Hände frei sein. Beim Tablet oder beim Tragen bleiben Kopf und Mimik aktiv. Im Sitzen und beim Gehen fällt die Verbeugung kleiner aus.

Die [Gesten](../games/linden/character/animation/emotes.lua) verwenden die Restzeit in `state.wave`. Die [lokale Uhr](../games/linden/character/animation/performance.lua) läuft zwischen den Nachrichten weiter. Ein neu sichtbarer Spieler zeigt sofort die aktuelle Phase. Trifft eine kurze Geste bei einer bereits sichtbaren Figur spät ein, überlappen sich Anheben und Absenken.

Jeder Tanz ist eine Beschreibung aus Schritten, Armzielen und einer Funktion für den Körper. [Routine](../games/linden/character/animation/dances/routine.lua) macht daraus eine Schleife im Tempo des Stils. [Footwork](../games/linden/character/animation/footwork.lua) setzt die Füße für alle Tänze. Ein belasteter Ballen bleibt auf seiner Stelle, auch wenn sich der Fuß darüber dreht oder die Ferse hebt. Beim Einstieg, beim Wechsel und beim Beenden gehen die Füße nacheinander aus ihrem letzten Abdruck weiter. An Kanten tanzt die Figur auf den alten Abdrücken und hebt immer nur einen Fuß knapp an. Unter Rock oder Kleid geht ein hoher Fuß nach hinten, damit das Knie den Stoff nicht durchstößt. Die IDs 1 bis 12 gehören den kurzen Gesten, 13 bis 133 den Tänzen, Übergängen und Akzenten. Der [Codec](../games/linden/dancing/codec.lua) überträgt ID und Tempo am Ende des Zustands und hat Platz bis ID 4095. Der Tanz wird beim Ausloggen nicht gespeichert.

Alle Tänze folgen der Uhr der Welt. `state.wave` zählt bei ihnen nicht die Restzeit einer Geste, sondern von 2 bis 0 einen Durchlauf der Schleife. Wer denselben Tanz später beginnt, steigt im selben Takt ein.

Ein neuer Tanz ist ein Eintrag in der Datei seines Stils mit der nächsten freien ID. Eine vergebene ID ändert sich nie. [Einen Tanz hinzufügen](tanzen.md#einen-tanz-hinzufügen) erklärt die Felder. Gemeinsame Armziele stehen in [arms.lua](../games/linden/character/animation/dances/arms.lua).

## An der Stange

Poledance geht nur an einer Stange in Reichweite, derzeit an den beiden auf der Bühne der Ruby Rooms. [Poles](../games/linden/poles.lua) kennt ihre Plätze. Jede Stange trägt eine Person. Das Menü nennt den Weg dorthin oder sagt, dass die Stange besetzt ist. Der Server prüft beides noch einmal.

Auf dem Server bleibt die Figur auf ihrem Platz neben der Stange stehen. Nur das sichtbare Skelett geht, kreist und klettert. Kollision und Position ändern sich nicht, und nach dem Tanz kehrt die Figur an ihren Platz zurück. In der Ich-Ansicht bleibt auch der Blick dort und steigt beim Klettern mit. Die Schleife beginnt mit dem nächstgelegenen Schlag der Weltuhr statt mitten im Ablauf. Zwei Personen an zwei Stangen tanzen deshalb auf demselben Schlag, aber nicht unbedingt an derselben Stelle der Schleife.

[Path](../games/linden/character/animation/pole/path.lua) beschreibt Weg, Griffe und Tritte. [Pole](../games/linden/character/animation/pole/init.lua) legt sie über die stehende Figur und führt den Hin- und Rückweg. [Hand](../games/linden/character/animation/pole/hand.lua) schließt die Hand um die Stange.

Für jede Armbewegung gibt es [eigene Ziele](../games/linden/character/animation/emote_poses.lua) für Anlauf, Hauptbewegung und Rückweg. Der [Armverlauf](../games/linden/character/animation/emote_path.lua) berücksichtigt die Handlänge und den zusätzlichen Bauchüberstand `frame.belly` in Metern. Die Ziele werden für beide Skelette vorberechnet. Die Anpassung an die Figur ersetzt keine Kollisionserkennung für einzelne Kleidungsstücke.

## Prüfen

- `test crossing` prüft Regel, Übergang und Speicherung der Sitzhaltung. `check3d skirts` misst den Rock über den gekreuzten Beinen.
- `test postures` prüft Möbel, Ausweichhaltungen, Übertragung und Aufstehen. `test postures_motion` und `test postures_lying` messen auf beiden Skeletten Wege, Sohlen, Spätbeitritt und Röcke. `test postures_dance` wechselt aus jeder Haltung in einen Tanz und zurück, ohne Ruck an Gelenken oder Kamera. `check3d gestures` rendert auch die Seite **Haltung**.
- `test gestures` prüft die Auswahl, die [Netzwerkzeit](../tests/emote_clock.lua), [Gelenkwege und Fingerkontakt](../tests/emote_motion.lua) und [Abbrüche und Wechsel](../tests/emote_transitions.lua). Der [Posentest](../tests/dance_pose.lua) misst den Tanz auf beiden Skeletten bei 30, 60 und 120 Bildern pro Sekunde.
- `test gesture_switches` unterbricht jede Geste mit der ersten jeder Gruppe aus Stil, Form und Seite und umgekehrt. Kein Arm darf dabei springen.
- `test dances` misst jeden Tanz auf beiden Körpern, in drei Größen, flach und auf Absätzen: rutschende Füße, Bodenkontakt, Gleichgewicht, Hände im Körper, Sprünge, Wechsel, später Einstieg, Kanten und Weggehen.
- `test dancing` prüft [Wechsel, Gehen, Partner und Choreografien](tanzen.md#prüfen).
- `test dance_weight` misst bei den Tänzen ab Nummer 50, ob das Gewicht auf jedem Fuß ankommt und ob nie eine angehobene Ferse trägt. Tänze, die auf beiden Füßen sinken, und noch nicht überarbeitete stehen dort als Ausnahmen.
- `test pole_dance` prüft Belegung, Takt, Griff, Abstand zur Stange und alle Übergänge.
- `check3d dances` zeichnet für jeden Tanz einen Bogen unter `build/dances/`, `check3d dances rock` oder `check3d dances 20` nur einen Teil davon. Mit `back=pack left=suitcase right=coffee` tragen die Figuren diese Dinge.
- `luajit tests/dance.lua` prüft Gesten-IDs, Übertragung, Sperren und die Spielstände der Versionen 1 bis 8.
- `check3d gestures emotes` rendert ohne sichtbares Fenster unter `build/emotes/` für jede Geste zwölf Zeitpunkte aus vier Perspektiven und Körperformen. `check3d gestures emotes 7` beschränkt die Ausgabe auf die Verbeugung.
- `check3d gestures emotes wechsel` zeigt nach dem fünften Bild von oben nach unten den Wechsel vom Winken zum Zeigen, den Abbruch von „Hände hoch“, den Wechsel vom Klatschen zum Herz und den Griff zum Telefon beim Abschirmen der Augen.
