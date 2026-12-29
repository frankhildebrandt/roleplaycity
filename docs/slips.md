# Slips, Tangas und Stringtangas

Im Kleiderladen unter **Slips** stehen **Tangas** und **Stringtangas**
nebeneinander. Die Kacheln beider Gruppen zeigen die Rückseite, der Spiegel
öffnet mit der Vorderseite. In der Nahansicht bleibt der Bund auch unter
einem langen Shirt sichtbar. „Ganzkörper“ zeigt wieder das vollständige
Outfit. Bei der Anprobe ändert sich nur die Vorschau.

| ID | Schnitt | Form und Verarbeitung |
| --- | --- | --- |
| 22 | Tanga · Hüftband | Tiefer, leicht gerundeter Bund mit paralleler Steppnaht |
| 23 | Tanga · V-Bund | Hochgezogene Seiten und ein spitz zulaufendes Rückenteil |
| 24 | Tanga · Spitze | Breite Spitzenborte am Bund und schmale Borte am Bein |
| 25 | Tanga · Fächer | Zwei seitlich auseinanderlaufende Flachbänder |
| 26 | Stringtanga · T-Steg | Gleichmäßig schmaler Rückensteg unter einem geraden Querband |
| 27 | Stringtanga · Y-Steg | Zwei nach oben laufende Bänder mit tiefem Treffpunkt hinten |
| 28 | Stringtanga · Passe | Kleine dreieckige Rückenpasse unter einem Spitzenbund |
| 29 | Stringtanga · Doppelband | Zwei parallel umlaufende schmale Bänder |
| 30 | Muschelslip | Tiefe Hüfte, breites Rückenteil und bogenförmiger Spitzenabschluss |
| 31 | Wickelslip | Seitlich versetzte Spitze mit diagonal verlaufender Blende |
| 32 | Paspelslip · Taille | Hoher Bund, gebogene Seiteneinsätze und schmale Paspeln |

## Schnitt und Material

Den Unterschied zwischen Rückendreieck und schmalem Steg beschreiben
[Calida](https://blog.calida.com/de/string-tanga-unterschied/) und
[Triumph](https://de.triumph.com/slips/string-tanga). Die Nähhinweise
von [Made for Mermaids](https://www.madeformermaids.com/aphroditehacks/)
zeigen die verschiedenen Bundabschlüsse. [Sinclair Patterns](https://uk.sinclairpatterns.com/products/kiki-underwear-briefs-knickers-undies-pdf-sewing-pattern)
beschreibt die Verarbeitung eines geschlossenen Zwickels und Varianten
für die Beinausschnitte. Diese Quellen dienten nur der Recherche zu Schnitt
und Verarbeitung. Konturen, Maße, Nähte und Namen sind eigene Entwürfe.

Die [Schnitte](../scripts/characters/underwear/tangas.py) verwenden dieselbe
lokale [CC0-Schneiderform](../assets/characters/README.md) und dieselben
Gelenke wie die [Grundkollektion](waesche.md). Das Vorderteil geht durchgehend
in den Zwickel über. Die vier Stringstege sind an der schmalen Stelle auf
der Grundform etwa 10 bis 14 mm breit. Die Stoffkanten sind bis zu 0,65 mm
dick. Flachgummi, Naht und Spitze teilen sich mit dem Hauptstoff eine
blickdichte Oberfläche. Der umgelegte Rand schließt an denselben Punkten,
Gelenkgewichten und Formzielen wie die angrenzende Haut.

Damit große Schritte den Gummibund nicht verziehen, folgt er der Taille.
Unter langen Shirts und Unterhemden sitzt er enger am Körper. Unter der
Goth-Korsage weicht das Vorderteil nur an der Spitze zurück. Bei der hinten
länger geschnittenen Knotenbluse entfällt die zusätzliche Rückenweite der
Wäsche. Ihr offener Saum braucht an den Seiten etwas Platz.

## Nachbauen und prüfen

Die [Namen](../games/linden/character/briefs.lua) belegen die vorhandenen
`briefs`-Plätze 22–32. Die beiden Bibliotheken `underwear-briefs-*.glb`
enthalten pro Schnitt den Stoff, die Taille und die Beine. Die übrigen
Schnitte bleiben in ihren eigenen Bibliotheken.

```sh
build/characters/venv/bin/python -B scripts/characters/underwear/build_briefs.py
build/characters/venv/bin/python -B tests/briefs_assets.py
build/characters/venv/bin/python -B tests/underwear_assets.py
build/characters/venv/bin/python -B tests/underwear_waist.py
build/roleplaycity test underwear
build/roleplaycity check3d briefs
build/roleplaycity check3d briefs shop
build/roleplaycity check3d briefs layers
```

Der Geometrietest arbeitet direkt auf den ausgelieferten GLBs. Er prüft
63 Kombinationen aus Gewicht und Fitness, die Passformen für Shirts und
separate Oberteile, die Anschlüsse und die tatsächlichen Stoffkonturen.
Die Bildtafeln unter `build/briefs-*.png` zeigen beide Figuren und als
Vergleich den bestehenden Schnitt 15. Der Schichttest prüft die Zeichenliste
und wechselt die Farbe unter zwölf verschiedenen Kleidungsstücken im Sprint
und im Sitzen. Die sichtbaren Kontrollbilder müssen auf den Farbwechsel
reagieren. Ein zweiter Vergleich ermittelt über dem Klassikslip die sichtbare
Stofffläche von acht Oberteilen und einem Unterhemd. Beim Umfärben der neuen
Slips darf sich innerhalb dieser Fläche kein Pixel verändern. Die 1.056
Vergleiche erfassen beide Figuren im Sprint, beim Sitzen und beim Gehen.
