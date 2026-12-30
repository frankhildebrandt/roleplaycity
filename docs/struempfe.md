# Strümpfe

Wähle in der Anprobe den Platz für Strümpfe. Du kannst Höhe, Abschluss, Farbe,
Muster und Gewebe getrennt einstellen und darüber Socken anziehen. Die
Einstellungen gelten für beide Beine und beide Körperformen. In der Garderobe
unter **I** kannst du deine erworbenen Teile neu kombinieren.

| Einstellung | Auswahl |
| --- | --- |
| Länge | 20 klassische Höhen, zwei Strumpfhosen, 14 besondere Schnitte und „Keine Strümpfe“ |
| Abschluss | 16 verschiedene Ränder, Bänder und Halter |
| Stofffarbe | 128 [Farben](stoffe.md) |
| Muster | 128 [Stoffe](stoffe.md) |
| Gewebe | Blickdicht, Feinstrumpf, Hauchzart, Feinnetz, Grobnetz und Grobstrick |

Die Vorschau blendet lange Hosen und Schuhe vorübergehend aus, damit du den Rand
und den Übergang zum Fuß siehst. Deine Auswahl für diese Teile bleibt erhalten.
Die Socken liegen außen auf dem Strumpf. Unter einer langen Hose oder einem
[Stiefel](schuhe.md) kann ein Bündchen ganz oder teilweise verschwinden.

## Länge und Abschluss

![Zwanzig Schafthöhen mit demselben Sportbund, aufsteigend von links nach rechts](strumpflaengen.png)

Jede der 34 Schafthöhen lässt sich mit jedem Abschluss tragen. Beim Wechsel der Länge bleibt der
Abschluss erhalten und umgekehrt. Bei kurzen Strümpfen wird ein breites Bündchen
schmaler, damit sein Muster auf den Schaft passt. Halter enden bei niedrigen
Schnitten an einem zweiten Band am Bein. Ab dem kurzen Overknee reichen sie
bis unter die Shorts. Die Bänder und Schnallen liegen flach auf dem Bein.

![Sechzehn Abschlüsse in derselben Höhe an einem schwarzen Feinstrumpf](strumpfbuende.png)

## Overknees mit Motiv

Bei den **Katzen-Overknees** (36) ragen zwei spitze Öhrchen aus dem Bund.
Vorne sitzen Augen, Nase, Mund und Schnurrhaare, über dem Knöchel zwei helle
Streifen. Die **Kreuz-Overknees** (37) haben über jedem Knie ein umgekehrtes
silbernes Kreuz. Gekreuzte Bänder lassen außen am Bein Haut durchscheinen.
Beide Schnitte passen auch zu anderen kurzen Kleidern und Röcken. Mit Schwarz
(3), Uni und feinem Saum kommen die Motive gut zur Geltung.

## Strumpfhosen

Die beiden durchgehenden Schnitte haben einen normalen oder hohen Bund. Bei
ihnen bleibt die Auswahl des Strumpfabschlusses für den nächsten Wechsel
gespeichert. Die Hüftpartie ist blickdicht, auch bei transparentem Gewebe
an den Beinen.

## Drei Kombinationen zum Ausprobieren

- **Am Kai** passen knöchelhohe Strümpfe in Elfenbein mit Sportstreifen am Bund zu Stadtsneakern.
- **Im Büro** lässt ein schwarzer Feinstrumpf mit feinem Saum und Nadelstreifen Tattoos durchscheinen.
- **Auf der Bühne** lässt sich Bordeaux mit Overknees, Grobnetz und Bogenspitze oder Spitze mit Haltern kombinieren.

## Darstellung

[Stockings.fit](../games/linden/character/stockings.lua) nutzt die vorhandenen
Hautflächen von Bein und Fuß. Textur, Tattoos, Hautfarbe, Gelenkgewichte und
Körperform bleiben erhalten. Auf den sichtbaren Teilen setzt die Funktion
`kind = 16`, die Stofffarbe in `accent` und einen gemeinsamen Wert in `variant`.
Die 544 Kombinationen aus Höhe und Abschluss teilen sich diese Darstellung.
Nur die aufgesetzten Besätze der [Backbord-Modelle](herrenbackbord.md)
benötigen bei ausreichendem Platz ein zusätzliches Modell.

Im [Shader](../shaders/stockings.glsl) enthält `detail.w` den Wert `-64 * fields`.
In `fields` belegen Länge, Muster, Körperform, Gewebe und Abschluss ab dem
niedrigsten Bit 5, 4, 1, 3 und 4 Bits. Drei weitere Bits ab Position 17
enthalten die oberen Bits der Musternummer ab null. Bit 20 ergänzt die
Schnittnummer für Modelle ab 33. Die sechs unteren Bits des Betrags von
`detail.w` bleiben für Gesichtsdetails frei. Der [Bund](../shaders/stocking_cuffs.glsl)
verwendet Höhe und Umfang in der verformten Ruhepose. So bewegen sich Muster
und Ränder beim Abrollen mit dem Bein.

Der Schaft eines ungemusterten Feinstrumpfs lässt 57 Prozent des Kontrasts
einer Tätowierung durch, Hauchzart 79 Prozent. Bei Netzgewebe bestimmt das
Fadenmuster, wie viel Haut sichtbar bleibt. Zehen, Ferse, Halter und Stoffbänder
sind blickdicht. Die ersten 16 Muster berechnet der Shader direkt. Für die weiteren
112 Muster bindet er den gemeinsamen Stoffatlas neben der Hauttextur. Die
Anzahl der Wiederholungen rund ums Bein ist ganzzahlig, damit die seitliche
Naht keine Motive trennt.

## Prüfen

- [Alle Einstellungen](../tests/stockings.lua) durchlaufen für jede Körperform
  alle Kombinationen aus Länge, Abschluss, Farbe, Muster und Gewebe.
- [Garderobe](../tests/stockings_wardrobe.lua) prüft gespeicherte Figuren aus
  2026.12.4, Anprobe, Besitz, unabhängige Wechsel und Kombinationen mit Schuhen.
- [Passform](../tests/stockings_fit.py) vergleicht die Höhen und die Übergänge
  am Knöchel über beide Körperformen und unterschiedliche Kleidungsstücke.
- `check3d stockings` zeichnet die [Übersichten und Bildpaare](../tests/stockings_graphics.lua)
  im unsichtbaren Grafikfenster. `python3 -B tests/stockings_pixels.py build`
  prüft danach mit NumPy und Pillow die Tattoos unter Stoff, den Kontrast der
  Netze, den Übergang zu den Shorts und die Unterscheidbarkeit aller
  48 zusätzlichen Muster auf beiden Körperformen.
- `check3d footwear` zeigt den knöchelhohen Abschluss mit Blütenspitze in
  drei Phasen eines normalen Schritts an fünf verschiedenen Schuhmodellen.
