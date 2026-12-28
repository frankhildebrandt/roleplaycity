# Referenzen für das Warten im Stand

Jeder der sechs [Gehstile](charaktere.md#animation-in-lua) hat eine eigene Art zu warten. Aufgezeichnete Menschen geben vor, was beim Warten passiert, wie lange es dauert und wie weit es ausschlägt. Die Bewegung entsteht aus den Gelenken der eigenen Figuren. Das Repository enthält keine Aufnahmen, keine Bilder daraus und keine übernommenen Kurven.

## Quellen und Lizenzen

Die Messwerte stammen aus der [CMU Graphics Lab Motion Capture Database](http://mocap.cs.cmu.edu). Bedingungen, Danksagung, BVH-Umwandlung und Stand des Spiegels stehen bei den [Gangreferenzen](gangreferenzen.md#quellen-und-lizenzen).

> The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217.

Die Videos sind kostenlose Clips von Mixkit. Sie dienten nur zum Hinsehen und sind nicht Teil des Projekts.

## Ausgewertete Aufnahmen

[idle_reference.py](../scripts/characters/idle_reference.py) misst nur die Momente, in denen beide Füße stehen. Alle Werte sind Mediane, die Hüfte zeigt den Bereich vom 5. bis zum 95. Perzentil.

| Aufnahme | Dauer | Fußabstand | Hüfte zur Seite | Ellbogen links, rechts | Handgelenk neben der Hüfte |
| --- | --- | --- | --- | --- | --- |
| 137_28 „Normal Wait“ | 31 s | 24 cm | −18 bis 11 cm | 28°, 37° | 17, 16 cm |
| 137_19 „Gangly Teen Wait“ | 44 s | 17 cm | −9 bis 7 cm | 25°, 33° | 16, 15 cm |
| 137_23 „Graceful Lady Wait“ | 38 s | 11 cm | −10 bis 8 cm | 80°, 93° | 12, 5 cm |
| 137_41 „Strong Man Wait“ | 43 s | 30 cm | −8 bis 8 cm | 44°, 38° | 22, 22 cm |
| 40_10, 40_11 Warten auf den Bus | 52 s, 50 s | 16, 12 cm | −10 bis 12 cm | 70°, 73° und 51°, 40° | 15, 14 cm und 16, 14 cm |
| 140_06 „Idle“ | 30 s | 39 cm | −6 bis 9 cm | 57°, 61° | 14, 13 cm |

```sh
python3 -I scripts/characters/idle_reference.py ORDNER 137_28 137_19 137_23 137_41 40_10 40_11 140_06
```

Das Skript braucht NumPy. Die Aufnahmen bleiben außerhalb des Repositorys.

## Was davon im Spiel steckt

- Ein Beinwechsel dauert in den Aufnahmen meist zwischen 0,3 und 1,1 Sekunden. Wechsel mit einem Schritt sind darin enthalten. Im Spiel sind es 0,9 bis 1,4 Sekunden, weil die Füße stehen bleiben und die Hüfte weicher ankommen soll.
- In 137_23 bleiben die Unterarme fast rechtwinklig gebeugt vor der Taille. Daraus wurde der Unterarm vor dem Körper bei **Elegant**.
- In 137_41 stehen die Füße breit, das Bein wechselt selten, aber deutlich. **Wuchtig** pendelt langsam und weit zwischen beiden Beinen.
- Beim Warten auf den Bus liegt mit gebeugtem Ellbogen immer wieder eine Hand auf Hüfthöhe, jeweils 1 bis 7 Sekunden lang. In 40_10 geht die rechte Hand außerdem gut eine Sekunde zum Kopf. Daraus wurden die Griffe bei **Zielstrebig** und **Lässig**.
- Die Personen spielen das Warten sichtbar aus. Im Spiel pendelt die Hüfte deshalb nur bis zu 5 cm zu jeder Seite.

| Stil | Beinwechsel im Mittel | Eigene Merkmale |
| --- | --- | --- |
| Natürlich | alle 9 s | ruhiger Wechsel, legt die Hände vor dem Körper ineinander |
| Lässig | alle 13 s | hängt lange auf einem Bein, blickt nach unten, reibt sich den Nacken |
| Zielstrebig | alle 8 s | steht auf beiden Beinen, schaut sich um, tippt mit dem Fuß, Hände in den Hüften |
| Elegant | alle 12 s | ein Bein gestreckt, die andere Ferse gehoben, Unterarm vor der Taille |
| Federnd | alle 4,5 s | wechselt oft, wippt auf den Ballen, blickt lebhaft umher |
| Wuchtig | alle 10 s | wiegt sich weit, atmet tief, lockert die Schultern |

## Videos

| Clip | Beobachtung | Grenze |
| --- | --- | --- |
| [Warten am Aufzug](https://mixkit.co/free-stock-video/waiting-for-an-elevator-22134/) | Die Hände liegen tief vor dem Körper ineinander, der Blick geht kurz nach oben zur Anzeige. | Die Kamera schwenkt, die Person ist teilweise außerhalb des Bildes. |
| [Warten auf den Bus](https://mixkit.co/free-stock-video/bored-young-woman-with-red-hair-waiting-for-a-bus-47987/) | Etwa zwei Sekunden Blick nach unten, dann hebt sich der Kopf in 0,5 bis 1 Sekunde und sinkt über drei Sekunden wieder. | nur der Oberkörper |
| [Warten auf den Flug](https://mixkit.co/free-stock-video/passenger-waiting-for-a-flight-22598/) | Ein Bein trägt, das andere Knie ist locker. Die Haltung bleibt 17 Sekunden fast unverändert. | von hinten, Arme verschränkt |
| [Mann vor einem Gebäude](https://mixkit.co/free-stock-video/man-standing-outside-abandoned-building-407/) | Hände vor der Brust, eine Hand am Kinn, dazwischen Gewichtswechsel. | gestellte Szene |
| [Warten auf jemanden](https://mixkit.co/free-stock-video/asian-woman-waiting-for-someone-47971/) | Der Kopf dreht von der Seite nach vorn, danach folgt ein kurzer Blick nach unten. | nur der Oberkörper |
| [Füße beim Warten](https://mixkit.co/free-stock-video/feet-with-baseball-bat-waiting-17491/) | Die Fußspitze tippt, die Ferse bleibt am Boden. | dunkel, vermutlich verlangsamt |

## Grenzen

- Ein Video, das alltägliches Stehen von vorn und vom Kopf bis zu den Füßen zeigt, fehlt. Dafür stehen die CMU-Aufnahmen.
- Die sechs Arten zu warten sind gestaltet. Die Messwerte geben nur den Rahmen vor.
- Figuren treten beim Warten nicht um. In den Aufnahmen kommt das häufig vor.
- Der Ablauf hängt an der Figur und an der lokalen Uhr. Zwei Mitspieler sehen bei derselben Figur denselben Stil, aber nicht im selben Moment dieselbe Geste.
- Im Kürbiskostüm und unter dem Faltencape bleiben die Hände vom Körper weg. Solche Figuren lockern stattdessen die Schultern.
- Weite Ärmel und lange Haare berechnen keine Berührung mit den Armen. Einzelne Falten können sich überschneiden.
