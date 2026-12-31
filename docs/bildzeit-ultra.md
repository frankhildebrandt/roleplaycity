# Bildzeit auf Ultra

Protokoll vom 31. Dezember 2026 auf dem Branch `t3/ultra-bildzeit`, Ausgangsstand `d925161a`. Ziel war, die mittlere Bildzeit auf Ultra zu halbieren, ohne das Bild zu verändern. Der erste Teil beschreibt den Weg. Der zweite sammelt, was [verworfen oder zurückgestellt](#verworfen-oder-zurückgestellt) wurde und wann sich ein neuer Blick lohnt.

## Testaufbau

M5 Pro mit Metal, 2.560 × 1.600 Pixel, Profil Ultra mit SMAA und 100 % Renderauflösung. Der [Ortsvergleich](../tests/render_timing.lua) zeichnet je Szene 90 Bilder im Stand und 90 beim Gehen und wartet nach jedem Bild auf die GPU. Alter und neuer Stand liefen je Szene direkt nacheinander. Störte ein anderer Grafiktest, wurde der Lauf wiederholt.

```sh
RPC_EDGES=2 ./build/roleplaycity check3d timing gross 4 stadt
```

Die Zeiten je Durchgang stammen aus Zeitstempeln der GPU, die eine eigene Messbibliothek zwischen Metal und dem Spiel aufzeichnet. Sie liegt nicht im Repository. Bei ausgeschalteten Bausteinen zeigt der Unterschied nur, was höchstens zu holen ist.

## Ergebnis

Mittlere Bildzeit in Millisekunden, einmal gemessen:

| Szene | Vorher | Nachher | Gespart |
| --- | ---: | ---: | ---: |
| `stadt` | 28,1 | 11,9 | 58 % |
| `kai-mittag` | 33,8 | 13,2 | 61 % |
| `kai-regen` | 39,8 | 14,6 | 63 % |
| `pass` | 23,0 | 10,5 | 55 % |
| `forst` | 23,8 | 10,8 | 55 % |
| `cafe` | 40,0 | 10,8 | 73 % |
| `strasse-nachtregen` | 40,3 | 15,2 | 62 % |
| `salon-nacht` | 46,4 | 13,4 | 71 % |
| `baudi-halle` | 38,4 | 11,7 | 70 % |
| `personen-nacht` | 41,3 | 17,0 | 59 % |
| **Mittel** | **35,5** | **12,9** | **64 %** |

### Gegenprobe auf einem M1 Pro

Gleicher Aufbau auf einem zweiten Mac (M1 Pro, 16 GPU-Kerne, 32 GB, macOS 27.2.1, am Netzteil). Die Tabelle zeigt das Mittel aus zwei Durchgängen, der zweite in umgekehrter Reihenfolge. Je Szene wichen sie höchstens 0,3 % voneinander ab.

| Szene | Vorher | Nachher | Gespart |
| --- | ---: | ---: | ---: |
| `stadt` | 111,8 | 36,2 | 68 % |
| `kai-mittag` | 136,1 | 40,2 | 70 % |
| `kai-regen` | 162,0 | 42,7 | 74 % |
| `pass` | 90,6 | 30,5 | 66 % |
| `forst` | 92,6 | 31,8 | 66 % |
| `cafe` | 162,8 | 28,1 | 83 % |
| `strasse-nachtregen` | 154,5 | 40,6 | 74 % |
| `salon-nacht` | 167,3 | 30,6 | 82 % |
| `baudi-halle` | 145,9 | 29,4 | 80 % |
| `personen-nacht` | 171,7 | 53,4 | 69 % |
| **Mittel** | **139,5** | **36,3** | **74 %** |

Der ältere Chip gewinnt mehr, bleibt auf Ultra in dieser Auflösung aber bei rund 28 Bildern pro Sekunde.

### Noch nicht gemessen

Nicht gemessen sind Vulkan, Windows, Linux und kleinere Renderauflösungen. Bei 67 oder 77 % fällt der Gewinn vermutlich kleiner aus, weil die feste Arbeit je Bild gleich bleibt.

## Was die Zeit gekostet hat

Die CPU brauchte rund 2,5 ms, die GPU den Rest. Am Kai entfielen 26 ms allein auf den Hauptdurchgang, alle übrigen Durchgänge zusammen kamen auf rund 5 ms.

In `stadt` fiel der Hauptdurchgang von 21 auf 3,4 ms, sobald [world.fs](../shaders/world.fs) nur eine Farbe ausgab. Weiche Schattenränder kosteten per Schalter 3 bis 4 ms, aus dem Code entfernt aber rund 7 ms. Die GPU bezahlte also auch für Code, der nicht lief. Damit war die Größe der Programme das Problem und nicht die Zahl der Dreiecke.

## Was geändert wurde

| Schritt | Wirkung |
| --- | --- |
| Ein kleines Programm je Oberfläche, Dreiecke beim Hochladen danach sortiert | `stadt`: Hauptdurchgang 21 → 5 ms. Der größte Teil des Gewinns |
| Eigene Programme für Haut, Haare, Strähnen, Kleidung und Maschen | `personen-nacht`: Hauptdurchgang 14,3 → 8,1 ms |
| [still.fs](../shaders/still.fs) glättet im Stand nur die Kanten | 0,5 ms im Stand |
| Lichtkegel immer in halber Auflösung | 1,35 → 0,42 ms bei Regen in der Nacht, Bildunterschied im Mittel höchstens 0,016 von 255 |
| Sonnenstrahlen mit 8 statt 14 Schritten | 0,62 → 0,44 ms |
| Kein Spiegelstrahl fürs Hitzeflimmern außerhalb des flachen Blicks, keine Sonnenabfrage auf abgewandten, trockenen Flächen | `kai-mittag`: Hauptdurchgang 6,3 → 5,4 ms |
| Keine Suche nach weichen Schattenrändern unter geschlossener Wolkendecke | Zusammen mit dem Schritt darüber bei Regen 1,1 ms |

Wie die Programme zusammenhängen, steht unter [Kleine Programme je Oberfläche](grafik.md#kleine-programme-je-oberfläche).

Die Option **Lichtkegel** kennt nur noch **Aus** und **Ein**. Gespeicherte Profile mit der früheren Stufe **Ultra** lesen sich als **Ein** und bleiben gültig.

## Geprüft

- 52 feste Ansichten auf Ultra gegen den alten Stand: im Mittel meist höchstens 0,12 von 255 Unterschied, `salon-platz` 0,92. `strand-regenbogen` wich in der Reihe stärker ab, weil sich die Belichtung noch anpasste. Einzeln aufgenommen stimmen die Mittelwerte beider Stände überein.
- Alle 246 Tests aus `ctest` und die Grafikprüfungen zu den geänderten Teilen laufen durch.
- `check3d folds` schlägt fehl, im Ausgangsstand ebenso ([folds.lua](../tests/folds.lua), Glanz des Lederanzugs).
- Die OpenGL-Referenz wurde nur übersetzt und nicht im Bild verglichen.

## Verworfen oder zurückgestellt

### Gebaut, gemessen und verworfen

| Idee | Befund | Wieder ansehen, wenn |
| --- | --- | --- |
| Wolkenvolumen in 64 statt 32 Streifen | Spart rund 0,2 ms, aber ein Wetterwechsel kommt am Himmel doppelt so spät an. `check3d billows` schlägt an | der Umlauf nur bei ruhigem Wetter langsamer werden darf |
| Umgebungsschatten aus halb so großer Tiefenkarte | Bleibt bei 0,71 ms | eine Tiefenpyramide gebaut wird. Mit künstlich kleinem Suchradius sank der Durchgang auf 0,38 ms, teuer sind also die weit verstreuten Zugriffe |
| Schräge Nahebene statt Schnittabstand im Spiegelbild des Wassers | Unverändert 1,3 ms für Eckpunkte. Das Beschneiden selbst kostet | Geometrie unter dem Wasserspiegel schon vor dem Zeichnen wegfällt. Ohne Beschneiden waren es 0,72 ms |
| Schlanker Eckpunkt-Shader für Wände und Boden | 0,1 ms | Eckpunkte zum Engpass werden |
| Gleiche Eckpunkte über den Index teilen | Kein messbarer Gewinn, dafür mehr Arbeit beim Hochladen | Modelle deutlich mehr gemeinsame Eckpunkte haben. Hier war es ein knappes Viertel |
| Figuren deckend und ohne `discard` | Kein messbarer Gewinn | viele Figuren hintereinander stehen |
| Schnee, Tauchen, Kontaktlicht und Fensterlicht aus Wand und Boden auslagern | Kein messbarer Gewinn | eines davon deutlich wächst |

### Nur abgeschätzt

| Idee | Warum zurückgestellt | Höchstens zu holen |
| --- | --- | --- |
| Weiche Sonnenschatten in halber Auflösung | Braucht einen eigenen Durchgang und einen Ersatzweg für Figuren, Laub und Scheiben | 0,5 bis 0,9 ms, der größte einzelne Effekt im Hauptdurchgang |
| Wolkenvolumen in Innenräumen auslassen | Der Himmel bleibt durch Fenster sichtbar. Es bräuchte eine sichere Prüfung, ob er im Bild ist | 0,4 ms im Café, im Salon und in der Halle |
| Spiegelbild des Wassers verkleinern | Ändert das Bild. **Spiegelungen** lässt sich schon einzeln herunterstellen | Ein Teil von rund 2,2 bis 2,6 ms bei Regen |
| Bewegungsunschärfe vereinfachen | Kostet nur beim Gehen und ist schon schlank | 0,5 ms |
| Lua und CPU | Rund 2 ms, ohne einzelnen Schwerpunkt. `scene.render` braucht 0,57 ms, `scene.update` 0,33 ms | Wenig, solange die GPU bremst. Bei niedriger Auflösung oder vielen Figuren neu messen |
| Alles-Programm beim Wechsel der Detailstufe aufteilen | [transition.fs](../shaders/transition.fs) zeichnet nur kurz und wenige Kacheln | Nicht gemessen. Bei schneller Fahrt könnte es Spitzen verursachen |

### Aus der Recherche nicht angegangen

- **Kleinere Renderauflösung mit Hochrechnen:** 67 und 77 % gibt es samt TAA schon als Option. Als Standard für Ultra hätte sie den Vergleich verfälscht, weil weniger Bildpunkte jede Zahl verbessern. Für noch mehr Leistung ist das der nächste große Hebel, dann mit Bildvergleich gegen MetalFX.
- **Verdeckte Objekte weglassen (Hi-Z):** Der Renderer verwirft schon alles außerhalb des Blickfelds und zeichnet von vorn nach hinten. In `stadt` kosteten alle Eckpunkte des Hauptdurchgangs 1,4 ms. Interessant wird es bei dichterer Bebauung.
- **Nanite, Meshlets, Zeichnen allein durch die GPU:** Großer Umbau, und SDL GPU bietet keine Mesh-Shader. Am Kai waren es rund 0,9 Millionen Dreiecke im Hauptdurchgang. Das ist keine Menge, die solche Technik verlangt.
- **Schatten zwischenspeichern:** Gibt es für die zwei weiten Karten. Die nahe Karte entsteht jedes Bild neu, weil sich Figuren und Fahrzeuge darin bewegen, und kostet 0,3 bis 0,8 ms. Feste und bewegte Teile zu trennen wäre möglich.
- **Deferred, Clustered Lighting, MegaLights:** Lampen kosteten vor dem Umbau rund 2 bis 3 ms, danach am Kai höchstens 0,6 ms. In `stadt` war diese Probe gestört. Für Plätze mit sehr vielen Lampen neu prüfen.
- **Gröbere Detailstufen und HLOD:** Hätten das Bild verändert und an der Größe der Programme nichts geändert.
- **Zwischenbilder erzeugen:** Erhöht die Bildrate auf dem Papier, verkürzt aber keine Renderzeit und verzögert die Eingabe.
- **Virtuelle Texturen, Streaming, gestufte Simulation:** Betreffen Speicher, Ladezeiten und CPU. Das war hier nicht der Engpass.

### Reihenfolge für später

1. 67 oder 77 % Renderauflösung mit TAA und MetalFX bewerten. Das ist der größte Hebel.
2. Nahe Schattenkarte in feste und bewegte Teile trennen.
3. Weiche Sonnenschatten in halber Auflösung.
4. Geometrie unter dem Wasserspiegel vor dem Spiegelbild aussortieren.
5. Wolkenvolumen in Innenräumen auslassen.

Vor jedem Schritt neu messen. Die Zahlen gelten für diesen Stand und diesen Mac.
