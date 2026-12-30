# Corvane

Corvane ist das Wäschehaus in 25 Chain Street. Vorn liegen und hängen BHs,
Slips, Bodys und Nachtwäsche. Hinter dem Durchgang beginnt der Lingerie-Salon
mit vier Kabinen. Die [Einrichtung](../games/linden/klint/community/lingerie.lua)
zeigt auf ihren Figuren echte Schnitte aus dem Sortiment. Jede Serie besteht aus drei Dateien
mit demselben Namen:

| Datei | Inhalt |
| --- | --- |
| `games/linden/character/corvane/<serie>.lua` | Artikel mit Schnittnummer, Namen, Kategorie, Anlass, Farbe, Muster und Preis |
| `scripts/characters/corvane/<serie>.py` | Schnittmuster |
| `assets/characters/corvane-<serie>-<1…5>-<rig>.glb` | gebackene Teile, gleichmäßig auf fünf Pakete verteilt |

## Artikel

```lua
{113, "Modellname", "BHs", "Alltag", color = 26, print = 1, price = 2900, opening = 0.081},
```

Die Farbe und das Muster gehören fest zum Artikel. Der Preis steht in Cent.
Die Schnittnummern laufen lückenlos weiter und bleiben nach der
Veröffentlichung unverändert, denn sie stecken in gespeicherten Figuren und
in den Artikelnummern. `opening` nennt den Abstand zwischen Schulter und
Ausschnitt in Metern, sobald die Vorderseite tiefer als 60 mm schließt.
`"cups"` steht für geteilte Körbchen, die sich jeder Seite einzeln anpassen.
`hem` nennt den Saum langer Beine in Millimetern am größeren Körper. Danach
richten sich Strumpfkanten und der Bildausschnitt im Editor.

`midriff = true` kennzeichnet bauchfreie Oberteile. Sie bringen für jeden
Hosenbund eine passende Haut mit. `cloth` nennt das Material aus
[`materials.lua`](../games/linden/character/materials.lua), aus dem ein
Schnitt ab Werk genäht ist, etwa 14 für feines Netz oder 22 für Lack.

Eine Kategorie fasst höchstens 40 Artikel. Lege für mehr eine neue an.

## Crop-Tops

Die zehn Crop-Tops der Serie `crops` belegen die Schnittnummern 270 bis 279.
Die Nummern 250 bis 269 bleiben den beiden ersten Serien vorbehalten.
Bei Nadelöhr kostet die Maßanfertigung jedes Corvane-Modells das Dreifache
des Ladenpreises. Ein geänderter Bereich kostet insgesamt 15 € zusätzlich,
auch wenn sich dort Stoff, Blickdichte und Futter ändern.

## Underboob

Die 20 Tops und 13 BHs stehen in der Kategorie und Kollektion „Underboob“.
Die Serie `underboob` belegt Tops 250–254 und BHs 388–392. Die Serie
`cutouts` ergänzt Tops 255–269 und BHs 393–400, darunter einen Leiter-Tank,
ein weites Sweatshirt, einen Ring-Neckholder und ein Bandeau.

Die Teile lassen sich einzeln wählen. Ein längerer BH bleibt
unter dem Saum eines kurzen Tops sichtbar. Bei der Anprobe zeigt BH 17
den Schnitt des Tops allein. Ohne Top folgt der stilisierte Torso in dieser
Einstellung beiden Seiten unabhängig.

Beide Lagen nutzen `opening = "cups"`, damit auch die Haut unter dem Saum
der linken und rechten Brustform folgt. Die Front der Tops lässt Platz für
Schalen-BHs. Das orange Kurzshirt hat einen frei beweglichen Saum.

