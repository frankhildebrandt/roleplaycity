# Beleuchtung mit SDL GPU

Die Bindungen gelten pro Shaderstufe. Bei einem Wechsel des Fragmentshaders behalten die
Vertexdaten ihre Plätze. `bindings.txt` enthält genau einen Eintrag je Dateiname. Der
[Layoutbericht](README.md) nennt die Offsets und enthält auch auf Metal ungenutzte Slots.

## Programme und Uniforms

Die Tabellen nennen die Größen in Byte. `Frame` belegt 2208 Byte in Slot 0 der jeweiligen
Stufe. Steht `Draw` allein, liegt er in Slot 0, nach `Frame` in Slot 1.

| Vertex | Fragment | Vertex-Uniforms | Fragment-Uniforms | Ziel |
|---|---|---|---|---|
| world.vs | world.fs | Frame, Draw 2192 | Frame, Draw 48 | Wände und alles, was kein eigenes Programm hat, in Szene oder Spiegelbild |
| world.vs | lacquer.fs | Frame, Draw 2192 | Frame, Draw 48 | Autolack und jede Fläche eines nassen oder schmutzigen Fahrzeugs |
| world.vs | ground.fs | Frame, Draw 2192 | Frame, Draw 48 | Gelände, Straßen und Pflaster |
| world.vs | casement.fs | Frame, Draw 2192 | Frame, Draw 48 | Gemalte Fenster samt Zimmern |
| world.vs | water.fs, sky.fs | Frame, Draw 2192 | Frame, Draw 48 | Wasser und Himmel |
| world.vs | object.fs | Frame, Draw 2192 | Frame, Draw 48 | Instanzen mit Texturen |
| world.vs | weather.fs | Frame, Draw 2192 | Frame, Draw 48 | Regen, Schnee, Gischt und Laub |
| world.vs | transition.fs | Frame, Draw 2192 | Frame, Draw 48 | Komplementäre Pixel beim Wechsel der Detailstufe |
| world.vs | canopy.fs | Frame, Draw 2192 | Frame, Draw 48 | Kacheln mit windbewegten Pflanzen und Ausschnitten im Blattwerk |
| world.vs | card.fs | Frame, Draw 2192 | Frame, Draw 48 | Bilder ferner Bäume, dazu als 15. Textur alle Ansichten aus `Portraits` |
| grass.vs | grass.fs | Frame, Kacheln 160 | Frame, Draw 48 | Halme ohne Vertexdaten. Vertextexturen: Boden aus `Lawn` und das Höhenbild von oben |
| runoff.vs | weather.fs | Frame, Raster 16 | Frame, Draw 48 | Tropfen von Dachkanten ohne Vertexdaten. Vertextextur: das Höhenbild von oben |
| world.vs | pane.fs | Frame, Draw 2192 | Frame, Draw 48 | Klares Glas über der fertigen Szene, schreibt weder Tiefe noch Bewegung oder Eigenfarbe |
| caster.vs | cover.fs | Frame, Draw 2192 | Draw 16 | RG16_FLOAT und Tiefe |
| caster.vs | depth.fs | Frame, Draw 2192 | keine | Tiefe |
| person.vs | person.fs | Frame, Placement 160, Former 3600, Draw 3600 | Frame, Draw 208, Folds 432 | Szene, Studio oder maskierter Schatten |
| person.vs | skin.fs, hair.fs, strands.fs, garment.fs, fabric.fs | wie person.fs | wie person.fs | Haut, Haare, einzelne Strähnen, Kleidung und Maschen in Szene oder Studio |
| person.vs | depth.fs | Frame, Placement 160, Former 3600, Draw 3600 | keine | Tiefe ohne Alphatest |
| glow.vs | glow.fs | Frame | Frame | Szene, Dreiecksstreifen |
| tracks.vs | tracks.fs | Frame | Frame, 16 | Fußabdrücke und Reifenspuren als Faktor auf dem fertigen Licht der Szene. Vertex-Speicher: `Marks`, Vertextextur: Rauschen |
| screen.vs | chipped.fs | keine | Draw 96 | RGBA16_FLOAT der Szene, abgenutzte Kanten. Liest eine Kopie des Lichts und die Sprödigkeit aus dem Alphakanal der Eigenfarbe |
| steam.vs | steam.fs | Frame, Draw 1040 | Draw 16 | RGBA16_FLOAT der Szene, Dreiecksstreifen |
| puffs.vs | steam.fs | Frame, Draw 16 | Draw 16 | dasselbe Ziel wie steam.vs. Vertex-Speicher: Lampen und `Puffs` |
| screen.vs | bake.fs | keine | Draw 16 | Material und Relief |
| screen.vs | skylight.fs | keine | Draw 16 | vier benachbarte Höhen pro Durchlauf |
| screen.vs | shafts.fs | keine | Frame, Draw 1200 | RGBA16_FLOAT in halber Größe |
| screen.vs | bloom_down.fs | keine | Draw 16 | RGBA16_FLOAT, fünf Stufen ab Viertelgröße |
| screen.vs | bloom_up.fs | keine | Draw 16 | dieselben Stufen, additiv |
| screen.vs | occlusion.fs | keine | Draw 48 | RGBA16_FLOAT in halber Größe |
| screen.vs | occlusion_blur.fs | keine | keine | RGBA16_FLOAT in halber Größe |
| screen.vs | bounce_shape.fs | keine | Draw 32 | RGBA16_FLOAT in Viertelgröße, Richtung und Entfernung der Flächen |
| screen.vs | bounce_light.fs, bounce_blur.fs | keine | keine | RGBA16_FLOAT in Viertelgröße |
| screen.vs | bounce.fs | keine | Draw 32 | RGBA16_FLOAT in Viertelgröße, ankommendes Licht und Entfernung |
| screen.vs | echo.fs | keine | keine | RGBA16_FLOAT in halber Größe, Licht und Entfernung für das nächste Bild |
| screen.vs | meter.fs | keine | keine | RGBA16_FLOAT, 16 × 9, Helligkeit als Zweierlogarithmus |
| screen.vs | iris.fs | keine | Frame, Draw 16 | RGBA16_FLOAT, ein Punkt, gewohnte Helligkeit und Belichtung |
| screen.vs | billows.fs | keine | Frame, Draw 16 | RGBA16_FLOAT, 1536 × 48, ein Streifen der Wolkenkuppel |
| screen.vs | film.fs | keine | Draw 64 | RGBA8_UNORM, für ein HDR-Display RGBA16_FLOAT, danach post.fs |
| screen.vs | bokeh_split.fs | keine | Draw 32 | RGBA16_FLOAT in halber Größe, Licht und Unschärfe, nur mit Tiefenunschärfe |
| screen.vs | bokeh_reach.fs | keine | keine | RGBA16_FLOAT, eine Kachel je 16 × 16 Punkte |
| screen.vs | bokeh_far.fs, bokeh_fill.fs, bokeh_near.fs | keine | Draw 16 | RGBA16_FLOAT in halber Größe, Licht mal Deckung und Deckung |
| screen.vs | bokeh.fs | keine | Draw 32 | dasselbe Format wie film.fs |
| screen.vs | smaa_edges.fs, smaa_weights.fs | keine | Draw 16 | RG8_UNORM und RGBA8_UNORM, nur mit SMAA |
| screen.vs | smaa_blend.fs | keine | Draw 16 | dasselbe Format wie film.fs, danach post.fs |
| screen.vs | temporal.fs | keine | Draw 16 | RGBA16_FLOAT in Fenstergröße, danach post.fs, nur mit TAA |
| screen.vs | post.fs, still.fs | keine | Draw 544 | RGBA8_UNORM, Alpha unter 1 steht für Licht über Weiß |
| screen.vs | present.fs | keine | Draw 16 | Fenster als RGBA16_FLOAT, linear, nur auf einem HDR-Display |
| screen.vs | depth.fs | keine | keine | einzelne Kachel im Tiefenatlas |
| ink.vs | ink.fs | Draw 64 | Draw 16 | HUD oder Schilder |

