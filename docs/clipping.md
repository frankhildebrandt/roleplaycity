# Clipping suchen

`check3d clipping` würfelt Outfit, Figur und Haltung und sucht Stellen, an denen eine innere Lage durch eine äußere
sticht. Dafür braucht kein Kleidungsstück eigene Sollwerte. Die Lagen haben eine feste Reihenfolge: Haut, Wäsche,
Shirt, Kleid und Hose, zuletzt Jacke oder Mantel.

```sh
./build/roleplaycity check3d clipping            # 20 Sekunden lang neue Outfits
./build/roleplaycity check3d clipping 60 4000    # 60 Sekunden ab Startwert 4000
./build/roleplaycity check3d clipping show 4012  # ein Outfit wiederholen
./build/roleplaycity check3d clipping known 60   # ein festes Outfit aus der bekannten Liste zeigen
./build/roleplaycity check3d clipping check      # 300 feste Outfits gegen die bekannten Stellen
./build/roleplaycity check3d clipping record     # die bekannten Stellen neu aufnehmen
```

Die Suche speichert die 20 größten Stellen als Bildtafel unter `build/clipping-<Startwert>.png`. Der Ring markiert die
Stelle. Jede Lage trägt eine eigene Farbe: Shirt und Kleid rot, Unterhemd hellblau, Hose grün, Jacke dunkelblau.

## Was als Fehler zählt

[`findCrossings`](../native/graphics/clipping.cpp) betrachtet die Figur aus acht Richtungen. Eine Stelle zählt, wenn

- eine innere Lage höchstens 12 mm vor der äußeren sichtbar ist und sich beide am Rand der Stelle berühren,
- beide Lagen am selben oder am benachbarten Knochen hängen, damit eine Hand auf dem Oberschenkel liegen darf,
- die Stelle an einer Seite mindestens 1 cm breit und insgesamt mindestens 1 cm² groß ist.

Der Kragen eines klassischen Hemds liegt absichtlich auf dem Revers und zählt nicht. Andere Kragen und der Bund der
klassischen Jeans können einen Fehlalarm auslösen. Schau dir deshalb das Bild an, bevor du einen Schnitt änderst.

## Bekannte Stellen

[`known.lua`](../tests/clipping/known.lua) enthält die Stellen, die es bei der Aufnahme schon gab. `check` weist auf neue
Stellen ab 2 cm² hin und legt ihr Bild unter `build/clipping-new.png` ab. Die Hinweise sind zum Nacharbeiten gedacht und
lassen die Prüfung nicht fehlschlagen. Behobene Stellen meldet `check` ebenfalls, danach kürzt `record` die Liste. Die
Datei hält auch die Größe des Katalogs fest. Neue Kleidungsstücke verändern die festen Outfits deshalb nicht und kommen
erst mit der nächsten Aufnahme dazu.

Die CI führt `check` bei jedem Push auf `main` und `checks/lindenholm` auf dem Mac aus, wenn dort ein Metal-Gerät
vorhanden ist. Neue Stellen erscheinen als Warnung am Lauf, das Bild liegt dort als Artefakt `clipping`.

## Was die Suche nicht sieht

Freie Rockbahnen und [bewegliche Säume](stoffe.md#freie-säume-und-stofffall) formt erst der Vertex-Shader. Die Suche
überspringt sie. Jacken prüft sie nur offen. Schuhe, Gürtel, Harness, Stulpen, Kopfbedeckungen und Haare gehören nicht
dazu.
