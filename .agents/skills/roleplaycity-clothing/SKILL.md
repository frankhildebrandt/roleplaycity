---
name: roleplaycity-clothing
description: Bearbeite die Clothing Engine von RoleplayCity. Für neue Schnitte und Kollektionen, Passform, durchstoßende Haut und Gürtel, geschlossene Ärmel oder Hosenbeine, zu steifen Stoff, Falten, Säume und deren Bewegung im Stand, beim Laufen oder Sitzen. Auch für transparente Stoffe, sichtbare Wäsche am Bund und abstehendes Haar.
---

# Kleidung in RoleplayCity

Arbeite im Projektstamm. Prüfe zuerst `git status --short`. Stimmen Spiel und Arbeitskopie überein? Suche den angezeigten Namen unter `games/linden/character` und ordne ihm die gespeicherte Nummer zu. Erhalte bestehende Nummern. Bei mehreren Arbeitskopien mit verschiedenen Kollektionen vergleiche die Kataloge und die GLBs. Lass eine fremde laufende Laborsitzung und deren lokale Änderungen bestehen.

## Schnitt finden und nachstellen

```sh
python3 -B .agents/skills/roleplaycity-clothing/scripts/probe.py top16 bottom60 openCoat31 dress25 costume11
cmake --build build --parallel 4 --target roleplaycity
build/roleplaycity check3d cloth 16 60
build/roleplaycity check3d cloth 16 60 fit
```

Die Probe erwartet exakte Mesh-Namen und liest beide Körper direkt aus den GLBs. Für `coat 31` heißt das Mesh `openCoat31`. Bei `costume 11` prüfe `costume11` und `costumeAccent11` gemeinsam. Klassische Hemden heißen `upper4` und liegen mit ihrer Haut `trim4` in `male.glb` und `female.glb`. Streetwear trägt eigene Namen wie `dressMandarin`, sie stehen im Katalog unter `games/linden/character`. Mit `--assets pfad/zum/characters` prüfst du eine isolierte Ausgabe. Die maximale Länge in mm beschreibt den gebackenen Bewegungsvektor. Die Verformung hängt von der Pose ab. Ein festes Bündchen kann ohne `_DRAPE` korrekt sein. UV0-Rockmarker enthalten negative Hüft- und Kniehöhen. Ein Kleid kann sie durchgehend tragen. Die Wirkung setzt unterhalb der Hüfte ein.

Die Grafikprobe benötigt den lokalen Grafiktreiber. Ersetze `16 60` durch Oberteil- und Hosennummer oder durch `coat 31`, `dress 25` oder `costume 11`. Prüfe beide Tafeln `build/stoff-*-1.png` und `-2.png`, mit `fit` zusätzlich `-1-fit.png` und `-2-fit.png`. Sichere die Vorher-Bilder unter einem eigenen Namen. Achte auf Unteransicht, Profil, Winken, Sprint und Sitz. Der Modus `cloth pixels` prüft das Abbremsen separat. Prüfe auch das Verhältnis von enger und weiter Figur.

Für Bewegung nutze Filmstreifen. `build/roleplaycity check3d cloth reel coat=31,top=20,bottom=26` simuliert mit 60 Hz Anlaufen und Bremsen, Drehen, Winken und Setzen. Die Schlüssel stammen aus `Look.limits`. Die Tafeln heißen `build/stofffilm-*-1.png` und `-2.png`. Ein Fehler zeigt sich oft nur in einem Zwischenbild.

## Ursache trennen

- **Abschlussfläche oder fehlendes Gliedmaß**. Prüfe die Randringe im Generator. Nähe nur den dünnen Umschlag und den kurzen Besatz an die Stoffkante. Lasse die Haut hinter die freie Kante reichen. Erhalte gemeinsame Nähte an engen Einfassungen. Kontrolliere Gewichte, Morphs, gleiche Diagonalen und die Bindung beider Lagen.
- **Steifer oder schwebender Stoff**. Prüfe zuerst Schnittweite, Höhe und Falten im Stand. `scripts/characters/layers_drape.py` leitet den Spielraum aus dem Abstand zum Körper ab. Hänge Besatz und Futter über `shell.bindings` an den gleichen Rand. Prüfe `scripts/characters/gltf.py`, `native/graphics/skin_mesh.cpp`, `shaders/person.vs` und `shaders/drape.glsl`, wenn Daten fehlen.
- **Durchstoßen in einer Pose**. Vergleiche Grundstoff, Haut, Besatz und Bund einzeln. Prüfe den Übergang der Hüftgewichte an der Taille und die Handfreiheit in `games/linden/character/motion.lua`. Für Röcke, Schöße und Kleider prüfe `shaders/skirt.glsl`. Freie Ärmel dürfen am selben Kleid hängen. Jeder Punkt soll genau einen Bewegungsweg haben. Der Verschluss einer Jacke hat eigene Daten in `detail.xyz`, der Nachlauf liegt in `fabricMotion`. Eine geschlossene Jacke schwingt an Ärmeln und Saum also weiter. Haut und Stoff einer Öffnung brauchen dieselben Gewichte, am Armloch wie am Hosenbund. Kopple zweiteilige Kostümschöße über `Costumes.tails`, damit beide Farben auf dieselbe Pose und Absatzhöhe reagieren.
- **Nachschwingen**. Prüfe `games/linden/avatar.lua` und `games/linden/character/skirt_motion.lua`. Verwende dieselbe Pose für Schatten und Hauptbild. Enge Röcke und Kleider bekommen dort einen `flex`-Wert unter 1. Bei allen anderen Schnitten steckt das Gewicht des Stoffs schon als Dicke im gebackenen `_DRAPE`. Vergleiche bei Laufzeitänderungen `build/roleplaycity check3d cloth 16 60 crowd` mit identischen Eingaben vor und nach der Änderung.
- **Transparenter oder offener Stoff**. Die Haut darunter muss demselben Ausschnitt und derselben Form folgen wie der Stoff. Prüfe `games/linden/character/sheer.lua` und `games/linden/character/openwork.lua`.
- **Fehlende Wäsche oder Kante an der Hüfte**. Bund, Haut und Wäsche brauchen dieselbe Form, siehe `native/graphics/waist_fit.hpp`. Der Slip bleibt über dem Bund sichtbar, auch bei blickdichtem Stoff.
- **Lose Striche auf dem Stoff**. Suche im Generator nach Zierteilen, die keine Naht und keinen Verschluss bilden. Prüfe auch den Rücken.

