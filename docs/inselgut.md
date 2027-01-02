# Inselgut für Lindenholm

Die 15 Objekte lassen sich einzeln platzieren. Jedes hat einen eingebetteten RGB-Atlas, drei Detailstufen und eine bis vier Kollisionsboxen. Die fertigen GLBs belegen zusammen 6.341.104 Byte, mit den 15 Manifesten 6.348.438 Byte (6,05 MiB). Das Paket enthält eigene Modelle und gezeichnete Texturen. Die Referenzfotos sind keine Bestandteile der Dateien.

## Maße und Aufwand

Die Außenmaße in Metern stammen aus den Manifesten. Die drei Dreieckszahlen gelten pro Exemplar für LOD0, LOD1 und LOD2. Jede Detailstufe braucht genau einen Zeichenaufruf pro Modell und Renderdurchgang. Identische Exemplare derselben Stufe zeichnet die Engine zusammen.

| Objekt-ID | Breite × Tiefe × Höhe | Dreiecke | Boxen |
| --- | --- | --- | ---: |
| `inselgut_rad_mint` | 1,860 × 0,632 × 1,164 | 9.824 / 2.092 / 258 | 2 |
| `inselgut_rad_rot` | 1,860 × 0,632 × 1,164 | 9.936 / 2.200 / 258 | 2 |
| `inselgut_radstaender` | 2,357 × 0,500 × 0,442 | 2.464 / 660 / 228 | 1 |
| `inselgut_rosen_rosa` | 2,398 × 0,851 × 1,085 | 15.796 / 884 / 102 | 1 |
| `inselgut_rosen_rot` | 2,398 × 0,873 × 1,086 | 15.124 / 884 / 102 | 1 |
| `inselgut_zaun` | 2,398 × 0,121 × 0,900 | 1.576 / 360 / 228 | 1 |
| `inselgut_bank` | 1,940 × 0,647 × 0,929 | 3.624 / 804 / 96 | 1 |
| `inselgut_bank_weiss` | 1,923 × 0,627 × 0,969 | 2.516 / 492 / 108 | 1 |
| `inselgut_blumenstand` | 2,610 × 1,720 × 2,653 | 14.136 / 2.596 / 276 | 4 |
| `inselgut_marktstand` | 2,610 × 1,720 × 2,653 | 16.812 / 2.098 / 196 | 4 |
| `inselgut_ortsplan` | 1,650 × 0,360 × 2,180 | 1.772 / 268 / 76 | 1 |
| `inselgut_wegweiser` | 1,650 × 0,280 × 2,530 | 2.196 / 684 / 124 | 2 |
| `inselgut_briefkasten` | 0,490 × 0,369 × 1,460 | 2.228 / 572 / 64 | 1 |
| `inselgut_reusen` | 1,288 × 0,821 × 0,975 | 12.608 / 1.462 / 120 | 2 |
| `inselgut_taukiste` | 0,917 × 0,647 × 0,634 | 11.806 / 1.114 / 84 | 1 |

## Platzierung

Die Objekte stehen auf dem Boden. Bei `yaw = 0` zeigt die Vorderseite nach **+Z**, die Breite verläuft entlang X. Der lokale Ursprung ist der Aufbaupunkt. Überstehende Teile wie Rücklicht oder loses Tau können die Mitte der Hüllbox leicht verschieben. Alle Farben sind im Atlas enthalten. Ein RGBA-Wert in Lua ist entbehrlich.

**Räder.** Die Fahrtrichtung ist +X. Das mintgrüne Rad hat einen tiefen Einstieg und Weidenkorb, das rote einen höheren Rahmen, einen Lattenkorb und eine einzelne Satteltasche. Beide haben 28-Zoll-Laufräder, Schutzbleche, Gepäckträger und einen eigenen Seitenständer. Die drei Stellplätze sind unabhängig belegbar. Im folgenden Beispiel liegen die Vorderradnaben bei lokalem `z = 0.305` und die Hinterräder auf der Seite +Z.

```lua
local park = objects:group({x = 0, z = 0, yaw = 0})
park:place("inselgut_radstaender", {})
park:place("inselgut_rad_rot",  {x = -.78, z = .86, yaw = 90})
park:place("inselgut_rad_mint", {x =    0, z = .86, yaw = 90})
park:place("inselgut_rad_rot",  {x =  .78, z = .86, yaw = 90})
```

**Hecken und Zaun.** Beide Rosenfarben enthalten einen Friesenwall mit zwei Steinlagen und abgeschlossenen Stirnseiten. Hecken und weißer Lattenzaun lassen sich mit `dx = 2.40` aneinanderreihen. Bei parallelem Verlauf liegen die Mittellinien von Hecke und Zaun im Musteraufbau 0,53 m auseinander.

