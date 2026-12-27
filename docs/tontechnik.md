# Studioausrüstung für Lindenholm

Alle zehn Objekte stehen einzeln im Workshop bereit. Die Stühle und Hocker bleiben separate Möbel. Die Betriebsleuchten, Pegel, Wellenformen und Sucherbilder sind gezeichnete Details. Die Modelle enthalten keine Ton- oder Videoaufnahmen und greifen auf keine Geräte zu. Die Softbox hat eine helle Streufläche. Eine aktive Lichtquelle kann das jeweilige Gebäude platzieren.

## Maße und Ausrichtung

Die Maße sind die gerundeten Außenmaße aus den Manifesten in Metern, einschließlich der Bedienelemente, Kabel und Füße.

| ID | Ausstattung | Breite × Tiefe × Höhe |
| --- | --- | --- |
| `ton_regie` | Regietisch mit 24 Kanälen, zwei Bildschirmen und Abhörlautsprechern | 2,380 × 1,034 × 1,387 |
| `ton_mix` | Mischplatz mit 16 Kanälen, Mehrspuransicht und Nahfeldlautsprechern | 1,980 × 0,884 × 1,423 |
| `ton_mikro` | Mikrofon mit Spinne, Popfilter und Kopfhörer am Stativ | 0,483 × 0,470 × 1,765 |
| `ton_drums` | Fünfteiliges Schlagzeug mit Hi-Hat, drei weiteren Becken und Stöcken | 1,872 × 1,272 × 1,332 |
| `ton_keys` | Stagepiano mit 88 Tasten, Klappständer und Pedal | 1,419 × 0,544 × 0,886 |
| `ton_amp` | Gitarrenverstärker mit Stoffbespannung und Tragegriff | 0,726 × 0,338 × 0,641 |
| `ton_gitarre` | Sechssaitige E-Gitarre auf einem gepolsterten Ständer | 0,442 × 0,378 × 1,090 |
| `ton_rack` | Rollrack mit Pegelanzeigen, Patchfeld und Steckkabeln | 0,666 × 0,765 × 1,263 |
| `ton_kamera` | Stativkamera mit Schwenkgriff und ausgeklapptem Sucher | 0,788 × 0,832 × 1,722 |
| `ton_softbox` | Achteckige Softbox auf einem Dreibein | 0,826 × 0,800 × 2,168 |

Der lokale Ursprung liegt mittig auf dem Boden. Bei `yaw = 0` steht die bedienende Person auf der Seite **+Z**. Das Kameraobjektiv, die Streufläche der Softbox und das bemalte Resonanzfell der Bassdrum zeigen nach **−Z**. Die Objektivmitte liegt bei 1,551 m, die Mitte der Streufläche bei 1,755 m. Das komplette Mikrofon bleibt innerhalb eines Kreises mit 0,58 m Durchmesser.

```lua
local studio = objects:group({x = 0, z = 0, yaw = 0})
studio:place("ton_regie", {x = 0, z = -2})
studio:place("ton_rack", {x = 1.8, z = -2, yaw = -12})
```

Die Gruppe übernimmt Gelände und Drehung. Auf einem Teppich oder einem Podest entspricht `lift` der zusätzlichen Höhe über dem Gelände. Am Regietisch steht der Stuhl etwa 1,1 m in Richtung +Z vor der Tischmitte.

## Offline neu bauen und prüfen

Der [Generator](../examples/tontechnik/build.py) verwendet den Greenware-Export des Restaurants und den gemeinsamen Objektimport. Python ab 3.11 und die Pakete aus [examples/shop/requirements.txt](../examples/shop/requirements.txt) genügen. Greenware bringt NumPy und Shapely mit. Alle Formen und RGB-Texturen entstehen im Generator. Für die Beschriftung dient die mit Pillow gelieferte Schrift.

```sh
python3 examples/tontechnik/build.py --work build-next-tontechnik/work
python3 tests/tontechnik.py
```

Der erste Befehl erzeugt je ID die Quell-GLB im Arbeitsverzeichnis und aktualisiert im Katalog das Paar `model.glb` und `manifest.lua`. Für einen Probeimport einzelner Modelle steht ein getrennter Ausgabeordner zur Verfügung.

```sh
python3 examples/tontechnik/build.py ton_regie ton_mix --work build-next-tontechnik/work --output build-next-tontechnik/objects
```

Der [Pakettest](../tests/tontechnik.py) vergleicht den Neuaufbau im Speicher mit den installierten Dateien und prüft Kollisionen, die drei Detailstufen, eingebettete Texturen und den Bodenkontakt. Er sucht gleichgerichtete Überlagerungen auch zwischen verschiedenen Materialien und prüft die Blickrichtung an markanten Flächen.