- Für `Frame` bleibt die Feldfolge aus `frame.glsl`. `pass` ist 0 für die Welt samt Spiegelbild,
  1 für Schatten und Abdeckung, 2 für das Studio und 3 für das Studio mit Schatten.
- `world.vs` und `caster.vs` erhalten `model` bei 0, `surface` bei 64, `formerModel` bei 80
  und `placement[128]` bei 144. Der Renderer schreibt den 144-Byte-Kopf und nur für Oberfläche 12 die tatsächlich gezeichneten Instanzen.
  Jede Instanz erhält zwei `vec4` mit Weltposition und Maßstab sowie normiertem Quaternion
  in der Reihenfolge x, y, z, w. Bis zu 64 Instanzen pro Aufruf, `first_instance = 0`. `world.fs` erhält `colDiffuse` bei
  0, `glow` bei 16, `surface` bei 28 und `body` bei 32. `body` enthält Rauheit, Metall, Stärke der
  Normalkarte und Stärke der Verschattung. In `cover.fs` liegt `surface` bei 0.
- Beim Detailwechsel belegt die vorzeichenbehaftete Pixelmaske für Gelände `model[0].w`.
  Statische Instanzen drehen sich nur um die Hochachse. In ihrem freien Quaternionfeld x
  codiert der Renderer die Maske mit Betrag 2 bis 3. Der Shader setzt x vor der Drehung
  auf 0 zurück. Alte und neue Stufe teilen sich komplementäre Pixel im Hauptbild.