**Bänke.** Die Holzbank mit Gusseisenwangen und die weiße Küstenbank haben dieselbe Sitzhöhe von 0,48 m. Beide Plätze blicken nach +Z. Die Definitionen einmal vor der ersten Platzierung registrieren. Der [Modelltest](../tests/inselgut.lua) setzt die Testpersonen bei lokalem `z = 0.94` vor die Bank. Der [Straßentest](../tests/neighbours.lua) prüft mit zwei Personen alle 65 Bänke auf der Insel. Er hält vor beiden Plätzen den Bereich von 0,85 bis 1,35 m frei und prüft, dass beide wieder an ihrer ursprünglichen Stelle aufstehen.

```lua
local seats = {{x = -.46, z = .0725}, {x = .46, z = .0725}}
objects:define("inselgut_bank", {seats = seats})
objects:define("inselgut_bank_weiss", {seats = seats})
```

**Markt.** Der Blumenstand hat vier Straußeimer. Der Obststand zeigt Äpfel, Birnen, Pfirsiche und Pflaumen in geneigten Kisten sowie eine Hängewaage. Kunden stehen auf der Seite +Z, der Zugang hinter die Theke liegt auf −Z. Für Personal ist `x = 0, z = -.41` bei 0,32 m Spielerradius frei. Die vier Boxen decken Theke, hintere Pfosten und Dach ab. Unter dem Dach bleiben 2,12 m frei.

**Orientierung.** Der überdachte Ortsplan zeigt die Insel mit Norden oben und einen Ausschnitt der Altstadt. Küste, See, Straßen und Ortsdaten kommen beim Bau aus dem Spielatlas. Die Karte hat keine ortsfeste Standortmarkierung. Am beidseitigen Wegweiser liegen Westhafen und Tannenpass in Richtung −X, Oststrand und Silbersee in Richtung +X. Das passt zu einer Ost-West-Verzweigung nahe der Altstadt. Beim Briefkasten zeigen die Klappe und das Leerungsschild nach +Z. Schilder, Preise und Leerungszeiten sind Dekoration.

**Hafen.** Die drei gestapelten Reusen öffnen sich nach beiden Seiten der Z-Achse. Die Nummernschilder und das lose Ende der Trosse an der Taukiste liegen auf +Z.

## Offline bauen und prüfen

Vom Projektstamm aus werden Python ab 3.11 mit den [Shop-Abhängigkeiten](../examples/shop/requirements.txt) und LuaJIT im Suchpfad benötigt. Der [Generator](../examples/inselleben/build.py) verwendet Greenware 0.1.7, NumPy, Pillow und den vorhandenen Objektimport. [Die Kartenquelle](../examples/inselleben/atlas.lua) liest die lokalen Inselmodule. Schriftzüge verwenden die [Schriftauswahl des Cafés](../examples/cafe/schrift.py). Für einen bytegleichen Neuaufbau sind Pillow 13.0.0 und dieselben Schriftdateien und Kartendaten nötig. Die ausgelieferten Beschriftungen verwenden Georgia und Arial Bold unter macOS.

```sh
python3 examples/inselleben/build.py
luajit tests/inselgut.lua
python3 examples/inselleben/check.py
sh examples/inselleben/render.sh
```

Der Generator schreibt die Quell-GLBs mit den Kollisionsknoten nach `build-next-inselgut/work` und das importierte Paar `model.glb` und `manifest.lua` pro ID nach `assets/objects`. Ein einzelner Probeimport ist beispielsweise mit `python3 examples/inselleben/build.py inselgut_rad_mint --output build-next-inselgut/probe` möglich.

Der [Lua-Test](../tests/inselgut.lua) lädt alle Modelle in eine eigene flache Welt und prüft Maße, Kollisionswege, Sitzen und Aufstehen, Reihenanschlüsse, den belegten Radständer und die LOD-Wahl. Der [Geometrietest](../examples/inselleben/check.py) vergleicht den Neuaufbau im Speicher mit dem Katalog. Er prüft zusätzlich die eingebetteten PNGs, UVs, Bodenkontakt, Normalen und gleichgerichtete koplanare Überlappungen aller 45 Meshes.

Der [Grafiktest](../examples/inselleben/render.sh) kopiert `build-public/roleplaycity`, die benötigten Lua-Module, Shader und Modelle in ein neues Verzeichnis unter `build-next-inselgut`. Er lädt die GLBs mit dem echten Client-Renderer in einem unsichtbaren Fenster. Die Ausgabe nennt das Verzeichnis der PNGs. Es entstehen sechs Ansichten je Objekt und 14 Gruppen- und Detailansichten. Für eine Auswahl werden die Namen ohne Präfix übergeben, etwa `sh examples/inselleben/render.sh rad_mint bank`.

In der Testszene mit zwei Exemplaren je Modell meldet der Farbpass bei allen drei Stufen jeweils 30 Instanzen und 15 Zeichenaufrufe. Die Kamerapositionen bei 8, 28 und 72 m ergeben 244.836, 34.340 und 4.640 Dreiecke. Diese Zahlen betreffen die Testszene ohne Boden, Schatten und Spielfiguren.
