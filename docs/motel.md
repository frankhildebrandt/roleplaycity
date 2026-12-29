# Motel Strandläufer

Das Motel an der Seestraße am Oststrand hat **20 begehbare Zimmer auf zwei Etagen**. Auf der Inselkarte mit **Tab** unter **Gebäude** das Motel wählen und mit **Eingabe** anreisen. Vom Vorplatz geht es geradeaus zur Rezeption mit [Schließfachservice](wirtschaft.md). Der Geldautomat steht rechts davor. Zwei Außentreppen führen zum überdachten Laubengang.

Mit **E** öffnest und schließt du die Zimmertür von beiden Seiten. Im Zimmer etwa zwei Meter von der Tür zurücktreten, damit das Türblatt Platz hat. **E** bedient auch die 62 Sitzplätze und die [28 Betten](liegen.md). Das hintere Einzelbett erreichst du von der Seite.

![Motel mit zwei Flügeln und zwei Treppen in der Küstendemo](motel/kueste.png)

[Inselstandort](motel/insel.png) · [Leuchtschild](motel/rueckschild.png) · [Ostflügel](motel/giebel.png) · [Rezeption](motel/empfang.png) · [Aufstieg](motel/aufstieg.png) · [Laubengang](motel/gang.png) · [Zimmer 11](motel/zimmer11.png)

## Zimmer finden

Die Nummerierung läuft von der Straße aus links um den Hof bis zum rechten Flügel. Jedes Zimmer hat ein [Bad](motel/bad.png), einen [Kleiderschrank](motel/schrank.png) mit drei Bügeln und Wäsche, eine Kofferablage, einen Sessel und eine Bank vor dem Fenster. Die Rezeption hat zwei weitere Sessel. Von den **62 Sitzplätzen** liegen 32 unten und 30 oben.

| Variante | Erdgeschoss | 1. OG | Einrichtung |
| --- | --- | --- | --- |
| [Koje](motel/insel20.png) | 01, 10 | 11, 20 | Doppelbett und [Küchenzeile](motel/kueche.png) mit Spüle, zwei Kochplatten, Kühlschrank, Hängeschrank, Kessel und Geschirr. Eine Tasse markiert die Tür. |
| [Düne](motel/duene.png) | 03, 05, 06, 08 | 13, 15, 16, 18 | Doppelbett, Nachttisch, Sitzecke am Fenster |
| [Reede](motel/reede.png) | 02, 04, 07, 09 | 12, 14, 17, 19 | Zwei Einzelbetten quer zur Fassade, gemeinsamer Nachttisch, versetzte Sitzecke |

[Gesamtmodell](motel/modell.png) · [Grundriss mit den zehn Zimmern im EG](motel/grundriss.png) · [Schnitt durch 01 und 02](motel/schnitt.png) · [Sitzprobe im OG](motel/sitzplatz.png)

## Lokal spielen

