# Nachbarhäuser auf Lindenholm

[Coastline](../games/linden/scenery/buildings/coastline/init.lua) zeichnet geschlossene Nachbarhäuser für Ladenzeilen und Dorfstraßen. Die Türen sind Kulisse. Das Modul schreibt in die Geometrie der Kachel und legt weder Standorte noch Kollisionen oder Interaktionen an. Der Weltplan liefert die Grundstücke.

## Einbau

```lua
local Coastline = require("games.linden.scenery.buildings.coastline")

draw.frontage = Coastline.shop
draw.captain = Coastline.home
```

Beide Funktionen erhalten wie `Homes.cottage` das vorhandene `Kit.new(g, b, detail)` und `b`. Im Beschriftungsdurchlauf ruft `Buildings.label` für die Detailstufen 0 und 1 `Coastline.label(fonts, b, x, z)` auf. Hier sind `x, z` der **Weltmittelpunkt** des Hauses. Im Kit sind `b.x, b.z` dagegen kachellokal. Der Zeichenweg muss `name`, `yaw`, `joinLeft` und `joinRight` beim Umrechnen der Koordinaten erhalten.

`b.y` ist die Geländehöhe, `b.h` die Bauhöhe darüber. Die Wände reichen 1,5 m ins Gelände. `b.w` bezeichnet immer die Ausdehnung entlang X und `b.d` entlang Z. Alle Maße sind Meter. Die getesteten Größen beziehen sich auf die Straßenansicht.

| `b.kind` | Frontbreite | Tiefe | Höhe |
| --- | ---: | ---: | ---: |
| `frontage` | 7–14 | 8–16 | 9–16 |
| `captain` | 10–18 | 8–13 | 7,2–10 |

| `b.yaw` in Grad | `b.facing` | Front | Rechts von der Straße gesehen | Frontbreite |
| --- | ---: | --- | --- | --- |
| fehlt oder 0 | 1 | +Z | +X | `b.w` |
| fehlt oder 0 | −1 | −Z | −X | `b.w` |
| 90 | 1 | +X | −Z | `b.d` |
| 90 | −1 | −X | +Z | `b.d` |

### Direkt anbauen

Von der Straße aus bekommt das linke Haus `joinRight = true` und das rechte Haus `joinLeft = true`. Ein Mittelhaus erhält beides. Die Mittelpunkte liegen entlang der Zeile um die halbe Summe der beiden Frontbreiten auseinander. Bei unterschiedlichen Tiefen richtet man die Vorderkanten bündig aus. Für eine Front nach +Z gilt dafür `b.z + b.d / 2` als gemeinsame Flucht.

An der gemeinsamen Seite schließt eine Wand die 31 cm bis zur Grundstücksgrenze. Seitenfenster, Gauben und Fallrohre entfallen dort. An einem Durchgang bleiben beide einander zugewandten Seiten frei. Die [Teststraße](../tests/coastline_scene.lua) zeigt zwei Paare mit 2,10 m Durchgang und zwei gegenüberliegende geschlossene Viererreihen.

Vorne und hinten bleiben je 48 cm für Laibungen, Stufen und Blumenkästen. Nur Markisen und Schilder samt Konsolen ragen vorn über die Grundfläche hinaus. Ihre Unterkante liegt mindestens 2,55 m über `b.y`. Der äußerste Beschlag reicht 1,774 m vor die Grundstücksgrenze. Beim Setzen von Bäumen und Laternen diesen Raum freihalten.

## Formen und Namen

Der ganzzahlige `b.seed` wählt die Form sowie Farben, Fensterlicht und die Lage der Ladentür. Mit Schritten von vier bleibt die Grundform erhalten.

| `b.seed % 4` | Ladenhaus | Kapitänshaus |
| ---: | --- | --- |
| 0 | Traufhaus mit Putz, rotem Dach und Giebelgauben | Weißer Putz, Reetkrüppelwalm, Klappläden und Fächeroberlicht |
| 1 | Holzgiebel mit Schieferdach | Backstein, rote Pfannen und Friesengiebel |
| 2 | Mansarddach, Schleppgaube und französischer Balkon | Backsteinlanghaus mit Reet und vorgezogenem Eingangsgiebel |
| 3 | Backstein mit Treppengiebel und hellen Abdeckungen | Holzhaus im Cape-Cod-Stil mit rotem Dach und Dreiecksportal |

