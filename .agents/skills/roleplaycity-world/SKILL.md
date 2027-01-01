---
name: roleplaycity-world
description: Baue oder korrigiere die Spielwelt von RoleplayCity. Für Gebäude, Fassaden, Innenräume, Treppen, Türen, Aufzüge, Möbel, Straßen, Materialien und Lampen sowie bei Flackern, offenen Ecken, Clipping, Kamera in der Wand, Durchlaufen von Wänden oder zu hellen Räumen.
---

# Weltbau in RoleplayCity

Die Liste nennt Fehler, die beim Bauen immer wieder aufgetreten sind. Geh sie vor dem Bauen durch und prüfe danach jeden passenden Punkt.

## Vor dem Bauen

- Bestimme Zweck, Zielgruppe und Gäste des Orts. Ein Hotel braucht eine Lobby, ein Club Bühne, Theke und Kabinen. Eine Dachterrasse braucht Gehbelag und Sitzplätze, kein Ziegeldach als Boden.
- Nimm vorhandene Bausteine. Für Wohnhäuser steht der Aufbau in `docs/klint-wohnen.md`, für Firmen und Schilder in `docs/reklame.md`, für Modelle in `docs/bauen.md`.
- Übernimm Signet, Möbel und Farben nur, wenn sie zu diesem Betrieb gehören.

## Flächen und Ecken

- Zwei sichtbare Flächen liegen nie in derselben Ebene. Innenwände beginnen mindestens 5 mm hinter der Fassade. Das gilt auch für Gitter, Fensterbänke, Bodenbeläge und Schilder.
- Jeder Eckstoß ist geschlossen. Ein Bauteil füllt die Ecke, das andere endet daran. Prüfe Brüstungen, Pfeiler, Gesimse und Innenecken von beiden Seiten.
- Träger, Rohre und Geländer enden an einem Bauteil, nicht in der Luft.
- Flache Teile aus Stein oder Putz bekommen durch den Kanteneffekt ausgebrochene Ränder. Sieh dünne Teile und geschützte Stellen aus der Nähe an. Die Regeln stehen in `docs/grafik.md` unter „Bestoßene Kanten“.
- Geneigte Dächer brauchen Rinne und Fallrohr.

## Räume, Kamera und Wege

- Die Kamera folgt knapp 3,5 m hinter der Figur. In engen Räumen wechselt sie in den Kopf. Plane Wohn- und Schlafräume mindestens 4,2 m breit und Hausflure 2,2 m. In Wohnhäusern setzt `spacious=true` diese Maße.
- Wände brauchen Kollision über ihre ganze sichtbare Höhe, auch neben der Treppe und auf oberen Etagen. Prüfe Figur und Kamera auf jeder Etage.
- Geh jede Treppe hinauf und hinunter. Figur und Kamera steigen gleichmäßig, der nächste Lauf darüber zählt nicht als Boden.
- Öffne jede Tür von beiden Seiten, auch wenn die Figur im Schwenkbereich steht. Vor und hinter der Tür bleibt der Weg frei.
- Möbel stehen auf dem Boden und schneiden weder Wand noch Nachbarn. Setz dich auf jede Art von Sitz und prüfe Knie, Hände und Rücken.
- Alles ist begehbar: jeder Raum, jede Terrasse, jeder Gang zwischen den Möbeln, auch Sauna, Carport und Pool. Zwischen zwei Möbeln bleiben mindestens 75 cm.
- Jeder Sitzplatz ist nutzbar, auch der mittlere auf dem Sofa, der im Whirlpool und auf dem WC. Neue Sitzmöbel brauchen Sitzpunkte (`shape.seats`).
- Jeder Bettplatz und jede Liege ist nutzbar, ein Doppelbett von beiden Seiten. Neue Liegemöbel brauchen einen Eintrag in `games/linden/rest/beds.lua`. In Wohnhäusern vergibt `rest=true` am Haus die Bettnummern, derzeit nur für eines. Reichen sie nicht, sag das, statt Betten zur Kulisse zu machen.
- Eine Tür in Reichweite hat beim Drücken von E Vorrang. Stell Sitze und Betten so, dass ein freier Standplatz neben ihnen außerhalb ihres Bereichs liegt.
- Prüfe das mit `tests/usable`: Der Test geht den Ort ab, setzt sich überall hin, legt sich überall hin und steht wieder auf. Leg für jeden neuen Ort eine Suite an, Vorlage ist `tests/klint_homes/estate.lua`.
- Ein begehbares Haus zeigt hinter seinen Fenstern nie Zufallsräume. Glashäuser zeichnen ihre echten Räume ab 85 m (`homes/interior.lua`), weiter weg leuchtet nur schlichtes Glas. Gemalte Scheiben fragen `homes/pictures.lua` und zeigen die Zimmerart, die wirklich dahinter liegt. Zufällige Räume (`window_rooms.lua`) bleiben Häusern vorbehalten, die niemand betreten kann.
- Der Wechsel zwischen Nah- und Fernansicht darf nicht auffallen. Vergleiche Bilder kurz vor und kurz nach der Grenze, bei Tag und bei Nacht.
- Eine Änderung an Grundriss oder Maßstab verschiebt alles darin. Prüfe danach Möbel, Stützen, Lampen, Türen und Kollision neu.

