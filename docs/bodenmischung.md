# Bodenübergänge

Die Farben in [ground.lua](../games/linden/scenery/ground.lua) bestimmen den
Bewuchs und den Untergrund. Zwischen zwei Eckpunkten des Geländes verläuft die
Farbe stetig. [groundLayers](../shaders/ground_mix.glsl) wertet diese Farbe vor
der Schattierung aus. In feuchten Senken tritt Erde zwischen den Halmen hervor.
Auf grauem Boden nimmt der Felsanteil mit der Höhe und der Hangneigung zu.
Das Muster liegt in Weltkoordinaten und nutzt die vorhandene Rauschtextur.

Bis einschließlich vier Prozent Anteil entfällt die Materialprobe. Ab 96 Prozent
genügt die Probe der dominierenden Schicht. Dazwischen gewichtet `groundCover`
die sichtbaren Schichten mit ihrer Reliefhöhe. So können auch drei Böden
aufeinandertreffen. Farbe, Normale, Glanz und Verschattung folgen denselben
Gewichten. Halme übernehmen die Tönung der Wiese und lesen nur die Graskarte.

## Straßen und Wege

Der vorzeichenbehaftete Abstand `uv.x` ist am Fahrbahnrand null und wächst nach
außen. [roadEdge](../shaders/wear.glsl) unterscheidet den unbefestigten Weg
(`secondary.y = -2`) vom städtischen Bordstein (`-1`). Auf Landstraßen franst
der Asphalt wenige Zentimeter aus. Weiter außen ragen einzelne Schottersteine
ins Gras. Die Markierungen folgen weiterhin dem ursprünglichen Abstand und der
Strecke entlang der Straße.

[landscape](../shaders/landscape.glsl) überspringt den Untergrund unter
deckendem Asphalt und Schotter. Der sichtbare Anteil von Asphalt und Platten
steuert zugleich Nässe und Verschleiß. Separat gezeichnete Beläge behalten
ihren vollen Verschleiß. Die Mischung ändert weder die Geländeform noch die
Schrittgeräusche oder die Fahrphysik.
