# Kuttermond · Hafenkneipe für Lindenholm

Die Kneipe am Westhafen hat eine Winkeltheke, elf Gästeplätze, ein Büro und ein Gäste-WC. Der Kutter vor der Mondsichel ist das Zeichen der fiktiven Hausmarke. Er erscheint am Giebel, an den Zapfhähnen und auf den Flaschen von Kaigold, Roter Priel und Sanddorn.

![Kuttermond vom Anleger aus im Spiel](kneipe/mole.png)

## Lokal betreten

Im Projektstamm mit [gebautem Client](../README.md#aus-dem-quellcode-starten) und Python ab 3.9 starten. Alle Spielmodelle liegen fertig bei.

```sh
python3 examples/kneipe/run.py
```

**WASD** bewegt die Figur, **Shift** beschleunigt. Mit rechter Maustaste oder Pfeiltasten umsehen, mit dem Rad zoomen. **E** öffnet und schließt die Schiebetüren, setzt dich hin oder lässt dich am Ausgangspunkt aufstehen. **B** schaltet die Gäste ein und aus, **C** wechselt die Kamera, **G** winkt, **Esc** beendet die Demo.

[run.py](../examples/kneipe/run.py) sucht `build/roleplaycity` bzw. `build/Release/roleplaycity.exe`. Mit `--engine PFAD` wählst du einen anderen Client. Der [Beispielkai](../examples/kneipe/demo.lua) läuft ohne Server in einem temporären Verzeichnis. Insel und Bauplan bleiben unverändert.

![Alle elf Sitzplätze belegt und ein Wirt hinter der Theke im Spiel](kneipe/stube.png)

[Leerer Schankraum](kneipe/schankraum.png) · [Barhocker mit Figur](kneipe/hocker.png) · [Grundriss in Blender](kneipe/grundriss.png)

## Am rechten Barhocker

Zwischen den sauberen Wassergläsern und dem Windlicht liegen der [Flaschenöffner](../examples/kneipe/opener.py) mit abgeriebener Emaille und zwei eingedrückte Kronkorken. Auf der tieferen Gästeablage steht ein leeres Glas mit Salzspur und einem Abdruck am Rand. Daneben liegt der gefaltete Bon für Kaigold und Sanddorn. Die [Aufdrucke und der Lippenabdruck](../examples/kneipe/patina.py) stecken in den Texturen. Die unterbrochene Salzspur besteht aus schmalen Flächen auf der Glaswand.

Beim Öffner steuert dieselbe Maske die Farbabplatzer und die freiliegenden Stahlflächen. Eine zweite Textur mit 324 × 96 Pixeln unterscheidet Metall, polierte Fasen und Emaille. Jede Detailstufe braucht dafür nur eine Materialgruppe.

Alle vier Modelle lassen sich im Baukatalog einzeln platzieren. Der Drehpunkt liegt auf der Standfläche. Die [feste Gruppe](../games/linden/placements/kneipe.lua) verwendet den Kronkorken zweimal mit unterschiedlicher Drehung. Keines der Teile hat eine Kollisionsbox. Die Nahansicht beider Ebenen entsteht bei `--render` als `thekenablage.png`.

| ID | Maße in mm (Breite × Tiefe × Höhe) | Auflage |
| --- | --- | --- |
| `kneipe_flaschenoeffner` | 160 × 40 × 4 | Tresen, 1,056 m |
| `kneipe_kronkorken` | 37 × 38 × 10 | Tresen, 1,056 m |
| `kneipe_bon` | 76 × 105 × 11 | Gästeablage, 0,810 m |
| `kneipe_wasserglas_benutzt` | 86 × 86 × 108 | Gästeablage, 0,810 m |

## Gläser

Die leeren Becher haben eine [durchsichtige Innen- und Außenwand](bauen.md#dünnes-glas). Der gerundete Rand und der vertiefte Boden bleiben deckend. Beim Pils umschließt eine einzige Glaswand [Bier und Schaum](../examples/kneipe/pils_print.py). Der [Aufdruck des Kutters](../examples/kneipe/drinks.py) folgt den Facetten des Glases. Alle drei Modelle verwenden je zwei Materialgruppen pro Detailstufe.

| Modell | Anzahl in der Kneipe | Dreiecke pro Glas bei LOD 0 / 1 / 2 |
| --- | ---: | ---: |
| `kneipe_wasserglas` | 26 | 348 / 108 / 52 |
| `kneipe_wasserglas_benutzt` | 1 | 548 / 108 / 52 |
| `kneipe_pils` | 6 | 472 / 130 / 46 |

## Büro und Gäste-WC

Geh links an der Theke vorbei und unter dem WC-Schild durch. Geradeaus liegt das Gäste-WC, rechts im [Flur](kneipe/flur.png) das Büro. Links führt der Seitenausgang an den Kai. Auf der [Insel](kneipe/westhafen.png) bleibt die Gasse zum Nachbarhaus frei.

| [Büro mit Schichtplan und Reservierungsbuch](kneipe/buero.png) | [Gäste-WC mit Sichtschutz und Waschplatz](kneipe/wc.png) |
| --- | --- |
| ![Büro](kneipe/buero.png) | ![Gäste-WC](kneipe/wc.png) |

Beide Schiebetüren starten geschlossen. Tritt auf einer der beiden Seiten bis auf 96 cm an die Tür und drücke **E**. Solange eine Figur im Durchgang steht, bleibt die Tür offen. [Drehstuhl](kneipe/dienst.png) und WC haben eigene Sitzpunkte. Die Demogäste belegen ausschließlich Plätze im Schankraum.

Der [Anbau](../games/linden/placements/kneipe_anbau.lua) nutzt sechs neue IDs. [kneipe_anbau](../examples/kneipe/annex.py) ist die Hülle. [kneipe_bueroschild, kneipe_wc_schild, kneipe_dienstplan, kneipe_reservierungsbuch und kneipe_seifenspender](../examples/kneipe/backroom.py) sind einzeln platzierbar. Die [Aufdrucke und Fliesen](../examples/kneipe/stationery.py) gehören zu den eingebetteten Basistexturen. Türblätter, Büro- und Sanitärmöbel stammen aus den vorhandenen Restaurant-, Wachen- und Motelpaketen.

## In Lua einbauen

[Die Gruppe](../games/linden/placements/kneipe.lua) vor der Erzeugung der Weltzellen einmal pro Standort aufrufen. Auf der Insel den vorhandenen Objektindex auf Client und Server verwenden. Dieses Beispiel erzeugt eine eigene ebene Fläche.

```lua
local Objects = require("engine.world.objects")
local objects = Objects.new(48, function() return 0 end)
local pub = require("games.linden.placements.kneipe")
local lights = pub(objects, {x = 0, z = 0, yaw = 37})
```

In einer eigenen Szene wie in der [Demo](../examples/kneipe/demo.lua) den Objektindex an `World.new` übergeben. Für Licht und [Schiebetüren](../games/linden/placements/schiebetueren.lua) vor `Scene.new` die folgenden Funktionen setzen. Lindenholm erledigt das bereits.

```lua
style.scenery.lights = lights
style.scenery.update = require("games.linden.scenery").update
```

Bei mehreren Gruppen im [Lichthaken](grafik.md#lampen) jede Lichtfunktion einmal pro Bild aufrufen. Alle 13 Hänge- und Außenleuchten leuchten gleichzeitig.

**Drehpunkt** ist die Mitte der vorderen Schwelle. Bei 0° zeigt die Fassade nach Süden (+Z), bei 90° nach Osten (+X). Lokal reichen die Teile von −6,94 bis +6,43 m in X und von −14,66 bis +1,61 m in Z. Haupt- und Seiteneingang freihalten. Die Öffnungen sind 2,04 bzw. 1,20 m breit, die Stürze beginnen bei 2,40 m.

| Bauteil | Standpunkt und Maße |
| --- | --- |
| Hülle, Tür | Boden der Schwelle bzw. unteres Scharnier. Das Blatt verläuft längs +X. |
| Anbau | Anschluss an die hintere Schwelle bei X −4,48 und Z −9,60 m. Die Vorderseite nutzt die Rückwand der Kneipe. Zwei 1,22 m breite Öffnungen mit je 1,29 m Schiebeweg. |
| Tresen, Kurzstück, Ecke | Bodenmitte, Front +Z. Breiten 1,80 / 0,90 / 0,90 m. Ecke verbindet −X mit −Z. Gastablage 0,81 m, Zapfanlage auf 1,056 m. |
| Regale, Tische, Getränke | Mitte der Standfläche. Regalböden auf 0,98 / 1,46 / 1,94 / 2,42 m. Tische 0,776 m. Bierdeckel erhöhen um 0,0045 m. |
| Sieben Hocker, zwei Zweierbänke | Bodenmitte, Blick nach +Z. Sitzhöhe 0,47 m bei Originalgröße. |
| Schilder, Leuchten, Dartscheibe | Wandanker bzw. Mitte der Aufhängung. Scheibenmitte 1,73 m hoch, Wurflinie 2,37 m davor. |

Für einzelne Möbel die [Sitzpunkte](../games/linden/placements/seating.lua) vor dem Platzieren registrieren. Die Gesamtgruppe erledigt das selbst. Der automatische Werkstattkatalog lädt nur Geometrie und Manifest.

```lua
require("games.linden.placements.seating")(objects, {"kneipe_barhocker"})
local bar = objects:group({x = 15, z = 0, yaw = 90})
bar:place("kneipe_tresen", {})
bar:place("kneipe_zapfanlage", {z = -0.16, lift = 1.056})
bar:row("kneipe_barhocker", {x = -0.52, z = 0.9, yaw = 180, count = 2, dx = 1.04})
```

## Prüfen und neu erzeugen

```sh
python3 -m unittest discover -s examples/kneipe
luajit tests/kneipe.lua
luajit tests/kneipe_tresen.lua
luajit tests/kneipe_pils.lua
python3 examples/kneipe/run.py --test
python3 examples/kneipe/run.py --render
```

- Der [Dateitest](../examples/kneipe/test_assets.py) prüft Texturen, UVs, Dreiecke, Manifestzahlen und die Standfläche der [losen Barartikel](../examples/kneipe/service.py) in allen drei Detailstufen. Der [Spieltest](../tests/kneipe.lua) prüft auch die Abstände auf beiden Ebenen der Theke. Zusammen mit dem [Raumtest](../tests/kneipe_anbau.lua) deckt er bei 360 Drehungen die Laufwege, beide Türseiten, Sichtschutz, Sitzen und Aufstehen ab.
- Die [Tresenprobe](../tests/kneipe_tresen.lua) kontrolliert den Sitz der Zapfanlagen und den Abstand der Getränke zu den Regalböden. Die [Pilsprobe](../tests/kneipe_pils.lua) prüft beide Gläser auf der 81 cm hohen Gästeablage im Ropewalk. Der [Geometrietest](../examples/kneipe/test_pils.py) prüft die tatsächliche Auflagefläche in allen drei Detailstufen.
- Der [Katalogtest](../tests/kneipe_catalog.lua) besucht den Westhafen und acht temporäre Inselstandorte. Eine Serversimulation prüft mit zwei Figuren die Übertragung der Türzustände und das Schließen bei belegter Schwelle.
- [Aufnahmen](../examples/kneipe/views.lua) landen unter `build/kneipe/screens/`. Der Client testet Gehen, Türen, Sitzen, Kamera und Gäste mit simulierten Tasten.

Die 47 eigenen und 13 wiederverwendeten Modelle ergeben 203 Instanzen und 54 Kollisionsboxen. Für LOD 0 / 1 / 2 summieren sich die Materialgruppen der 60 unterschiedlichen Modelle auf 65 / 65 / 63. Zählt man die Dreiecke für jede Platzierung, ergibt das 116 097 / 31 648 / 9 588 Dreiecke. Dabei steht die gesamte Kneipe jeweils in derselben Detailstufe.

Nur der Neubau braucht NumPy, Pillow ab 10.1 und Blender. Öffner, Kronkorken und Bon wurden mit Blender 5.2.4 LTS gebaut. [Alle IDs und Quellen](../examples/kneipe/recipes.py) liegen in `examples/kneipe/`. Ohne ID baut [build.py](../examples/kneipe/build.py) alle Modelle. Für einen Probelauf `--output build/kneipe/probe` ergänzen.

```sh
python3 examples/kneipe/build.py kneipe_flaschenoeffner kneipe_kronkorken kneipe_bon kneipe_wasserglas_benutzt
blender --background --factory-startup --python-exit-code 1 --python examples/kneipe/evening.py
```

Der erste Befehl erzeugt je ID eine gepackte Blender-Datei und eine Roh-GLB mit drei LODs in `build/kneipe/raw/`. Nur Modelle mit Kollision bekommen separate `COL_`-Boxen. Der [Projektimporter](bauen.md) schreibt `assets/objects/<ID>/model.glb` und `manifest.lua`. Vor Handarbeit eine Kopie sichern. Neubauten ersetzen diese Dateien. Systemschriften können abweichen.

Der zweite Befehl nutzt nach `--render` die Lua-Platzierungen aus `build/kneipe/ensemble.csv` für `build/kneipe/Kuttermond.blend`, vier Abendbilder und den Grundriss. Cycles ergänzt Glanz und weiche Lichtquellen.

**Grenzen.** Jedes Teil folgt dem Gelände und braucht eine ebene Fläche. Die Außentüren stehen offen. Die Schiebetüren haben kein Schloss. Fenster sperren den Durchgang, kleine Dekoration bleibt passierbar. Darts, Zapfanlage, Waschplatz und Reservierungsbuch sind statische Requisiten.