```sh
build/characters/venv/bin/python -B scripts/characters/corvane/build.py underboob
build/characters/venv/bin/python -B scripts/characters/corvane/build.py cutouts
build/characters/venv/bin/python -B tests/corvane_assets.py underboob cutouts
build/roleplaycity check3d underboob
build/roleplaycity check3d corvane underboob top 250 254 2 0.25 bra=17,bottom=2
build/roleplaycity check3d corvane underboob bra 388 392 2 0.25 bottom=2
```

## Strumpfhalter

`suspenders = true` kennzeichnet Unterteile mit Clips. Trägt die Figur dazu
lange Strümpfe mit einem der Bündchen „Mit Haltern“ oder „Spitze mit Haltern“,
rückt [`Stockings.held`](../games/linden/character/stockings.lua) den Saum an
die Clips und lässt die aufgemalten Halter weg. Der Strumpf bleibt derselbe
Artikel. Backe die Mitte der Clips 11 mm unter 0,747 m, am kleineren Körper
mal 0,903.

## Neckholder

Träger im Nacken enden immer in einer gebundenen Schleife mit zwei losen
Enden. [`ties.py`](../scripts/characters/underwear/ties.py) führt sie zum
Nacken und bindet sie.

## Crop-Tops

Die Serie `crops` umfasst zehn Schnitte. Die Brust bleibt bei allen bedeckt:
Der Saum schließt unter ihr ab, offene Fronten sind mit Stoff hinterlegt. Ein
Saum oberhalb von 300 mm ist an der Haut vernäht und rutscht auch mit
erhobenen Armen nicht hoch. Beim Mesh-Neckholder sind die Körbchen ein eigenes
Teil `topCups258`, angemeldet mit `cups = true`. Stoffwahl und Blickdichte ändern nur das Netz darum herum.
`corvane_crops.py` misst diese Regeln auf 63 Figuren.

## Plätze

- BHs, Bustiers und Hemdchen belegen `bra`, Slips und Shorts `briefs`.
- Bodys und Korsagen aus `bodies` und `corsages` belegen ebenfalls `bra`. Sie
  bringen ihr Unterteil mit und ersetzen den Slip. Unter einer Hose zeigt
  `corvane-waist` den Stoff bis in den Bund.
- Nachthemden und Negligés belegen `dress`.
- Crop-Tops belegen `top`.
- Schlafanzüge bestehen aus `top` und `bottom`, Morgenmäntel aus `coat`.

## Backen

```sh
P=build/characters/venv/bin/python
$P -B scripts/characters/corvane/build.py bras --pack 1 --jobs 2
$P -B scripts/characters/corvane/waist.py
```

Ein Modul nennt in `SLOTS` seine Nummern und backt in `bake(room, slot, index)`
einen Schnitt. [`sewing.py`](../scripts/characters/corvane/sewing.py) macht
aus einem gezeichneten Oberteil, Unterteil oder Body fertige Netze mit Haut,
Einfassung und losem Besatz. Kleider näht
[`gown.make`](../scripts/characters/klint_dresses/gown.py).

Die Schaufensterfiguren stehen als Tabelle in
[`mannequins.py`](../scripts/characters/corvane/mannequins.py):

```sh
cd scripts/characters && ../../build/characters/venv/bin/python -B -m corvane.mannequins alltag
```

[`quantize.py`](../scripts/characters/quantize.py) speichert Körperformen,
Gewichte und Hautkoordinaten mit 16 Bit. Das spart rund ein Drittel der
Dateigröße. Die Abweichung liegt unter 0,02 mm.

## Prüfen

```sh
$P -B tests/corvane_assets.py bras
$P -B tests/corvane_gowns.py nightgowns
$P -B tests/corvane_lounge.py
$P -B tests/corvane_crops.py
$P -B tests/torso_fit.py corvane-bras-1
build/roleplaycity check3d corvane bras bra 113 120 2
```

`corvane_assets.py` verlangt geschlossene Nähte, saubere Flächen auf 63
Figuren und deutlich verschiedene Umrisse. `check3d corvane` speichert einen
Kontaktbogen unter `build/`.
