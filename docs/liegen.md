# Hinlegen in Lindenholm

Geh in der [Klinik](krankenhaus.md) an ein Patientenbett oder die Untersuchungsliege.
Im [Motel](motel.md) kannst du auf beiden Etagen alle 28 Einzel- und Doppelbetten benutzen.
Stell dich seitlich oder ans Fußende und drück **E**. Das hintere Einzelbett erreichst du
vom Gang zwischen den Betten aus. Deine Figur stützt sich ab, schwingt die Beine auf
die Matratze und legt den Kopf ab. Die Kleidung bleibt unverändert.

Draußen geht das auch: An den [South Sands](klint-orte.md#am-wasser-und-in-den-vierteln)
in The Breakers stehen zwölf Strandliegen mit Blick aufs Meer. Im [Saltlight](klint-orte.md#am-wasser-und-in-den-vierteln)
liegst du an den Becken, in den Cabanas und am Strand.

Am Doppelbett bestimmt die Seite, von der du kommst, das Kopfkissen. Das ganze Bett
ist für eine Person reserviert. Eine Wand oder ein Sichtschutz zwischen dir und dem
Bett verhindert die Benutzung. Leg vorher getragene Gegenstände ab und steck das
Telefon oder Tablet weg.

Im Liegen wechselst du mit der **Leertaste** die [Haltung](#haltungen-im-liegen).

Drück erneut **E**, um aufzustehen. Ist dein vorheriger Platz besetzt, sucht das Spiel
einen freien Platz an den Seiten oder am Fußende. Sind alle Ausgänge blockiert, bleibst
du liegen und kannst es später erneut versuchen.

Beim Verlassen des Servers wird dein Bett frei. Beim nächsten Anmelden stehst du
wieder neben dem Bett. Ist der gespeicherte Platz besetzt, sucht das Spiel in
der Nähe nach einem freien Punkt.

## Haltungen im Liegen

Die **Leertaste** oder **A** am Controller nimmt die nächste Haltung, mit der **Umschalttaste**
oder **RT** die vorige. Unter **J** und **Haltung** stehen alle zur Auswahl. Was das Bett
nicht trägt, ist blass und nennt den Grund. **E** und **X** helfen aus jeder Haltung auf.
Auf einer [Trage](erste-hilfe.md#trage) gibt es nur die Rückenlage.

| ID | Haltung | Braucht | Sonst |
| --- | --- | --- | --- |
| 33 | Hände hinter dem Kopf | nichts | |
| 34, 35 | Auf der linken oder rechten Seite | flaches Kopfteil | normal |
| 36 | Auf dem Bauch | flaches Kopfteil, Hose | 34 |
| 37 | Eingerollt | flaches Kopfteil, breite Matratze, Hose | 34 |
| 38 | Auf den Ellbogen gestützt | flaches Kopfteil | 34 |
| 39 | Am Kopfende angelehnt | Kopfende | 33 |
| 40 | Ein Bein angestellt | Hose | 33 |

Auf der Untersuchungsliege, der Strandliege und der Sonnenliege bleiben damit nur 33 und 40. Mit Telefon oder Tablet in der
Hand liegt die Figur auf der Seite, statt sich auf den Bauch zu drehen oder einzurollen.

Der [Katalog](../games/linden/postures/catalog.lua) und die [Ziele](../games/linden/character/animation/settled/beds.lua)
sind Daten, die Überblendung teilen sie mit den [Haltungen im Sitzen](emotes.md#haltungen-im-sitzen).
Ein neues Bett braucht in den Auflagepunkten `rest` für den Abstand zum Kopfende und
`cushion` für die Höhe des Kissens über der Decke, auch wenn das Kissen ein eigenes Möbel
ist. Alle Betten eines Modells brauchen deshalb dieselbe Anordnung der Kissen. Ohne `rest`
ist „Am Kopfende“ gesperrt. `postures_lying` prüft mit kleinen und großen Figuren, dass der
Kopf in jeder Haltung auf dem Kissen liegt.

## Wie die Bewegung entsteht

Die Betten erhalten ihre IDs in der Reihenfolge der Möbel im Bauplan. Die [Auflagepunkte](../games/linden/rest/beds.lua)
geben die Höhe über dem Modellursprung und den Abstand von der Bettmitte bis zur
Kopfauflage an. Die Untersuchungsliege und die [Strandliege](../examples/klint_strand/README.md)
tragen den Oberkörper auf ihrer geneigten Lehne. Wer einen längeren Rumpf hat, lehnt flacher an. Bei den Motelbetten erhöhen die Kissen den Rücken und der Bettläufer die
Fersen. Die [Gelenkbewegungen](../games/linden/rest/posture.lua) überlagern die
normale Atmung und Mimik beider Skelette.

Die folgenden Aufnahmen dienten als Bewegungsreferenz. Im Spiel werden daraus keine
Bilder, Töne oder Animationsdaten verwendet.

- Beim [Hinlegen](https://mixkit.co/free-stock-video/young-man-lays-on-a-bed-with-a-strong-stomach-25596/)
  trägt der Arm ab etwa 8,6 s Gewicht. Zwischen 9,1 und 9,5 s beugt sich der Ellbogen,
  der Kopf sinkt zuletzt ab. Im Spiel gibt der Stützarm beim Zurücklehnen nach.
- In der [Ruheposition](https://mixkit.co/free-stock-video/boy-puts-his-cell-phone-aside-so-he-can-go-31412/)
  sind in den ersten drei Sekunden Brust und Kopf erhöht. Beim Drehen ab 7,5 s
  folgt der Kopf dem Oberkörper. Die Liegepose übernimmt die gestaffelte Bewegung.
- Beim [Aufrichten an der Bettkante](https://mixkit.co/free-stock-video/girl-stretching-on-the-edge-of-her-bed-after-waking-31400/)
  senken sich ab etwa 2,1 s die Arme. Im Spiel kommen die Hände vor dem Aufstehen
  wieder an die Kante.
- Beim [Drehen von der Seite auf den Rücken](https://mixkit.co/free-stock-video/man-lying-down-moving-a-lot-because-of-not-being-31414/)
  geht zwischen 7,6 und 8,7 s die Schulter voraus, der Arm kommt zuletzt. So rollt auch
  die Figur zwischen den Haltungen.
- In [Seitenlage](https://mixkit.co/free-stock-video/girl-asleep-on-a-sofa-33455/) liegen die
  Hände vor dem Gesicht unter der Wange, die Knie sind leicht gebeugt.
- [Auf dem Bauch](https://mixkit.co/free-stock-video/young-woman-with-insomnia-on-her-laptop-in-her-bed-51392/)
  umfassen die Arme das Kissen, der Kopf liegt zur Seite gedreht.
