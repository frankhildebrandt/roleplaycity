# Bildzeit in Lindenholm

## Testaufbau

Ausgangspunkt ist der ausgelieferte [Mac-Client 2026.12.5](https://github.com/frankhildebrandt/roleplaycity/commit/6cd768c35e65b127d4fbf1e116a5f1436a3e05e6). Vergleich auf demselben M5 Pro mit Metal, 2.560 × 1.600 Pixeln, gleicher Kamera, Grafikstufe 3 und unverändertem Sichtbereich. Alle Läufe warten nach jedem Bild auf die GPU. Das schließt die Wartezeit ein und verhindert, dass sich Arbeit nur in der Warteschlange aufstaut. Im normalen Spiel laufen CPU und GPU über Bildgrenzen hinweg parallel.

Die Reihenfolge war jeweils alt, neu, neu, alt. Jede Tabellenzelle ist das Mittel der beiden Läufe derselben Version. Die letzte Spalte mittelt in jedem Lauf die längsten 1 % aller Bildzeiten, einschließlich des langsamsten Bilds. Alle Zeiten in Millisekunden. Das Ziel von 40 % bezog sich auf die mittlere Zeit pro Bild auf der kombinierten Fahrt.

| Probe | Bilder je Lauf | 2026.12.5 | 2026.12.6 | Zeit gespart | Langsamste 1 % alt → neu |
| --- | ---: | ---: | ---: | ---: | ---: |
| Fahrt Stadt und Forst | 6.600 | 4,01 | 2,40 | 40,2 % | 10,18 → 5,31 |
| Davon Stadt | 4.440 | 4,23 | 2,48 | 41,3 % | 10,65 → 5,56 |
| Davon Forst | 2.160 | 3,55 | 2,22 | 37,4 % | 8,34 → 4,26 |
| 16 Figuren | 180 | 5,04 | 2,98 | 40,9 % | 9,41 → 7,31 |
| 64 Figuren | 180 | 12,73 | 6,37 | 49,9 % | 19,67 → 10,82 |
| 128 Figuren | 180 | 22,31 | 11,01 | 50,7 % | 28,82 → 17,44 |
| Neun Orte, jeweils im Stand und beim Gehen | 1.620 | 4,76 | 3,43 | 27,8 % | 12,36 → 9,02 |

Auf der kombinierten Fahrt lagen die beiden Mittelwerte bei 4,011 und 4,002 ms vor dem Umbau sowie 2,395 und 2,399 ms danach. Im neuen Stand dauerte das längste Bild 12,57 ms. Zu zweit auf derselben GPU schwankten die Zeiten stärker. Bei einer früheren Fahrt mit einem zweiten laufenden Spiel sank der Mittelwert von 4,42 auf 3,20 ms. Für die neun Orte einschließlich Regen und Innenräumen betrug die Ersparnis in zwei Messreihen rund 28 und 35 %. Die Werte sind keine Garantie für andere Rechner, für Windows oder für einen einzelnen Ort.

## Nachmessen

Die [Fahrt](../tests/stream_drive.lua) folgt festen Punkten in Stadt und Forst, jeweils beim ersten Besuch und auf der Wiederholung. Für jede Fahrt setzt sie Auto, Gang, Federung und seitliche Drift zurück und vergleicht in jedem Schritt die Strecke und die Kameraposition. Die [Figurenprobe](../tests/crowd_drive.lua) bewegt die Kamera bei Baudi 08 um lokal simulierte Personen auf acht Ringen. Sie öffnet keine Netzwerkverbindungen. Mit `roles` tragen die Gäste abwechselnd die komplette Rollengalerie auf beiden Körpermodellen. Die Bildfolge mit `capture` dient der Sichtprüfung und geht nie in die Zeitmessung ein. Der [Ortsvergleich](../tests/render_timing.lua) deckt auch Regen am Kai, die Straße bei Nacht und die Halle ab. Für einen direkten Vergleich die gleichen Messskripte in beiden Ständen verwenden und Hintergrundlast niedrig halten.

```sh
RPC_STREAM_CSV=build/fahrt.csv ./build/roleplaycity check3d stream alle 3 gross
./build/roleplaycity check3d crowd 16
./build/roleplaycity check3d crowd 64
./build/roleplaycity check3d crowd 128
./build/roleplaycity check3d timing gross 3
./build/roleplaycity check3d crowd 128 capture
./build/roleplaycity check3d crowd 128 roles
./build/roleplaycity check3d crowd 64 roles capture
```

Der letzte Aufruf schreibt zwölf Ansichten ohne Zeitmessung. Für einen getrennten Versuch mit ausgelasteter Spielsimulation und definierter Verzögerung gibt es die [Synchronisationsproben](synchronisation.md).

## Was spart Zeit?

- Die vier Höhen des Himmelslichts teilen sich dieselben Geländezugriffe. Beim Kontaktlicht bleiben alle 18 Abtastungen verfügbar. Je drei unabhängige Tiefenabfragen können gleichzeitig laufen. Lampen werden paarweise ausgewertet.
- C++ bündelt Geländeflächen, feste Objekte und die sichtbaren Teile einer Figur. Die GPU bekommt die Gelenkmatrizen einmal je Pose. Jede Schattenkamera prüft ihre Sichtbarkeit selbst.
- Eine unveränderliche Kachel darf nach dem Verlassen im [Puffer](../engine/client/mesh_cache.lua) bleiben. Die Kosten umfassen mindestens 32 KiB je Eintrag und zusammen höchstens 128 MiB je Welt. Das ist eine Grenze für die angerechneten Geometriedaten. Treiber, Lua-Objekte, aktive Geometrie und Texturen benötigen weiteren Speicher.
- Nach dem Abschicken der Zeichenbefehle nutzt der GPU-Client einen Teil der Wartezeit zum Vorbereiten der nächsten Umgebung. Beim ersten Bild, bei Aufnahmen und Sprüngen von mehr als vier Metern erfolgt die Vorbereitung vor den Schatten. Das vermeidet einen Bildwechsel mit der Beleuchtung des alten Standorts.

## Bildvergleich

34 feste Ansichten bei 1.600 × 1.000 Pixeln und Grafikstufe 3 ergeben 54,4 Millionen Bildpunkte. Auf Metal überschritten 4.311 Bildpunkte eine Differenz von zwei Stufen in mindestens einem RGB-Kanal. Die höchste Differenz zu 2026.12.5 betrug 28 von 255. Bei OpenGL waren es 19 Bildpunkte und höchstens sechs Stufen.

Die alte Vulkan-Fassung unter MoltenVK schwankte schon zwischen identischen Läufen. Insbesondere vor Baudi und im Café wich die Beleuchtung vom Metal-Bild ab. Deshalb wurde zusätzlich der neue Vulkan-Lauf wiederholt. Hier lagen sechs Bildpunkte mehr als zwei Stufen auseinander, maximal fünf. Diese Wiederholung prüft die Stabilität des neuen Stands. Sie belegt keine Pixelgleichheit mit der alten Version oder einer nativen Windows-GPU.
