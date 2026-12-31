# Tätowierungen rund um Arm, Bein und Rumpf

Für die sechs Borten aus dem [Atelier](tattoo-atelier.md), die zehn [Endlosbänder aus Abgrund](tattoo-abgrund.md) und die acht Reife der [Kupferstille](tattoo-kupferstille.md) stehen zwei Platzierungen zur Wahl. Als Einzelmotiv erscheint die gesamte quadratische Zeichnung. Im Rundummodus schließt sie sich auf der Haut. Bei 0° liegt die Motivmitte am Klick, bei 90° verschiebt sie sich um ein Viertel des Umfangs. Der Winkel kippt das Band dabei nicht.

## Freie Schichten

Der [native Decoder](../native/graphics/ink_layer.hpp) liest weiterhin 14 Zeichen pro Schicht. Die Tabelle zählt die Zeichen ab null. Ein Paar bedeutet `64 * n[i] + n[i + 1]` und die Division ganzer Zahlen rundet ab.

| Stelle | Bedeutung |
| --- | --- |
| 0–1 | Platz im Block `1 + n[0] + 64 * (n[1] / 12)` von 1 bis 320, Tinte `n[1] % 12` von 1 bis 10 |
| 2–3 | Seitenlänge in Millimetern von 12 bis 350 für die Nummern 1–164 und von 12 bis 1.000 für 165–380 |
| 4–5 | `1024 * Block + Winkel` mit 0–359° als Einzelmotiv, zusätzlich `+ 512` für ein umlaufendes Band. Die Katalognummer ist `320 * Block + Platz` |
| 6 | `Körper + 3 * ((100 - Stärke) / 5)` mit Körper 1 oder 2 und Stärke von 5 bis 100 Prozent in Fünferschritten |
| 7–9 | Bisherige Dreiecksnummer mit der höchstwertigen Stelle zuerst |
| 10–13 | Zwei Paare für die baryzentrischen Gewichte in 4.095 Schritten, zusammen höchstens 4.095 |

Nur die Nummern 65, 69, 122, 127, 131, 132, 235–244 und 341–348 erlauben den Rundummodus. Codes der Nummern 1–320 tragen den Block 0 und bleiben Zeichen für Zeichen gleich. Ein älterer Stand lehnt höhere Blöcke als ungültig ab, deshalb brauchen Server und Client denselben Katalog. Vier Blöcke passen in das Winkelpaar, also bis zu 1.280 Nummern.

Die Werte 1 und 2 an Stelle 6 bleiben bei voller Stärke erhalten. Die Stärke skaliert die vormultiplizierten Farbkanäle und den Alphawert gemeinsam. Zwei übereinanderliegende Schichten mit je 50 Prozent lassen bei deckender Ausgangstinte rund ein Viertel der Haut durch.

## Verlauf auf der Haut

Die [Querschnitte](../native/graphics/ink_section.hpp) messen die Haut in der Bindepose alle zehn Millimeter entlang der Gelenke. Die [Abwicklung](../native/graphics/ink_wrap.hpp) folgt der Beugung von Ellenbogen und Knie. Pro Querschnitt bestimmen die Längen der geschnittenen Dreiecke die Verteilung der Tinte. Dadurch schließen die Enden auch dort, wo die Haut auf zwei getrennten oder gespiegelten Texturflächen liegt.

Die Anzahl ganzer Wiederholungen entspricht dem Umfang am Klick geteilt durch `Größe × 224 / 256`, auf die nächste ganze Zahl gerundet und mindestens eins. Eine Wiederholung nutzt die Spalten 16 bis 239 einschließlich. Die vertikale Skalierung bleibt bei allen 256 Zeilen der Zeichnung. In den Zellen der Kupferstille mit 512 Pixeln verdoppeln sich alle diese Werte. An den Grenzen des geschlossenen Bereichs endet das Band. Auf offenen Flächen wie der Schulter, im Gesicht oder auf den Fingern greift der gewöhnliche Stempel. Veränderungen der Körperform dehnen die Tätowierung mit der Haut.

Der [Bildspeicher](../native/graphics/ink_sheet.hpp) lädt jedes Motivblatt beim ersten Gebrauch. Die [acht oder bei der Kupferstille neun Filterstufen](../native/graphics/ink_art.hpp) entstehen einzeln je verwendetem Motiv und Platzierungsart. Im Bandmodus greift die horizontale Filterung auf die jeweils andere Seite der 224 Nutzpixel zu. Der [zweipixelige Überstand](../native/graphics/ink_gutter.hpp) belegt bei Einzelmotiven und Bändern ausschließlich freie Texel der Hauttextur. Damit bleibt die Stärke auch direkt an der Naht erhalten.

## Prüfen

Die Skripte verwenden die Raylib-Abhängigkeit aus dem Build-Verzeichnis. Für einen abweichenden Pfad lässt sich `RPC_BUILD_DIR` setzen.

```sh
sh tests/ink_wrap.sh
sh tests/tattoo_uv.sh
sh tests/ink_wrap.sh --views
```

Der [native Test](../tests/ink_wrap.cpp) arbeitet ohne Fenster. Er prüft alle Motivblätter, die Filterstufen, alle Deckkraftwerte, das gleichzeitige Laden und die Rückkehr zum Einzelmotiv. Je 360 Strahlen schneiden die tatsächlichen Hautdreiecke beider Körper. Die Messung der gefilterten Hautfarbe untersucht unter anderem die Spitzenborte, die Anzahl pinker Sonnen der Nachtbrücke, ihre Drehung und die Transparenz an der Naht.

Der zusätzliche [Grafiktest](../tests/ink_wrap_views.cpp) braucht einen Grafikkontext. Er erzeugt `build-next-ink-wrap/ansichten.png` mit fünf Bändern aus je sechs Richtungen und einer Reihe mit sechs Deckkraftwerten. Er verwendet die echten Hautdreiecke, eine einheitliche Hautfarbe und die trilineare Filterung des Raylib-Adapters. Kleidung, Bewegung und die Bedienung im Studio werden separat im Spiel geprüft.
