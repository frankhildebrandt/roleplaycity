# Hosen

Beide erwachsenen Grundkörper haben dieselben 23 neuen Schnitte. Jeder lässt sich mit den
16 Farben und 16 Drucken des [Stoffkatalogs](../games/linden/character/fabrics.lua) kombinieren.
Platz 1 heißt „Standardhose“ und erhält die bisherige Wahl des Outfits.

| Nr. | Schnitt | Erkennbares Detail |
| --- | --- | --- |
| 2 | Sprintshorts | Hochgezogener Seitenbogen mit schmaler Einfassung |
| 3 | Trailshorts | Längerer Rücken, Zugkordel und schräge Beintasche |
| 4 | Laufshorts · Doppellage | Kurze Außenbahn über anliegendem Innenbein |
| 5 | Laufleggings | Geschwungene Seitenteile und schräge Knienaht |
| 6 | Capri-Leggings | Breiter Abschluss an der Wade, Kontraststreifen unter dem Knie |
| 7 | Radlerhose | Hoher Bund und breite Beinabschlüsse über dem Knie |
| 8 | Basketballshorts | Tiefer Schritt, Seitenkeil und doppelte Einfassung |
| 9 | Aufwärmhose | Gerade Beine mit seitlichen Druckknopfleisten |
| 10 | Trainingshose | Schmaler Verlauf, doppelte Seitenlinie und enges Bündchen |
| 11 | Jogginghose | Weiche Falten, lange Kordel und geraffte Knöchel |
| 12 | Baggy-Jeans | Tiefer Bund, weites Bein, Gesäßtaschen und Gliederkette |
| 13 | Skate-Bermudas | Knieumspielender Umschlag und seitlicher Gurt mit Schnalle |
| 14 | Cargohose | Je zwei aufgesetzte Taschen mit Klappen pro Bein |
| 15 | Parachute-Hose | Ballonbeine, lange Gurte und geraffter Saum |
| 16 | Bandana-Shorts | Seitliches Dreieckstuch mit Randstreifen und Ring |
| 17 | Shorts über Leggings | Weite Taschenbahn über schmalem, langem Bein |
| 18 | Montagehose | Gerippte Kniepolster, Hammer in Schlaufe und Gliedermaßstab |
| 19 | Malerbermudas | Verstärkte Vorderseiten, Pinsel und Farbrolle |
| 20 | Zunfthose | Doppelter Latzverschluss, Kniebesatz und Maßstabtasche |
| 21 | Drapierte Hose | Einseitige gefütterte Wickelbahn mit Ring und schrägen Falten |
| 22 | Schlaghose | Enges Knie und nach unten auffächernde Kontrasteinsätze |
| 23 | Pluderhose | Tiefer Schritt, hohe Bündchen und zwei Bögen an einer Ringschließe |
| 24 | Fächer-Culotte | Weite Wadenlänge mit seitlichen Faltenfächern |

## Einbindung

[`Bottoms.fit(look, add, parts, targets, animated, lowerSkin)`](../games/linden/character/bottoms.lua)
liest `bottom`, `bottomColor` und `bottomPrint`. Die Garderobe entscheidet über die Sichtbarkeit.
Kleid, Kostüm und Uniform haben Vorrang. Bei einem neuen Schnitt entfallen die alte Hose,
die Grundshorts und deren Beinmodell. Ein zusammenhängendes Outfit wird dafür am Bund getrennt.
Bei Platz 1 und unbekannten Nummern fügt der Aufruf nichts hinzu.

Für den Bund gibt es kein zusätzliches Argument. Wenn `jacket == 1` und `(coat or 1) == 1`,
gilt bei `top > 1` das gemeinsame Rückenprofil aus
[`back_ease`](../scripts/characters/underwear/finish.py) mit bis zu 23 mm Zugabe. Dasselbe gilt
bei Standardoberteil, `outfit == 8` und sichtbarem BH (`bra > 1`). Hier liefert
`Underwear.fit(..., true, false)` das Taillenteil. Bei den übrigen Oberteilen reicht der
eingezogene Bund unter das offene Sakko. `Bottoms.fit` setzt `backEase` und `underShirt`
vorübergehend für die Hose und stellt beide Werte danach wieder her.

Die Schnitte 2, 3, 4, 6, 7, 8, 13, 16, 19 und 24 geben das angefügte Beinsegment
`bottomLegsN` zurück. Es nutzt die Hautfarbe der Figur und die Karte von `lowerSkin()` samt
Tätowierungen. Die Garderobe reicht es an `Stockings.fit` weiter. Bei den 13 langen Hosen
bleibt der Rückgabewert `nil` und die Füße werden mit `covered = true` angepasst.

## Herstellung und Prüfung

Der [Generator](../scripts/characters/bottoms/build.py) nutzt die lokalen
[CC0-Quelldaten der Figuren](../assets/characters/README.md) und die gemeinsamen Schnittwerkzeuge
für Unterwäsche und Kleider. Alle Hosen sind blickdicht. Die Taschen, Falten, Glieder und Werkzeuge
folgen über die Gewichte dem Skelett der Figur. Sie haben keine eigene Physiksimulation.

Pro Schnitt enthält `bottomN` ein Stoffmesh mit Oberfläche 15. `TEXCOORD_0` speichert Umfang
und Höhe, `TEXCOORD_1.x` markiert Grundstoff (0), Kontrastband (1), Naht (2) und Beschläge (4).
Der gemeinsame Stoffshader projiziert das Druckmuster in der Ruhepose.

```sh
build/characters/venv/bin/python -B scripts/characters/bottoms/build.py
luajit tests/bottoms.lua
build/characters/venv/bin/python -B tests/bottoms_fit.py
./build-public/roleplaycity check3d bottoms
```

Die beiden Ausgaben heißen `assets/characters/bottoms-male.glb` und
`assets/characters/bottoms-female.glb`. Mit `--output` lässt sich ein Prüfverzeichnis wählen.
Der Geometrietest prüft 63 Körperformen pro Grundkörper, die UV-Masken, die Dreiecksrichtung,
die Anschlüsse am Fuß und den Bund mit neun Standardoberteilen, allen Tops und der BH-Taille.
Für die Sitzprobe beugt er beide Oberschenkel um 82 Grad und prüft das Sakko und die BH-Taille.
Der [versteckte Grafiktest](../tests/bottoms_graphics.lua) schreibt zwölf Tafeln nach
`build/bottoms-*.png`. Die Übersichten zeigen die Schnitte von links nach rechts ab Platz 1.
Zwei Nahansichten zeigen Verschlüsse, Werkzeuge und Falten.
