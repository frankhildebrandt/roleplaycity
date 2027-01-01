# Taschen an der Figur und am Boden

Die Dateien unter [games/linden/gear](../games/linden/gear) zeichnen getragene, gehaltene und abgelegte Taschen. Sie lesen nur den Zustand einer Figur. Kaufen, Packen, Ablegen und Speichern gehören nicht dazu.

## Aufruf

Der Zustand einer Figur enthält `gear = {back = id, hip = id, left = id, right = id}`. Leere Plätze fehlen.

| Kennung | Gegenstand | Platz |
| --- | --- | --- |
| `pack` | Rucksack | `back` |
| `holster` | Waffenholster | `hip` |
| `suitcase`, `briefcase`, `sports`, `shopping`, `food` | Koffer, Aktentasche, Sporttasche, Einkaufstüte, Lebensmitteltüte | `left` oder `right` |
| Artikel aus [goods.lua](../games/linden/economy/goods.lua) | Flasche, Becher, Burger und so weiter | `left` oder `right` |

[appearance.lua](../games/linden/gear/appearance.lua) hat zwei Funktionen:

```lua
Appearance.worn(renderer, avatar, state, distance, weapon)
Appearance.dropped(renderer, item, height, distance)
```

- `worn` läuft schon in `Avatar:draw`. Es liest `player.state.gear` und für das Holster `player.state.holstered`. Nur bei `"pistol"` steckt eine Waffe darin.
- `dropped` zeichnet `item = {id, x, y, z, yaw}`. `height(x, z)` liefert den Boden derselben Etage, etwa aus `Levels.view(world, floor)`. Gib in jedem Bild dieselbe Tabelle weiter, solange die Tasche liegt. An ihr hängt die berechnete Lage.

## Was wann zu sehen ist

| Lage | Rücken | Hüfte | Hände |
| --- | --- | --- | --- |
| Stehen, Gehen, Laufen, Treppe | ja | ja | ja |
| Sitzen | nein | ja | nur kleine Artikel, keine Taschen |
| Telefon | ja | ja | links |
| Tablet, Kiste tragen | ja | ja | nein |
| Waffe in der Hand | ja | ja | links, beim Zielen und Zuschlagen keine |
| Taucherflasche an Land | nein | ja | ja |
| Auto, Leiter, Klettern, Bett, Sturz, Schwimmen | nein | nein | nein |

Ausgeblendete Dinge bleiben im Zustand. [slots.lua](../games/linden/gear/slots.lua) enthält diese Regeln.

## Sitz und Bewegung

- Die Gurte des Rucksacks und der Gürtel des Holsters sind Teile der Figur. Sie legen sich wie das [Geschirr von Thornbuckle](thornbuckle.md) über Haut, Hemd oder Jacke. [straps.lua](../games/linden/gear/straps.lua) misst dabei Rücken und Hüfte aus und setzt Rucksack und Holster darauf.
- Jeder Arm hält für sich. Mit Last hängt er fast gestreckt und schwingt schwächer. Flaschen und Becher umschließt die Hand vor dem Bauch, Burger und Kartons liegen auf der Handfläche. Die Vorbilder stehen in den [Gangreferenzen](gangreferenzen.md#tragen).
- Ein gedämpftes Pendel lässt Taschen nachschwingen. An weiten Röcken lehnen sie außen an.
- Auf Treppen beugt sich der Arm und hebt große Taschen über die Stufen. Koffer und Aktentasche neigen sich dabei mit der Steigung, Tüten hängen senkrecht.
- Auf dem Boden richtet sich eine Tasche nach 25 Höhenpunkten unter ihr. Ab rund 12 Grad Gefälle kippen schmale Taschen auf die Seite.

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
./build/roleplaycity check3d taschen bild 11 0.9 "1 back=pack left=suitcase right=coffee;2 dress=5 hair=8 back=pack right=shopping" "0.2 1.6 3.14"
./build/roleplaycity check3d taschen gang 11 0.9 "1 back=pack left=suitcase;2 right=shopping" "1.57" film1.4
./build/roleplaycity check3d taschenwelt bilder
./build/roleplaycity check3d taschenwelt zeit
```

Die Bilder landen unter `build/`. `zeit` vergleicht in einem Lauf dieselbe Szene ohne Taschen, mit 48 beladenen Figuren und mit 140 zusätzlichen Taschen am Boden.

