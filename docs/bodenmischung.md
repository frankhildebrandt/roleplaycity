# Bodenübergänge

Die Farben in [ground.lua](../games/linden/scenery/ground.lua) bestimmen den
Bewuchs und den Untergrund. Zwischen zwei Eckpunkten des Geländes verläuft die
Farbe stetig. [groundLayers](../shaders/ground_mix.glsl) wertet diese Farbe vor
der Schattierung aus. In feuchten Senken tritt Erde zwischen den Halmen hervor.
Auf grauem Boden nimmt der Felsanteil mit der Höhe und der Hangneigung zu.
Für Sand muss der Boden zugleich hell und gelblich sein. Der Geröllanteil
nimmt bei einer Helligkeit zwischen 0,54 und 0,58 bis auf null ab. So bleibt
der Übergang vom Garten zu den hellen Stadtplatten frei von Sand und Geröll.
Klint-Grau (0,404) und Fels (0,529) behalten ihren Steinanteil. An steilen
Hängen kommt unabhängig von der Farbe Fels zum Vorschein.

Das Muster liegt in Weltkoordinaten und nutzt die vorhandene Rauschtextur.
Alle Schichten richten sich nach der ursprünglichen Geländenormale. Erst
danach ändern die Ackerfurchen die Farbe und die Neigung für die Beleuchtung.

Bei natürlichen Böden liest `groundCover` nur Schichten mit mehr als vier
Prozent Anteil. Ab 96 Prozent genügt die Probe der dominierenden Schicht.
Dazwischen gewichtet der Shader die sichtbaren Schichten mit ihrer Reliefhöhe.
So können auch drei Böden aufeinandertreffen. Farbe, Normale, Glanz und
Verschattung folgen denselben Gewichten. Die [Projektion von Fels, Erde und
Kies](naturmaterialien.md) folgt der Hangneigung. Auch mit dem Schotter vom
Straßenrand gibt es pro Bildpunkt höchstens eine Parallaxensuche. Halme
übernehmen die Tönung der Wiese und lesen nur die Graskarte.

## Unter den Baumkronen

[forestFloor](../shaders/forest_floor.glsl) mischt die Farbtöne von Nadeln
und altem Laub. Moospolster übernehmen einen Teil der Erdschicht und nutzen
dafür die Grasstruktur. Mit dichterer Laubdecke tritt das Blattrelief hervor.
Auf ebenem Waldboden verhindert die geringe Helligkeit, dass die graubraune
Mischfarbe zwischen Nadeln und Wald als Geröll erscheint. Fels und das hellere
Grau in Klint behalten ihren Schotteranteil.

## Straßen und Wege

Der vorzeichenbehaftete Abstand `uv.x` ist am Fahrbahnrand null und wächst nach
außen. [roadEdge](../shaders/wear.glsl) unterscheidet den unbefestigten Weg
(`secondary.y = -2`) vom städtischen Bordstein (`-1`). Auf Landstraßen franst
der Asphalt wenige Zentimeter aus. Weiter außen ragen einzelne Schottersteine
ins Gras. Die Markierungen folgen weiterhin dem ursprünglichen Abstand und der
Strecke entlang der Straße.

[landscape](../shaders/landscape.glsl) überspringt den Untergrund unter
deckendem Asphalt, Schotter und Stadtplatten. Nur im schmalen Saum zwischen
Garten und Platten liest der Shader beide Oberflächen. Auf einer zwei Meter
langen Kante zwischen den reinen Palettenfarben ist dieser Saum etwa 22 cm
breit. Der sichtbare Anteil von Asphalt und Platten steuert zugleich Nässe
und Verschleiß. Separat gezeichnete Beläge behalten ihren vollen Verschleiß.
Die Mischung ändert weder die Geländeform noch die Schrittgeräusche oder die
Fahrphysik.

## Nässe und Schnee

[`world.glsl`](../shaders/world.glsl) liest den Regenschutz einmal für die
Oberfläche. Derselbe Wert steuert die Nässe auf dem Gehweg, den Erdanteil
zwischen den Halmen und die dunklen Vertiefungen im Schotter. Bei Frost
entfällt die zusätzliche Nässe von Grasnarbe und Schotter. Auf der Fahrbahn
nimmt die Wirkung von Salz und Reifen in den äußeren 35 cm bis zum Rand
stetig ab.

Schnee und [Pfützen](../shaders/puddles.glsl) nutzen dieselbe Fahrspur.
Je steiler die Fläche, desto besser läuft sie ab. Zwischen zwei und acht
Prozent Gefälle verschwindet das stehende Wasser allmählich. Die
[Gischt am Reifen](../shaders/puffs.vs) liest Wetter und Regenschutz am
Radkontakt. Für die gemeinsame [Wasserlinie](../shaders/waterline.glsl)
nimmt sie dort eine ebene Radspur an. Am Strand benetzt in der unteren
Hälfte der Brandungszone nur das Meer den Sand. In der oberen Hälfte
setzt die Regenwirkung zwischen den Wellen allmählich wieder ein.

[`pavingRunoff`](../shaders/wear.glsl) liefert den Regenlauf und die
zugrunde liegende Rauschprobe gemeinsam. So folgen die Schmutzspuren am
Fahrbahnrand und das Spritzwasser am [Haussockel](grafik.md#feuchte-am-sockel)
demselben Muster.
