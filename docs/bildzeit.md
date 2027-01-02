# Bildzeit in Lindenholm

Die Arbeit an der Ultra-Stufe steht in einem [eigenen Protokoll](bildzeit-ultra.md).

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

## Viele verschiedene Outfits auf der erweiterten Insel

Mit 45 Treffpunkten und 31 Rollenlooks füllte der Client den Speicher für
übersetzte Lua-Pfade bereits bei der Kamerafahrt über den Vorplatz. In einer
getrennten Diagnose mit 128 lokal animierten Figuren hat LuaJIT diesen Speicher
während 180 Messbildern 14-mal geleert. Immer wieder dieselben Schleifen zu
übersetzen kostet Zeit.

[Der Client](../engine/main.lua) wartet deshalb länger, bevor er eine Schleife
oder eine Abzweigung übersetzt. Für die oft ausgeführten Pfade lässt er Platz
für 16.384 Traces und 16 MiB Maschinencode. Das sind Obergrenzen.
Spielserver und Launcher behalten ihre bisherigen Einstellungen. Details zu den
[Optionen](https://luajit.org/ext_jit.html#jit_opt) und den
[Standardwerten](https://github.com/LuaJIT/LuaJIT/blob/v2.1/src/lj_jit.h) stehen bei LuaJIT.

Auf demselben M5 Pro lief jede Einstellung zweimal mit identischen Spielinhalten
bei 2.560 × 1.600 Pixeln auf Stufe 3 mit Metal. Die Reihenfolge wurde im zweiten
Durchlauf umgekehrt. Der Diagnosezähler und die Bildschirmaufnahmen waren aus.
Die Werte in Millisekunden enthalten das Warten auf die GPU. Die Tabelle mittelt
beide Läufe. Die Pfeile führen vom Standard zur angepassten Einstellung. Das
95. Perzentil ist die Zeit, in der 95 % der Bilder fertig waren.

| Probe | Bilder je Lauf | Standard | Angepasst | 95. Perzentil | Langsamste 1 % |
| --- | ---: | ---: | ---: | ---: | ---: |
| Stadt und Forst | 6.600 | 4,89 | 4,52 | 9,04 → 7,02 | 11,84 → 8,25 |
| Davon Stadt | 4.440 | 5,41 | 4,78 | 9,44 → 7,22 | 12,04 → 8,42 |
| Davon Forst | 2.160 | 3,82 | 4,00 | 5,29 → 6,31 | 9,15 → 6,93 |
| Neun Szenen, stehend und gehend | 1.620 | 4,95 | 4,19 | 8,08 → 6,82 | 13,38 → 9,98 |
| 128 Figuren mit Startvorlagen | 180 | 16,36 | 16,09 | 22,45 → 18,40 | 29,12 → 24,57 |
| 128 Figuren mit Rollenlooks | 180 | 20,01 | 17,09 | 29,07 → 19,00 | 32,50 → 21,42 |
| 64 Figuren mit Rollenlooks | 180 | 12,11 | 13,15 | 15,99 → 15,83 | 23,16 → 18,30 |
| 16 Figuren mit Rollenlooks | 180 | 5,12 | 5,02 | 7,08 → 6,96 | 10,19 → 9,86 |

Die CPU-Zeit für die 128 lokal animierten Figuren mit Rollenlooks ging
im Mittel von 9,40 auf 6,17 ms zurück.
Die gesamte Bildzeit sank in dieser Probe um 14,6 %.
Die Messung erfasst weder Netzwerklast noch Verbindungen von 128 Spielern.

Die mittlere Bildzeit stieg im Forst um 0,18 ms und bei 64 Rollenlooks um
1,04 ms. Die langsamsten 1 % der Bilder wurden in beiden Szenen schneller.
Der Vergleich entstand vor der Anpassung der offenen Jacken.

## Glaswand im Motorradladen

Highside Cycles brauchte nach der Einrichtung deutlich länger als die baugleiche, fast leere Halle von Halcyon. Teuer war vor allem die Glaswand zur Werkstatt: Jede Scheibe rechnete für alle Lampen im Umkreis die weichen Ränder, Kontaktschatten und Schatten der Figuren, obwohl davon nur eine blasse Spiegelung bleibt. Seit sie je Lampe einmal vergleicht, sinkt die Zeit beim Umschauen.

Gemessen auf dem M5 Pro mit Metal bei 2.560 × 1.600 Pixeln und Grafikstufe 3. Die Werte in Millisekunden sind Mediane aus vier Runden in der Reihenfolge alt, neu, neu, alt.

| Ort und Blick | Alt | Neu |
| --- | ---: | ---: |
| Highside, Halle, Tag, Stand | 16,9 | 16,8 |
| Highside, Halle, Tag, Drehung | 22,6 | 20,7 |
| Highside, Halle, Nacht, Stand | 17,3 | 17,5 |
| Highside, Halle, Nacht, Drehung | 23,5 | 21,7 |
| Halcyon, Halle, Tag, Drehung | 16,2 | 15,6 |
| Halcyon, Halle, Nacht, Drehung | 17,9 | 17,1 |

In acht Blickrichtungen wichen höchstens 0,006 % der Bildpunkte um mehr als 2 von 255 Stufen ab. Von der übrigen Zeit entfallen rund 2 ms auf die 18 kleinen Lampen der Einrichtung. Die Dreiecke der Möbel fallen kaum ins Gewicht.

## Fremde Figuren kommen in Sicht

Bis 2027.01.3 entstand eine neue Figur in einem einzigen Bild. Modelle lesen, Schnitte
anpassen, Texturen entpacken und Haare wachsen lassen hielten das Spiel so lange an.
Diese Arbeit erledigen jetzt andere Threads. [backstage.lua](../games/linden/character/backstage.lua)
gibt sie ab und macht in einem späteren Bild weiter. Alle fremden Figuren zusammen
bekommen dafür 2 ms pro Bild, dazu höchstens eine Textur, die gerade zur Grafikkarte geht.
Eine neue Figur bleibt unsichtbar, bis alles sitzt. Körperhaar wächst erst ab 14 m
Entfernung, dort blendet der Shader es ein.

Gemessen mit [24 bunt angezogenen Fremden](../tests/arrival_cast.lua): die längste zusätzliche
CPU-Zeit des Hauptfadens in einem Bild, in ms. Median und Spanne aus vier alten und
fünf neuen Läufen im Wechsel auf einem M5 Pro. Der Rechner war nicht ruhig, die Last
lag zwischen 8 und 42.

| Phase | vorher | nachher |
| --- | ---: | ---: |
| Kalt, einzeln nacheinander | 61,6 (59,3 bis 77,6) | 3,6 (2,4 bis 4,6) |
| Kalt, zwölf gleichzeitig | 520,6 (477,9 bis 539,5) | 4,1 (2,5 bis 7,4) |
| Warm, zwölf gleichzeitig | 25,7 (22,1 bis 43,9) | 2,9 (2,0 bis 4,0) |
| Warm, einzeln nacheinander | 32,1 (29,8 bis 35,2) | 4,3 (3,0 bis 7,5) |

Dafür dauert es länger, bis jemand vollständig ist und erscheint: einzeln bis zu 31 Bilder statt 12,
bei zwölf gleichzeitig bis zu 69 statt 22.

```sh
./build/roleplaycity check3d auftauchen build/auftauchen.csv
./build/roleplaycity check3d ankunftsbilder
./build/roleplaycity test arrivals
```

`auftauchen` misst und nennt die teuersten Schritte. `ankunftsbilder` vergleicht sofort und
nach und nach angezogene Figuren im Bild. `arrivals` zählt Schritte ohne echte Uhr und
schlägt an, sobald wieder schwere Arbeit im Bild landet.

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
- Die drei Clubs in Klint sind bis auf die Fassade geschlossen. Steht die Kamera darin, zeichnet der Client die Stadt hinter der Rückwand nicht ([outlook.lua](../games/linden/klint/clubs/outlook.lua)). In den Ruby Rooms entfällt ab 5 m hinter der Tür auch die Straße, weil der Empfang zweimal abbiegt. Schatten und der Blick durch Tür und Fenster bleiben vollständig.
- Eine unveränderliche Kachel darf nach dem Verlassen im [Puffer](../engine/client/mesh_cache.lua) bleiben. Die Kosten umfassen mindestens 32 KiB je Eintrag und zusammen höchstens 128 MiB je Welt. Das ist eine Grenze für die angerechneten Geometriedaten. Treiber, Lua-Objekte, aktive Geometrie und Texturen benötigen weiteren Speicher.
- Nach dem Abschicken der Zeichenbefehle nutzt der GPU-Client einen Teil der Wartezeit zum Vorbereiten der nächsten Umgebung. Beim ersten Bild, bei Aufnahmen und Sprüngen von mehr als vier Metern erfolgt die Vorbereitung vor den Schatten. Das vermeidet einen Bildwechsel mit der Beleuchtung des alten Standorts.

## Bildvergleich

34 feste Ansichten bei 1.600 × 1.000 Pixeln und Grafikstufe 3 ergeben 54,4 Millionen Bildpunkte. Auf Metal überschritten 4.311 Bildpunkte eine Differenz von zwei Stufen in mindestens einem RGB-Kanal. Die höchste Differenz zu 2026.12.5 betrug 28 von 255. Bei OpenGL waren es 19 Bildpunkte und höchstens sechs Stufen.

Die alte Vulkan-Fassung unter MoltenVK schwankte schon zwischen identischen Läufen. Insbesondere vor Baudi und im Café wich die Beleuchtung vom Metal-Bild ab. Deshalb wurde zusätzlich der neue Vulkan-Lauf wiederholt. Hier lagen sechs Bildpunkte mehr als zwei Stufen auseinander, maximal fünf. Diese Wiederholung prüft die Stabilität des neuen Stands. Sie belegt keine Pixelgleichheit mit der alten Version oder einer nativen Windows-GPU.