Im Projektordner mit [gebautem Client](../README.md#macos-auf-apple-silicon) starten. Die [Demo](../examples/motel/scene.lua) läuft ohne Server auf einer eigenen Küstenstraße mit Stellplätzen, Kutter und Leuchtturm. Der [Starter](../examples/motel/run.py) nutzt eine temporäre Kopie unter `build/motel/` und Symlinks. Getestet auf macOS. Mit `--exe PFAD` lässt sich ein anderer Client wählen.

```sh
python3 examples/motel/run.py
python3 examples/motel/run.py --render
python3 examples/motel/run.py --network
```

**WASD** bewegt die Figur, **Shift** beschleunigt, **Pfeiltasten** oder Ziehen mit der rechten Maustaste ändern den Blick. **C** wechselt die Kamera. **E** bedient Türen, Sitzplätze und Betten, **G** winkt, **Esc** beendet die Demo. Mit `--render` läuft die Figur nach oben und in Zimmer 11. Der Client prüft Kamera und Sitzaktion, lädt alle 89 GLBs und speichert 23 Spielansichten unter `build/motel/screens/`, darunter zwei am echten Inselstandort. Das versteckte Fenster braucht Grafikzugriff.

Mit `--network` läuft ein separater [Test mit zwei Clients](../tests/motel_network.lua) auf `127.0.0.1` ohne Grafikfenster. Beide reisen zum Motel und betreten die übereinanderliegenden Zimmer 04 und 14. Sie prüfen die Türzustände, setzen sich gleichzeitig, legen sich in zwei verschiedene Betten und stehen wieder auf.

## Mit Lua platzieren

```lua
local Objects = require("engine.world.objects")
local motel = require("games.linden.placements.motel")
local objects = Objects.new(48, function() return 0 end)
local lights = motel(objects, {x = -10.5, z = 0, yaw = 0})
```

- Der [Aufruf](../games/linden/placements/motel.lua) setzt 990 Instanzen von 85 Modellen. Der Ursprung liegt im Hof, 4,38 m vor der Schwelle der Rezeption. Bei 0° liegt die Straße in +Z, bei 90° in +X. Lokal X von −11 bis +32 m und Z von −12 bis +12 m eben freihalten. Die Firsthöhe beträgt 9,12 m.
- [Hof und Flügel](../games/linden/placements/motel/courtyard.lua) verwenden dasselbe 5,25 m breite Modul unten und 3,84 m höher. Eine optionale Liste mit 20 Werten aus `koje`, `duene`, `reede` bestimmt die [Einrichtung](../games/linden/placements/motel/rooms.lua) in Nummernfolge. Eine kurze Liste mit ein bis sechs Werten baut weiterhin die eingeschossige 6-m-Reihe mit offen fixierten Türen.
- Vor der Zellenerzeugung aufrufen. Pro Zelle `cell.seats = {}` anlegen und `objects:populate(cell)` aufrufen. Die [Etagenlogik](../games/linden/levels.lua) führt die Figur stufenlos entlang der 22 sichtbaren Stufen. Die [Zimmertüren](../games/linden/placements/motel/doors.lua) verwenden den gemeinsamen Zustand `world.open` und die [Türanimation](../games/linden/doors/motion.lua). Die Demo bindet `scenery.update` und die zurückgegebene Funktion `lights(renderer)` ein. Im Standardhof sortiert der Renderer die 94 Lichtquellen nach Sichtbarkeit.
- Möbel stehen auf dem Boden bei `lift = 0.01`, Badmöbel bei `0.017`. Zum Bodenwert addieren sich 0,54 m für den Koffer, 0,57 m für die Nachttischlampe, 0,90 m für Kessel und Hängeschrank sowie 1,784 m für die Kleiderbügel. Wandteile beziehen sich auf die Montagefläche, Türen auf das linke Band.

## Nachbauen und prüfen

[recipes.py](../examples/motel/recipes.py) ordnet jeder ID ihre Quelle zu. Der [Bau](../examples/motel/build.py) mit Python 3.12, Greenware 0.1.7, NumPy und Pillow schreibt Zwischenmodelle nach `build/motel/source/` und importiert sie gemäß [bauen.md](bauen.md) als `assets/objects/motel_<id>/{model.glb,manifest.lua}`. Ohne IDs entstehen alle 89 Modelle. Jede GLB hat eine eingebettete PNG-Basistextur und drei Detailstufen mit je einer bis drei Materialgruppen. 36 Modelle verwenden zusammen 80 Kollisionsboxen, 53 bleiben durchlässig.

```sh
python3 examples/motel/build.py motel_kleiderschrank motel_kochfeld --output build/motel/probe
python3 examples/motel/build.py --check
luajit tests/motel.lua
./build/roleplaycity test motel
ctest --test-dir build --output-on-failure -R '^(motel|doors|rest|venues|prop_catalog|vehicles|economy)$'
blender --background --factory-startup --python-exit-code 1 --python examples/motel/section.py
blender --background --factory-startup --python-exit-code 1 --python examples/motel/section.py -- --exterior
```

- `--check` vergleicht Modelle und Manifeste bytegenau mit einem Neubau. Andere Schrift- oder Bibliotheksversionen können die Texturbytes verändern. [Blender 4.5](../examples/motel/section.py) liest die GLBs mit denselben [Lua-Platzierungen](../examples/motel/section.lua). Für die Schnitte entfallen obere Etage und hohe Anbauteile.
- Die [Tests](../tests/motel.lua) prüfen [Wege und Kollision](../tests/motel_walk.lua) in allen Zimmern und Duschen, beide Treppen, Geländer, Sitzen, Liegen, Aufstehen, gespeicherte Positionen, fünf Drehwinkel, zwei [getrennte Anlagen und 128 Gäste auf dem Vorplatz](../tests/motel_courtyard.lua) sowie die [Übertragung der Türzustände](../tests/motel_doors.lua).
- Im Farbpass der Demo meldet die Straßenansicht 589 Instanzen, 58 Zeichenaufrufe und 160.658 Dreiecke. Die Fernansicht kommt mit 561 Instanzen, 53 Aufrufen und 38.038 Dreiecken aus. Die Messung umfasst die GLB-Objekte inklusive Bäumen, ohne Gelände, Figuren und Schatten.

**Grenzen.** Schrank, Küchengeräte und Schlüssel sind Ausstattung ohne Inventar, Kochfunktion oder Buchungssystem. Die Fenster sind zwischen den Sprossen durchsichtig und halten die Figur auf. Die Etagen trennen Sprache und Sitzbelegung. Zimmer derselben Etage haben keine eigene Sprachisolierung.
