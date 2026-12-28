# Referenzen für Gehen und Laufen

Die Bewegungen entstehen aus den [Schrittwerten](../games/linden/character/animation/tempo.lua) der eigenen Figuren. Gemessene Menschen geben vor, wie groß jede Bewegung ist und wann sie im Schritt ihren höchsten Wert erreicht. Das Repository enthält keine Aufnahmen und keine übernommenen Kurven, sondern nur Mittelwerte aus eigener Auswertung.

## Quellen und Lizenzen

| Quelle | Verwendet für | Bedingungen |
| --- | --- | --- |
| [CMU Graphics Lab Motion Capture Database](http://mocap.cs.cmu.edu) | Becken, Rumpf, Schultern, Arme | „This dataset of motions is free for all uses.“ Produkte mit den Daten dürfen verkauft werden, die Daten selbst nicht, auch nicht umgewandelt ([Startseite, Webarchiv](https://web.archive.org/web/2024/http://mocap.cs.cmu.edu/)). |
| Fukuchi, Fukuchi, Duarte: [Gehen](https://doi.org/10.6084/m9.figshare.5722711), [Aufsatz](https://doi.org/10.7717/peerj.4640) | Hüfte, Knie und Sohle bei 1,6 m/s | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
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
| [Weg im Park](https://mixkit.co/free-stock-video/man-walking-and-running-through-a-park-path-28879/), [Mann in Sportkleidung](https://mixkit.co/free-stock-video/man-in-sportswear-walking-through-a-park-32614/) | kaum Einzelheiten | Figur sehr klein bzw. Hände in den Taschen |

Die Videos dienten nur zum Hinsehen. Sie sind nicht Teil des Projekts.

## Grenzen

- Eine Seitenansicht des ganzen Körpers beim alltäglichen Gehen fehlt als Video. Dafür stehen die CMU-Messungen.
- Oberhalb von 4,5 m/s gibt es keine Messwerte. Rennen und Sprinten setzen den Verlauf fort.
- Die sechs Gehstile sind gestaltet. Für sie gibt es keine Messreihe.
- Auf Treppen folgen die Füße der Schräge und nicht den einzelnen Stufen.
