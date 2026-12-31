# Fels, Erde und Kies

Auf Findlingen legt [`coat`](../shaders/materials.glsl) das Material von oben
und von beiden Seiten auf den Stein. Die Flächennormale bestimmt die Anteile
der drei Projektionen. [`triplanar`](../shaders/minerals.glsl) mischt Farbe,
Höhe, Glanz und Verschattung mit denselben Gewichten. Die Steigungen der
Reliefkarte werden in Weltkoordinaten auf die gemeinsame Tangentialebene
projiziert.
Eine glatte Karte lässt dadurch auch eine schräge Normale unverändert.

## Einbindung im Gelände

`GroundSample groundMaterial(int layer, Face base, vec3 n)` erwartet für
`base` die vorhandene Ebene `level` und für `n` die normierte Flächennormale
vor dem Auftragen des Materials. Der folgende Aufruf ersetzt in
[`openGround`](../shaders/landscape.glsl) nach der Schichtwahl das bisherige
`apply(material(...), ...)`.

```glsl
GroundSample surface = groundMaterial(layer, level, finish.normal);
color *= surface.tone;
finish = surface.finish;
```

`surface.height` enthält die gemischte Höhe für Übergänge. `surface.finish`
enthält die fertige Normale in Weltkoordinaten, den Glanz und den Anteil
des Umgebungslichts in Vertiefungen. Bei `ROCK`, `SOIL` und `GRAVEL` wirkt
die dreiseitige Projektion. Alle übrigen Schichten behalten ihre bisherige
Ausrichtung. Für einzelne Ebenen wie den Straßenrand liefert `material`
weiterhin ein `Grain` mit zweidimensionaler Steigung.

## Kacheln und Nahbereich

Ein ortsfestes Rauschfeld wählt zwei zufällig versetzte Ausschnitte derselben
Kachel. Farb- und Reliefkarte wechseln gemeinsam zwischen ihnen. Die
Filterung verwendet die projizierten Pixelschritte `stepX` und `stepY`,
damit der Wechsel des Ausschnitts die Mip-Stufe an der Grenze nicht ändert.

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
Fels bei 0,14, für Erde bei 0,24 und für Kies bei 0,30.
