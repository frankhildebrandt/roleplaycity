# Fels, Erde und Kies

Auf Findlingen legt [`coat`](../shaders/materials.glsl) das Material von oben
und von beiden Seiten auf den Stein. Die Flächennormale bestimmt die Anteile
der drei Projektionen. [`triplanar`](../shaders/minerals.glsl) mischt Farbe,
Höhe, Glanz und Verschattung mit denselben Gewichten. Die Steigungen der
Reliefkarte werden in Weltkoordinaten auf die gemeinsame Tangentialebene
projiziert. Eine glatte Karte lässt auch eine schräge Normale unverändert.

## Einbindung im Gelände

[`openGround`](../shaders/landscape.glsl) merkt sich vor `groundTint` die
Geländefarbe und die normierte Flächennormale. Deren Y-Komponente bestimmt
die Hangneigung. Für jede Schicht ruft
[`groundSample`](../shaders/ground_mix.glsl) die Funktion
`groundMaterial(layer, level, finish.normal)` mit derselben ursprünglichen
Normalen auf. Bei Fels, Erde und Kies mischt sie bis zu drei Projektionen.
Auf ebenem Grund genügt die Ansicht von oben.

Erst nach der Tönung der Schicht multipliziert `surface.tone` die Grundfarbe.
`surface.finish` liefert die fertige Normale in Weltkoordinaten, Glanz und
Umgebungslicht in den Vertiefungen. `surface.height` gewichtet die Schicht
im [Bodenübergang](bodenmischung.md). Gras bleibt matt. Die Ackerfurchen
neigen die gemischte Normale erst zum Schluss. Am Straßenrand liest
`looseStones` den Kies auf einer einzigen Ebene mit `material`.

## Kacheln und Nahbereich

Nur das Auswahlfeld für die beiden Kachelausschnitte liest `tilesFor`
mit fester Mip-Stufe 3 direkt aus den Weltkoordinaten. Die 512 Pixel der
[Rauschkarte](../native/graphics/noise.hpp) ergeben auf dieser Stufe 64
Texel über rund 27 m, also 42 cm je Texel in der Projektion. Damit bleiben
die Ausschnitte auch beim Wechsel des Kameraankers am selben Ort. Die Farb-
und Reliefkarten samt Detailnormalen verwenden weiter `textureGrad` mit
den projizierten Pixelschritten `stepX` und `stepY`.

Projektionen ohne Anteil entfallen. Eine gedrehte, fünfmal feinere Abtastung
der Reliefkarte ergänzt die Normale und blendet zwischen 2,5 und 8 m aus.
Sie braucht keine weitere Textur.

## Aufwand der Parallaxe

`reliefWeights` bestimmt vor dem ersten Zugriff auf die Höhenkarte die
Anteile von Erde, Kies, Fels und Straßenschotter. Nur eine Schicht mit mehr
als der Hälfte des mineralischen Anteils darf den Blick mit `sunk` verfolgen.
In dieser Schicht muss auch eine Projektion mehr als die Hälfte beitragen.
Vor einem Wechsel von Schicht, Achse oder Kachel klingt der Versatz weich ab.
Zwischen 6 und 12 m läuft er ganz aus. Das begrenzt die Suche auf höchstens
einen Strahl pro Bildpunkt. Die anderen Schichten liefern weiter ihre Höhe,
Farbe und Oberflächeneigenschaften.

Eine CPU-Probe zählte die Starts der Höhensuche für 256 × 256 Punkte auf
einer ebenen Fläche von 32 × 32 m um den Weltursprung. Von links nach rechts
lief die Farbe von `0xafae58` bis `0x88887c`, der Abstand zur Straße von
−0,2 bis 1,8 m. Die Straße hatte den Stil 0, der Boden war trocken, der
Blickversatz betrug `(2, −2, 1)` m. Die Probe nutzte die
[Rauschkarte](../native/graphics/noise.cpp) des Spiels. Die eigentlichen
Materialhöhen gehen erst nach dem Start in die Suche ein.

Ohne Begrenzung auf die vorherrschende Schicht starteten 101.688 Suchen,
davon bis zu vier am selben Punkt. Mit der Begrenzung waren es 59.865,
höchstens eine je Punkt. Auf reinem Acker blieben es 65.534, unter deckendem
Asphalt null. Die Zählung sagt nichts über die Bildzeit auf einer GPU aus.

## Wiederholungen prüfen

Eine isolierte Metal-Probe auf dem M5 Pro nutzte die Materialrezepte mit
512 Pixeln Kantenlänge. Die horizontale Testfläche lag um den Weltursprung
und zeigte acht mal vier Kacheln auf 512 × 256 Pixeln bei abgeschalteter
Parallaxe. Gemessen wurde die Korrelation von `tone.r` mit demselben Kanal
64 Pixel weiter rechts, also genau eine Kachel entfernt. Bei einfacher
Wiederholung betrug sie 1,00. Mit den versetzten Ausschnitten lag sie für
Fels bei 0,15, für Erde bei 0,24 und für Kies bei 0,32.

Für die Kameraprobe lagen je 65.536 feste Weltpunkte auf einer Ebene,
einem 75,5° steilen Hang und einer senkrechten Wand. Die Referenz aus 2 m
wurde mit 8, 24, 48, 96, 192, 384 und 768 m Abstand verglichen. Bei 48 m
wurde zusätzlich ein Pixelschritt auf das Vier-, Acht- und Sechzehnfache
gestreckt. Mit der vorherigen Auswahl über `noiseOn` wechselte die dominante
Kachel in 176.726 von 1.966.080 Vergleichen. Mit fester Mip-Stufe blieben
beide Kachelversätze und das Mischgewicht in allen Vergleichen identisch.