- `person.vs` erhält in Slot 1 je Teil `fabricMotion` bei 0, `surface` bei 12, `detail` bei 16, `matModel` bei 32
  und `formerModel` bei 96. Slot 3 enthält je Figur und Pass einmal `blend` bei 0 und `joints[56]` bei 16,
  Slot 2 dieselben Werte aus dem vorigen Bild. Ohne TAA liest sie niemand, dann genügen dort 16 Byte.
  In `person.fs` liegen `colDiffuse`, `detail`, `surface`, `soak`, `cameraOwner`, `lodFade`,
  `zones`, `blend`, `foldSize` und `lodBacking` bei 0, 16, 32, 36, 40, 44, 48, 176, 192 und 200.
  `lodFade` steuert die Deckkraft von Haaren oder die komplementären Pixelmasken von
  Nah- und Ferngeometrie. `lodBacking` schließt offene Maschen vor dem Geometriewechsel.
  `soak` ist die Nässe der ganzen Figur. `cameraOwner` markiert die
  eigene Figur im Hauptbild. Für maskierte Schatten mit `pass = 1` nur Tiefe schreiben. Auch dann
  gültige Ressourcen binden. Als Ersatz für ein gerade beschriebenes Ziel eine separate
  Textur desselben Typs verwenden.
- `bake.fs` erhält `int layer` bei 0 und `float side` bei 4, `skylight.fs` die erste Höhe als `float slice` bei 0.
  `screen.vs` zeichnet drei Vertices ohne Vertexbuffer. Für `glow.vs` vier Vertices je Lampe,
  `first_vertex = first_instance = 0`, Tiefentest ohne Schreiben, Blendfaktoren ONE und ONE_MINUS_SRC_COLOR.
- Attribute für Welt und Person liegen bei 0 Position, 1 UV, 2 Normale, 3 RGBA als UBYTE4_NORM
  und 5 zweite UV. Personen ergänzen bei 7 und 8 Gelenknummern und Gewichte als FLOAT4, bei
  9–12 die vier Positionsdeltas und bei 13, 14, 15, 6 die Normalendeltas als FLOAT3.
  Ink nutzt 0, 1 und 3 sowie die Matrix `clip` bei 0.

## Koordinaten

Alle Matrizen über `MatrixToFloatV` in Spaltenreihenfolge übergeben. Die Kamera, der Blick von
oben, die Sonnen- und Lampenschatten, das Spiegelbild und Ink behalten den GL-Clipraum.
Die Vertexshader setzen nur für SDL GPU `z = (z + w) * 0.5`. Der Viewport hat den Tiefenbereich
0 bis 1. Für die geklemmten Sonnenkaskaden `enable_depth_clip = false` setzen.

