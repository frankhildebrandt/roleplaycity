# Alltagsbewegungen in Linden

Die Animationen entstehen auf beiden Skeletten aus Gelenkdrehungen. Die
verlinkten Aufnahmen dienten zum Beobachten der Bewegungsabläufe. Das Spiel
enthält daraus weder Bilder noch Ton oder Bewegungsdaten.

Mit **E** wird eine Tür bedient. **F** hebt einen beweglichen Gegenstand auf
oder stellt ihn ab. Mit **U** blickt die Figur im Stand auf das Handgelenk.
Beim Losgehen endet der Blick. Die Geste ist in der Außenansicht und für
andere Spieler sichtbar. In der Ich-Perspektive blendet die Kamera die eigene
Figur aus. Das Zifferblatt des vorhandenen Armbanduhr-Modells bleibt statisch.
Keine dieser Bewegungen öffnet ein Menü.

| `state.activity` | Dauer | Ablauf im Spiel |
|---|---|---|
| 1 links, 2 rechts | 0,90 s | Griff anvisieren, bei 0,30 s erreichen, bis 0,48 s drücken, loslassen und zurückziehen |
| 3 | 1,50 s | In die Hocke gehen, von 0,64 bis 0,80 s zugreifen, mit der Last aufstehen |
| 4 | 1,50 s | Langsamer absenken, von 0,74 bis 0,90 s loslassen, mit freien Händen aufstehen |
| 5 | 1,85 s | Auf das Handgelenk blicken, Ärmel freimachen, Unterarm eindrehen, ab 1,22 s wieder aufblicken |
| 8 | 1,20 s | An die Kante treten, beide Hände auflegen, hochziehen, mit einem Knie voran darübersteigen |

## Klettern

Die Sprungtaste zieht die Figur an allem hoch, was vor ihr steht und 0,6 bis
2,25 m über die Füße reicht. Niedrigere Hindernisse nimmt ein Sprung. Auf
tiefen Flächen bleibt sie stehen, kann dort gehen und weiterspringen. Über
Geländer und schmale Mauern führt der Weg auf die andere Seite, auch von einer
Dachkante in die Tiefe. Türen, höhere Wände und Autos lassen sich nicht
erklettern, ebenso Stellen ohne Platz zum Stehen. Auf den oberen Stockwerken
Lindenholms bleibt das Klettern aus. [Climbing](../games/linden/climbing.lua)
sucht Kante und Ziel auf dem Server, [Footing](../games/linden/footing.lua)
bestimmt, was eine Figur trägt. Die Haltung ist ohne eigene Videoreferenz
entstanden. `./build/roleplaycity check3d climbing` legt eine Bildfolge unter
`build/climbing` ab.

## Steile Hänge und Klippen

Bis 52 Grad Steigung trägt der Boden. Steilere Hänge führen nicht hinauf, egal
wie langsam oder schräg jemand geht. Wer darauf gerät, rutscht mit 3 m/s ab und
kann dort nicht abspringen. Eine Last bleibt liegen. Alle Straßen und Wege
bleiben unter 39 Grad, die steilsten bewachsenen Berghänge enden bei 51 Grad.
Darüber liegen Felseinschnitte an Straßen und die Klippen am Meer, die bei 59
Grad beginnen. Treppen, Kais und Böden gelten nicht als Hang. Stufen ohne
eigenes Hindernis nimmt eine Figur im Freien bis 0,5 m Höhe, darüber hilft nur
Klettern.
[Terrain](../games/linden/island/terrain.lua) kennt die Neigung,
[World](../engine/world/init.lua) hält die Schritte auf und
[Slide](../games/linden/slide.lua) lässt die Figur abrutschen.

## Beobachtungen aus den Aufnahmen

- **Türgriff.** Bei [Erik Mclean](https://www.pexels.com/video/person-opening-a-door-9161794/)
  (1,17–2,90 s) erreicht der Daumen den Griff vor den anderen Fingern.
  Beim [Aufdrücken der Tür](https://www.pexels.com/video/open-open-door-4101574/)
  (0,50–3,00 s) folgt der Arm dem Türblatt. Im Spiel schließt der Daumen zuerst.
  Schulter und Ellbogen schieben die Hand beim Drücken noch etwas nach vorn.
- **Aufheben.** Beim [Greifen eines Pakets](https://www.pexels.com/video/man-picking-up-a-box-to-be-delivered-7835653/)
  (4,40–5,80 s) liegt die geöffnete Hand kurz an, bevor der Arm das Paket
  heranzieht. Beim [Anheben der Hantel](https://www.pexels.com/video/a-man-lifting-a-barbell-5837785/)
  (8,05–8,68 s) beginnt der Hub aus Hüfte und Beinen. Im Spiel greifen beide
  Hände seitlich zu und die Beine beginnen die Streckung vor dem Anziehen der Arme.
- **Abstellen.** Bei der [Paketablage](https://www.pexels.com/video/woman-delivering-parcel-at-the-doorstep-6170051/)
  (4,13–5,63 s) kommt das Paket um 4,97 s zur Ruhe. Die Person bleibt zunächst
  unten und löst die Hände um 5,30 s. Deshalb bleibt die Hüfte im Spiel während
  des Lösens tief und die Rückbewegung dauert kürzer als das Absenken.
- **Uhr.** Bei [Ketut Subiyanto](https://www.pexels.com/video/a-man-waiting-and-looking-at-the-time-5029485/)
  (2,40–5,73 s) senkt sich der Blick und der Arm schafft Platz am Ärmel, bevor
  das Zifferblatt nach innen dreht. Bei [Barbara Olsen](https://www.pexels.com/video/man-checking-the-time-in-his-watch-7868441/)
  (1,33–3,66 s) geht der Blick schon aufwärts, während der Unterarm noch oben
  bleibt. Im Spiel enden Blick und Armbewegung ebenfalls zeitversetzt.

## Anbindung

Pro Figur einmal `Interactions.new(pose, look)` erzeugen. Unmittelbar vor
`motion:apply` mit `interactions:prepare(player, time, motion)` das Tragegewicht
setzen. Nach dem Setzen von `motion.ground` und vor dem Ragdoll
`interactions:apply(player, time, motion, layer)` aufrufen. `state.remaining`
zählt von `Interactions.duration[id]` in Sekunden herunter. Ohne Aktivität
bleibt die Grundpose erhalten.

`Interactions.handle(door)` schätzt die Griffposition der geschlossenen Tür
in Weltkoordinaten. Der Oberkörper richtet sich zu Beginn einmal aus. Die
Armlänge bleibt begrenzt, auch wenn die Spielreichweite größer ist. Trägt
die Figur nur rechts eine Uhr, hebt sie den rechten Arm, sonst den linken.

Beim Aufheben enthält `state.carry` sofort die Objekt-ID, beim Absetzen
entfällt sie sofort. Die Animation steuert den sichtbaren Anteil der Tragepose
über `motion.carry` und gibt ihn am Ende oder bei Abbruch wieder frei.
Die Tiefe der Hocke richtet sich nach der Körpergröße, damit die Hände auf
ebenem Boden in etwa 42 cm Höhe zugreifen. Nach dem Animationsschritt liefert
`motion:grasp()` die Mitte zwischen den Händen und die Ausrichtung der Figur
als `x, y, z, yaw`.
