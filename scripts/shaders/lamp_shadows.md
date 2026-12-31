# Nahschatten von Lampen prüfen

Im Projektstamm mit Clang und den [Shaderwerkzeugen](README.md) ausführen.
Die [CPU-Probe](../../tests/lamp_shadow_edges.cpp) bindet den [GLSL-Filter](../../shaders/lamp_shadow.glsl)
direkt in C++ ein. Clangs Vektortypen übernehmen die Achsentausche. Der simulierte
Atlas vergleicht D16-Tiefen vor der bilinearen Filterung. Alle Ausgaben bleiben temporär.

```sh
out=$(mktemp -d)
clang++ -std=c++20 -O2 tests/lamp_shadow_edges.cpp -o "$out/lamp-edges"
"$out/lamp-edges"
python3 scripts/shaders/compile.py --output "$out/gpu"
python3 scripts/shaders/compile.py --output "$out/gpu" --check
```

Bei 60 Winkeln und drei Lagen im Texel misst die Probe die Breite von 10 bis 90 %
Licht, den mittleren Versatz der halbdunklen Kontur und deren Sprünge je 2 mm.
Die alte Kante ist 320 mm hoch. Ein 20 mm hoher Körper ging im alten Tiefenversatz
ganz verloren. Er soll jetzt eng anliegen, der hohe Körper weich auslaufen.
Eine bewegte Empfangsfläche prüft die Übergänge in Schritten von 0,1 mm.

Die [Kontaktprobe](../../tests/lamp_shadow_contacts.hpp) misst 10 mm hinter dem Fuß
von Stuhlbein, Tischbein und Flasche die dunkelste Stelle im Querschnitt. Sie mittelt
neun Lagen und zählt die Abfragen der vier Messreihen unter Lampen in 1,62 und 2,40 m
Höhe. Als Kostengrenze dienen die Abfragezahlen des früheren Filters mit 0,75 Texel
Radius. An der Tür zählt der Kontrast 10 mm links und rechts der Schattenkante.
Bei 64² treffen schmale Körper in einzelnen Lagen keinen Tiefentexel.

Die Linde-Probe verwendet die projizierten Höhen von Vase und Tulpen bei 128².
Am Vasenfuß müssen im Mittel über 99 % Schatten bleiben. Die Kosten zählen bilineare
Abfragen für sechs Pendelleuchten pro Tischpunkt. Die Grafikzeit misst erst das Spiel.
64² ist eine zusätzliche Kontrollgröße. Auf der niedrigsten Geometriestufe schaltet
das Spiel die Lampenschatten ganz ab.

## Vergleich im integrierten Spiel

Nach dem zentralen Shaderbau je Stand mit derselben Kamera und demselben Treiber
ausführen. Die Ansichten `microdetails` und `finchbar` setzen die entsprechenden
Integrationszweige voraus. Für die zweite Serie `shots=build/lampen-nachher` setzen.

```sh
shots=build/lampen-vorher
./build/roleplaycity check3d microdetails "$shots" lindesalon,lindefenster,laternenfuss,klint-licht tag,nacht,nachtnass
./build/roleplaycity check3d klint "$shots" finchday,finchrain,finchentry,finchfloor,finchbar
./build/roleplaycity check3d profiles "$shots"
./build/roleplaycity check3d lamps
./build/roleplaycity check3d spots
./build/roleplaycity check3d daylight
./build/roleplaycity check3d suspension
cp build/suspension-bordstein.png "$shots/"
./build/roleplaycity check3d timing gross 4 cafe
./build/roleplaycity check3d timing gross 4 salon-nacht
./build/roleplaycity check3d timing gross 4 strasse-nachtregen
./build/roleplaycity check3d timing gross 1 salon-nacht
```

Im 1440 × 900 großen Nachtbild von Linde den Ausschnitt x 570–786, y 419–514
und die Untertassen prüfen. Auf helle Spalten am Fuß, Stufen im Blütenschatten,
flackernde Flaschen, Streifen auf schrägen Flächen und den Reifenkontakt am Bordstein
achten. Flackerwerte der Mikrodetailprobe sowie Median und p95 der Bildzeiten im
Stand und beim Gehen getrennt vergleichen. Für die Bilddifferenzen eignet sich
`python3 tests/microdetails_pixels.py build/lampen-vorher build/lampen-nachher`.