`viewProjection` wirkt auf Positionen relativ zu `origin`. Bei der Kamera ist das die Rotation
gefolgt von der Projektion, bei Schatten die Projektion des jeweiligen Lichts. `model` und
`matModel` enthalten bereits den Abzug von `origin`. `eye`, Lampen und Kontakte bleiben in
Weltkoordinaten. `shadowMatrix[i]` transformiert von der aktuellen relativen Position über
`origin - focus` und die Lichtmatrix in GL-Texturkoordinaten mit `0.5 * xyz + 0.5`.

`reflectionPlane` enthält die Höhe und den Zustand −1 beim Zeichnen, 0 ohne Bild und +1 beim
Lesen. SDLs standardmäßig aktive Clipdistanz liefert nur bei `pass == 0` und Zustand −1 den
Abstand zur Ebene. Alle anderen Durchgänge erhalten +1. Für die Spiegelkamera bleibt die
bisherige vertikale Projektion erhalten. Die Shader drehen Y erst beim Lesen der gerenderten
Bilder um, einschließlich Verzerrung, Studiolicht und Postprozess. Geladene UVs bleiben gleich.

Die Abdeckung blickt mit `x_ndc = 2*x/144 - 1`, `y_ndc = 1 - 2*z/144` nach unten. Sie speichert
Höhe über der Blockunterkante und Deckung in RG, Löschwert (−1000, 0). Das RGBA8_UNORM-Volumen
hat 96 × 96 × 36 Zellen in der Reihenfolge X, Z, Y. Die Höhe der Lagen steht in `skylight_grid.glsl`. Beim Füllen des Volumens und
Backen der Materialien zählt `gl_FragCoord.xy` direkt ab der ersten gespeicherten Zeile.

## Sampler und Farbraum

| world.fs | person.fs | Textur | Format und Filter |
|---|---|---|---|
| 0 | 0 | texture0 | 2D RGBA8_UNORM, Objekt- oder Personenbild, trilinear, repeat |
| 1 | 1 | shadowMap | Tiefenarray mit 3 Lagen, linear, Vergleich LESS_OR_EQUAL, clamp |
| 2 | 2 | shadowDepth | gleiches Array, nearest ohne Vergleich, clamp |
| 3 | 3 | noiseMap | 2D RGBA8_UNORM, trilinear, repeat |
| 4 | – | materialMap | 2D-Array RGBA8_UNORM_SRGB, 14 Lagen, trilinear, repeat |
| 5 | – | reliefMap | 2D-Array RGBA8_UNORM, 14 Lagen, trilinear, repeat |
| 6, 7 | – | billowOld, billowNew | 2D RGBA16_FLOAT, 1536 × 1536, linear, clamp, Wolken mit Volumen |
| 8 | – | echoMap | 2D RGBA16_FLOAT in halber Größe mit 5 Stufen, trilinear, clamp, voriges Bild |
| 9 | – | reflectionMap | 2D RGBA8_UNORM, linear, clamp |
| 10 | 4 | skyVolume | 3D RGBA8_UNORM, linear, clamp |
| 11 | 5 | lampShadow | D16_UNORM-Array mit 6 Lagen, linear, Vergleich LESS_OR_EQUAL, clamp |
| 12 | – | normalMap | 2D RGBA8_UNORM, trilinear, repeat, ohne Karte weiß |
| 13 | – | finishMap | 2D RGBA8_UNORM mit Verschattung, Rauheit, Metall, ohne Karte weiß |
| – | 6 | fabricSheet | 2D RGBA8_UNORM, Stoffmuster |

Für die Tiefenarrays D32_FLOAT auf Unterstützung für `DEPTH_STENCIL_TARGET | SAMPLER` prüfen.
D16_UNORM eignet sich auch für die Kaskaden. Für trilineare Sampler die ganze Mipmap-Kette
freigeben, etwa mit `max_lod = 32`. Der Wert 0 sperrt auch den Zugriff auf den Mittelwert der
Materialfarbe in der kleinsten Mipmap. Die Referenz nutzt Anisotropie 4 für Rauschen und 6
für die beiden Materialarrays.

