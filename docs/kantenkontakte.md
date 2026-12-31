# Kanten und Bodenkontakt

## Wo Material fehlt

[Bestoßene Kanten](grafik.md#bestoßene-kanten) brauchen eine Fläche mit
[Bruchneigung](../shaders/brittle.glsl) und eine nach außen weisende Ecke
oder Silhouette. [chipped.fs](../shaders/chipped.fs) prüft die Tiefe und liest
das Licht am selben Punkt knapp hinter der Kante. An einer Ecke müssen die
Bruchneigungen zusammenpassen. Starke Unterschiede der unbeleuchteten Farben
blenden den Übergang aus. Am offenen Umriss darf der Hintergrund durchscheinen.

Abgeriebene Stellen fangen mehr Licht von der helleren Seite auf. Der Bruch
zeigt blassere Körner und eine dunkle Vertiefung. Unterseiten nutzen sich
weniger ab. Das Muster sitzt in der Welt und wird mit wachsender Pixelfläche
gröber gefiltert. Die Schattierung entsteht im fertigen HDR-Licht. Rauheitskarte,
Geometrie und Kollision bleiben unverändert. Welche Kante Menschen tatsächlich
berühren, erfährt der Bildfilter nicht.

## Wo Flächen zusammentreffen

[occlusion.fs](../shaders/occlusion.fs) nutzt die vorhandenen 16 Tiefenproben
für die Umgebung. Ein Hindernis über der Fläche verstärkt deren Verschattung
bis zu einem Abstand von 20 cm. Ein Sprung zur Kamera zählt weniger, wenn
keine nähere Probe den Kontakt bestätigt. Genau am Wandfuß kann die geschätzte
Normale zwischen Wand und Boden zeigen. Hier tragen beide Seiten zusammen
höchstens so viel zur Verschattung bei wie ein voller Kontakt. Damit bleibt
der Exponent für die Offenheit auch in engen Fugen zwischen 1,7 und 2,4.

Der [Weichzeichner](../shaders/occlusion_blur.fs) schätzt für jede Probe die
inverse Tiefe aus der örtlichen Steigung. Auf einer Ebene stimmt die Schätzung
auch bei flachem Blick. Für gekrümmte Flächen und Rundungsfehler bleiben
0,4 % Spielraum. Bis 0,6 % Abweichung fällt das Gewicht weich auf null.

Je Achse liefern vier Punkte drei Steigungen. Der Median fängt eine einzelne
Stufe ab, auch wenn sie das Gefälle gerade ausgleicht. Bei einem großen äußeren
Tiefensprung bevorzugt der Filter die flachere Seite am Mittelpunkt. Er liest
jede der 16 Proben einmal. Der Betrag von Alpha enthält dafür schon die inverse
Tiefe. Null kennzeichnet die Ferne, ein negatives Vorzeichen die von der Sonne
abgewandten Flächen. Diese zählen nur beim Umgebungsschatten mit. So hellt
eine abgewandte Wand den direkten Kontaktschatten auf dem Boden nicht auf.

[film.fs](../shaders/film.fs) wendet Umgebungsschatten und direkte Schatten auf
getrennte Lichtanteile an. Ohne diesen Durchgang übernimmt
[post_contacts.glsl](../shaders/post_contacts.glsl) den direkten Schatten.
Bei auffälliger Tiefenänderung prüft er pro betroffener Achse einen Texel
gegenüber dem Nachbarn aus der Bildschirmableitung. Auf einer Ebene liegt
die inverse Tiefe genau zwischen den beiden Nachbarwerten. Kleine Änderungen
und Sprünge über die halbe aktuelle Tiefe brauchen keine weitere Probe.
Die vorhandenen Kontakte für Füße und Reifen bleiben in der Szene. Verdeckte
oder außerhalb des Bilds liegende Hindernisse kann das Tiefenbild nicht zeigen.

## Gegenproben

Bei 58° vertikalem Blickwinkel und 1.080 Zeilen eine ebene Straße aus 1,70 m
Höhe bei 12, 14, 16 und 18 m axialer Tiefe prüfen. Auch aus 1,20 m Höhe bei
14 m muss `surface` im Ersatzweg 1 bleiben. Lichtwinkel und Reichweite
dämpfen den Schatten anschließend unabhängig davon.

Für den Filter nacheinander jede der 16 Proben im 4 × 4-Feld auf 1 setzen,
die übrigen auf 0. Auf einer 45°-Wand und auf dem Boden bei 10 m muss jede
Probe 1/16 beitragen, jede Reihe 1/4. Eine um 25 mm versetzte parallele Fläche
bei 2 m soll nichts beitragen. Die Zwischenwerte dabei auf RGBA16F runden.

Auf Rundungen zeigt `1 / sum(w²)` die wirksame Zahl der Proben für die auf
Summe 1 normierten Gewichte `w`. Bei 1.080 Zeilen im inneren Bereich bis 90 %
des sichtbaren Radius prüfen. Geeignet sind ein Kopf als Kugel mit 11 cm Radius
in 2 m Entfernung, eine Kugel mit 50 cm Radius in 5 m und ein Stamm mit 25 cm
Radius in 6 m. Für alle drei sollten im Mittel knapp 16 Proben beitragen.
An einer Wand mit der Rückseite zur Sonne muss der direkte Schatten auf der
Wand null bleiben und am Fuß auf dem Boden erhalten bleiben.

Für den Bildvergleich eignen sich [chipped](../tests/chipped.lua),
[surroundings](../tests/surroundings.lua) und [flicker](../tests/render_flicker.lua).
Bei seitlicher Bewegung auch auf helle Säume an schmalen Pfosten und dunkle
Punkte zwischen Bodenplatten achten.
