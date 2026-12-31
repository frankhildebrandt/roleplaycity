# Fels, Erde und Kies

Auf Findlingen legt [`coat`](../shaders/materials.glsl) das Material von oben
und von beiden Seiten auf den Stein. Die Flächennormale bestimmt die Anteile
der drei Projektionen. [`triplanar`](../shaders/minerals.glsl) mischt Farbe,
Höhe, Glanz und Verschattung mit denselben Gewichten. Die Steigungen der
Reliefkarte werden in Weltkoordinaten auf die gemeinsame Tangentialebene
projiziert. Eine glatte Karte lässt auch eine schräge Normale unverändert.

## Einbindung im Gelände

`GroundSample groundMaterial(int layer, Face base, vec3 n)` erwartet für
`base` die vorhandene Ebene `level` und für `n` die unveränderte, normierte
Flächennormale. Für die Einbindung im Bodenpaket sichert `openGround`
diese Normale **vor `groundTint`**. Die Ackerfurchen verändern eine Kopie.

```glsl
vec3 terrainNormal = finish.normal;
vec3 rowNormal = terrainNormal;
float green = groundTint(dist, patches, color, rowNormal);
```

Für die Hangneigung zählt `terrainNormal.y`. Jede Schicht verwendet dieselbe
ursprüngliche Normale für die Projektion, auch bei einer Mischung aus
mehreren Materialien.

```glsl
GroundSample surface = groundMaterial(layer, level, terrainNormal);
color *= surface.tone;
finish = surface.finish;
```

Erst nach dem Mischen der Schichten kommt die Furchenwirkung einmal hinzu.
So beeinflussen die Furchen die Beleuchtung, während die Projektionsgewichte
auf dem Hang gleich bleiben.

```glsl
finish.normal = normalize(finish.normal + (rowNormal - terrainNormal));
```

`surface.height` enthält die gemischte Höhe für Übergänge. `surface.finish`
enthält die fertige Normale in Weltkoordinaten, den Glanz und den Anteil
des Umgebungslichts in Vertiefungen. Bei `ROCK`, `SOIL` und `GRAVEL` wirkt
die dreiseitige Projektion. Alle übrigen Schichten behalten ihre bisherige
Ausrichtung. Für einzelne Ebenen wie den Straßenrand liefert `material`
weiterhin ein `Grain` mit zweidimensionaler Steigung.

## Kacheln und Nahbereich

Nur das Auswahlfeld für die beiden Kachelausschnitte liest `tilesFor`
mit fester Mip-Stufe 3 direkt aus den Weltkoordinaten. Die 512 Pixel der
[Rauschkarte](../native/graphics/noise.hpp) ergeben auf dieser Stufe 64
Texel über rund 27 m, also 42 cm je Texel in der Projektion. Damit bleiben
die Ausschnitte auch beim Wechsel des Kameraankers am selben Ort. Die Farb-
und Reliefkarten samt Detailnormalen verwenden weiter `textureGrad` mit
den projizierten Pixelschritten `stepX` und `stepY`.

Projektionen ohne Anteil entfallen. Nur bei mehr als halbem Gewicht darf
eine Projektion den Blick mit `sunk` durch die Höhenkarte verfolgen. Vor
einem Wechsel der führenden Achse oder Kachel klingt der Versatz ab. Eine
gedrehte, fünfmal feinere Abtastung der Reliefkarte ergänzt die Normale und
blendet zwischen 2,5 und 8 m aus. Sie braucht keine weitere Textur.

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