Vertexfarben, Objekt- und Personenbilder, `colDiffuse` und `detail.rgb` sind Anzeigewerte.
Die linearen glTF-Faktoren vor der Verwendung als `colDiffuse` nach sRGB umrechnen.
Alpha enthält je nach Material Deckung, Kennung oder Maske. Lampenlicht ist linear, wie in
`color.hpp` mit Exponent 2,2 und Anpassung an Grau berechnet. Die Szene schreibt Anzeigewerte
in RGBA8_UNORM, die Swapchain nutzt SDR. Nur das erste Backziel kodiert RGB automatisch als
sRGB. `bake.fs` dekodiert dafür die Rezeptfarbe und lässt die Höhe im Alphakanal linear.
Nach allen Schichten für beide Materialarrays Mipmaps erzeugen. `skylight.fs` liest in Slot 0
die RG16_FLOAT-Abdeckung linear mit clamp. Jeder Durchlauf schreibt vier RG16_FLOAT-Bilder. OpenGL bindet dafür direkt vier Ebenen des 3D-Volumens. SDL kopiert die vier Ergebnisse auf der GPU ins Volumen. `ink.fs` nutzt in Slot 0 den RGBA8_UNORM-Atlas mit
geradem Alpha.

## Lampen und Atlas

`world.fs` und `person.fs` binden mit `SDL_BindGPUFragmentStorageBuffers` ab Slot 0 zwei
`GRAPHICS_STORAGE_READ`-Puffer. `glow.vs` bindet nur `Lamps` in Vertex-Storage-Slot 0.

| SDL-Slot | Block | Größe | Reihenfolge |
|---|---|---|---|
| 0 | Lamps | 13 424 Byte | Zwei `vec4` für Gitterecke und Zellgröße, 24 Kegel à 48 Byte, dann 255 Lampen à 48 Byte |
| 1 | Cells | 2 097 152 Byte | 131 072 Einträge à `uvec4` mit 16 Lampen-IDs |

In einer Lampe liegen `position`, `core`, `light`, `edge`, `place`, `shade`, `halo`, `distant`
bei 0, 12, 16, 28, 32, 36, 40 und 44. Die Zelle hat den Index
`x + 64 * (z + 64 * (y + 16 * level))`. Das feine Gitter hat Level 0, das grobe Level 1.
Jedes Wort beginnt mit dem niederwertigsten Byte. 255 beendet die Liste.

Der Atlas hat 1536 × 1536 Texel pro Lage. Die Flächenfolge ist +X, −X, +Y, −Y, +Z, −Z.
`LampShadows::clip` behält nah 0,5 und fern 32. Für `place` von 0 bis 143 beginnen Viewport und
Scissor oben links bei `(128 * (place % 12), 128 * (place / 12))` mit ganzzahliger Division.
Der Shader dreht Y nur innerhalb der 128 × 128 großen Kachel um. Die Lage mit LOAD und STORE
öffnen, `cycle = false`, mit `screen.vs` und `depth.fs` bei aktiviertem Tiefenschreiben und
Vergleich ALWAYS die Kachel auf 1 setzen, dann die Schattenwerfer zeichnen.

Lage 6 gehört den Kegeln, etwa den Scheinwerfern. Sie hat vier Kacheln von 768 × 768 Texeln, die
in jedem Bild neu entstehen. `Spots::clip` behält nah 0,3, fern liegt die Reichweite. Eine Lampe mit
`place` unter -1,5 verweist mit `-2 - place` auf ihren Kegel. Der Shader bildet mit `axis` und `right`
dieselben Achsen wie die Matrix.

## HDR und Entwicklung

`linearTarget` in `Frame` ist 1, wenn der Durchgang Licht statt Anzeigewerte sammelt. Die Szene, ihr
Spiegelbild und der Hintergrund schreiben dann nach RGBA16_FLOAT. `reflectionPlane.y` hat beim Lesen den
Wert 2 für ein Spiegelbild mit Lichtwerten und 1 für Anzeigewerte. `emission` und `polish` schalten
leuchtende Flächen und trockene Glanzlichter. `haloFade` nimmt den Lichthöfen den Anteil, den der
Lichtschein übernimmt. Alle vier Werte sind im effizienten Renderer 0. `cloudShade` ist der Anteil der Sonne, den eine
Wolke nimmt, und wirkt in beiden Renderern.

