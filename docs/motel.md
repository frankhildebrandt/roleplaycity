# Motel Strandläufer

Das Motel an der Seestraße am Oststrand hat **20 begehbare Zimmer auf zwei Etagen**. Auf der Inselkarte mit **M** unter **Gebäude** das Motel wählen und mit **Eingabe** anreisen. Vom Vorplatz geht es geradeaus zur Rezeption mit [Schließfachservice](wirtschaft.md). Der Geldautomat steht rechts davor. Zwei Außentreppen führen zum überdachten Laubengang.

Mit **E** öffnest und schließt du die Zimmertür von beiden Seiten. Im Zimmer etwa zwei Meter von der Tür zurücktreten, damit das Türblatt Platz hat. **E** bedient auch die 62 Sitzplätze und die [28 Betten](liegen.md). Das hintere Einzelbett erreichst du von der Seite.

![Motel mit zwei Flügeln und zwei Treppen in der Küstendemo](motel/kueste.png)

[Inselstandort](motel/insel.png) · [Leuchtschild](motel/rueckschild.png) · [Ostflügel](motel/giebel.png) · [Rezeption](motel/empfang.png) · [Aufstieg](motel/aufstieg.png) · [Laubengang](motel/gang.png) · [Zimmer 11](motel/zimmer11.png)

Die verlinkten Ansichten zeigen die Anlage vor der Überarbeitung von Empfang und Reiseutensilien.

## Zimmer finden

Die Nummerierung läuft von der Straße aus links um den Hof bis zum rechten Flügel. Jedes Zimmer hat ein [Bad](motel/bad.png), einen [Kleiderschrank](motel/schrank.png) mit drei Bügeln und Wäsche, eine Kofferablage, einen Sessel und eine Bank vor dem Fenster. Die Rezeption hat zwei weitere Sessel. Von den **62 Sitzplätzen** liegen 32 unten und 30 oben.

| Variante | Erdgeschoss | 1. OG | Einrichtung |
| --- | --- | --- | --- |
| [Koje](motel/insel20.png) | 01, 10 | 11, 20 | Doppelbett und [Küchenzeile](motel/kueche.png) mit Spüle, zwei Kochplatten, Kühlschrank, Hängeschrank, Kessel und Geschirr. Eine Tasse markiert die Tür. |
| [Düne](motel/duene.png) | 03, 05, 06, 08 | 13, 15, 16, 18 | Doppelbett, Nachttisch, Sitzecke am Fenster |
| [Reede](motel/reede.png) | 02, 04, 07, 09 | 12, 14, 17, 19 | Zwei Einzelbetten quer zur Fassade, gemeinsamer Nachttisch, versetzte Sitzecke |

[Gesamtmodell](motel/modell.png) · [Grundriss mit den zehn Zimmern im EG](motel/grundriss.png) · [Schnitt durch 01 und 02](motel/schnitt.png) · [Sitzprobe im OG](motel/sitzplatz.png)

## Spuren der Gäste

Auf der [Theke](../examples/motel/reception.py) stehen der Blumenkrug, das aufgeschlagene Gästebuch mit Füller und die gedrehte Messingglocke. Der lose Schlüssel gehört zum Schließfachservice. Die 20 Zimmerschlüssel hängen weiter am Brett. Fünf Zimmer erzählen mit wenigen Dingen etwas über ihre Gäste.

| Modell | Ort im Standardhof | Details |
| --- | --- | --- |
| [`motel_fachschluessel`](../examples/motel/locker.py) | Zwischen Gästebuch und Glocke | Messing mit gefräster Nut, angeschlagene Emaille mit Strandläufer und ein türkisfarbener Glasring in zwei Ösen |
| [`motel_inselkarte`](../examples/motel/chart.py) | Rechts der Glocke und auf den Fenstertischen in 05 und 17 | Vier gefaltete Felder mit Querknick, Wasserrand und eigener vereinfachter Küstenlinie vom Oststrand bis zum Nordkap |
| [`motel_brillenetui`](../examples/motel/spectacles.py) | Am Fenster in 08 und neben der Lampe in 11 | Um 31° geöffnetes Kaimetrik-Etui mit Stoffbezug, Kupfernaht und zusammengeklappter Sonnenbrille |
| [`motel_vogelfuehrer`](../examples/motel/guide.py) | Am Fenster in 02 und 11 | „Am Spülsaum“ mit Austernfischer, aufgebogenem Deckel und herausragendem Wellenbrecher-Lesezeichen |

