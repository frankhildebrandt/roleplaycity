# Inselspuren auf Lindenholm

Auf dem Tisch vor dem Buchladen liegen ein Buch mit Lesezeichen und eine Brille.
An der Werft führen Öltropfen von der Auffangwanne weg. Am Fischerweg stehen
Verstärker und Gitarrenkoffer schon zum Abholen bereit. Vor dem Schollenstand
läuft Schmelzwasser über das Pflaster. Im Hofkino hat jemand einen Schirm
und Kopfhörer vergessen. Die 118 kleinen Szenen bestehen aus 618 von Hand
gesetzten Details. Im [Katalog](#katalog) stehen die
280 Modelle mit ihren festen IDs, Abmessungen und Fundorten.

## Eine Spur setzen

Die [Ortsdateien](../games/linden/scenery/traces/places/) ordnen die Szenen nach
Gegend und Anlass. Jeder Aufruf einer Gruppe setzt genau ein Modell. Die folgenden
Ausschnitte sind bereits auf der Insel verbaut.

```lua
local reading = plan:group("Buchladen · unter der Markise", 8.6, 2.65, 0, 0.854)
reading("spur_lesezeichen", -0.164, 0.231, -13)
reading("spur_lesebrille", 0.116, 0.235, 21)

local gear = plan:wall("Alte Werft · vor dem Stapellauf", 390, 3514, true)
gear("spur_anker", -2.074, 0.441, 90)
gear("spur_regattaplakat", -3.341, 0, 0, 1.08)

local balcony = plan:balcony("Osthof · Frühaufsteher", 67, 43, 1, 1)
balcony("spur_kaffeetisch", -0.287, 0.537)
balcony("spur_wecker", -0.406, 0.56, 14, 0.7)
```

* `plan:group(name, x, z, angle, level)` verankert die Gruppe an Weltkoordinaten
  in Metern. Ohne `level` ermittelt der Plan für jedes Modell die Höhe
  einschließlich Bordstein. Eine feste Höhe wie 0,854 m gilt für die ganze
  Tischplatte. `angle` dreht die Gruppe in Grad um die Y-Achse.
* `plan:wall(name, x, z, back)` erwartet den Mittelpunkt eines
  [Inselgebäudes](../games/linden/island/buildings.lua). Die Gruppe beginnt
  mittig an der vorderen Fassade, mit `true` an der Rückwand. Der Sockel,
  die Verkleidung und Fenster können vorspringen.
* `plan:balcony(name, x, z, side, floor)` nutzt die Oberkante der Balkonplatte
  am Wohnblock. Von außen gesehen steht −1 für links und 1 für rechts.
  Die erste Balkonreihe ist 1.
* `gruppe(id, dx, dz, turn, lift)` verschiebt den Anker in lokalen Metern.
  +X geht nach rechts, +Z aus der Wand heraus. Bei 0° zeigt die Vorderseite
  in positive Z-Richtung der Welt, bei 90° in positive X-Richtung. `turn`
  dreht das einzelne Modell in Grad, `lift` erhöht es in Metern. Winkel und
  Zuschläge sind standardmäßig null. Hier steht der Wecker 70 cm über dem Balkonboden auf dem Tisch.

Erst die Auflage, dann die kleinere Spur darauf setzen. Sperrige Stücke gehören
in den bereits gesperrten Bereich vor einer zurückgesetzten Wand. Auf Gehwegen
bleibt die Laufspur frei. Tore, Türen, Rampen, Einstiege, Sitzplätze
und Marktstände freihalten. Bei geneigtem Sand folgt die Hilfsfunktion
[`sand`](../games/linden/scenery/traces/places/coast.lua) dem Gefälle in X.
Sie ist auf die Küstenrichtung am Oststrand und Modelle ohne gedrehte Quader
ausgelegt.

## Modelle und Kacheln

Jede exportierte Funktion einer [Modellgruppe](../games/linden/scenery/traces/models/)
erhält das Präfix `spur_`. Der Funktionsname bestimmt die ID. Beim Gruppenwechsel
bleibt er bestehen, damit die Platzierungen gültig bleiben.
Neue Gruppen im [Katalogmodul](../games/linden/scenery/traces/catalog.lua)
eintragen. `true` markiert Wandmodelle. Das [Werkzeug](../games/linden/scenery/traces/kit.lua)
verarbeitet lokale Meter. Farbflächen liegen wenige Millimeter über dem
Untergrund, Wandbilder zeigen nach +Z. Holz, Erde und Beton nutzen
die vorhandene Geometrie und die Materialien des Spiels.

Der [Plan](../games/linden/scenery/traces/plan.lua) löst Höhen und Winkel beim
Laden einmal auf. Der [Zellindex](../games/linden/scenery/traces/init.lua)
ordnet jede Platzierung genau einer 48-m-Kachel zu. Bei Gebäuden bestimmt der
Hausmittelpunkt die Kachel, damit ein Balkon und sein Mobiliar gemeinsam die
Detailstufe wechseln. Beim Aufbau von LOD 0 schreibt die Szenerie vor dem
gemeinsamen Upload in das vorhandene Mesh. Erst nach Verdrängung aus dem
Cache muss die Geometrie neu aufgebaut werden. Die anderen Stufen überspringen
die Spuren. Es gibt keine zusätzlichen Zeichenaufrufe je Modell, physikalischen
Objekte, Interaktionen oder Netzwerkzustände.

## Prüfen

```sh
luajit tests/traces.lua
./build/roleplaycity check3d traces build/inselspuren
./build/roleplaycity check3d traces build/inselspuren balkon
./build/roleplaycity check3d traces_cost
```

Der [Modelltest](../tests/traces.lua) prüft jede ID, Modellgrenzen und
Dreieckszahlen. Er vergleicht die Geometrie nach Normalisierung von Größe und
Position. Farbe und Reihenfolge der Bauteile ändern diesen Vergleich nicht. Im Spieltest
vergleicht er die Dreieckszahlen zusätzlich mit der nativen Geometrie. Nach
LOD-Wechsel und Leeren des Zellcaches müssen alle Teile wieder identisch sein.

Der [Standorttest](../tests/traces_placement.lua) baut die umgebenden
126 Kacheln der Grundkarte mit einem Geometrieprotokoll nach. Er prüft
Wandkontakt, Auflagen und Überschneidungen anhand von Hüllquadern sowie
[Freiräume](../tests/traces_clearance.lua) für Fahrzeuge, Bauten, Vegetation,
Sitze und Ankünfte. Pro Grundfläche prüft ein 5 × 5-Raster Höhen und Abstände
zur Fahrbahn. Bei mehr als 22 cm Höhe über dem Boden muss der Anker schon
durch bestehende Hindernisse für die Spielfigur gesperrt sein. Der Test
lässt eigene Werkstattumbauten und bewegliche Objekte aus.

Die [40 Ansichten](../tests/traces_graphics.lua) zeigen die Details in ihrer
Umgebung. Der Test versetzt die Kamera
achtmal leicht und zählt Pixel, deren Farbe wiederholt stark wechselt.
Bei 1.280 × 800 Pixeln waren das höchstens neun Pixel pro Ansicht.
Die Seitenansicht `strandkorb` prüft auch die Dachkante.
Seit Rückwand und Seitenstreben an der Unterseite des Dachs enden, fallen in
diesem Bild zwei statt 2.897 Pixel auf. Beide liegen außerhalb der Dachkante.

## Lokale Kosten

Alle Modelle zusammen ergeben einmalig gezählt 33.491 Dreiecke. Auf der Karte
verteilen sich 56.597 Dreiecke auf 67 Nahkacheln mit höchstens 3.125 je Kachel.
Das reine Erzeugen der Spuren vor dem Upload dauert im Median 0,084 ms je
belegter Kachel, im 95. Perzentil 0,268 ms.

Der [Kostenvergleich](../tests/traces_cost.lua) wechselt die Reihenfolge mit
und ohne `Traces.draw` in derselben Szene. Pro Lauf folgen auf vier
Aufwärmrunden 21 Messungen. Die Tabelle zeigt für jede Spalte den Median aus
drei Läufen auf Metal. Die ersten drei Zeilen messen den Neuaufbau derselben
zwölf Kacheln einschließlich Upload und Freigabe. Die letzten zwei messen
Zell- und Detailwechsel mit Cache. Nach der warmen Startansicht folgen je
zwölf Schritte à sechs Meter vor und zurück. Die Zeiten gelten jeweils für
den gesamten Durchlauf.

| Szene | Meshes in beiden Fällen | Bytes ohne → mit | Median in ms ohne → mit | 95. Perzentil in ms ohne → mit |
|---|---:|---:|---:|---:|
| LOD 0 | 12 | 30.978.096 → 33.605.628 | 57,394 → 62,578 | 63,181 → 67,615 |
| LOD 1 | 12 | 7.633.032 → 7.633.032 | 22,693 → 24,541 | 27,587 → 28,507 |
| LOD 2 | 12 | 2.676.828 → 2.676.828 | 7,881 → 7,345 | 17,104 → 15,279 |
| Kai–Markt und zurück | 19 | 13.442.760 → 13.638.312 | 35,219 → 35,984 | 41,578 → 40,645 |
| Werft–Netzhof und zurück | 25 | 6.406.992 → 6.742.080 | 26,132 → 27,227 | 30,593 → 34,199 |

### Frühere Stadtfahrt mit 402 Details

Die [Messfahrt](../tests/stream_drive.lua) mit `check3d stream stadt 2 klein`
lief mit 1.280 × 800 Pixeln auf Metal. Für die Referenz wurde nach dem Laden
des Katalogs nur `Traces.draw` durch eine leere Funktion ersetzt. Beide Varianten
nutzten dieselbe Kamerafahrt und eine GPU-Synchronisierung pro Bild. Die Werte
sind die Mediane aus drei Vergleichspaaren mit identischer Ladereihenfolge und
je 2.220 Bildern pro Durchgang.

| Durchgang | Median in ms ohne → mit | 95. Perzentil in ms ohne → mit | 99. Perzentil in ms ohne → mit |
|---|---:|---:|---:|
| Erste Fahrt | 1,828 → 1,931 | 3,508 → 3,698 | 5,308 → 6,266 |
| Wiederholung | 1,743 → 1,511 | 2,818 → 2,487 | 3,842 → 3,345 |

Im ersten Durchgang blieben es 148 Kachelaufbauten und insgesamt 425 Uploads.
Die hochgeladenen Dreiecke stiegen von 649.337 auf 656.683. Die Wiederholung
kam in beiden Fällen ohne Kachelaufbau und Upload aus. Ein Bild mit Spuren
dauerte 17,688 ms. Alle anderen blieben unter 16,7 ms. Die Laufzeiten
schwanken auch bei identischer Geometrie, etwa in den beiden Fernstufen.
Sie beschreiben die lokalen Testläufe.

## Katalog

X, Y und Z geben die **lokalen Minimal- und Maximalwerte in Millimetern** an,
vor der Drehung und nach außen gerundet. Bei Rohren und Rundungen umschließen
sie auch die äußersten möglichen Kanten. So reicht der Anker 434 mm hinter
seinen Bezugspunkt und 292 mm davor. Die beiden letzten Spalten nennen je
eine Platzierung und deren gerundete Weltkoordinaten in Metern. Die genauen
Werte und Winkel stehen in den Ortsdateien.

Mit `luajit tests/traces_catalog.lua` die folgenden Tabellen neu ausgeben.

### [Aufkleber und Patina](../games/linden/scenery/traces/models/patina.lua) · Wand

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_abplatzung` | -388…352 | 0…385 | 5…7 | 9 | Atelier · Materialproben | -19,20 / -3,09 |
| `spur_ausgeblichen` | -259…259 | 0…340 | 5…11 | 11 | Druckerei · Plakatwand | -67,20 / -4,14 |
| `spur_blechflicken` | -296…296 | 0…584 | 0…42 | 146 | Werft · Ölwechsel | 458,94 / 3522,19 |
| `spur_farbprobe` | -167…159 | 3…306 | 5…9 | 14 | Atelier · Materialproben | -19,20 / -3,42 |
| `spur_grauschleier` | -557…556 | 0…160 | 5…8 | 36 | Buchladen · Aushänge am Durchgang | 19,20 / -4,59 |
| `spur_inventarmarke` | -130…130 | 0…152 | 5…8 | 20 | Kanalweg · alte Waschküche | -53,40 / 50,42 |
| `spur_kleberand` | -161…161 | 6…204 | 5…9 | 9 | Buchladen · Aushänge am Durchgang | 19,20 / -3,51 |
| `spur_papierboot` | -153…159 | 0…172 | 5…7 | 3 | Buchladen · Aushänge am Durchgang | 19,20 / -2,74 |
| `spur_rissanker` | -208…208 | 0…1020 | 5…33 | 62 | Dachbodentag · zweite Abholung | 60,81 / -95,42 |
| `spur_rostfahne` | -109…99 | 0…681 | 5…62 | 50 | Werft · Ölwechsel | 458,49 / 3522,19 |
| `spur_rostnaht` | -74…126 | 0…816 | 5…8 | 14 | Werft · gebrochene Feder | 453,17 / 3505,81 |
| `spur_sternaufkleber` | -136…136 | 14…250 | 6…11 | 38 | Druckerei · Plakatwand | -67,20 / -2,90 |
| `spur_wellensticker` | -115…115 | 1…231 | 3…11 | 102 | Alte Werft · vor dem Stapellauf | 387,11 / 3522,19 |

### [Ausbesserungen](../games/linden/scenery/traces/models/repairs.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_abdeckblech` | -405…405 | 0…19 | -260…260 | 122 | Markt · Platten und Reparaturen | -31,81 / -66,20 |
| `spur_alterpfosten` | -142…142 | 0…37 | -141…141 | 66 | Markt · Platten und Reparaturen | 9,84 / -68,92 |
| `spur_eisenklammer` | -438…390 | 0…20 | -125…145 | 126 | Markt · Platten und Reparaturen | -7,49 / -65,62 |
| `spur_falschesformat` | -347…347 | 6…8 | -125…125 | 14 | Markt · Platten und Reparaturen | -3,98 / -69,65 |
| `spur_kabelschlitz` | -825…825 | 5…9 | -115…115 | 12 | Marktgasse · alte Leitungen | -28,45 / -46,10 |
| `spur_messnagel` | -158…158 | 0…22 | -127…127 | 52 | Marktgasse · alte Leitungen | 8,41 / -45,94 |
| `spur_nahtverguss` | -785…846 | 6…8 | -239…239 | 16 | Marktgasse · alte Leitungen | -31,14 / -46,18 |
| `spur_plattentausch` | -500…500 | 5…9 | -313…313 | 7 | Markt · Platten und Reparaturen | -9,00 / -65,31 |
| `spur_schieberdeckel` | -189…189 | 0…19 | -189…189 | 102 | Marktgasse · alte Leitungen | -27,28 / -46,10 |
| `spur_setzsteinbogen` | -510…510 | 6…7 | -177…187 | 16 | Markt · Platten und Reparaturen | -0,41 / -64,37 |
| `spur_stopfbeton` | -496…499 | 6…8 | -170…253 | 18 | Markt · Platten und Reparaturen | -24,82 / -71,02 |
| `spur_teerflicken` | -551…537 | 5…9 | -387…336 | 46 | Stadtring · ausgebesserter Rand | -112,89 / -159,44 |
| `spur_ziegelersatz` | -255…255 | 5…7 | -129…129 | 12 | Stadtring · ausgebesserter Rand | -112,77 / -160,50 |

### [Balkon](../games/linden/scenery/traces/models/balcony.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_balkonkasten` | -431…431 | 0…351 | -123…139 | 312 | Am Ring · frische Luft | -132,17 / -4,92 |
| `spur_drahtstuhl` | -203…203 | 0…836 | -197…197 | 200 | Gartenweg · Schachpartie | -10,49 / 86,99 |
| `spur_fernglas` | -95…95 | 0…95 | -116…78 | 164 | Marktblick · letzte Abendsonne | -73,53 / -69,96 |
| `spur_kaffeetisch` | -247…247 | 0…700 | -247…247 | 100 | Gartenweg · Schachpartie | -11,31 / 87,01 |
| `spur_klappstuhl` | -219…219 | 0…886 | -235…221 | 156 | Gartenweg · Schachpartie | -12,12 / 87,01 |
| `spur_laternenhaus` | -119…119 | 0…501 | -119…119 | 148 | Marktblick · letzte Abendsonne | -74,11 / -69,84 |
| `spur_liegekissen` | -206…206 | 0…115 | -181…181 | 70 | Marktblick · letzte Abendsonne | -72,86 / -69,97 |
| `spur_teppichstange` | -409…409 | 0…1050 | -152…152 | 102 | Am Ring · frische Luft | -130,87 / -5,05 |
| `spur_tomatenstab` | -164…219 | 0…1250 | -147…147 | 380 | Marktblick · letzte Abendsonne | -74,55 / -69,93 |
| `spur_waeschestaender` | -509…509 | 6…927 | -210…210 | 198 | Osthof · kleiner Waschtag | 70,88 / 35,06 |
| `spur_wecker` | -91…91 | 0…206 | -39…46 | 172 | Osthof · Frühaufsteher | 63,93 / 35,05 |
| `spur_wollkorb` | -207…207 | 0…338 | -207…207 | 120 | Osthof · kleiner Waschtag | 69,87 / 35,07 |
| `spur_zitronenbaum` | -241…241 | 0…1061 | -241…253 | 284 | Osthof · Frühaufsteher | 64,51 / 35,05 |

### [Fischerei](../games/linden/scenery/traces/models/fishery.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_angelpose` | -151…168 | 0…62 | -31…31 | 88 | Westhafen · auf die Mole | -3541,74 / -669,22 |
| `spur_angeltasche` | -201…201 | 0…381 | -122…143 | 128 | Westhafen · auf die Mole | -3541,56 / -668,87 |
| `spur_anker` | -327…327 | 0…84 | -434…292 | 194 | Alte Werft · vor dem Stapellauf | 387,93 / 3522,63 |
| `spur_auslegerlicht` | -99…99 | 0…248 | -99…99 | 156 | Tauwerk · Beschläge | 317,75 / 3505,53 |
| `spur_echolot` | -156…156 | 0…278 | -86…86 | 58 | Westhafen · auf die Mole | -3542,03 / -668,81 |
| `spur_fender` | -342…360 | 0…228 | -114…185 | 144 | Alte Werft · vor dem Stapellauf | 386,55 / 3522,56 |
| `spur_fischwaage` | -230…230 | 0…492 | -164…169 | 226 | Westhafen · Tagesfang | -3467,91 / -742,59 |
| `spur_hummerkorb` | -384…384 | 0…387 | -244…244 | 416 | Westhafen · Tagesfang | -3466,21 / -742,61 |
| `spur_ruderblatt` | -94…94 | 0…46 | -861…640 | 64 | Alte Werft · vor dem Stapellauf | 389,12 / 3522,56 |
| `spur_schaelbrett` | -259…259 | 0…64 | -146…146 | 33 | Westhafen · Tagesfang | -3468,97 / -742,63 |
| `spur_senklot` | -87…261 | 0…316 | -87…87 | 180 | Tauwerk · Beschläge | 318,43 / 3505,17 |
| `spur_spierboje` | -191…220 | 0…802 | -191…191 | 122 | Alte Werft · vor dem Stapellauf | 385,85 / 3522,62 |
| `spur_sturmlicht` | -113…113 | 0…432 | -113…113 | 212 | Netzhof · auf den Frachtkisten | 390,05 / 3539,46 |

### [Flecken](../games/linden/scenery/traces/models/spills.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_farbpinselstrich` | -220…390 | 6…7 | -79…124 | 14 | Werft · zweiter Anstrich | 385,40 / 3423,57 |
| `spur_fassabdruck` | -335…329 | 6…6 | -340…340 | 36 | Kai drei · beschädigte Ladung | 542,02 / 3523,41 |
| `spur_fussspur` | -154…154 | 5…5 | -346…367 | 20 | Alte Werft · vor dem Stapellauf | 385,66 / 3523,55 |
| `spur_kaffeelache` | -293…409 | 5…8 | -147…148 | 56 | Lindenkai · unter der Linde | -9,07 / 5,86 |
| `spur_kalkspritzer` | -197…385 | 5…6 | -198…221 | 22 | Werft · zweiter Anstrich | 393,55 / 3424,15 |
| `spur_kettenfett` | -347…377 | 5…6 | -59…81 | 32 | Werft · Ölwechsel | 459,76 / 3522,62 |
| `spur_oelhaut` | -738…783 | 5…8 | -392…372 | 31 | Werft · Ölwechsel | 457,50 / 3523,59 |
| `spur_reifenbogen` | -663…663 | 5…5 | -119…182 | 28 | Werft · gebrochene Feder | 462,14 / 3504,55 |
| `spur_saegehaeufchen` | -224…376 | 0…64 | -225…221 | 60 | Tannenpass · Kaminholz | -891,32 / -4046,69 |
| `spur_salzausbluehung` | -772…706 | 6…8 | -129…169 | 32 | Netzhof · gerissene Masche | 382,50 / 3543,33 |
| `spur_schlammfahne` | -847…770 | 6…9 | -210…227 | 39 | Kai drei · beschädigte Ladung | 540,07 / 3523,66 |
| `spur_tropfspur` | -679…619 | 5…5 | -122…141 | 36 | Werft · Ölwechsel | 458,97 / 3523,48 |
| `spur_wasserstand` | -559…490 | 5…9 | -347…267 | 24 | Markt · Platten und Reparaturen | -0,10 / -65,09 |

### [Fracht](../games/linden/scenery/traces/models/cargo.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_bruchkiste` | -416…416 | 0…412 | -261…261 | 181 | Kai drei · beschädigte Ladung | 538,26 / 3522,59 |
| `spur_eiskiste` | -341…341 | 0…227 | -223…223 | 156 | Westhafen · Tagesfang | -3467,17 / -742,70 |
| `spur_faltplane` | -407…407 | 0…216 | -280…296 | 61 | Westhafen · auf die Mole | -3540,04 / -668,83 |
| `spur_fassdaube` | -294…294 | 0…754 | -294…294 | 244 | Kai drei · beschädigte Ladung | 541,53 / 3522,67 |
| `spur_frachtplombe` | -473…473 | 0…568 | -305…351 | 108 | Werft · neuer Rahmen | 329,50 / 3406,40 |
| `spur_holzpalette` | -576…576 | 0…153 | -320…320 | 134 | Kai drei · beschädigte Ladung | 537,06 / 3522,61 |
| `spur_packstroh` | -362…362 | 0…302 | -195…195 | 132 | Kai drei · beschädigte Ladung | 539,12 / 3522,74 |
| `spur_paketrolle` | -514…514 | 0…174 | -87…87 | 144 | Kai drei · beschädigte Ladung | 539,98 / 3522,55 |
| `spur_sackkarre` | -236…236 | 0…1159 | -320…222 | 240 | Kai drei · beschädigte Ladung | 540,87 / 3522,66 |
| `spur_segelsack` | -192…192 | 0…703 | -192…239 | 184 | Alte Werft · vor dem Stapellauf | 387,14 / 3522,68 |
| `spur_spannband` | -347…475 | 0…64 | -150…150 | 132 | Kai drei · beschädigte Ladung | 536,98 / 3523,22 |
| `spur_umreifung` | -414…437 | 0…384 | -230…322 | 102 | Kai drei · beschädigte Ladung | 537,10 / 3522,56 |
| `spur_wellblech` | -432…432 | 0…1140 | -45…48 | 111 | Werft · Blechwerkstatt | 461,14 / 3423,35 |

### [Fugen und Kanten](../games/linden/scenery/traces/models/joints.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_dornriss` | -476…586 | 6…7 | -275…268 | 18 | Druckerei · Papier am Beetrand | -63,91 / 6,62 |
| `spur_fugenhalm` | -185…185 | 6…210 | -58…58 | 12 | Buchladen · Falllaub | 8,35 / 6,00 |
| `spur_kantenbruch` | -290…260 | 0…32 | -140…135 | 30 | Buchladen · Falllaub | 8,51 / 7,00 |
| `spur_kaugummifleck` | -87…161 | 6…9 | -68…68 | 16 | Lindenkai · unter der Linde | -9,45 / 6,66 |
| `spur_kreuzfuge` | -325…325 | 5…71 | -295…325 | 12 | Lindenkai · unter der Linde | -6,00 / 5,00 |
| `spur_moosnaht` | -392…385 | 0…28 | -78…78 | 182 | Markt · hinter dem Blumenkübel | -12,71 / -60,76 |
| `spur_regenrinne` | -620…581 | 6…8 | -65…38 | 12 | Markt · zwei freie Plätze | -27,18 / -63,08 |
| `spur_rillenschmutz` | -627…529 | 6…8 | -300…70 | 20 | Lindenkai · unter der Linde | -7,82 / 5,00 |
| `spur_rinnenlaub` | -405…405 | 5…21 | -69…72 | 12 | Buchladen · Falllaub | 7,29 / 5,06 |
| `spur_sandkeil` | -470…570 | 6…8 | -71…120 | 6 | Druckerei · Papier am Beetrand | -65,80 / 6,41 |
| `spur_splittnest` | -395…280 | 6…20 | -158…158 | 169 | Stadtring · ausgebesserter Rand | -112,70 / -154,07 |
| `spur_wurzelhub` | -280…388 | 6…31 | -170…180 | 10 | Stadtring · ausgebesserter Rand | -112,99 / -156,12 |
| `spur_zigarettenrest` | -43…108 | 0…20 | -10…54 | 54 | Markt · zwei freie Plätze | -26,03 / -63,56 |

### [Fundstücke](../games/linden/scenery/traces/models/lost.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_briefmappe` | -127…127 | 0…70 | -95…125 | 62 | Markt · zwei freie Plätze | -28,91 / -63,88 |
| `spur_drachenrolle` | -126…235 | 0…152 | -76…150 | 184 | Oststrand · auf Wind warten | 3281,81 / -2086,50 |
| `spur_fotoapparat` | -81…81 | 0…120 | -34…119 | 120 | Westhang · Blick ins Tal | -2826,04 / -2706,10 |
| `spur_handschuh` | -67…113 | 0…46 | -168…117 | 104 | Lindenkai · unter der Linde | -11,20 / 7,47 |
| `spur_kinderkreide` | -69…373 | 0…24 | -206…160 | 84 | Brunnenplatz · nach der Schule | 44,35 / -3,70 |
| `spur_klappschirm` | -252…235 | 0…94 | -46…74 | 104 | Westhafen · gleich zur Fähre | -3588,92 / -668,82 |
| `spur_kopfhoerer` | -122…122 | 0…104 | -123…98 | 200 | Oststrand · Kopfhörer vergessen | 3278,58 / -2067,28 |
| `spur_pausenradio` | -126…194 | 0…370 | -44…67 | 130 | Werft · neuer Rahmen | 330,73 / 3406,35 |
| `spur_pudelmuetze` | -124…124 | 0…258 | -124…124 | 112 | Brunnenplatz · nach der Schule | 54,10 / -2,04 |
| `spur_rollkoffer` | -197…197 | 0…970 | -108…125 | 198 | Westhafen · gleich zur Fähre | -3588,05 / -668,91 |
| `spur_rucksack` | -169…169 | 0…434 | -155…173 | 168 | Westhafen · gleich zur Fähre | -3588,52 / -669,07 |
| `spur_schluesselbund` | -85…102 | 0…14 | -78…72 | 132 | Buchladen · Falllaub | 11,21 / 7,46 |
| `spur_strickkorb` | -192…192 | 0…370 | -192…192 | 152 | Westhafen · ein freier Nachmittag | -3561,34 / -668,99 |

### [Gartenarbeit](../games/linden/scenery/traces/models/gardening.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_blumenkelle` | -59…59 | 0…42 | -191…167 | 42 | Mühlenhof · der erste Satz | 753,70 / -1571,92 |
| `spur_erdsack` | -334…334 | 0…169 | -195…195 | 43 | Mühlenhof · der erste Satz | 754,62 / -1572,08 |
| `spur_gartenschere` | -71…71 | 0…33 | -120…123 | 88 | Westhafen · Rosenhaus | -3560,86 / -726,85 |
| `spur_giesskanne` | -264…356 | 0…386 | -131…131 | 172 | Westhafen · Feierabend am Fass | -3520,36 / -726,92 |
| `spur_holzstoss` | -282…282 | 0…512 | -204…215 | 336 | Tannenpass · Kaminholz | -891,73 / -4047,17 |
| `spur_kompostsieb` | -272…272 | 0…96 | -209…209 | 204 | Mühlenhof · der erste Satz | 755,31 / -1572,13 |
| `spur_kraeutertrockner` | -395…395 | 0…915 | -140…140 | 272 | Südhafen · für die Kombüse | 393,94 / 3374,82 |
| `spur_mistgabel` | -134…156 | 0…1397 | -106…67 | 118 | Mühlenhof · am Scheunentor | 622,53 / -1575,37 |
| `spur_pflanzholz` | -93…93 | 0…62 | -211…125 | 96 | Mühlenhof · der erste Satz | 753,11 / -1571,75 |
| `spur_pflanzschild` | -104…104 | 0…415 | -14…41 | 28 | Westhafen · kleiner Dünengarten | -3534,05 / -726,79 |
| `spur_rechen` | -232…232 | 1…1429 | -85…55 | 180 | Mühlenhof · am Scheunentor | 623,00 / -1575,39 |
| `spur_schlauchwagen` | -224…224 | 0…777 | -215…215 | 384 | Westhafen · Feierabend am Fass | -3519,64 / -727,08 |
| `spur_topfturm` | -154…154 | 0…463 | -154…154 | 288 | Westhafen · Rosenhaus | -3558,81 / -727,12 |

### [Hinterhof](../games/linden/scenery/traces/models/yard.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_flaschenkorb` | -162…162 | 0…368 | -115…115 | 224 | Nordwall · Leergut an der Rückwand | -12,03 / -160,91 |
| `spur_hofbesen` | -236…236 | 0…1278 | -111…59 | 168 | Nordwall · Leergut an der Rückwand | -14,37 / -160,65 |
| `spur_hofschuh` | -79…79 | 0…300 | -165…154 | 96 | Mühlenhof · am Scheunentor | 623,35 / -1575,24 |
| `spur_hoftonne` | -257…257 | 0…950 | -284…249 | 132 | Seitenhof · Abfuhr am Morgen | 65,47 / 50,84 |
| `spur_kartonbund` | -331…331 | 0…158 | -246…246 | 74 | Dachbodentag · zweite Abholung | 60,06 / -95,93 |
| `spur_kehrblech` | -141…141 | 0…164 | -282…108 | 70 | Gartenweg · frisch gewischt | -31,63 / 77,13 |
| `spur_papierschnur` | -194…194 | 0…255 | -141…141 | 108 | Seitenhof · Abfuhr am Morgen | 67,26 / 50,82 |
| `spur_putzschwamm` | -66…73 | 0…77 | -40…40 | 96 | Gartenweg · frisch gewischt | -31,25 / 77,01 |
| `spur_teppichklopfer` | -128…128 | 0…28 | -291…286 | 144 | Kanalweg · alte Waschküche | -55,46 / 50,92 |
| `spur_waescheklammern` | -116…116 | 0…104 | -82…82 | 180 | Kanalweg · alte Waschküche | -54,89 / 50,99 |
| `spur_waschpulver` | -112…129 | 0…390 | -60…62 | 40 | Kanalweg · alte Waschküche | -53,39 / 50,95 |
| `spur_wassereimer` | -165…165 | 0…403 | -165…165 | 172 | Gartenweg · frisch gewischt | -30,96 / 77,17 |
| `spur_wischmopp` | -136…143 | 4…1293 | -137…68 | 160 | Gartenweg · frisch gewischt | -30,53 / 77,36 |

### [Kaffeepause](../games/linden/scenery/traces/models/coffee.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_butterbrot` | -105…105 | 0…80 | -84…84 | 54 | Lesesaal · Frühstück | -30,89 / 2,90 |
| `spur_kassenbon` | -42…42 | 4…39 | -82…115 | 14 | Atelier · kurze Pause | -8,40 / 2,89 |
| `spur_lesebrille` | -83…83 | 2…16 | -93…66 | 188 | Buchladen · unter der Markise | 8,72 / 2,88 |
| `spur_lesezeichen` | -92…88 | 0…59 | -114…171 | 51 | Buchladen · unter der Markise | 8,44 / 2,88 |
| `spur_milchkanne` | -98…79 | 0…129 | -58…58 | 109 | Atelier · kurze Pause | -8,75 / 2,90 |
| `spur_pappbecher` | -63…63 | 0…167 | -63…63 | 108 | Lindenkai · unter der Linde | -8,32 / 5,78 |
| `spur_schachbrett` | -209…209 | 0…86 | -209…209 | 208 | Gartenweg · Schachpartie | -11,31 / 87,01 |
| `spur_skatblatt` | -104…104 | 3…10 | -65…65 | 12 | Rösterei · Feierabendrunde | -52,26 / 2,92 |
| `spur_teeaufguss` | -115…83 | 0…83 | -74…76 | 120 | Lesesaal · Frühstück | -31,15 / 2,90 |
| `spur_thermometer` | -29…29 | 0…37 | -104…104 | 82 | Nordkap · der Wind dreht | -980,92 / -6599,43 |
| `spur_thermoskanne` | -56…102 | 0…339 | -56…56 | 132 | Gartenweg · Schachpartie | -10,04 / 86,90 |
| `spur_zeitung` | -186…186 | 0…24 | -127…127 | 46 | Druckerei · erste Ausgabe | -65,00 / 2,92 |
| `spur_zuckerbrief` | -57…57 | 0…14 | -26…26 | 18 | Atelier · kurze Pause | -8,55 / 2,82 |

### [Küstengarten](../games/linden/scenery/traces/models/garden.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_blumentreppe` | -424…424 | 0…757 | -142…142 | 396 | Westhafen · Rosenhaus | -3559,57 / -727,14 |
| `spur_gezeitenbeet` | -435…435 | 0…447 | -228…228 | 216 | Westhafen · kleiner Dünengarten | -3533,66 / -727,16 |
| `spur_kuestentopf` | -211…211 | 0…691 | -211…211 | 320 | Westhafen · Rosenhaus | -3554,02 / -726,98 |
| `spur_muschelschale` | -190…190 | 0…129 | -190…190 | 144 | Westhafen · kleiner Dünengarten | -3534,41 / -727,12 |
| `spur_nistkasten` | -187…187 | 0…1436 | -168…201 | 88 | Nordkap · Blick zur Küste | -990,95 / -6537,89 |
| `spur_regenfass` | -311…311 | 0…763 | -311…384 | 180 | Westhafen · Feierabend am Fass | -3521,12 / -727,13 |
| `spur_rosenspalier` | -384…384 | 0…1542 | -32…225 | 360 | Westhafen · Rosenhaus | -3561,09 / -727,37 |
| `spur_rosmarin` | -138…182 | 0…522 | -116…116 | 200 | Am Ring · Küchengrün | -138,65 / -5,10 |
| `spur_saatreihe` | -361…361 | 0…362 | -159…159 | 176 | Südhafen · für die Kombüse | 395,39 / 3374,80 |
| `spur_steinlaterne` | -242…242 | 0…830 | -242…242 | 136 | Westhafen · kleiner Dünengarten | -3532,14 / -727,06 |
| `spur_stranddistel` | -222…222 | 0…740 | -189…233 | 200 | Westhafen · kleiner Dünengarten | -3533,02 / -726,89 |
| `spur_vogelbad` | -298…298 | 0…713 | -298…298 | 176 | Westhafen · Feierabend am Fass | -3518,62 / -727,08 |
| `spur_windrad` | -191…191 | 0…1144 | -31…94 | 56 | Nordkap · der Wind dreht | -988,69 / -6599,18 |

### [Leergut](../games/linden/scenery/traces/models/returns.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_altglas` | -64…64 | 0…152 | -64…65 | 98 | Seitenhof · Abfuhr am Morgen | 68,69 / 50,84 |
| `spur_buegelflasche` | -36…36 | 0…294 | -36…36 | 180 | Seitenhof · Abfuhr am Morgen | 68,50 / 51,15 |
| `spur_deckelstapel` | -59…87 | 0…51 | -59…59 | 96 | Seitenhof · Abfuhr am Morgen | 68,86 / 50,93 |
| `spur_dosenlasche` | -40…40 | 0…167 | -40…40 | 134 | Hinter der Passage · letzte Runde | 85,04 / -95,87 |
| `spur_flachmann` | -63…63 | 0…202 | -27…27 | 84 | Rösterei · Feierabendrunde | -52,03 / 2,87 |
| `spur_flachtraeger` | -173…173 | 0…223 | -123…123 | 144 | Seitenhof · Abfuhr am Morgen | 67,77 / 50,99 |
| `spur_knickdose` | -78…67 | 0…90 | -39…39 | 121 | Markt · zwei freie Plätze | -26,25 / -63,71 |
| `spur_konserve` | -56…56 | 0…176 | -115…56 | 180 | Nordwall · Leergut an der Rückwand | -13,21 / -160,78 |
| `spur_kronkorken` | -25…25 | 0…14 | -25…25 | 160 | Seitenhof · Abfuhr am Morgen | 68,33 / 51,28 |
| `spur_limonade` | -104…182 | 0…86 | -43…43 | 160 | Hinter der Passage · letzte Runde | 85,15 / -96,17 |
| `spur_pfandkiste` | -219…219 | 0…288 | -157…158 | 566 | Seitenhof · Abfuhr am Morgen | 68,28 / 50,76 |
| `spur_saftkarton` | -43…43 | 0…232 | -42…43 | 32 | Nordwall · Leergut an der Rückwand | -12,94 / -161,03 |
| `spur_scherben` | -179…108 | 0…42 | -109…129 | 38 | Hinter der Passage · letzte Runde | 83,88 / -95,76 |

### [Nach dem Auftritt](../games/linden/scenery/traces/models/live.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_gitarrenkoffer` | -225…216 | 0…1151 | -84…86 | 158 | Fischerweg · nach dem Auftritt | -3512,66 / -668,79 |
| `spur_klinkenkabel` | -180…384 | 0…38 | -137…137 | 260 | Fischerweg · nach dem Auftritt | -3513,34 / -669,25 |
| `spur_konzertband` | -92…124 | 0…28 | -46…46 | 126 | Speicher 7 · auf dem Heimweg | -3493,48 / -681,92 |
| `spur_plattenkiste` | -192…192 | 0…338 | -156…158 | 210 | Fischerweg · nach dem Auftritt | -3513,96 / -668,87 |
| `spur_setliste` | -108…108 | 4…22 | -158…153 | 31 | Fischerweg · nach dem Auftritt | -3514,64 / -668,76 |
| `spur_trommelstock` | -209…190 | 0…31 | -125…93 | 120 | Fischerweg · nach dem Auftritt | -3514,48 / -669,14 |
| `spur_verstaerker` | -301…301 | 0…578 | -137…166 | 328 | Fischerweg · nach dem Auftritt | -3513,33 / -668,85 |

### [Sperrmüll](../games/linden/scenery/traces/models/bulk.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_bilderrahmen` | -363…363 | 0…472 | -22…22 | 73 | Nordhof · vor dem Umzug | -77,91 / -95,56 |
| `spur_bildschirmbruch` | -249…249 | 0…481 | -123…123 | 44 | Dachbodentag · zweite Abholung | 62,09 / -95,91 |
| `spur_korbbruch` | -303…303 | 0…327 | -203…203 | 276 | Kanalweg · alte Waschküche | -54,21 / 50,91 |
| `spur_lampenschirm` | -273…273 | 0…352 | -273…273 | 156 | Nordhof · vor dem Umzug | -78,60 / -95,92 |
| `spur_matratze` | -447…447 | 0…1794 | -104…105 | 68 | Nordhof · vor dem Umzug | -74,84 / -95,70 |
| `spur_roehrenfernseher` | -344…344 | 0…694 | -201…267 | 136 | Nordhof · vor dem Umzug | -76,94 / -95,94 |
| `spur_rollrost` | -389…389 | 0…1712 | -59…59 | 180 | Nordhof · vor dem Umzug | -73,88 / -95,65 |
| `spur_schranktuer` | -313…290 | 0…1688 | -32…113 | 116 | Dachbodentag · zweite Abholung | 63,79 / -95,61 |
| `spur_schublade` | -325…325 | 0…178 | -205…286 | 122 | Nordhof · vor dem Umzug | -77,75 / -96,03 |
| `spur_sessel` | -439…439 | 0…966 | -311…329 | 118 | Nordhof · vor dem Umzug | -75,94 / -95,94 |
| `spur_stuhlbruch` | -224…224 | 0…848 | -205…205 | 112 | Dachbodentag · zweite Abholung | 62,73 / -95,91 |
| `spur_teppichrolle` | -657…657 | 0…304 | -152…152 | 256 | Dachbodentag · zweite Abholung | 63,71 / -96,06 |
| `spur_waschmaschine` | -299…299 | 0…868 | -286…320 | 229 | Kanalweg · alte Waschküche | -53,37 / 50,90 |

### [Sperrstunde](../games/linden/scenery/traces/models/lastcall.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_aschenbecher` | -98…98 | 0…51 | -98…98 | 272 | Stadtring · Hinterzimmer | 178,16 / -160,92 |
| `spur_bierkranz` | -53…163 | 3…4 | -55…55 | 27 | Kuttermond · eine letzte vor der Tür | -3556,93 / -710,02 |
| `spur_kippenschachtel` | -39…31 | 0…28 | -79…42 | 76 | Kuttermond · eine letzte vor der Tür | -3555,76 / -709,66 |
| `spur_rumflasche` | -104…120 | 0…303 | -88…52 | 160 | Stadtring · Hinterzimmer | 177,97 / -160,63 |
| `spur_spruehdose` | -37…133 | 0…217 | -37…71 | 150 | Osthof · frisch gesprüht | 171,54 / -20,90 |
| `spur_sturmfeuerzeug` | -52…21 | 0…19 | -49…25 | 68 | Kuttermond · eine letzte vor der Tür | -3555,39 / -709,78 |
| `spur_wuerfelrunde` | -85…90 | 0…98 | -52…52 | 156 | Stadtring · Hinterzimmer | 178,32 / -161,11 |

### [Strand](../games/linden/scenery/traces/models/beach.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_badelatschen` | -151…151 | 0…91 | -132…132 | 104 | Oststrand · Tauchpause | 3283,63 / -2107,43 |
| `spur_badetuch` | -365…365 | 0…20 | -779…779 | 56 | Oststrand · noch eine Runde | 3284,67 / -2107,08 |
| `spur_flugdrache` | -308…466 | 0…60 | -328…587 | 46 | Oststrand · auf Wind warten | 3282,50 / -2086,85 |
| `spur_muschelfund` | -86…86 | 0…41 | -75…85 | 112 | Brunnenplatz · nach der Schule | 44,58 / -7,34 |
| `spur_sandburg` | -313…313 | 0…488 | -226…226 | 152 | Oststrand · die Flut kommt | 3276,45 / -2091,91 |
| `spur_sandeimer` | -138…144 | 0…383 | -138…172 | 164 | Oststrand · die Flut kommt | 3275,82 / -2091,96 |
| `spur_sandfoermchen` | -139…164 | 0…54 | -159…159 | 100 | Oststrand · die Flut kommt | 3276,91 / -2091,63 |
| `spur_schnorchel` | -202…190 | 0…73 | -160…106 | 80 | Oststrand · Tauchpause | 3283,37 / -2106,87 |
| `spur_schwimmring` | -343…343 | 0…185 | -343…343 | 308 | Oststrand · noch eine Runde | 3285,53 / -2107,25 |
| `spur_sonnenmilch` | -55…55 | 0…202 | -27…32 | 70 | Oststrand · im Schatten | 3276,56 / -2092,97 |
| `spur_strandkorbdecke` | -247…247 | 0…323 | -137…137 | 120 | Oststrand · im Schatten | 3276,30 / -2093,22 |
| `spur_strandtasche` | -222…222 | 0…395 | -105…105 | 192 | Oststrand · im Schatten | 3276,35 / -2092,61 |
| `spur_treibholz` | -422…352 | 0…114 | -179…146 | 64 | Oststrand · noch eine Runde | 3287,18 / -2109,79 |

### [Tau und Netz](../games/linden/scenery/traces/models/rigging.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_achterleine` | -522…416 | 0…104 | -228…193 | 280 | Tauwerk · Beschläge | 326,49 / 3505,35 |
| `spur_klampe` | -293…293 | 0…187 | -101…101 | 212 | Tauwerk · Beschläge | 318,36 / 3505,48 |
| `spur_knotenprobe` | -374…395 | 0…90 | -150…179 | 120 | Netzhof · Knoten üben | 381,56 / 3544,97 |
| `spur_korkleine` | -636…625 | 0…84 | -139…157 | 256 | Netzhof · gerissene Masche | 390,83 / 3543,07 |
| `spur_leinenhaspel` | -191…191 | 0…103 | -155…155 | 172 | Netzhof · Knoten üben | 381,69 / 3545,64 |
| `spur_netzflicken` | -229…229 | 0…42 | -231…231 | 100 | Netzhof · gerissene Masche | 391,54 / 3542,69 |
| `spur_netznadel` | -31…31 | 0…28 | -180…194 | 85 | Netzhof · gerissene Masche | 390,71 / 3541,90 |
| `spur_netzrolle` | -463…463 | 0…263 | -126…136 | 528 | Netzhof · gerissene Masche | 391,69 / 3540,65 |
| `spur_schaekel` | -108…135 | 0…58 | -115…124 | 96 | Netzhof · auf den Frachtkisten | 391,00 / 3539,48 |
| `spur_spleiss` | -471…496 | 0…86 | -142…139 | 156 | Netzhof · auf den Frachtkisten | 390,62 / 3538,98 |
| `spur_takelblock` | -132…132 | 0…174 | -303…132 | 240 | Tauwerk · Beschläge | 317,28 / 3505,34 |
| `spur_tauraute` | -476…476 | 0…34 | -374…374 | 84 | Netzhof · gerissene Masche | 391,27 / 3541,68 |
| `spur_tauschnecke` | -319…412 | 0…66 | -346…289 | 448 | Westhafen · auf die Mole | -3540,89 / -668,95 |

### [Verpackungen](../games/linden/scenery/traces/models/wrappers.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_bonbonpapier` | -78…78 | 0…60 | -31…31 | 56 | Buchladen · Falllaub | 8,38 / 6,53 |
| `spur_brottuete` | -90…126 | 0…87 | -111…196 | 17 | Markt · verwehtes Papier | -17,91 / -56,04 |
| `spur_chipstuete` | -92…92 | 0…44 | -147…147 | 58 | Markt · hinter dem Blumenkübel | -11,97 / -61,79 |
| `spur_eiswaffel` | -94…237 | 0…100 | -72…93 | 59 | Markt · hinter dem Blumenkübel | -11,72 / -61,42 |
| `spur_faltkarton` | -342…342 | 0…328 | -296…296 | 90 | Dachbodentag · zweite Abholung | 61,30 / -95,94 |
| `spur_folienrest` | -86…84 | 6…24 | -53…78 | 10 | Druckerei · Papier am Beetrand | -64,72 / 7,67 |
| `spur_pappkern` | -183…183 | 0…86 | -43…97 | 109 | Nordhof · vor dem Umzug | -79,19 / -96,07 |
| `spur_pizzaschachtel` | -176…176 | 0…343 | -175…175 | 97 | Hinter der Passage · letzte Runde | 85,93 / -96,04 |
| `spur_pommeskorb` | -89…89 | 0…38 | -63…63 | 102 | Markt · verwehtes Papier | -14,75 / -56,21 |
| `spur_schmutzbeutel` | -179…179 | 0…429 | -179…179 | 128 | Seitenhof · Abfuhr am Morgen | 66,70 / 50,98 |
| `spur_tragetasche` | -132…132 | 0…358 | -71…71 | 136 | Hinter der Passage · letzte Runde | 85,48 / -95,83 |
| `spur_versandtasche` | -172…172 | 0…28 | -131…131 | 24 | Druckerei · Papier am Beetrand | -64,49 / 7,24 |
| `spur_wickelpapier` | -140…166 | 6…54 | -93…111 | 4 | Lindenkai · unter der Linde | -8,45 / 6,37 |

### [Wandbilder und Beschläge](../games/linden/scenery/traces/models/ink.lua) · Wand

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_hafenherz` | -529…718 | 0…1091 | 6…11 | 95 | Osthof · frisch gesprüht | 171,35 / -20,43 |
| `spur_kettenhalter` | -102…102 | 0…655 | 0…151 | 417 | Werft · nach Schichtende | 326,51 / 3505,81 |
| `spur_mondsichel` | -386…144 | 0…885 | 6…7 | 36 | Fischerweg · nach dem Auftritt | -3512,95 / -668,40 |
| `spur_nachtkonzert` | -407…378 | 0…1156 | 4…74 | 49 | Fischerweg · nach dem Auftritt | -3523,06 / -668,40 |
| `spur_nadelrose` | -246…246 | 0…838 | 5…13 | 124 | Osthof · frisch gesprüht | 169,97 / -20,43 |
| `spur_scherbenspiegel` | -230…230 | 0…630 | 0…39 | 26 | Stadtring · Hinterzimmer | 178,84 / -160,43 |

### [Werkstatt](../games/linden/scenery/traces/models/garage.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_altreifen` | -323…323 | 0…188 | -323…323 | 288 | Werft · gebrochene Feder | 462,63 / 3505,38 |
| `spur_auffangwanne` | -388…388 | 0…109 | -212…212 | 103 | Werft · Ölwechsel | 456,97 / 3522,70 |
| `spur_batterie` | -162…162 | 0…288 | -96…96 | 160 | Werft · Blechwerkstatt | 461,82 / 3423,50 |
| `spur_bock` | -455…455 | 0…722 | -254…254 | 112 | Werft · neuer Rahmen | 331,98 / 3406,35 |
| `spur_federbein` | -219…334 | 0…188 | -94…94 | 272 | Werft · gebrochene Feder | 461,53 / 3505,49 |
| `spur_felge` | -211…211 | 0…211 | -211…211 | 252 | Werft · gebrochene Feder | 462,03 / 3505,33 |
| `spur_fettlappen` | -141…170 | 2…49 | -88…104 | 4 | Werft · Ölwechsel | 458,69 / 3522,79 |
| `spur_heber` | -219…188 | 0…327 | -95…95 | 104 | Werft · gebrochene Feder | 453,60 / 3505,34 |
| `spur_kabeltrommel` | -130…355 | 0…384 | -192…244 | 248 | Werft · Blechwerkstatt | 460,55 / 3423,65 |
| `spur_oelkanister` | -136…136 | 0…409 | -68…71 | 78 | Werft · Ölwechsel | 457,58 / 3522,57 |
| `spur_schmierpresse` | -233…286 | 0…188 | -41…53 | 112 | Werft · Ölwechsel | 458,47 / 3522,53 |
| `spur_schweissschirm` | -163…163 | 0…346 | -142…56 | 56 | Werft · Blechwerkstatt | 461,38 / 3423,73 |
| `spur_trichter` | -121…162 | 0…251 | -121…121 | 92 | Werft · Ölwechsel | 457,90 / 3522,73 |

### [Werkzeug](../games/linden/scenery/traces/models/tools.lua) · Auflage

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_farbroller` | -144…157 | 0…84 | -144…252 | 104 | Werft · zweiter Anstrich | 384,28 / 3423,58 |
| `spur_gehrungssaege` | -318…275 | 0…264 | -97…135 | 72 | Werft · neuer Rahmen | 331,31 / 3406,49 |
| `spur_hammer` | -97…102 | 0…62 | -164…203 | 64 | Werft · neuer Rahmen | 329,74 / 3406,43 |
| `spur_kelle` | -107…107 | 6…90 | -206…219 | 49 | Werft · zweiter Anstrich | 393,04 / 3423,58 |
| `spur_lackdose` | -119…119 | 0…195 | -119…121 | 124 | Werft · zweiter Anstrich | 384,79 / 3423,58 |
| `spur_maulschluessel` | -54…54 | 0…25 | -192…192 | 86 | Werft · gebrochene Feder | 461,60 / 3505,19 |
| `spur_pinsel` | -47…47 | 0…32 | -160…151 | 66 | Werft · zweiter Anstrich | 385,03 / 3423,68 |
| `spur_rohrzange` | -75…75 | 0…44 | -176…148 | 80 | Werft · Ölwechsel | 459,11 / 3522,66 |
| `spur_schraubendreher` | -146…150 | 0…48 | -24…24 | 76 | Werft · neuer Rahmen | 328,63 / 3406,18 |
| `spur_schraubenschale` | -139…139 | 0…41 | -96…96 | 280 | Werft · neuer Rahmen | 329,43 / 3406,58 |
| `spur_wasserwaage` | -412…412 | 0…82 | -27…53 | 86 | Werft · neuer Rahmen | 328,42 / 3406,48 |
| `spur_werkzeugkasten` | -273…273 | 0…335 | -122…135 | 180 | Werft · gebrochene Feder | 454,21 / 3505,41 |
| `spur_zollstock` | -107…111 | 0…71 | -13…141 | 96 | Werft · neuer Rahmen | 329,31 / 3406,36 |

### [Zettel und Plakate](../games/linden/scenery/traces/models/posters.lua) · Wand

| ID | X | Y | Z | Dreiecke | Fundort | X / Z in m |
|---|---:|---:|---:|---:|---|---:|
| `spur_abrisszettel` | -181…181 | 0…481 | 4…12 | 38 | Buchladen · Aushänge am Durchgang | 19,20 / -3,20 |
| `spur_druckreste` | -327…296 | 0…638 | 4…9 | 6 | Buchladen · Aushänge am Durchgang | 19,20 / -4,50 |
| `spur_fahrplanrest` | -208…208 | 0…642 | 5…85 | 65 | Uhrturm · Wochenmarkt | -21,21 / -89,84 |
| `spur_fischwoche` | -301…301 | 0…522 | 5…11 | 15 | Westhafen · Tagesfang | -3467,47 / -742,19 |
| `spur_flohmarkt` | -205…205 | 0…560 | 4…12 | 20 | Druckerei · Plakatwand | -67,20 / -2,62 |
| `spur_kinobogen` | -290…290 | 0…912 | 4…12 | 27 | Buchladen · Aushänge am Durchgang | 19,20 / -3,79 |
| `spur_klebezettel` | -244…238 | 0…309 | 5…46 | 15 | Atelier · Materialproben | -19,20 / -2,91 |
| `spur_losnummer` | -191…191 | 0…176 | 4…25 | 13 | Rösterei · Tagesangebot | -28,80 / -1,92 |
| `spur_notizzettel` | -107…107 | 0…240 | 5…11 | 8 | Nordhof · vor dem Umzug | -75,90 / -95,42 |
| `spur_regattaplakat` | -270…270 | 0…760 | 5…12 | 11 | Alte Werft · vor dem Stapellauf | 386,66 / 3522,19 |
| `spur_sonnenangebot` | -228…228 | 0…626 | 5…12 | 68 | Dünenweg · Sommerschluss | 3243,09 / -2119,60 |
| `spur_tapetenwechsel` | -358…399 | 4…756 | 4…44 | 19 | Druckerei · Plakatwand | -67,20 / -3,34 |
| `spur_wochenkarte` | -171…171 | 0…686 | 5…10 | 22 | Rösterei · Tagesangebot | -28,80 / -1,50 |
