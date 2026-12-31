# Geometrievorlagen für geparkte Räder

Ein Rad gehört zum Mesh seiner Zelle. Die [Lua-Vorlage](../games/linden/scenery/city/cycle/stamp.lua)
hält Korb, Rahmen und Ständer in dieser Reihenfolge im lokalen Raum bereit. Durch die
beiden Bereichsgrenzen kann sie Korb und Ständer unabhängig weglassen. Der Korb bleibt
kantig. Für schwarze Reifen glättet sie Flanke und Schulter gemeinsam, bei heller
Flanke getrennt. Nur diese beiden Nahvarianten brauchen jeweils einmal die Glättung
mit 62°. Saatwert, Lack und Standort erzeugen keine weiteren Vorlagen. Die Bügel
werden weiterhin beim Aufbau der Zelle geglättet.

`ziel:stamp(quelle, x, y, z, yaw, palette [, first, limit])` kopiert eine untexturierte
Dreiecksliste vor dem Upload. Die [Engine](../native/graphics/geometry.cpp) dreht
Positionen und Normalen um die Y-Achse im Bogenmaß und verschiebt die Positionen.
Das optionale Intervall zählt Dreiecke ab null und schließt `limit` aus. Die Farben
der Quelle sind Palettenplätze von 1 bis 255. Jede Dreiecksecke erhält die passende
Farbe einschließlich Materialbyte. Alle drei Ecken müssen dasselbe Material haben.
Der Aufruf prüft den Bereich vor dem Anhängen und erzeugt kein eigenes GPU-Mesh.

## Nachmessen

Im Projektverzeichnis mit Release, Ninja und LuaJIT ausführen.

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --target geometry-stamp-test -j4
ctest --test-dir build -R '^geometry-stamp$' --output-on-failure
build/geometry-stamp-test benchmark
build/geometry-stamp-test benchmark mason
```

Der [Test](../tests/geometry_stamp.lua) liest die echte Möblierung der Zellen
(240, 11856) und (336, 11664). Der [Messlauf](../tests/geometry_stamp_bench.lua)
gibt die Rohwerte für die Räder samt Bügeln und für das gesamte Mobiliar aus.
Jede Adresse startet in einem eigenen Prozess. Der erste Aufbau umfasst jeweils
die Erzeugung der Vorlage, der Lua-Vergleich legt dabei die früher beim Import
erzeugten Punktlisten an. Nach vier weiteren Aufwärmpaaren folgen 31 Paare mit
wechselnder Reihenfolge. Speicherbereinigung und Ergebnisprüfung liegen außerhalb
der Messung. Die Zeiten sind CPU-Millisekunden auf einem Apple M1 Pro ohne GPU.

| Nahbereich | Dreiecke | Erster Aufbau | Warm, Median | Warm, p95 | Davon Glättung, Median |
|---|---:|---:|---:|---:|---:|
| 27 East Cut Avenue, 3 Räder | 16.154 | 12,208 → 6,331 | 8,004 → 0,354 | 8,815 → 0,495 | 3,347 → 0,147 |
| 11 Mason Street, 6 Räder | 33.036 | 21,778 → 7,459 | 16,160 → 0,822 | 16,950 → 0,977 | 6,813 → 0,383 |

Die Mediane der verstrichenen Zeit lagen bei 8,004 → 0,354 und 16,163 → 0,824 ms.
Mit dem übrigen Mobiliar sank die CPU-Zeit von 9,122 auf 1,400 bzw. von 16,497 auf
0,963 ms. In fünf frischen Clientprozessen je Fall kosteten Modulimport und erster
Aufbau zusammen im Median 14,917 → 9,421 bzw. 20,760 → 10,440 ms. In East Cut
stieg der erste Aufbau allein von 6,892 auf 7,273 ms, weil die neuen Vorlagen
erst bei Bedarf entstehen.

Die acht Vorlagen reservierten zusammen 1.049.944 Byte in ihren CPU-Vektoren.
Die Zielvektoren für die Räder belegten in der Nähe 1.835.008 → 1.805.664 bzw.
3.670.016 → 3.611.328 Byte. Die Kapazitäten hängen von der Standardbibliothek ab.

In Klint prüft CTest alle drei Sichtstufen. Bei 213 Standorten in 139 Zellen
stimmten Reihenfolge, Farben samt Material und Rendergruppen für 5.624.304 Ecken
überein. Die größte Abweichung betrug 1,92 µm für Positionen und 0,000774 für
Normalen, jeweils als euklidischer Abstand nach oben gerundet. Die Prüfgrenzen
liegen bei 4 µm und 0,001. Die Zeitwerte sind Vergleichswerte ohne Bestehensgrenze.
