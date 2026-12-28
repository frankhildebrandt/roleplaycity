# Strümpfe

Bei der Charaktererstellung und in den vier Modeläden findest du unter **Stil → Strümpfe**
fünf getrennte Einstellungen. In der eigenen Garderobe unter **I → Strümpfe** kannst du
erworbene Längen und Abschlüsse frei neu kombinieren. Die Auswahl gilt für beide Beine
und steht beiden Körperformen offen.

| Einstellung | Auswahl |
| --- | --- |
| Länge | 20 Höhen von Sneaker über Knöchel, Wade und Knie bis zum oberen Oberschenkel sowie „Keine Strümpfe“ |
| Abschluss | 16 verschiedene Ränder, Bänder und Halter |
| Stofffarbe | 16 [Farben](stoffe.md) von Marine bis Tanne |
| Muster | 16 [Muster](stoffe.md), darunter Uni, Ringel, Spitze und Mondphasen |
| Gewebe | Blickdicht, Feinstrumpf, Hauchzart, Feinnetz, Grobnetz und Grobstrick |

Die Vorschau blendet lange Hosen und Schuhe vorübergehend aus, damit du den Rand
und den Übergang zum Fuß siehst. Deine Auswahl für diese Teile bleibt erhalten.
Socken und Strümpfe schließen einander aus. Unter einer langen Hose oder einem
[Stiefel](schuhe.md) kann ein Bündchen ganz oder teilweise verschwinden.

## Länge und Abschluss

![Zwanzig Schafthöhen mit demselben Sportbund, aufsteigend von links nach rechts](strumpflaengen.png)

Jede Länge lässt sich mit jedem Abschluss tragen. Beim Wechsel der Länge bleibt der
Abschluss erhalten und umgekehrt. Bei kurzen Strümpfen wird ein breites Bündchen
schmaler, damit sein Muster auf den Schaft passt. Halter enden bei niedrigen
Schnitten an einem zweiten Band am Bein. Ab dem kurzen Overknee reichen sie
bis unter die Shorts. Die Bänder und Schnallen liegen flach auf dem Bein.

![Sechzehn Abschlüsse in derselben Höhe an einem schwarzen Feinstrumpf](strumpfbuende.png)

Drei Kombinationen zum Ausprobieren

- **Am Kai** passen knöchelhohe Strümpfe in Elfenbein mit Sportstreifen am Bund zu Stadtsneakern.
- **Im Büro** lässt ein schwarzer Feinstrumpf mit feinem Saum und Nadelstreifen Tattoos durchscheinen.
- **Auf der Bühne** lässt sich Bordeaux mit Overknees, Grobnetz und Bogenspitze oder Spitze mit Haltern kombinieren.

## Darstellung

[Stockings.fit](../games/linden/character/stockings.lua) nutzt die vorhandenen
Hautflächen von Bein und Fuß. Textur, Tattoos, Hautfarbe, Gelenkgewichte und
Körperform bleiben erhalten. Auf den sichtbaren Teilen setzt die Funktion
`kind = 16`, die Stofffarbe in `accent` und einen gemeinsamen Wert in `variant`.
Damit brauchen die 320 Paare aus Länge und Abschluss weder eigene 3D-Modelle
noch weitere Zeichenaufrufe.

Im [Shader](../shaders/stockings.glsl) enthält `detail.w` den Wert `-64 * fields`.
In `fields` belegen Länge, Muster, Körperform, Gewebe und Abschluss ab dem
niedrigsten Bit 5, 4, 1, 3 und 4 Bits. Die sechs unteren Bits des Betrags von
`detail.w` bleiben für Gesichtsdetails frei. Der [Bund](../shaders/stocking_cuffs.glsl)
verwendet Höhe und Umfang in der verformten Ruhepose. So bewegen sich Muster
und Ränder beim Abrollen mit dem Bein.

Der Schaft eines ungemusterten Feinstrumpfs lässt 57 Prozent des Kontrasts
einer Tätowierung durch, Hauchzart 79 Prozent. Bei Netzgewebe bestimmt das
Fadenmuster, wie viel Haut sichtbar bleibt. Zehen, Ferse, Halter und Stoffbänder
sind blickdicht. Die Muster entstehen ohne zusätzliche Texturen und können sich
im Detail vom Stoffatlas unterscheiden.

## Prüfen

- [Alle Einstellungen](../tests/stockings.lua) durchlaufen für jede Körperform
  491.520 Kombinationen aus Länge, Abschluss, Farbe, Muster und Gewebe.
- [Garderobe](../tests/stockings_wardrobe.lua) prüft gespeicherte Figuren aus
  2026.12.4, Anprobe, Besitz, unabhängige Wechsel und Kombinationen mit Schuhen.
- [Passform](../tests/stockings_fit.py) vergleicht die Höhen und die Übergänge
  am Knöchel über beide Körperformen und unterschiedliche Kleidungsstücke.
- `check3d stockings` zeichnet die [Übersichten und Bildpaare](../tests/stockings_graphics.lua)
  im unsichtbaren Grafikfenster. `python3 -B tests/stockings_pixels.py build`
  prüft danach mit NumPy und Pillow die Tattoos unter Stoff, den Kontrast der
  Netze und den Übergang zu den Shorts.
- `check3d footwear` zeigt den knöchelhohen Abschluss mit Blütenspitze in
  drei Phasen eines normalen Schritts an fünf verschiedenen Schuhmodellen.