Die beiden [Inselmarken](reklame.md) stammen vom gemeinsamen [Signetbogen](../assets/brands/emblems.png). Die Raumwahl folgt der Zimmernummer, auch bei einer eigenen Möblierung. Die Gegenstände sind frei platzierbare, durchlässige Modelle ohne Interaktion.

## Lokal spielen

Im Projektordner mit [gebautem Client](../README.md#macos-auf-apple-silicon) starten. Die [Demo](../examples/motel/scene.lua) läuft ohne Server auf einer eigenen Küstenstraße mit Stellplätzen, Kutter und Leuchtturm. Der [Starter](../examples/motel/run.py) nutzt eine temporäre Kopie unter `build/motel/` und Symlinks. Getestet auf macOS. Mit `--exe PFAD` lässt sich ein anderer Client wählen.

```sh
python3 examples/motel/run.py
python3 examples/motel/run.py --render
python3 examples/motel/run.py --network
```

**WASD** bewegt die Figur, **Shift** beschleunigt, **Pfeiltasten** oder Ziehen mit der rechten Maustaste ändern den Blick. **C** wechselt die Kamera. **E** bedient Türen, Sitzplätze und Betten, **G** winkt, **Esc** beendet die Demo. Mit `--render` läuft die Figur nach oben und in Zimmer 11. Der Client prüft Kamera und Sitzaktion, lädt alle 93 GLBs und speichert 23 Spielansichten unter `build/motel/screens/`, darunter zwei am echten Inselstandort. Das versteckte Fenster braucht Grafikzugriff.

Mit `--network` läuft ein separater [Test mit zwei Clients](../tests/motel_network.lua) auf `127.0.0.1` ohne Grafikfenster. Beide reisen zum Motel und betreten die übereinanderliegenden Zimmer 04 und 14. Sie prüfen die Türzustände, setzen sich gleichzeitig, legen sich in zwei verschiedene Betten und stehen wieder auf.

## Mit Lua platzieren

```lua
local Objects = require("engine.world.objects")
local motel = require("games.linden.placements.motel")
local objects = Objects.new(48, function() return 0 end)
local lights = motel(objects, {x = -10.5, z = 0, yaw = 0})
```

- Der [Aufruf](../games/linden/placements/motel.lua) setzt 998 Instanzen von 89 Modellen. Der Ursprung liegt im Hof, 4,38 m vor der Schwelle der Rezeption. Bei 0° liegt die Straße in +Z, bei 90° in +X. Lokal X von −11 bis +32 m und Z von −12 bis +12 m eben freihalten. Die Firsthöhe beträgt 9,12 m.
- [Hof und Flügel](../games/linden/placements/motel/courtyard.lua) verwenden dasselbe 5,25 m breite Modul unten und 3,84 m höher. Eine optionale Liste mit 20 Werten aus `koje`, `duene`, `reede` bestimmt die [Einrichtung](../games/linden/placements/motel/rooms.lua) in Nummernfolge. Eine kurze Liste mit ein bis sechs Werten baut weiterhin die eingeschossige 6-m-Reihe mit offen fixierten Türen.
- Vor der Zellenerzeugung aufrufen. Pro Zelle `cell.seats = {}` anlegen und `objects:populate(cell)` aufrufen. Die [Etagenlogik](../games/linden/levels.lua) führt die Figur stufenlos entlang der 22 sichtbaren Stufen. Die [Zimmertüren](../games/linden/placements/motel/doors.lua) verwenden den gemeinsamen Zustand `world.open` und die [Türanimation](../games/linden/doors/motion.lua). Die Demo bindet `scenery.update` und die zurückgegebene Funktion `lights(renderer)` ein. Im Standardhof sortiert der Renderer die 94 Lichtquellen nach Sichtbarkeit.
- Möbel stehen auf dem Boden bei `lift = 0.01`, Badmöbel bei `0.017`. Zum Bodenwert addieren sich 0,54 m für den Koffer, 0,57 m für die Nachttischlampe, 0,90 m für Kessel und Hängeschrank sowie 1,784 m für die Kleiderbügel. Wandteile beziehen sich auf die Montagefläche, Türen auf das linke Band.
- Die Theke steht lokal bei `z = -4.675`. Ihre Ablage liegt 1,08 m über dem Fuß, der [Beistelltisch und der Nachttisch](../examples/motel/tables.py) enden bei 0,557 und 0,57 m. Für lose Dinge zählt die tatsächliche Höhe des Möbels. Bei ebenem Erdgeschoss ergeben sich 1,09, 0,567 und 0,58 m über Gelände. Der Blumenkrug bleibt in der Mitte des Fenstertisches.

## Nachbauen und prüfen

[recipes.py](../examples/motel/recipes.py) ordnet jeder ID ihre Quelle zu. Der [Bau](../examples/motel/build.py) mit Python 3.12, Greenware 0.1.7, NumPy und Pillow schreibt Zwischenmodelle nach `build/motel/source/` und importiert sie gemäß [bauen.md](bauen.md) als `assets/objects/motel_<id>/{model.glb,manifest.lua}`. Ohne IDs entstehen alle 95 Modelle, darunter zwei [englische Drucke](../examples/motel/english.py) für Klint. Jede GLB hat eine eingebettete PNG-Basistextur und drei Detailstufen mit je einer bis drei Materialgruppen. 36 Modelle verwenden zusammen 80 Kollisionsboxen, 59 bleiben durchlässig.

Die elf Modelle des Empfangs und der Tischszenen haben je eine Materialgruppe pro Stufe. Die Inselkarte bleibt matt. Für die anderen zehn Modelle legt der [Atlas](../examples/motel/model.py) Rauheit und Metallanteil auf dieselben UV-Koordinaten wie die Farbe. Die Holzmaserung der Theke, die Drehrillen der Glocke, das Messing des Fachschlüssels und der gewebte Etuistoff erhalten zusätzlich [Normalen und Umgebungsverdeckung](../examples/finish.py). Reine Materialpaletten brauchen nur ein Viertel der Kantenlängen.

Die [UV-Abwicklung](../examples/motel/wrapping.py) folgt am Etui und am runden Tischrand den tatsächlichen Bogenlängen. Vier aneinander anschließende Abschnitte der Thekenplatte teilen sich eine Birkenmaserung mit rund 2 mm pro Texel. Die Leisten des Schlüsselbretts tragen ihre Maserung längs, der Fachschlüssel hat kurze Kratzer auf poliertem Messing.

```sh
python3 examples/motel/build.py --work build/motel-detail --output build/motel-detail/objects
python3 examples/motel/build.py --work build/motel-detail --output build/motel-detail/objects --check
python3 examples/motel/build.py --check
python3 tests/motel_assets.py
luajit tests/motel.lua
./build/roleplaycity test motel
ctest --test-dir build --output-on-failure -R '^(motel|doors|rest|venues|prop_catalog|vehicles|economy)$'
blender --background --factory-startup --python-exit-code 1 --python examples/motel/section.py
blender --background --factory-startup --python-exit-code 1 --python examples/motel/section.py -- --exterior
```

- `--check` vergleicht Modelle und Manifeste bytegenau mit einem Neubau. Andere Schrift- oder Bibliotheksversionen können die Texturbytes verändern. [Blender 4.5](../examples/motel/section.py) liest die GLBs mit denselben [Lua-Platzierungen](../examples/motel/section.lua). Für die Schnitte entfallen obere Etage und hohe Anbauteile.
- Die [Tests](../tests/motel.lua) prüfen [Wege und Kollision](../tests/motel_walk.lua) in allen Zimmern und Duschen, beide Treppen, Geländer, Sitzen, Liegen, Aufstehen, gespeicherte Positionen, fünf Drehwinkel, zwei [getrennte Anlagen und 128 Gäste auf dem Vorplatz](../tests/motel_courtyard.lua) sowie die [Übertragung der Türzustände](../tests/motel_doors.lua).
- Die [GLB-Prüfung](../tests/motel_assets.py) liest die installierten Modelle, prüft Dreiecke, Normalen und Auflagehöhen und tastet die Materialkarten an den UVs der Dreiecke ab. Bei den fünf neu abgewickelten Modellen misst sie außerdem die Texelgröße in der Nahstufe und die Verzerrung in allen Stufen.
- Die [Platzierungsprüfung](../tests/motel_details.lua) ordnet die Dinge anhand der tatsächlichen Möbel und Nummernschilder zu. Selbst auf der sechseckigen Fernstufe müssen alle gedrehten Ecken der Gegenstände auf der Platte bleiben.
- Die Manifeste aller 998 Instanzen im Standardhof ergeben zusammen 941.346, 216.748 und 53.630 Dreiecke für LOD0, LOD1 und LOD2. Dabei wird der ganze Hof je einmal in einer einzigen Detailstufe gezählt. Die tatsächliche Sichtauswahl und die Zeichenaufrufe pro Ansicht misst die Demo mit `--render`.

**Grenzen.** Schrank, Küchengeräte und Schlüssel sind Ausstattung ohne Inventar, Kochfunktion oder Buchungssystem. Die Fenster sind zwischen den Sprossen durchsichtig und halten die Figur auf. Die Etagen trennen Sprache und Sitzbelegung. Zimmer derselben Etage haben keine eigene Sprachisolierung.
