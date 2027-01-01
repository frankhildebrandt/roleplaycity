# Hinlegen in Lindenholm

Geh in der [Klinik](krankenhaus.md) an ein Patientenbett oder die Untersuchungsliege.
Im [Motel](motel.md) kannst du auf beiden Etagen alle 28 Einzel- und Doppelbetten benutzen.
Stell dich seitlich oder ans Fußende und drück **E**. Das hintere Einzelbett erreichst du
vom Gang zwischen den Betten aus. Deine Figur stützt sich ab, schwingt die Beine auf
die Matratze und legt den Kopf ab. Die Kleidung bleibt unverändert.

Draußen geht das auch: An den [South Sands](klint-orte.md#am-wasser-und-in-den-vierteln)
in The Breakers stehen zwölf Strandliegen mit Blick aufs Meer.

Am Doppelbett bestimmt die Seite, von der du kommst, das Kopfkissen. Das ganze Bett
ist für eine Person reserviert. Eine Wand oder ein Sichtschutz zwischen dir und dem
Bett verhindert die Benutzung. Leg vorher getragene Gegenstände ab und steck das
Telefon oder Tablet weg.

Drück erneut **E**, um aufzustehen. Ist dein vorheriger Platz besetzt, sucht das Spiel
einen freien Platz an den Seiten oder am Fußende. Sind alle Ausgänge blockiert, bleibst
du liegen und kannst es später erneut versuchen.

Beim Verlassen des Servers wird dein Bett frei. Beim nächsten Anmelden stehst du
wieder neben dem Bett. Ist der gespeicherte Platz besetzt, sucht das Spiel in
der Nähe nach einem freien Punkt.

## Wie die Bewegung entsteht

Die Betten erhalten ihre IDs in der Reihenfolge der Möbel im Bauplan. Die [Auflagepunkte](../games/linden/rest/beds.lua)
geben die Höhe über dem Modellursprung und den Abstand von der Bettmitte bis zur
Kopfauflage an. Die Untersuchungsliege und die [Strandliege](../examples/klint_strand/README.md)
tragen den Oberkörper auf ihrer geneigten Lehne. Bei den Motelbetten erhöhen die Kissen den Rücken und der Bettläufer die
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
