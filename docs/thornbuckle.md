# Thornbuckle

Thornbuckle in 15 Chain Street verkauft 30 Harnesse, Mieder, Halsbänder und
Schulterstücke. Die [Einrichtung](../games/linden/klint/community/leather.lua)
zeigt vier davon auf Büsten. Die Kollektion hat drei Serien mit je zehn
Schnitten: klassisches Leder (2 bis 11), Gothic (12 bis 21) und Clubwear
(22 bis 31).

Ein Harness ist eine eigene Lage über Shirt, Kleid oder BH. Unter offenen
Jacken bleibt er sichtbar. Geschlossene Mäntel verdecken ihn. Ohne Oberteil
trägt die Figur keinen. Modell, Material, Riemen und Metall belegen die Felder
`harness`, `harnessFinish`, `harnessColor` und `harnessMetal`.

## Artikel

[`harness_cuts.lua`](../games/linden/character/harness_cuts.lua) nennt für
jeden Schnitt Namen, Kategorie, Anlass, Preis in Cent, Material und Farben.
Die Schnittnummern stecken in gespeicherten Figuren und bleiben nach der
Veröffentlichung unverändert. Kategorien sind Harness, Mieder, Schulter,
Halsband und Kette.

## Sitz auf der Kleidung

1. [`Harness.outline`](../games/linden/character/harness.lua) passt die Riemen
   der nackten Figur an. Dabei wirken alle Regler für Körper und Brust.
2. [`Cinch`](../native/graphics/cinch.hpp) rafft Stoff und Haut unter Gurten,
   die mindestens 70 % des Rumpfs umschließen. Daneben weitet sich der Stoff
   wieder. Einzelne Riemen raffen nichts.
3. [`StrapBed`](../native/graphics/strap_bed.hpp) hebt das Leder über alle
   Lagen darunter. Ringe, Schnallen und Kettenglieder behalten ihre Form.
   Unter einer Jacke liegen Schleifen flach am Rücken.

## Neue Schnitte

```sh
P=build/characters/venv/bin/python
$P scripts/characters/harness/build.py --series gothic --rig female
cd scripts/characters && ../../$P -m harness.mannequins regen
```

Ein Schnitt ist eine Funktion in `leather.py`, `gothic*.py` oder `club*.py`.
Sie zeichnet mit [`kit.py`](../scripts/characters/harness/kit.py) Riemen und
Flächen in Millimetern auf den Körper und setzt Beschläge aus
[`fittings.py`](../scripts/characters/harness/fittings.py) darauf. Jeder
Beschlag erhält eine eigene Nummer ab 10 in der ersten Texturkoordinate. Bleib
unter 13.500 Punkten.

Zeige einen Schnitt über mehreren Oberteilen und Körpern:

```sh
build/roleplaycity check3d harness probe 12 2 1.2 "1 top=5;2 dress=5;1 build=9 outfit=4" "0.4 3.5"
```

Das Bild landet in `build/probe.png`. Prüfe enge, weite und offene Kleidung,
die schwerste Figur und mit `sit` am Ende auch das Sitzen.

Gestalte die Teile als Mode. Riemen rahmen weder einzelne Brüste noch den
Schritt, und die Büsten im Laden tragen Kleidung oder sind neutrale Formen.