Für Reet nutzt das Dach die vorhandene, braun abgetönte Grasstruktur mit modellierten Traufen und First. Die Ladenfront verwendet `b.name` einmal auf dem Fries. Die [Firmenfarbe und das Bildzeichen](reklame.md) bestimmen die Gestaltung des optionalen Auslegers. Je nach Firma misst `fonts.serif` oder `fonts.bold` den Namen für den Fries aus. Unbenannte Geschäfte und Wohnhäuser bleiben unbeschriftet.

## Lokale Prüfung

`luajit tests/coastline.lua` prüft 1.520 Hausgeometrien mit vier Blickrichtungen und Detailstufen, freien und angebauten Seiten sowie unterschiedlichen Detailstufen am selben Anschluss. Die [Messgeometrie](../tests/coastline_probe.lua) kontrolliert Grenzen, Fassadenflächen, Glasnormalen, Schriftpositionen und Dreiecksbudgets. Sie sucht auch nach verschiedenfarbigen Überdeckungen gleichgerichteter achsenparalleler Flächen. Schräge und gebogene Teile werden zusätzlich im Bild geprüft.

Für die isolierte Probe einmalig im Projektstamm eine eigene Ressourcenwurzel mit dem vorhandenen Grafikprogramm anlegen. Diese Verknüpfungen betreffen nur die Testwurzel.

```sh
out=build-next-coastline
mkdir -p "$out/tests"
cp build-public/roleplaycity "$out/"
cp -R engine shaders "$out/"
ln -s ../games "$out/games"
ln -s ../../tests/coastline_graphics.lua "$out/tests/graphics.lua"
ln -s ../../tests/coastline_scene.lua "$out/tests/coastline_scene.lua"
ln -s ../../tests/coastline_flicker.lua "$out/tests/coastline_flicker.lua"
ln -s ../../tests/coastline_cost.lua "$out/tests/run.lua"
```

```sh
./build-next-coastline/roleplaycity test coastline_cost
./build-next-coastline/roleplaycity check3d coastline views
./build-next-coastline/roleplaycity check3d coastline lod lod
./build-next-coastline/roleplaycity check3d coastline views flicker
./build-next-coastline/roleplaycity check3d coastline views flicker bare
```

Die [Grafikprobe](../tests/coastline_graphics.lua) rendert 17 Ansichten und acht Vergleichsbilder in einem unsichtbaren Fenster ohne Spielverbindung oder Mikrofon. Die Bilder liegen unter `build-next-coastline/views` und `build-next-coastline/lod`. Die [Flimmerprobe](../tests/coastline_flicker.lua) bewegt die Kamera in 19 Ansichten über je acht Bilder um insgesamt etwa 0,25 mm. Mit `bare` entfallen die Requisiten. Als instabil zählt ein Pixel, wenn ein Farbkanal mindestens dreimal um mehr als 40 von 255 Stufen springt. Die [Grenze](grafik.md) liegt bei 0,01 Prozent pro Ansicht. Bei 1.280 × 720 waren höchstens 39 Pixel mit Straße und 35 ohne Straße betroffen.

## Aufwand

Der [Kostentest](../tests/coastline_cost.lua) misst den Aufbau von jeweils vier Häusern mit der nativen Geometrie vor dem Hochladen. Die Medianwerte in Millisekunden stammen aus 71 Durchläufen nach zehn zum Aufwärmen. Sie schließen Schriften, Straßenmöbel und Bildausgabe aus. Die Werte hängen von Rechner und Last ab.

| Testgruppe | LOD 0 | LOD 1 | LOD 2 | LOD 3 |
| --- | ---: | ---: | ---: | ---: |
| Zwei Ladenpaare, Dreiecke | 9.336 | 2.198 | 752 | 216 |
| Aufbau in ms | 0,558 | 0,163 | 0,105 | 0,027 |
| Vier Kapitänshäuser, Dreiecke | 7.603 | 1.496 | 568 | 144 |
| Aufbau in ms | 0,422 | 0,120 | 0,090 | 0,026 |

LOD 0 enthält die Auslagen, Beschläge und Pflanzen. LOD 1 behält Gauben, Markisen und Schilder. In LOD 2 teilen sich Fenster und Wand eine Fläche. LOD 3 reduziert die Häuser auf Dachform und eine vereinfachte Straßenfront. Der Testaufbau prüft die Architektur isoliert. Geländeverlauf, freie Wege und Standortkollisionen sind im Weltplan zu prüfen.
