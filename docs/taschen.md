# Taschen an der Figur und am Boden

Die Dateien unter [games/linden/gear](../games/linden/gear) zeichnen getragene, gehaltene und abgelegte Taschen. Sie lesen nur den Zustand einer Figur. Kaufen, Packen, Ablegen und Speichern gehören nicht dazu.

## Aufruf

[gear/init.lua](../games/linden/gear/init.lua) trägt in `state.gear = {back = id, hip = id, left = id, right = id}` ein, was eine Figur an den vier Plätzen trägt. Leere Plätze fehlen. Steckt im getragenen Holster eine Pistole, die gerade niemand in der Hand hält, steht in `state.holstered` `"pistol"`. Andere Spieler erfahren damit nur, was sie sehen können. Der übrige Inhalt von Holster und Taschen bleibt beim Server. Die Maße und Preise der Taschen stehen in [luggage.lua](../games/linden/economy/luggage.lua), ihre Modelle und Griffe in [bags.lua](../games/linden/gear/bags.lua).

Gespeicherte Profile nennen jeden Artikel und jede Tasche nach ihrem Platz in [goods.lua](../games/linden/economy/goods.lua). Neue Artikel und neue Taschen kommen deshalb immer ganz ans Ende dieser Datei. [published.lua](../tests/economy/published.lua) hält die vergebenen Plätze fest.

[appearance.lua](../games/linden/gear/appearance.lua) hat zwei Funktionen:

```lua
Appearance.wear(renderer, pose, motion, look, state, distance)
Appearance.lying(renderer, spot, height, distance)
```

- `wear` läuft in `Avatar:draw`. Nennt `state.holstered` die Pistole, steckt sie im Holster.
- `lying` ruft [belongings.lua](../games/linden/ground/belongings.lua) für jede Tasche am Boden auf. `spot` ist `{id, x, z, yaw, floor}` und bleibt dieselbe Tabelle, solange die Tasche liegt, denn an ihr hängt die berechnete Lage. `height(x, z)` liefert den gezeichneten Boden derselben Etage.

## Was wann zu sehen ist

| Lage | Rücken | Hüfte | Hände |
| --- | --- | --- | --- |
| Stehen, Gehen, Laufen, Treppe | ja | ja | ja |
| Sitzen | nein | ja | nur kleine Artikel, keine Taschen, kein Schläger und kein Brecheisen |
| Tanzen | ja | ja | ja |
| Tanz an der Stange | ja | ja | nein, bis die Figur wieder am Boden steht |
| Telefon | ja | ja | links |
| Tablet, Kiste tragen | ja | ja | nein |
| Waffe in der Hand | ja | ja | links, beim Zielen und Zuschlagen keine |
| Taucherflasche an Land | nein | ja | ja |
| Auto, Leiter, Klettern, Bett, Sturz, Schwimmen | nein | nein | nein |

Ausgeblendete Dinge bleiben im Zustand. [slots.lua](../games/linden/gear/slots.lua) enthält diese Regeln.

## Sitz und Bewegung

- Die Gurte des Rucksacks und der Gürtel des Holsters sind Teile der Figur. Sie legen sich wie das [Geschirr von Thornbuckle](thornbuckle.md) über Haut, Hemd oder Jacke. [straps.lua](../games/linden/gear/straps.lua) misst dabei Rücken und Hüfte aus und setzt Rucksack und Holster darauf. Das Holster hängt gerade herunter und liegt mit der Schlaufe am fertigen Gürtel an.
- Das Auflegen der Gurte dauert 30 bis 40 Millisekunden und hielte das Bild an. Im laufenden Spiel rechnet es deshalb ein eigener Faden ([strap_job.hpp](../native/graphics/strap_job.hpp)), und [fitting.lua](../games/linden/character/fitting.lua) verteilt die übrige Anprobe in Schritten von 2 Millisekunden auf mehrere Bilder. So lange behält die Figur ihr altes Aussehen. Wer neu ins Bild kommt, erscheint sofort und trägt Rucksack und Holster einige Bilder später. Beim Laden und in Vorschauen passiert weiter alles auf einmal.
- Jeder Arm hält für sich. Mit Last hängt er fast gestreckt und schwingt schwächer. Flaschen, Becher und Burger hält die Figur dicht vor dem Bauch, der Oberarm hängt dabei an der Seite. Halten beide Hände etwas, öffnen sich die Unterarme. Pizzakartons liegen weiter vorn auf der Handfläche. Die Vorbilder stehen in den [Gangreferenzen](gangreferenzen.md#tragen). Wer sich im Sitzen anlehnt oder vorbeugt, hält Becher und Karton trotzdem waagerecht und hebt sie über die Knie.
- Ein gedämpftes Pendel lässt Taschen nachschwingen. An weiten Röcken lehnen sie außen an. Beim Tanzen weicht der Arm dem Knie aus, damit kein Bein in den Koffer tritt.
- Auf Treppen beugt sich der Arm und hebt große Taschen über die Stufen. Koffer und Aktentasche neigen sich dabei mit der Steigung, Tüten hängen senkrecht.
- Auf dem Boden richtet sich eine Tasche nach 25 Höhenpunkten unter ihr. Auf einer Treppe rückt sie auf die nächste Stufe und dreht sich quer, wenn sie sonst nicht darauf passt. An anderen Stellen kippen schmale Taschen ab rund 12 Grad Gefälle auf die Seite.

## Modelle bauen

Die Modelle entstehen mit Greenware, der Koffer ist der vorhandene `motel_koffer`. Neue Artikel bekommen einen Eintrag in [goods.lua](../games/linden/gear/goods.lua). Ohne Eintrag hält die Figur ein schlichtes Päckchen. Die Gurte brauchen die [MakeHuman-Dateien](../assets/characters/README.md).

```sh
python examples/taschen/build.py                  # alle Modelle
python examples/taschen/build.py tasche_imbiss    # ein Modell
python examples/taschen/build.py --check          # Abgleich mit assets/objects
python -B scripts/characters/gear/build.py        # Gurte beider Körper
```

## Ansehen und messen

```sh
./build/roleplaycity test gear
./build/roleplaycity test gear_poses
./build/roleplaycity check3d dances 29 back=pack left=suitcase right=coffee
./build/roleplaycity check3d taschen bild 11 0.9 "1 back=pack left=suitcase right=coffee;2 dress=5 hair=8 back=pack right=shopping" "0.2 1.6 3.14"
./build/roleplaycity check3d taschen gang 11 0.9 "1 back=pack left=suitcase;2 right=shopping" "1.57" film1.4
./build/roleplaycity check3d taschenwelt bilder
./build/roleplaycity check3d taschenwelt zeit
./build/roleplaycity check3d taschenorte
./build/roleplaycity check3d taschensitz
./build/roleplaycity check3d taschenkosten
```

Die Bilder landen unter `build/`. `gear_poses` prüft Taschen und Artikel in Sitzhaltungen, beim Tanzen, an der Stange und in der Übertragung. `taschenorte` legt alle Taschen über das echte Inventar auf Gehweg, Gras, Straße und Treppe ab. `zeit` vergleicht in einem Lauf dieselbe Szene ohne Taschen, mit 48 beladenen Figuren und mit 140 zusätzlichen Taschen am Boden. `taschensitz` prüft, ob das Holster am Gürtel anliegt. `taschenkosten` misst das längste Bild beim Anlegen und prüft, dass die verteilte Anprobe dasselbe Ergebnis liefert wie die sofortige.
