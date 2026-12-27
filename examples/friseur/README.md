# Küstenschnitt

![Küstenschnitt mit offener Eingangstür, Friseursäule und Schaufenstern](vorschau/fassade.png)

[Frisierplätze](vorschau/platz.png) · [Grundriss](vorschau/schnitt.png)

Die Blender-Vorschau verwendet die importierten Modelle und ihre Lua-Platzierung.
Das Licht ist für die Vorschau gesetzt. Die automatische Außentür ergänzt erst Lindenholm.

## Platzierung

```lua
local salon = require("games.linden.placements.friseur")
local lights = salon(objects, {x = 0, z = 0, yaw = 0})
```

Der [Aufbau](../../games/linden/placements/friseur.lua) registriert die Sitzpunkte und beide
inneren Schiebetüren. Die zurückgegebene Funktion meldet acht Leuchten an den Renderer.
Die Front zeigt bei 0° nach +Z und bei 90° nach +X. Die Gruppe misst 14 × 13 m und reicht
lokal von x = −7 bis +7 und z = −13 bis 0. Die Oberkante des Wappens liegt bei 5,624 m.

Wähle ebenes Gelände. Der Boden liegt 12 mm darüber. `origin.lift` hebt alle Modelle
zusätzlich in Metern an. Sitzende Figuren folgen immer der Geländehöhe.

Die Schwelle liegt bei (0, 0), die lichte Öffnung misst 2,40 × 2,68 m. Die Türflügel
laufen 50 cm hinter der Vorderkante in zwei Taschen zwischen den Schaufenstern.
Für die automatische Eingangstür passt folgender Eintrag in die Türkonfiguration.

```lua
friseur_haus = {z = -0.5, w = 2.4, h = 2.62, style = "steel", swing = 0},
```

## Lokale Koordinaten

| Bereich | x in m | z in m | Funktion |
| --- | --- | --- | --- |
| Salon | −6,68 bis +6,68 | −9,35 bis −0,72 | Vom Empfang bis zu den beiden Innentüren |
| Frisierplätze | ±4,80 | −4,50 / −6,45 / −8,40 | Sechs `friseur_stuhl`, Sitzpunkte bei **±4,86**, Blick zur jeweiligen Außenwand |
| Waschplätze | ±1,16 | −10,56 | Zwei `friseur_waschplatz`, Sitzpunkte bei z = −10,50, Blick nach +Z |
| Wartebank | −6,05 | −1,371 / −2,161 / −2,951 | Drei Sitzpunkte mit Blick nach +X |
| Empfang | 3,74 | −2,39 | Tresenoberkante 1,052 m über dem Gelände |
| Kasse | 3,34 | −2,498 | Kundenanzeige nach +Z, Bedienseite nach −Z |
| Personal | −6,68 bis −2,64 | −12,72 bis −9,61 | Sitzpunkt (−5,797 / −10,322) |
| Waschbereich | −2,46 bis +2,46 | −12,72 bis −9,35 | Offene Nische hinter dem Mittelgang |
| WC | 2,64 bis 6,68 | −12,72 bis −9,61 | Sitzpunkt (5,923 / −12,143) |
| Innentüren | ±3,72 | −9,48 | Je 1,32 × 2,44 m Öffnung, mit **E** um 1,42 m nach außen verschiebbar |

Nur die sechs Frisierplätze sind für den Haarschnitt vorgesehen. Die Schaufenster
haben feste Brüstungen und freie Sicht. Die Spiegel zeigen eine statische Reflexion.
Kasse, Lesegerät und Werkzeuge sind eigenständige Modelle ohne Transaktionslogik.

## Modelle

Jeder Name in der Tabelle hat das Präfix `friseur_`. Zu jeder ID gehören `model.glb`
und `manifest.lua` in `assets/objects/<id>/`. Die Gruppe verwendet außerdem 19 vorhandene
Modelle für Pflanzen, Dekoration, Teeküche und WC.

| Quelle | IDs ohne Präfix |
| --- | --- |
| [Hülle](haus.py), [Fassade](fassade.py) und [Markisen](markise.py) | `haus`, `markise` |
| [Schilder](schilder.py) und [Porträts](kollektion.py) | `schriftzug`, `wappen`, `saeule`, `angebot`, `wandbild`, `personalschild`, `wcschild`, `schnitt`, `farbe`, `bart` |
| [Ausbau](ausbau.py) | `leuchte`, `intarsie`, `schiebetuer` |
| [Empfang](empfang.py) und [Kasse](kasse.py) | `empfang`, `wartebank`, `couchtisch`, `kasse`, `terminal`, `terminbuch` |
| [Stuhl](stuhl.py), [Waschplatz](waschen.py) und [Einrichtung](platz.py) | `stuhl`, `waschplatz`, `spiegel`, `konsole`, `regal`, `wandbord` |
| [Werkzeug](werkzeug.py) und [Rollwagen](wagen.py) | `foehn`, `werkzeug`, `pflege`, `rollwagen`, `farbschale`, `tuecher` |

## Offline neu bauen und prüfen

Im Projektstamm mit Python ab 3.11, Greenware 0.1.7, NumPy, Pillow und LuaJIT arbeiten.
Die Schilder verwenden lokal verfügbare Schriften. Die Schriftbilder können sich je nach System unterscheiden.

```sh
python3 examples/friseur/build.py
python3 examples/friseur/test_assets.py
luajit tests/friseur.lua
```

[build.py](build.py) erzeugt die Quell-GLBs mit drei Detailstufen und separaten
Kollisionskörpern in `build/friseur/quellen` und importiert sie über den Projektimporter.
Für einen Probeexport und die Vorschau mit Blender 4.5 genügen folgende Befehle.

```sh
python3 examples/friseur/build.py friseur_stuhl --output build/friseur/probe
blender -b --factory-startup --disable-autoexec --offline-mode --python-exit-code 1 \
  --python examples/friseur/ansichten.py -- --width 1120 fassade platz schnitt
```

Ohne Ansichtsnamen rendert [ansichten.py](ansichten.py) alle Perspektiven nach
`build/friseur/bilder`. Mit `--level 1` oder `--level 2` lassen sich die vereinfachten Modelle prüfen.
