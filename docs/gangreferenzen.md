# Referenzen für Gehen und Laufen

Die Bewegungen entstehen aus den [Schrittwerten](../games/linden/character/animation/tempo.lua) der eigenen Figuren. Gemessene Menschen geben vor, wie groß jede Bewegung ist und wann sie im Schritt ihren höchsten Wert erreicht. Das Repository enthält keine Aufnahmen und keine übernommenen Kurven, sondern nur Mittelwerte aus eigener Auswertung.

## Quellen und Lizenzen

| Quelle | Verwendet für | Bedingungen |
| --- | --- | --- |
| [CMU Graphics Lab Motion Capture Database](http://mocap.cs.cmu.edu) | Becken, Rumpf, Schultern, Arme | „This dataset of motions is free for all uses.“ Produkte mit den Daten dürfen verkauft werden, die Daten selbst nicht, auch nicht umgewandelt ([Startseite, Webarchiv](https://web.archive.org/web/2024/http://mocap.cs.cmu.edu/)). |
| Fukuchi, Fukuchi, Duarte: [Gehen](https://doi.org/10.6084/m9.figshare.5722711), [Aufsatz](https://doi.org/10.7717/peerj.4640) | Hüfte, Knie und Sohle bei 1,6 m/s, auch als Zielwerte für Oberschenkel und Knie im Test | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Fukuchi, Fukuchi, Duarte: [Laufen](https://doi.org/10.6084/m9.figshare.4543435), [Aufsatz](https://doi.org/10.7717/peerj.3298) | Hüfte, Knie und Sohle bei 2,5, 3,5 und 4,5 m/s | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

> The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.

Die CMU-Aufnahmen wurden in der BVH-Umwandlung von Bruce Hahne gelesen, Stand [09a07f5](https://github.com/una-dinosauria/cmu-mocap/tree/09a07f54f3bbb58797325f009282d0b2048a2871) eines öffentlichen Spiegels. Hahne stellt laut `READMEFIRST.txt` keine zusätzlichen Bedingungen. Die Lizenz der Fukuchi-Datensätze steht im DOI-Eintrag bei DataCite. Das Lizenzfeld der Figshare-Schnittstelle war am 28. Dezember 2026 leer.

## Ausgewertete Aufnahmen

| Gruppe | Aufnahmen | Schrittzyklen | Tempo im Mittel |
| --- | --- | --- | --- |
| Gehen | 07_01, 02, 06–12 · 08_01–03, 06, 08–10 · 35_01–04 | 65 | 1,46 m/s |
| Joggen | 35_17–26 · 16_35, 36, 45, 46 | 20 | 3,32 m/s |

[gait_reference.py](../scripts/characters/gait_reference.py) erkennt den Fersenkontakt, schneidet ganze Zyklen heraus, mittelt je Aufnahme und fasst linke und rechte Seite zusammen. Das Skript braucht NumPy. Die Aufnahmen bleiben außerhalb des Repositorys:

```sh
python3 -I scripts/characters/gait_reference.py ORDNER \
  walk=07_01,07_02,07_06,07_07,07_08,07_09,07_10,07_11,07_12,08_01,08_02,08_03,08_06,08_08,08_09,08_10,35_01,35_02,35_03,35_04 \
  jog=35_17,35_18,35_19,35_20,35_21,35_22,35_23,35_24,35_25,35_26,16_35,16_36,16_45,16_46
```

Die Ausgabe entspricht den Zielwerten in [animation_reference.lua](../tests/animation_reference.lua). `test motion` misst dieselben Größen an der fertigen Pose beider Grundkörper.

## Was die Messung zeigt

- Beim Aufsetzen ist das vordere Knie fast gestreckt. Die CMU-Skelette zeigen dort rund 28 Grad Beugung und strecken das Knie nie ganz. Für Oberschenkel und Knie gelten deshalb die Laborwinkel von Fukuchi.
- Beim Gehen pendelt das Becken über das Standbein. Der Ellbogen beugt sich beim Vorschwingen um etwa 17 Grad um seinen Mittelwert.
- Beim Joggen dreht das Becken fast entgegengesetzt zum Gehen: Die linke Seite liegt beim Aufsetzen des linken Fußes zurück. Die Hüften heben und senken sich um je 4,4 cm. Der Rumpf neigt sich rund 14 Grad nach vorn, der Ellbogen bleibt bei etwa 110 Grad.
- Schultern und Becken drehen gegeneinander. Die Arme führen der Schulter beim Joggen deutlich voraus.

## Videos

| Clip | Beobachtung | Grenze |
| --- | --- | --- |
| [Laufbahn in Zeitlupe](https://mixkit.co/free-stock-video/runner-on-a-track-in-slow-motion-609/) | Das Knie gibt nach dem Aufsetzen nach, der Fuß löst sich über den Ballen, die Ferse steigt bis zum Gesäß. | nur die Beine, höheres Tempo |
| [Laufband](https://mixkit.co/free-stock-video/slow-motion-of-a-woman-in-sportswear-jogging-on-a-47878/) | Der Oberkörper dreht sichtbar mit, die Fäuste pendeln zwischen Hüfte und Brust, der Zopf schwingt nach. | nur der Oberkörper |
| [Gehen auf dem Laufband](https://mixkit.co/free-stock-video/athlete-walking-on-the-treadmill-14691/) | In Seitenansicht setzt die Ferse zuerst auf. Vor dem Vorschwingen löst sich der hintere Fuß über den Ballen, das Knie beugt sich. | nur Unterschenkel und Schuhe |
| [Gehen von schräg hinten](https://mixkit.co/free-stock-video/elderly-man-walking-on-a-treadmill-26274/) | Die Fersen kommen abwechselnd auf, die Standphase reicht über die Körpermitte hinaus. | die Hände stützen sich ab |
| [Junger Mann mit Kopfhörern](https://mixkit.co/free-stock-video/young-man-walking-listening-to-music-from-his-headphones-4855/) | Ganzer Körper von der Seite: Das vordere Bein ist beim Aufsetzen fast gestreckt, die Fußspitze zeigt nach oben und die hintere Ferse ist schon oben. Das Spielbein beugt sich neben dem Standbein stark. | ruhiges Tempo |
| [Frau mit Koffer](https://mixkit.co/free-stock-video/woman-on-her-phone-walking-with-a-suitcase-46586/) | Absatzstiefel von vorn: Die Füße treffen fast eine Linie, die Hüfte wandert über das Standbein, der Rumpf bleibt aufrecht. | ein Arm hält das Telefon, einer zieht den Koffer |
| [Stilettos auf Stufen](https://mixkit.co/free-stock-video/feet-in-high-heels-of-a-woman-walking-down-steps-35987/) | Der Fuß bleibt gestreckt. Die Sohle setzt fast flach auf und rollt kaum ab. | nur die Füße |
| [Treppe in Absatzschuhen](https://mixkit.co/free-stock-video/close-up-of-a-woman-wearing-high-heels-running-up-49513/) | Die Ferse des Standfußes bleibt hoch, die Füße stehen eng beieinander. | nur die Beine, von hinten |
| [Weg im Park](https://mixkit.co/free-stock-video/man-walking-and-running-through-a-park-path-28879/), [Mann in Sportkleidung](https://mixkit.co/free-stock-video/man-in-sportswear-walking-through-a-park-32614/) | kaum Einzelheiten | Figur sehr klein bzw. Hände in den Taschen |

Die Videos dienten nur zum Hinsehen. Sie sind nicht Teil des Projekts.

## Tragen

Die CMU-Aufnahmen der Personen 70 und 123 („suitcase“) zeigen einen Koffer in der rechten Hand. [load_reference.py](../scripts/characters/load_reference.py) misst sie mit denselben Achsen wie das Gehen. Die 123er Dateien enthalten dieselben Bewegungen wie die 70er und zählen deshalb nicht als zweite Person. In 70_03, 70_04, 70_07 und ihren Gegenstücken war die Gehstrecke kürzer als eine Sekunde.

| Größe | Arm mit Koffer | Vergleich |
| --- | --- | --- |
| Beugung im Ellbogen, Median | 10 bis 15 Grad | 29 bis 37 Grad am freien Arm |
| Abstand vom Körper | 6 bis 9 Grad nach außen | etwa 5 Grad beim Gehen ohne Last |
| Pendeln der Schulter in 70_11 und 70_12 | rund 8 Grad zu beiden Seiten | 15 bis 25 Grad in 07_01 und 07_02 |

Die Aufnahmen laufen mit 0,73 bis 0,92 m/s, also langsamer als unser normales Gehen. Der Rumpf neigt sich rund 2 Grad von der Last weg. Aufnahmen ohne Last zeigen denselben Wert, deshalb bekommt die Figur keine eigene Neigung. Aus den Zahlen stammen Ellbogen, Abstand und Schwung in [hold.lua](../games/linden/gear/hold.lua).

| Clip | Beobachtung | Grenze |
| --- | --- | --- |
| [Aktentasche am Strand](https://mixkit.co/free-stock-video/business-man-with-black-briefcase-walks-at-beach-near-the-46277/) | Die Tasche hängt senkrecht, ihre lange Seite liegt in Gehrichtung. Sie dreht sich kaum und bleibt eine Handbreit neben dem Bein. | von hinten, ab der Hüfte |
| [Rucksack auf dem Waldweg](https://mixkit.co/free-stock-video/man-with-backpack-walking-on-a-forest-path-17954/) | Der Rucksack reicht von Schulterhöhe bis knapp über die Hüfte und ist schmaler als die Schultern. Er bewegt sich mit dem Rumpf, die Arme schwingen daran vorbei. | nur von hinten, die Figur wird schnell klein |
| [Papiertüten im Einkaufszentrum](https://mixkit.co/free-stock-video/women-walking-through-fashion-mall-shopping-9060/) | Leichte Tüten hängen am gestreckten oder gebeugten Arm und kippen mit den Henkeln. | nur der Oberkörper |
| [Schwere Säcke](https://mixkit.co/free-stock-video/homeless-man-walking-with-bags-6458/) | Der Müllsack hängt am gestreckten Arm und pendelt kaum. | langsame Schritte mit Bücken, zwei Beutel in einer Hand |
| [Stoffbeutel auf dem Markt](https://mixkit.co/free-stock-video/market-shoppers-992/) | Beutel hängen am gestreckten Arm neben dem Oberschenkel bis zum Knie. | nur Hüfte bis Fuß, kaum ganze Schritte |
| [Frau mit Rucksack](https://mixkit.co/free-stock-video/woman-with-backpack-walking-past-graffiti-975/) | Langes Haar fällt über den oberen Rand des Rucksacks, die Gurte liegen auf den Schultern. | nur der Oberkörper von hinten |
| [Weinrunde auf dem Balkon](https://mixkit.co/free-stock-video/group-of-friends-drinking-wine-on-a-balcony-42716/) | Der Oberarm hängt an der Seite, der Unterarm kreuzt vor dem Bauch. Das Glas steht zwischen Nabel und unteren Rippen, etwa eine Handbreit vor dem Körper. | von unten hinter einem Geländer, Weingläser statt Becher |
| [Kaffee vom Lieferdienst](https://mixkit.co/free-stock-video/delivery-driver-carrying-coffee-28954/) | Zwei Becher bleiben beim Gehen auf Nabelhöhe dicht am Bauch. Die Oberarme liegen am Rumpf, die Becher bewegen sich kaum. | beide Hände an einer Pappe, nur der Oberkörper |

Für Sporttasche, Waffenholster und das Laufen mit Last fand sich keine brauchbare Aufnahme. Diese Bewegungen leiten sich aus den Werten für Koffer und Tüte ab.

Auch eine Flasche, ein Becher oder ein Burger in nur einer Hand war im Stehen nirgends zu sehen. Diese Haltung folgt den beiden letzten Clips. Dass sich die Unterarme öffnen, wenn beide Hände etwas halten, ist eine eigene Annahme.

## Absätze

Die Neigung des Fußes im Schuh steuert den Gang stufenlos. Ein Plateau hebt den Fuß, ohne ihn zu neigen, und ändert deshalb fast nichts. Die Werte stehen als `heels` in den [Schrittwerten](../games/linden/character/animation/tempo.lua). Von den Studien wurden nur Zusammenfassungen und Tabellen gelesen.

| Studie | Befund |
| --- | --- |
| [PLOS ONE 2025](https://doi.org/10.1371/journal.pone.0327250), 4,9 cm gegen Sportschuhe | Der Doppelschritt schrumpft von 143,9 auf 130,4 cm, der Sohlenwinkel beim Aufsetzen von 29,9 auf 24,2 Grad und beim Abstoß von 78,3 auf 62,3 Grad. |
| [Medicine 2025](https://doi.org/10.1097/md.0000000000046762) | Das Knie ist beim Aufsetzen 7,6 Grad stärker gebeugt. |
| [Gait & Posture 2017](https://doi.org/10.1016/j.gaitpost.2017.09.034) | Das Becken dreht sich stärker. |
| [Life 2026](https://doi.org/10.3390/life16060977), 75 Frauen | Der Fuß steht etwas länger. Bei 8 cm wurde der Schritt hier nicht kürzer. |

Die Studien widersprechen sich bei der Schrittlänge. Das Spiel gibt das Tempo vor. Dort wird der Schritt kürzer und dafür schneller.

## Bilder und Prüfung

```sh
./build/roleplaycity check3d gait_sheet flach cut=2
./build/roleplaycity check3d gait_sheet hoch cut=29
./build/roleplaycity test gait_shoes
```

`gait_sheet` zeigt einen ganzen Zyklus in zehn Phasen von der Seite, von vorn und von hinten unter `build/gait`. Tempo, Gehstil und Richtung lassen sich mit `speed=`, `walk=` und `course=` ändern. [gait_shoes](../tests/gait_shoes.lua) prüft Bodenkontakt, Rutschen, das gestreckte Knie und den Einfluss der Absatzhöhe.

## Grenzen

- Für Rückwärts- und Seitwärtsgehen gibt es weder Video noch Messreihe. Die kürzeren Schritte und der Auftritt über die Fußspitze sind gestaltet.
- Die Schuhdaten enthalten kein Gewicht und keine Steifigkeit. Schwere Stiefel ändern den Gang deshalb nicht.
- Oberhalb von 4,5 m/s gibt es keine Messwerte. Rennen und Sprinten setzen den Verlauf fort.
- Die sechs Gehstile sind gestaltet. Für sie gibt es keine Messreihe.
- Auf den Holzstegen rasten die Sohlen auf einzelnen Stufen ein. Auf anderen Treppen kann die Figur der durchgehenden begehbaren Schräge folgen.

## Richtungswechsel

Im [öffentlichen Video der CDC](https://commons.wikimedia.org/wiki/File:The_Timed_Up_and_Go_(TUG)_Test.webm) sieht man bei 00:56 bis 00:58 einen Richtungswechsel am Bodenzeichen. Während der eine Fuß noch trägt, beginnt der Oberkörper die Drehung. Erst setzt ein Fuß in die neue Richtung, dann zieht der andere nach. Die langsamere Person im Video liefert die Reihenfolge der Bewegung. Das Tempo im Spiel orientiert sich zusätzlich an den [CMU-Aufnahmen](https://github.com/una-dinosauria/cmu-mocap/blob/09a07f54f3bbb58797325f009282d0b2048a2871/cmu-mocap-index-text.txt) und der nötigen Reaktionszeit auf die Tastatur.

Die [Auswertung](../scripts/characters/turn_reference.py) glättet die Gelenkbahnen bei 5 Hz. Aus der Verbindung der beiden Oberschenkelansätze ergibt sich die Ausrichtung des Beckens, aus den Oberarmansätzen die der Schultern. Die Tabelle zeigt den Betrag der höchsten Winkelgeschwindigkeit und das horizontale Tempo der Hüfte im selben Moment.

| Aufnahmen | Bewegung | Grad/s | m/s |
| --- | --- | ---: | ---: |
| 16_17 bis 16_20 | Gehen um die Ecke | 172–228 | 0,6–0,7 |
| 16_41 bis 16_44 | Joggen um die Ecke | 182–234 | 1,8–2,0 |
| 16_51 bis 16_54 | Rennen um die Ecke | 151–214 | 2,5–3,1 |

69_13, 69_16 und 69_18 zeigen zusätzlich Wendungen mit wenig Vorwärtsbewegung. Die Schultern eilen dem Becken je nach Schrittphase voraus oder fallen zurück. Die Originaldaten bleiben außerhalb des Spiels. Zur Wiederholung die gewünschten BVH-Dateien aus den Ordnern `data/016` und `data/069` als Argumente an `python3 scripts/characters/turn_reference.py` übergeben.

Der [Server](../games/linden/steering.lua) beginnt die Drehung mit begrenzter Beschleunigung. Er erlaubt bis zu 263 Grad/s im Gehen und 339 Grad/s im Sprint. So bleibt ein Wechsel per Tastatur auch bei einer halben Drehung steuerbar. Anders als bei einer geplanten Kurve kann die Figur eine plötzliche Eingabe erst im Moment des Richtungswechsels abbremsen. Für enge Wendungen verkürzt sie den Schritt deshalb sofort. Die [Animation](../games/linden/character/animation/stride.lua) führt die Füße dabei weiter auseinander. Die Standfläche bleibt bis zum Abstoß bestehen, solange das andere Bein noch Platz hat.

[48 Abläufe](../tests/animation_turns.lua) prüfen beide Körperformen und alle sechs Gehstile bei 30, 60 und 144 Bildern/s mit 20 oder 30 Positionsmeldungen pro Sekunde. Gemessen werden die tatsächlichen Fuß- und Kniepositionen nach der Animation, die Beckenhöhe, der Bodenkontakt und die Drehung zwischen zwei Bildern.