## Lagen zusammen prüfen

Ein Fehler an einem Teil betrifft oft alle Schnitte mit derselben Hilfsfunktion. Prüfe beide Körper von vorn, von der Seite und von hinten mit:

- Rock, Hose und Shorts
- langem und bauchfreiem Oberteil
- blickdichtem und transparentem Stoff, mit und ohne Wäsche

`build/roleplaycity check3d clipping check` vergleicht 300 feste Outfits mit den bekannten Stellen. Neue Stellen meldet es nur als Hinweis, der Lauf bleibt grün. Lies deshalb die Ausgabe. `check3d sheer`, `check3d lining` und `check3d underwear` zeigen Stoffe, Futter und Wäsche. `check3d waist_layers check` prüft Slips unter Oberteil, Rock und Korsage. `test outfit_layers` prüft die Lagen ohne Grafik.

## Haar

Offenes Haar liegt am Kopf an, glatt etwa 5 bis 12 mm über der Haut, Locken bis 20 mm. Hebt der Generator es weiter an, wirkt es wie eine Haube. Locken brauchen genug Stützpunkte pro Windung, sonst werden sie eckig. Die Generatoren liegen in `scripts/characters/salon`. Prüfe nach einer Änderung alle Frisuren auf beiden Körpern mit `build/roleplaycity test hair_rest` und `build/roleplaycity check3d styles`.

## Gezielt bauen

Die Quelldaten und die Einrichtung stehen in `assets/characters/README.md`. Nutze `py=build/characters/venv/bin/python` und rufe `"$py" -B scripts/characters/<Generator>` auf. Prüfe bei geteilten Hilfsfunktionen alle importierenden Pakete. Mit `--output build/stoffprobe` lassen sich die meisten Pakete getrennt backen. Die Engine lädt aus `assets/characters`. Erneuere beide GLBs und starte die Probe mit frischem Prozess.

| Paket | Generator | Test in tests/ |
| --- | --- | --- |
| tops, tops-mode | `tops/build.py --library tops` oder `--library tops-mode` | tops_fit.py, tops_mode_fit.py |
| tops-night, tops-shift, tops-hansekontor | `tops/night.py`, `tops/shift.py`, `hansekontor/build.py` | tops_night_fit.py, shift_fit.py, herrenkontor_fit.py |
| bottoms, bottoms-extra, bottoms-night | `bottoms/build.py`, optional `--extra-only`, bzw. `bottoms/night.py` | bottoms_fit.py, bottoms_night_fit.py |
| coats, coats-open | `coats/build.py`, für offene Jacken `--open-only` oder `--pack` laut Hilfe | coats_fit.py, coat_front_fit.py |
| dresses, nightlife, costumes | jeweils `<Paket>/build.py` | dresses.py, nightlife.py, costumes_fit.py |
| separates, layers | `separates/build.py`, `layers.py --meshes-only` | separates_fit.py, wardrobe_assets.py |
| male, female mit klassischen Hemden | `garments.py` | wardrobe_assets.py, sleeve_skin_fit.py |
| klint-* und *-klint* | `klint_<tops, bottoms, dresses, outer, extras, underwear, swim>/build.py` | klint_outer_fit.py, belts_fit.py, armwear_fit.py, `check.py` oder `verify.py` neben dem Generator |
| street-* | `street/<bandeau, college, mandarin …>.py` | street_*.py |

## Neue Schnitte speichern

Hänge neue Schnitte immer hinten an den Katalog an. Die Nummer steht in gespeicherten Profilen. Jeder Kleiderkatalog darf bis 1024 wachsen. Der große Vorrat liegt auf der letzten Seite in `games/linden/character/details.lua` unter `spare`. Ältere Seiten bleiben lesbar und behalten ihre Breiten.

## Absichern

Führe die passenden Python-Tests mit `"$py" -B tests/<Datei>` aus. Bei Shaderänderungen erzeuge die eingecheckten Ausgaben mit `python3 scripts/shaders/compile.py --report build/shader-layout.txt` und prüfe sie mit `python3 scripts/shaders/compile.py --check`.

```sh
build/roleplaycity check3d cloth pixels
build/roleplaycity check3d drape
ctest --test-dir build -R '^(tops|bottoms|coats|coat_closure|skirts|dresses|costumes|wardrobe_fit)$' --output-on-failure
git diff --check
```

Grenze Bildfehler in derselben Pose ein. Verfolge auffällige Pixel bis zur Stofflage, bevor du Toleranzen änderst. Berichte über beide Körper, benutzte Schnitte, Bilder, Grenzen und den tatsächlich geprüften Spielstand. Details stehen in `docs/stoffe.md` und `docs/roecke.md`.
