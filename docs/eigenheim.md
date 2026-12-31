# Freistehende Häuser auf Lindenholm

Das **Deichhaus** verbindet eine grüne Friesentür, einen weißen Lattenzaun und Rosen mit
einer Wohnküche am Gusseisenofen. Am hinteren Ausgang führt ein Klinkerhof zu
Pflanztisch, Holzhandwagen und Apfelbäumen. Ein Schlafzimmer hat ein Doppelbett, die
kleine Koje einen Schreibtisch und ein Einzelbett.

Die **Küstenvilla** hat einen hohen Salon mit verglaster Gartenfront, Kaminwand,
Kochinsel und einer Tafel für sechs. Der niedrigere Flügel umfasst drei Schlafzimmer,
eine offene Bibliothek, ein Duschbad und das private Wannenbad der Suite.
Auf dem Holzdeck stehen vier Sessel unter dem Sonnensegel und zwei weitere am
kleinen Tisch. Seitenwege führen bei beiden Häusern zum Hintereingang.

| Merkmal | `deichhaus` | `kuestenvilla` |
| --- | --- | --- |
| Hausnummer | 7 | 16 |
| Außenwände, Breite × größte Tiefe | 13,20 × 10,40 m | 20,80 × 15,60 m, L-Grundriss |
| Grundstück mit Pflanzen, lokales X | −12,899 bis +10,758 m | −15,016 bis +15,626 m |
| Grundstück mit Pflanzen, lokales Z | −22,157 bis +1,771 m | −25,308 bis +1,755 m |
| Vordere lichte Öffnung | 1,60 m | 2,24 m |
| Hintere Öffnung mit Mitte (X, Z) | 1,98 m bei (3,04, −10,25) | 2,84 m bei (2,50, −11,65) |
| Schiebetüren innen | 3 | 5 |
| Schlafzimmer, Bäder mit WC | 2, 1 | 3, 2 |
| Sitzplätze innen einschließlich WC, außen | 9, 4 | 17, 6 |
| Lichtquellen innen, außen | 12, 6 | 23, 13 |

## In der Welt

[Das Platzierungsmodul](../games/linden/placements/eigenheim/init.lua) stellt zwei Funktionen
bereit. Die Welt platziert pro Reiseziel genau eine vollständige Gruppe und übernimmt
die zurückgegebene Funktion für die Beleuchtung.

```lua
local homes = require("games.linden.placements.eigenheim")
local lights = homes[id](objects, origin)
```

`origin` enthält `x`, `z` und optional `yaw` in Grad. Die vordere Schwelle liegt bei (0, 0).
Bei 0° liegt die Straße in Richtung +Z, der Garten in Richtung −Z. Die gesamte Gruppe
braucht einen ebenen Standort. Der begehbare Weltboden liegt lokal auf Y = 0, Dielen und
Fliesen liegen 12 mm darüber. Der Bereich ab Z = +2 m bleibt für die Anreise frei.

Die Zuordnung der Reiseziele und Standorte erfolgt zentral. Der Wegetest toleriert an
den Außenwänden und Objektankern weniger als 1 cm Höhenabweichung zur Schwelle.
Bei einem Standort am Straßenrand auch nach der Geländeanpassung an die Fahrbahn
prüfen, ob der Grund eben bleibt. Ein Hang könnte niedrige Fensterbrüstungen überdecken.

Die [Türdefinitionen](../games/linden/placements/eigenheim/doors.lua)
liefern unter `entrances` die beiden Hüllen-IDs für `eingangstueren`, jeweils mit `rear`.
Vorder- und Gartentür öffnen beim Zulaufen und schließen nach dem Durchgang.
Die Innentüren laufen mit **E** jeweils 1,26 m in ihre Wandtasche. **E** dient auch zum
Hinsetzen und Aufstehen. Die Sitzpunkte werden vor dem ersten Möbelstück registriert.
Die zentrale Spielregel zur Fixierung muss alle Gegenstände der Gruppe erfassen,
einschließlich der wiederverwendeten Möbel und Kleinteile aus anderen Paketen.

## Betten

Alle Angaben sind relativ zum Hauseingang. Die Position bezeichnet die Mitte der
Liegefläche, das Kopfteil zeigt im ungedrehten Modell nach −Z.

| Haus | Modell | X | Z | Gierwinkel |
| --- | --- | ---: | ---: | ---: |
| Deichhaus | `eigenheim_sprossenbett` | −4,25 | −3,56 | 0° |
| Deichhaus | `eigenheim_kojenbett` | −5,14 | −8,33 | 90° |
| Küstenvilla | `eigenheim_polsterbett` | −4,05 | −14,10 | 0° |
| Küstenvilla | `eigenheim_kojenbett` | −8,92 | −2,41 | 90° |
| Küstenvilla | `eigenheim_sprossenbett` | −7,99 | −9,43 | 0° |

Für die zentrale Registrierung in `rest/beds.lua` gilt bei allen drei Modellen
`top = .55`, `head = .642`, `lumbar = .17`, `back = .17`, `neck = .05` und
`runner = .023`. Das Kojenbett hat `pillow = 0`, die Doppelbetten `pillow = .43`.
Der erste Kollisionskasten beschreibt jeweils die 2,14 m lange Matratze.
Die Standpunkte am Fußende liegen im Bettsystem bei X = ±0,12 m und Z = 1,52 m.

## Modelle und Bau

