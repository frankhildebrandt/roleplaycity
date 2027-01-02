# Cabrios in Lindenholm

Der **Sielbrand** ist ein flacher Zweisitzer mit kurzer runder Nase, hohen
Kotflügeln und breiter Hüfte. Hinter der Tür sitzt ein dunkler Lufteinlass,
hinter den Schalensitzen stehen zwei Überrollbügel. Der **Strandhafer** ist ein
gestreckter Viersitzer mit langer Haube, zwei Paar Rundleuchten in einer dunklen
Maske, hellem Scheibenrahmen und cremefarbenem Verdeck. Die Rückbank ist nur
gezeichnet, im Spiel sitzen in beiden Wagen zwei Personen. Der Sielbrand trägt
das Zeichen von Sielwerk, der Strandhafer das der Reetwerft, siehe
[Autohersteller](reklame.md#autohersteller).

Beide kommen aus dem [Karosseriebau](karosserie.md). Ihre Formen stehen in
[sielbrand.lua](../games/linden/vehicles/coachwork/models/sielbrand.lua) und
[strandhafer.lua](../games/linden/vehicles/coachwork/models/strandhafer.lua),
Radstand, Sitze und Farben in
[convertibles](../games/linden/vehicles/convertibles/init.lua).

## Das Verdeck

Mit dem Feld `soft` bekommt ein Modell ein Verdeck statt eines festen Dachs. Die
Dateien liegen unter [coachwork/open](../games/linden/vehicles/coachwork/open/init.lua):

| Datei | Aufgabe |
| --- | --- |
| `soft.lua` | Die Maße des geschlossenen Verdecks über derselben Karosserie |
| `frame.lua` | Scheibenrahmen mit Querholm und Dichtung |
| `tub.lua`, `hoops.lua` | Offener Innenraum, Verdeckkasten und Überrollbügel |
| `shell.lua` | Stoff mit Spriegelnähten, Heckscheibe und Seitenscheiben |
| `cover.lua` | Lackierter Deckel über dem Kasten |
| `pieces.lua`, `fold.lua` | Schnitt an den Gelenken und Bewegung der Teile |

`spec.roof(renderer, cache, car, pitch, roll, level, t, paint, accent)` bekommt
den linearen Fortschritt einer dreisekündigen Bewegung. Bei `t = 0` ist das
Verdeck zu. Zuerst fahren die Seitenscheiben herunter und der hintere Bügel hebt
sich. Darunter öffnet der Deckel. Der hintere Teil kippt in den Kasten, der
mittlere bleibt waagerecht darauf liegen und der vordere klappt darüber. Dann
schließt der Deckel. Bei `t = 1` wird nur noch er gezeichnet. Für den Rückweg
läuft derselbe Wert abwärts. Eine Seitenscheibe fährt auch herunter, bevor ihre
Tür öffnet.

Der Cache gilt je Modell, Farbkombination und Detailstufe. Nur der erste Aufruf
erzeugt die Teile, danach ändern sich allein Ort und Drehung.

| Modell | Länge × Breite mit Spiegeln | Höhe geschlossen | Platz nach oben beim Öffnen, ab Boden |
| --- | --- | --- | --- |
| Sielbrand | 4,12 × 2,14 m | 1,53 m | 2,02 m |
| Strandhafer | 4,48 × 2,12 m | 1,61 m | 2,40 m |

Die Höhen gelten auf ebener Straße. Die Kollisionshöhe `height` beschreibt
den geschlossenen Wagen. Dachaufbauten können den Schwenkweg versperren.

| Dreiecke für Karosserie und Verdeck | Nah | Mittel und Schatten | Fern |
| --- | ---: | ---: | ---: |
| Sielbrand | 17 902 | 2 248 | 248 |
| Strandhafer | 19 500 | 2 494 | 248 |

## Prüfen

`luajit tests/convertibles.lua` prüft Höhe und Breite des geschlossenen Verdecks,
ob es gefaltet unter den Deckel passt, die Gelenke auf geneigtem Untergrund, die
Schrittweite je Bild und die Seitenscheiben. `luajit tests/coachwork.lua` prüft
die Haut samt geschlossenem Verdeck, den Platz der Räder, Lampen, Kennzeichen und
die Sicht.

Der [Grafiktest](../tests/convertibles_graphics.lua) läuft mit dem
`check3d`-Eintrag `convertibles` im unsichtbaren Fenster. Die Aufrufe
`./build/roleplaycity check3d convertibles 0`, `check3d convertibles 1`
und `check3d convertibles 2` zeigen die drei Stufen. Die Bilder unter `build/`
zeigen unter anderem Cockpit, Dachbewegung, Seitenlicht und die Silhouette aus
der Entfernung.