`billowView` beschreibt die ältere und die neuere Wolkenkuppel mit Standort in `xy`, Uhrzeit in `z` und ihrem Anteil am
Bild in `w`. Sind beide Anteile 0, zeichnet `sky.glsl` die flache Decke. `dome.glsl` verteilt den Himmel flächentreu auf
einen Kreis. `gl_FragCoord` zählt dabei ab der ersten gespeicherten Zeile, das Nachschlagen dreht Y nicht um.

`storm` nennt in `xy` den Ort des Blitzes, in `z` sein Licht im Moment und in `w` die Stärke des Gewitters. Der
Wolkenkuppel fehlt `z`, `sky.glsl` legt das Licht des Blitzes beim Nachschlagen darüber.

Beim Sammeln von Licht enthält der Alphakanal der Szene den Anteil, der aus der Umgebung kommt. Figuren
mischen nach ihrer Deckkraft, deshalb setzt der Renderer ihren Anteil fest über die Blendkonstante
(`softLight`). Lichthöfe und Regen lassen den Wert stehen.

`occlusion.fs` liest die Tiefe nearest und schreibt offenen Anteil, Entfernung und Kontaktschatten nach RGB.
`occlusion_blur.fs` mittelt 4 × 4 Texel ähnlicher Entfernung. Beide laufen vor `film.fs`. Trägt dieser Durchgang
den Kontaktschatten, erhält `post.fs` als `rayCount` den Wert 0.

Mit Abpralllicht bekommt die Szene ein drittes Farbziel in RGBA8_UNORM. `recordAlbedo` aus `albedo.glsl` schreibt dort
die Wurzel der Eigenfarbe ohne Licht und in Alpha die Deckung. Das zweite Ziel für die Bewegung liegt dann auch ohne TAA
an. Leuchtende Flächen und Himmel schreiben 0. `bounce_shape.fs`, `bounce_light.fs`, `bounce.fs` und `bounce_blur.fs`
laufen nacheinander vor `film.fs`. Alle außer `bounce_light.fs` legen die Entfernung in Alpha ab. `lens` bei 0,
`depthScale` bei 16 und `focal` bei 24 führen in `view_points.glsl` von der Tiefe zu Punkten vor dem Auge.

`film.fs` liest Szene und Lichtschein linear, Kegel, Tiefe, Verdeckung, Abpralllicht, Eigenfarbe und die gewohnte Helligkeit nearest, alle mit clamp. Ein fehlender
Effekt bindet stattdessen die Szene und hat die Stärke 0. `bloomStrength` liegt bei 36, `depthScale` bei
40, die Schalter für Kegel, Verdeckung und Abpralllicht bei 48, 52 und 56, der für die Augenanpassung bei 60, davor stehen Farbstimmung und Belichtung. `shafts.fs` integriert bis zu 16 Kegel zu je 48 Byte und
legt die Entfernung in Alpha ab. `film.fs` vergrößert Kegel, Verdeckung und Abpralllicht damit entlang der Objektkanten.

## Postprozess

`post.fs` liest in Slot 0 die Farbe linear und in Slot 1 die Tiefe mit nearest ohne Vergleich.
Alle Sampler verwenden clamp. Die Tiefenunschärfe ist auf der GPU schon im Bild, `lens.y` wirkt
nur in der OpenGL-Referenz. Diese kennzeichnet die sichtbare Figur im Alphakanal des Farbbilds mit 0.
Vor der Erzeugung die Unterstützung für
`DEPTH_STENCIL_TARGET | SAMPLER` prüfen, D16_UNORM ist eine Alternative. SDL 3.4.22 unterstützt
weder einen Depth-Resolve noch das Binden von MSAA-Texturen an Fragment-Sampler. Für Tiefe sind
auch Storage-Flags ausgeschlossen. Bei MSAA-Farbe braucht der Postprozess separate 1×-Tiefe.