Die 54 Rezepte im [Generator](../examples/eigenheim/build.py) verwenden NumPy sowie
Greenware und Pillow aus der [Shop-Umgebung](../examples/shop/requirements.txt).
Die Geometrie entsteht mit Z nach oben, der gemeinsame Restaurant-Exporter dreht in
Spielachsen. Farbtafeln und selbst gezeichnete Muster sind als PNG eingebettet.
Jede ID hat drei absteigende Detailstufen und höchstens vier Materialgruppen je Stufe.
Der Import erzeugt je ID `model.glb` und `manifest.lua`. Kollisionskästen liegen
im Manifest. Böden, Vorhänge und kleine Dekorationen lassen den Laufweg frei.

Alle folgenden Namen tragen im Katalog das Präfix `eigenheim_`.

| Gruppe | Namen nach dem Präfix |
| --- | --- |
| Hüllen und Türen | `deichhaus`, `kuestenvilla`, `haustuer`, `portal`, `kassette`, `furniertuer` |
| Diele und Stoffe | `oelzeug`, `konsole`, `windrose`, `gardine`, `store`, `wimpel` |
| Wohnen | `ofen`, `kaminwand`, `rundteppich`, `samtsofa`, `leinensofa`, `flechtstuhl`, `tafel` |
| Küche und Bad | `landkueche`, `wandkueche`, `kochinsel`, `obstschale`, `dusche`, `wanne`, `waschtisch` |
| Schlafen und Arbeiten | `schrank`, `ankleide`, `schreibtisch`, `buecherwand`, `sprossenbett`, `kojenbett`, `polsterbett` |
| Licht | `deckenlicht`, `korbleuchte`, `pendel`, `wegleuchte` |
| Gärten | `heidehecke`, `rosenhecke`, `apfelbaum`, `kraeutertopf`, `duenenbeet`, `duenengras`, `strandkiefer` |
| Wege und Ausstattung | `bollerwagen`, `paddelbrett`, `fruehstueckshof`, `gartenplatten`, `sonnensegel`, `lattentisch`, `terrassensessel`, `gartenzaun`, `briefkasten`, `paketstele` |

Im Projektstamm baut der erste Befehl eine isolierte Kopie. Der zweite Befehl
aktualisiert gezielt eine ID im Spielkatalog. Ohne ID werden alle 54 Modelle gebaut.

```sh
python3 -B examples/eigenheim/build.py --work build-next-eigenheim/work --output build-next-eigenheim/objects
python3 -B examples/eigenheim/build.py eigenheim_haustuer
```

## Sofakissen

Die [Kissen](../examples/eigenheim/cushions.py) von `eigenheim_samtsofa` und
`eigenheim_leinensofa` liegen an Sitz, Rücken- und Armlehne an. In LOD0 und LOD1
reicht der untere Saum bis Y = 0,4685 m und sinkt damit 2,5 mm in die Sitzfläche
ein. LOD1 behält die Kissenmitte bei Y = 0,687 m. LOD2 lässt die Kissen weg.
Sitzpunkte und Kollisionskasten bleiben in allen Stufen gleich.

Der [Stoffgenerator](../examples/eigenheim/upholstery.py) legt Farbe, Rauheit,
Umgebungsverdeckung und Detailnormalen für Holz, Samt oder Leinen in drei
Texturen ab. Keder und Falten folgen auf beiden Stoffbahnen denselben UVs.
`klint_wohn_leinensofa` übernimmt das Netz und die Oberflächen des Villensofas
und färbt die Bezüge und das Holz in der Klint-Palette ein. Deshalb zuerst
das Villensofa bauen. Der [Regressionstest](../tests/eigenheim_sofas.py) liest
die importierten Modelle direkt aus dem Katalog.

```sh
python3 -B examples/eigenheim/build.py eigenheim_samtsofa eigenheim_leinensofa --work build/sofa/source
python3 -B examples/klint_furniture/build.py klint_wohn_leinensofa --work build/sofa/klint
python3 -B tests/eigenheim_sofas.py
```

## Prüfung

Nach zentraler Registrierung der Reiseziele, Eingänge und beiden Tests laufen die
Prüfungen mit der Spielbinary in der jeweiligen Ressourcenwurzel.

```sh
./roleplaycity test eigenheim
./roleplaycity check3d eigenheim ../views
```

[Der Wegetest](../tests/eigenheim.lua) prüft Grundstücksgrenzen, Höhen, Türschwenkbereiche,
Fensterbrüstungen, Dachkollisionen und die Anreise. Er geht durch alle vier Außentüren
in beide Richtungen, bedient die acht Schiebetüren von beiden Seiten und simuliert
eine zweite Person im Durchgang. Auf einem 10-cm-Raster sucht er mit dem Spielerradius
von 32 cm jeden freien Innenpunkt und die Zugänge zu den 36 Sitzplätzen. Straßenbänke
außerhalb der Gruppe zählen dabei nicht mit. Der Test prüft
auch Belegung, Rückkehr zum Standpunkt und die Wege um beide Häuser.

[Der Grafiktest](../tests/eigenheim_graphics.lua) rendert 33 Ansichten bei Tag und Nacht
im unsichtbaren Fenster, darunter belegte Sofas und einen Terrassensessel.
Er prüft die Kamerapositionen gegen die Spielkollision und misst bei ausgewählten
Blickwinkeln die tatsächlich gezeichneten Objekte im Farbdurchgang.
