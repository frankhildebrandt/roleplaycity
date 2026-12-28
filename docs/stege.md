# Hafenstege auf Lindenholm

Öffne mit **Tab** die [Inselkarte](insel.md) und wähle unter **Orte** einen der beiden Häfen.
Du kannst jeden Steg in beiden Richtungen begehen. Auf der Treppe und dem 1,80 m tiefen
Zwischenpodest gelten die normalen Gehtasten. Am anderen Ende führt eine Leiter in den Hof.

## Zwei Rundwege

Am **Südhafen** führt der **Werftlauf** vom Fährkai nach Nordwesten. Östlich vom gelben
Kran des Netzhofs beginnen die Stahlstufen mit gelben Kanten direkt neben der Lagerhalle.
Unter dem Steg laufen zwei Versorgungsrohre zu den Ventilen. Steig am Nordende in den Hof
hinab, geh etwa zehn Meter nach Westen und dann zwischen den Hallen nach Norden zum Kaiweg.

Am **Westhafen** liegt der **Reusenblick** etwa 20 m südwestlich vom Ankunftspunkt am
Fischerweg. Die Holztreppe beginnt neben dem letzten Fischerhaus. Vom überdachten Absatz
mit der Fischfahne siehst du über die Mole. Die Leiter neben dem Rettungsring führt in
den Hof. Geh rund 21 Meter nach Osten und durch die Lücke zwischen den Häusern nach Norden
zurück zum Fischerweg.

| Steg | Treppenfuß X / Z in m | Leiterfuß X / Z in m | Stufen | Sprossen | Deck über Grund |
| --- | --- | --- | --- | --- | --- |
| Werftlauf | 405,8 / 3530,5 | 405,8 / 3501,32 | 2 × 12 | 14 | 3,92 m |
| Reusenblick | −3596,4 / −680,1 | −3596,4 / −655,32 | 2 × 10 | 12 | 3,36 m |

## Leitern benutzen

- Stell dich mit freien Händen mittig vor die Leiter oder oben zwischen die farbigen
  Griffe. Drücke **E**, um die Leiter zu greifen. Beim Übersteigen kehrt **E** die Bewegung um.
- Halte **W** zum Klettern nach oben und **S** nach unten. Lass die Taste los, um dich
  festzuhalten. Die Blickrichtung ist frei. Mit **C** wechselst du die Perspektive.
- Am Ende steigst du automatisch ab. Mit **E** auf der Leiter kletterst du selbstständig
  zum näheren Ende. Ein weiterer Druck auf **E** hält dich wieder an.
- Pro Leiter kann eine Person klettern. Lass Platz zum Aussteigen. Ist der Weg versperrt,
  bleibst du an der Leiter und kannst umkehren oder es erneut versuchen.

Die Wegweiser stehen an den Treppen. Im Spiel erscheint keine zusätzliche Tastenanzeige.

## Einbau und Spielstand

Der [Bauplan](../games/linden/walkways/plan.lua) enthält Lage und Maße.
Die [Bauteile](../games/linden/walkways/structure.lua) liefern sowohl die
[Kollisionskörper](../games/linden/walkways/solids.lua) als auch die
[Geometrie](../games/linden/walkways/draw.lua). Benachbarte Kacheln teilen sich die
Kollision. Nur die Kachel in der Mitte zeichnet den Steg, sein Schild und die Leuchten.

[Levels](../games/linden/levels.lua) schaltet auf dem flachen Vorplatz in Ebene 3.
Der Laufweg schneidet jede 30 cm tiefe Stufe in der Mitte. Die
[Fußplatzierung](../games/linden/walkways/treads.lua) legt die Schuhe für die Beinbewegung
auf die einzelnen Stufen. Die normale Gangsteuerung behält ihre durchgehenden Zielpunkte.
Wer unter dem Steg hindurchgeht, bleibt am Boden.

Der [Server](../games/linden/walkways/ladder.lua) prüft beide Zugänge, den gemeinsamen
Überstieg und jede Höhenänderung. Auf der Leiter gilt Ebene 0 mit der Höhe in `lift`.
[Posture](../games/linden/posture.lua) überträgt die Leiternummer `climb` in den beiden
oberen Bits des Gestenfelds und den Übergang `grip` in Hundertsteln. Das Aussehen und
die Daten für gewöhnliche Bewegungen behalten ihre bisherige Kodierung. Beide Seiten
brauchen dieselbe Zuordnung der Leiternummern zu den Standorten.

Die [Kletterpose](../games/linden/walkways/pose.lua) folgt der geglätteten Höhe.
Hände und Füße wechseln an den 28 cm auseinanderliegenden Sprossen. Oben gleiten die
Hände auf die verlängerten Holme. Die [Kamera](../games/linden/walkways/camera.lua)
dreht beim Überstieg mit und berücksichtigt eigene Mausbewegungen.

Beim Speichern gilt der nähere Ausstieg als Standpunkt. Beim erneuten Anmelden prüft
das Spiel den Platz und sucht bei Bedarf in der Nähe. Eine erfolgreiche Schnellreise
beendet das Klettern. Ein ungültiges Ziel lässt die aktuelle Position unverändert.

## Offline prüfen

```sh
./build-public/roleplaycity test stege
./build-public/roleplaycity test motion
./build-public/roleplaycity test lookout
./build-public/roleplaycity test polizei
./build-public/roleplaycity check3d stege build/stege
```

[Die Simulation](../tests/stege.lua) geht von beiden Ankünften bis zur Straße und wieder
zurück. Ein zweiter Spieler empfängt die Zustände im Speicher. Die Tests messen auch die
Kontakte am Skelett, unterbrechen das Klettern, versperren Ausstiege und laden Spielstände
neu. [Die Grafikprobe](../tests/stege_graphics.lua) rendert beide Häfen in einem unsichtbaren
Fenster, prüft die Sicht auf die Figur mit Vergleichsbildern und schreibt die Ansichten als PNG.
Dafür sind weder eine Netzverbindung noch ein Audiogerät nötig.