## Straßen und Grundstücke

- Zwischen zwei parallelen Straßen muss ein Haus Platz haben. Liegen sie zu dicht, ändere den Straßenplan. Pflaster auf der Lücke behebt nichts.
- Führe Kurven als Bögen mit genug Stützpunkten. Sieh Bord, Rinne und Markierung im Bogen und an Einmündungen an.
- Nach einer Änderung am Straßenplan prüfe Adressen, Zufahrten, reservierte Grundstücke und die Gestaltung der betroffenen Häuser.
- Geparkte Autos sind fahrbar. Für Klint stehen sie in `games/linden/klint/parked.lua`. Nur erkennbare Wracks bleiben Kulisse.

## Material

- Gib jeder Fläche ein Material aus `games/linden/scenery/materials.lua`, nicht nur eine Farbe. Der Name muss zum Bauteil passen, `roof` ist Dachziegel.
- Prüfe Maße in Metern. Ein Dielenbrett ist etwa 20 cm breit, nicht 89.
- Fugen und Kanten brauchen echte Tiefe oder Relief. Aufgemalte Linien wirken aus der Nähe flach.
- Vergleiche die Schärfe benachbarter Flächen aus 1 m Abstand und suche Wiederholungen aus 20 m. Ein Muster darf nicht wie Mosaik aussehen.
- Korn und Rauheit sind oft gewollt. Glätte sie nicht, um einen anderen Fehler zu verdecken.

## Licht

- Eine helle Lampe leuchtet erst, wenn ihr Modul sie über `lights(renderer)` anmeldet. Radius und Grenzen stehen in `docs/grafik.md` unter „Lampen“.
- Innenräume sollen zur Nutzung passen. Ein Club im Rotlicht bleibt dunkel, auch mittags. Vergleiche Innenraum und Straße im selben Bild.
- Prüfe mittags, in der Dämmerung und nachts. Lass vor dem Bild einige Sekunden Spielzeit laufen, damit sich Belichtung, Schatten und Himmelslicht anpassen.

## Fehler beheben

1. Stell die gemeldete Ansicht nach. Benenne die Ursache, bevor du etwas änderst. Passt die Meldung zu mehreren Ursachen, prüfe alle oder frag nach.
2. Flackern, Springen und Ruckeln zeigen sich erst in Bewegung. Ein Standbild reicht dort nicht.
3. Such denselben Fehler in allen Häusern, Straßen oder Modellen, die denselben Baustein nutzen.
4. Behebe ihn im gemeinsamen Baustein. Ergänze einen Test, der alle Fälle durchgeht und vor der Korrektur fehlschlägt.
5. Sieh das Ergebnis im Labor aus mehreren Richtungen an, innen und außen. Nutze dafür `roleplaycity-lab`.

## Prüfen

`./build/roleplaycity test <suite>` startet eine Suite, `tests/run.lua` nennt alle.

| Änderung | Suite |
| --- | --- |
| Innenwand hinter der Fassade | `klint_homes.skin` |
| Innenecken, Hauspfeiler und Haustürlicht | `klint_homes.corners`, `klint_entrances` |
| Raumbreiten | `klint_homes.spacious` |
| Wände an Treppen, Gang und Kamera auf Stufen | `klint_homes.flanks`, `stairs_walk`, `glide` |
| Türen | `doors`, `klint_homes.yielding`, `klint_homes.living` |
| Einrichtung und Wege in Wohnungen | `klint_homes.fitted`, `klint_homes.walk_slate`, `klint_homes.walk_ashbank`, `klint_homes.walk_mills`, `klint_homes.walk_uptown` |
| Jeder Weg, Sitz und Bettplatz eines Orts | eigene Suite mit `tests/usable`, Beispiel `klint_homes.estate` |
| Zimmerart hinter gemalten Fenstern | `klint_homes.pictures`, `klint_windows` |
| Dachrinnen und Fallrohre | `klint_homes.gutters`, `klint_downpipes` |
| Straßenabstand, Adressen, Clubs, Hotels, Kollision | `klint` |
| Bestand und Dreiecke | `klint_homes.stock`, `klint_detail_budget` |
| Material und Licht | `materials`, `street_lights`, `night` |

`klint_homes.skin` und `klint_homes.corners` prüfen nur Wohnhäuser. Bei Läden, Clubs und Brücken such gleiche Ebenen und offene Ecken selbst. `check3d flicker` und `check3d materials` rendern Bilder und brauchen den Grafiktreiber.

Führe vor der Übergabe alle Suiten aus, die der geänderte Baustein berührt. Lies den Rückgabewert des Tests selbst. In einer Pipeline mit `tail` oder `grep` geht er ohne `set -o pipefail` verloren. Läuft ein Test nur unter Last ins Zeitlimit, wiederhole ihn einzeln und melde das.