`cameraProjection` bei 0 bleibt die aktuelle GL-Perspektive inklusive Linsenversatz.
`previousClip` bei 64 führt von den aktuellen Blickkoordinaten über inverse Rotation, den
Versatz der Augenpositionen, vorige Rotation und vorige Projektion zum vorigen Clipraum.
`lens` bei 128 enthält Verschlussanteil, Unschärfe und Fokusdistanz. `lightDirection` bei 144
ist die Lichtrichtung im Blickraum, `int rayCount` bei 156 die Kontaktqualität und
`int antialias` bei 160 die Kantenbehandlung: 0 keine, 1 FXAA, 2 Nachschärfen nach TAA. `bool glowing` bei 172 schaltet den
Anteil über Weiß im Alphakanal ein. Der Shader rechnet mit nach oben wachsendem Y
und berücksichtigt für die Kontaktnormalen die umgekehrte Bildschirmableitung.

Für heiße Luft folgen ab 224 `rayRight`, `rayUp` und `rayForward`, der Blickstrahl durch das Bild in Weltachsen.
In ihrem vierten Wert stehen die Stärke, die Höhe des Auges über dem Boden und die Zeit. `columns` bei 272 enthält
je Schwade zwei Vektoren, `int columnCount` bei 528 die Anzahl. Sind Stärke und Anzahl 0, liest der Shader nichts davon.
`heat` am Ende von `Frame` trägt Stärke und Bodenhöhe für die Spiegelung auf der Straße.

## Bewegung und gesammelte Bilder

Mit TAA hat die Szene ein zweites Farbziel in RG16_FLOAT. Mit zusätzlicher Tiefenunschärfe
wird daraus RGBA16_FLOAT, mit der Maske der eigenen Figur in B. Ohne TAA genügt für die
Maske ein R8_UNORM-Ziel. Der Tiefentest lässt nur sichtbare Teile der Figur durch.
Nur die Pässe der Tiefenunschärfe lesen die Maske.

`bokeh_split.fs` und `bokeh.fs` teilen sich `depthScale` bei 0, `focus` bei 8, `tracked` bei 12 und `reach` bei 16.
`tracked` wählt den Kanal der Maske. Alpha der verkleinerten Ebene geht von -1 im Vordergrund bis 1 im Hintergrund,
2 steht für die eigene Figur. `bokeh_reach.fs` hält je Kachel die größte Unschärfe des Vordergrunds fest.
Ohne Tiefenunschärfe laufen diese Pässe nicht und ihre Texturen sind freigegeben.

`recordMotion` aus `motion.glsl` schreibt dort, um welchen
Anteil des Bilds sich eine Fläche seit dem letzten Bild bewegt hat, nach rechts und nach oben. Der Löschwert ist 0.
Regen und Gischt schreiben einen Wert außerhalb des Bilds. Himmelsgrund und Lichthöfe lassen das Ziel per
Schreibmaske stehen, Schilder haben kein zweites Ziel. Das Spiegelbild und das Studio zeichnen ohne Bewegung.

`previousView` bei 432 in `Frame` führt von Positionen relativ zum aktuellen `origin` zum vorigen Clipraum. `jitter`
bei 496 ist der Versatz des Bilds im Clipraum, `previousTime` bei 504 die vorige Zeit für Wind und `tracking` bei 508
der Schalter. `skinDepth` bei 512 schaltet die Lichtstreuung in der Haut, `mirrors` bei 516 die Suche im vorigen Bild. Ohne ein voriges Bild bleibt `mirrors` 0. `viewProjection` enthält den Versatz, `previousView` nicht. `offset` bleibt in Ruhelage, deshalb enthält
`former` bei Pflanzen nur den Unterschied zwischen beiden Windständen.

`temporal.fs` liest Bild, Bewegung und Tiefe nearest und den Verlauf linear. `shift` bei 0 ist der Versatz als Anteil
des Bilds, `patience` bei 8 die Höchstzahl gesammelter Bilder und `fresh` bei 12 verwirft den Verlauf. Alpha zählt die
gesammelten Bilder. Der Verlauf hat immer Fenstergröße, Bild, Bewegung und Tiefe die der Szene.
