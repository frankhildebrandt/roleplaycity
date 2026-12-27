# Kuttermond · Hafenkneipe für Lindenholm

37 eigenständige Modelle, eine Winkeltheke, zwei Eingänge und elf Sitzplätze. Der Kutter vor der Mondsichel ist das Zeichen der fiktiven Hausmarke. Er erscheint am Giebel, an den Zapfhähnen und auf den Flaschen von Kaigold, Roter Priel und Sanddorn.

![Kuttermond vom Anleger aus im Spiel](kneipe/mole.png)

## Lokal betreten

Im Projektstamm mit [gebautem Client](../README.md#aus-dem-quellcode-starten) und Python ab 3.9 starten. Alle Spielmodelle liegen fertig bei.

```sh
python3 examples/kneipe/run.py
```

**WASD** bewegt die Figur, **Shift** beschleunigt. Mit rechter Maustaste oder Pfeiltasten umsehen, mit dem Rad zoomen. **E** setzt dich hin oder lässt dich am Ausgangspunkt aufstehen. **B** schaltet die Gäste ein und aus, **C** wechselt die Kamera, **G** winkt, **Esc** beendet die Demo.

[run.py](../examples/kneipe/run.py) sucht `build/roleplaycity` bzw. `build/Release/roleplaycity.exe`. Mit `--engine PFAD` wählst du einen anderen Client. Der [Beispielkai](../examples/kneipe/demo.lua) läuft ohne Server in einem temporären Verzeichnis. Insel und Bauplan bleiben unverändert.

![Alle elf Sitzplätze belegt und ein Wirt hinter der Theke im Spiel](kneipe/stube.png)

[Leerer Schankraum](kneipe/schankraum.png) · [Barhocker mit Figur](kneipe/hocker.png) · [Grundriss in Blender](kneipe/grundriss.png)

## In Lua einbauen

[Die Gruppe](../games/linden/placements/kneipe.lua) vor der Erzeugung der Weltzellen einmal pro Standort aufrufen. Auf der Insel den vorhandenen Objektindex auf Client und Server verwenden. Dieses Beispiel erzeugt eine eigene ebene Fläche.

```lua
local Objects = require("engine.world.objects")
local objects = Objects.new(48, function() return 0 end)
local pub = require("games.linden.placements.kneipe")
local lights = pub(objects, {x = 0, z = 0, yaw = 37})
```

In einer eigenen Szene aktiviert `style.scenery.lights = lights` die Beleuchtung. Bei mehreren Gruppen die nächstgelegene wählen. Die sechs Hänge- und zwei Außenleuchten nutzen im Umkreis von 32 m alle acht Lichtplätze des Renderers.

**Drehpunkt** ist die Mitte der vorderen Schwelle. Bei 0° zeigt die Fassade nach Süden (+Z), bei 90° nach Osten (+X). Lokal reichen die Teile von −6,43 bis +6,43 m in X und von −10,72 bis +1,61 m in Z. Beide Zugänge freihalten. Die Öffnungen der Hülle sind vorn 2,04 m und hinten 1,20 m breit. Die Stürze beginnen bei 2,40 m.

| Bauteil | Standpunkt und Maße |
| --- | --- |
| Hülle, Tür | Boden der Schwelle bzw. unteres Scharnier. Das Blatt verläuft längs +X. |
| Tresen, Kurzstück, Ecke | Bodenmitte, Front +Z. Breiten 1,80 / 0,90 / 0,90 m. Ecke verbindet −X mit −Z. Gastablage 0,81 m, Zapfanlage auf 1,056 m. |
| Regale, Tische, Getränke | Mitte der Standfläche. Regalböden auf 0,98 / 1,46 / 1,94 / 2,42 m. Tische 0,776 m. Bierdeckel erhöhen um 0,0045 m. |
| Sieben Hocker, zwei Zweierbänke | Bodenmitte, Blick nach +Z. Sitzhöhe 0,47 m bei Originalgröße. |
| Schilder, Leuchten, Dartscheibe | Wandanker bzw. Mitte der Aufhängung. Scheibenmitte 1,73 m hoch, Wurflinie 2,37 m davor. |

Für einzelne Möbel die [Sitzpunkte](../games/linden/placements/kneipe_sitze.lua) vor dem Platzieren registrieren. Die Gesamtgruppe erledigt das selbst. Der automatische Werkstattkatalog lädt nur Geometrie und Manifest.

```lua
require("games.linden.placements.kneipe_sitze")(objects)
local bar = objects:group({x = 15, z = 0, yaw = 90})
bar:place("kneipe_tresen", {})
bar:place("kneipe_zapfanlage", {z = -0.16, lift = 1.056})
bar:row("kneipe_barhocker", {x = -0.52, z = 0.9, yaw = 180, count = 2, dx = 1.04})
```

## Prüfen und neu erzeugen

```sh
python3 -m unittest discover -s examples/kneipe
python3 examples/kneipe/run.py --test
python3 examples/kneipe/run.py --render
```

- [Dateitest](../examples/kneipe/test_assets.py) prüft Texturen, UVs, Dreiecke und Manifestzahlen. [Spieltest](../tests/kneipe.lua) und [Katalogtest](../tests/kneipe_catalog.lua) prüfen 360 Drehungen, acht temporäre Inselstandorte, Kollision, Sitzbelegung und Aufstehen.
- [Aufnahmen](../examples/kneipe/views.lua) landen unter `build/kneipe/screens/`. Der Client testet Gehen, Sitzen, Kamera und Gäste mit simulierten Tasten. Im LOD-Test ergeben 144 Instanzen je 37 Zeichenaufrufe und 70 170 / 22 924 / 6 010 Dreiecke. 33 einfache Boxen sichern Wände und Möbel.

Nur der Neubau braucht NumPy, Pillow ab 10.1 und Blender 4.5. [Alle IDs und Quellen](../examples/kneipe/recipes.py) liegen in `examples/kneipe/`. Ohne ID baut [build.py](../examples/kneipe/build.py) alle Modelle. Für einen Probelauf `--output build/kneipe/probe` ergänzen.

```sh
python3 examples/kneipe/build.py kneipe_tresen
blender --background --factory-startup --python-exit-code 1 --python examples/kneipe/evening.py
```

Der erste Befehl erzeugt je ID eine gepackte Blender-Datei und Roh-GLB mit drei LODs und separaten `COL_`-Boxen in `build/kneipe/raw/`. Der [Projektimporter](bauen.md) schreibt `assets/objects/<ID>/model.glb` und `manifest.lua`. Vor Handarbeit eine Kopie sichern. Neubauten ersetzen diese Dateien. Systemschriften können abweichen.

Der zweite Befehl nutzt nach `--render` die Lua-Platzierungen aus `build/kneipe/ensemble.csv` für `build/kneipe/Kuttermond.blend`, zwei Abendbilder und den Grundriss. Cycles ergänzt Glanz und weiche Lichtquellen.

**Grenzen.** Jedes Teil folgt dem Gelände und braucht eine ebene Fläche. Türen stehen offen, Fenster sperren den Durchgang. Kleine Dekoration bleibt passierbar. Darts und Zapfanlage sind statische Requisiten.
