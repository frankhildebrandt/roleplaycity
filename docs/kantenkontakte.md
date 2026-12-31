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
keine nähere Probe den Kontakt bestätigt. Der [Weichzeichner](../shaders/occlusion_blur.fs)
erlaubt auf schrägen Flächen größere Tiefenunterschiede. Der Alphakanal des
Zwischenbilds enthält dafür die Toleranz in Metern. Null kennzeichnet die Ferne,
ein negatives Vorzeichen schließt den direkten Kontaktschatten aus.

[film.fs](../shaders/film.fs) wendet Umgebungsschatten und direkte Schatten auf
getrennte Lichtanteile an. Ohne diesen Durchgang übernimmt
[post_contacts.glsl](../shaders/post_contacts.glsl) den direkten Schatten.
Die vorhandenen Kontakte für Füße und Reifen bleiben in der Szene. Verdeckte
oder außerhalb des Bilds liegende Hindernisse kann das Tiefenbild nicht zeigen.

Für den Bildvergleich eignen sich [chipped](../tests/chipped.lua),
[surroundings](../tests/surroundings.lua) und [flicker](../tests/render_flicker.lua).
Bei seitlicher Bewegung auch auf helle Säume an schmalen Pfosten und dunkle
Punkte zwischen Bodenplatten achten.
