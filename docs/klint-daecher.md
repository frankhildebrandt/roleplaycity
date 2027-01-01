# Dächer

Klint wird oft aus der Höhe gesehen. Jedes Viertel hat deshalb einen eigenen Ton von oben: Silberanstrich und
Wäsche in Slate Row, Kies und Ballplätze in Ashbank, Atelierfenster und Wassertanks in Press Lane und Spindle Yard,
Sheddächer in Cinder Works, rostige Bahnen an den Kais, Platten und Beete in Gilt Terrace, heller Kies und
Dachbegrünung in The Breakers. Zwei von fünf Dächern bleiben ruhig.

## Aufbau

| Teil | Ort |
| --- | --- |
| Bausatz für alle Orte: Beläge, Aufbauten, Technik, Glas, Leben auf dem Dach | [`scenery/rooftops`](../games/linden/scenery/rooftops) |
| Auswahl je Viertel und Nutzung | [`klint/rooftops/programmes.lua`](../games/linden/klint/rooftops/programmes.lua) |
| Anschluss an Altstadt, Türme, Terrassen, The Breakers und Hallen | [`klint/rooftops`](../games/linden/klint/rooftops) |

`Rooftops.plan` verteilt die Stücke auf einem rechteckigen Feld. Kein Stück ragt über das Feld oder in ein anderes, und
was schon auf dem Dach steht, kommt als gesperrtes Rechteck dazu. Der Seed des Hauses legt alles fest. Alle Stufen und
alle Mitspieler sehen dasselbe Dach. Große Formen und Farben bleiben bis zum Horizont, Gitter, Fugen und Sprossen
gibt es nur in der Nähe.

Für ein neues Dach reicht ein Aufruf von [`klint/rooftops`](../games/linden/klint/rooftops/init.lua) mit Feld, Höhe,
Stil und Seed. Lindenholm braucht nur ein eigenes Programm.

## Begehbare Dächer

Auf den 23 gemeinsamen Dachterrassen liest
[`solids.lua`](../games/linden/scenery/rooftops/solids.lua) die Kollision aus denselben Zeichenbefehlen wie das Bild.
Zwischen zwei Stücken bleiben mindestens 80 Zentimeter Weg, Treppenhaus und Tür bleiben frei.

## Prüfen

```sh
build/roleplaycity test klint_roofs
build/roleplaycity check3d klint_roofs build/daecher 14,19,22 slate-row,nachbar
build/roleplaycity check3d klint_roofs_cost
```

Der erste Befehl prüft Ränder, Abstände und Kollision, der zweite fotografiert die Viertel aus 25, 45 und 80 Metern
und vom Nachbardach, der dritte zählt die Dreiecke je Viertel und Stufe.
