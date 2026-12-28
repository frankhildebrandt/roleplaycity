# Kopfbedeckungen auf Lindenholm

Beide Figuren können jeden der 16 Schnitte tragen. Die Farbe stammt aus der
[Stoffpalette](../games/linden/character/fabrics.lua). Am Strohhut färbst du
Band, Schleife und Einfassung, am Blütenkranz die großen Blüten und am
Papierboot den Rumpf. Messing, Glas und Stroh behalten ihre Materialfarben.

| ID | Schnitt | Erkennungsmerkmal |
|---:|---|---|
| 2 | Südwester | Vorne aufgestellt, hinten als Regenschutz bis zum Nacken gezogen |
| 3 | Schiffermütze | Hoher Mützendeckel, dunkler Schirm und goldene Kordel |
| 4 | Fischerhut | Abfallende Baumwollkrempe mit Steppnähten und seitlichen Ösen |
| 5 | Sonnenstrohhut | Breite, gewellte Krempe mit Schleife am Hutband |
| 6 | Baskenmütze | Seitlich fallender Filz mit kleinem Stiel |
| 7 | Schiebermütze | Flache, nach vorne gezogene Krone mit Druckknopf |
| 8 | Westernhut | Seitlich hochgerollte Krempe und genietetes Lederband |
| 9 | Radmütze | Kurzer, aufgeklappter Schirm und Streifen über dem Scheitel |
| 10 | Bommelmütze | Gerippter Strick, Zickzackborte und Wollbommel |
| 11 | Blütenkranz | Offener Scheitel zwischen Blättern und zweifarbigen Blüten |
| 12 | Leuchtturmhut | Gestreifter Turm mit Bullauge, Galerie und Laterne |
| 13 | Glockenhut | Einseitig abgesenkte Krempe mit seitlicher Spange |
| 14 | Kreissäge | Steifer Strohhut mit flachem Boden und gerader Krempe |
| 15 | Fliegermütze | Gefütterte Ohrenklappen und hochgeschobene Fliegerbrille |
| 16 | Dreispitz | Drei aufgeschlagene Seiten mit goldener Borte und Feder |
| 17 | Papierboot | Gefalteter Bug, spitzes Heck und heller Mittelaufbau |

## Auswahl und Passform

Der [Katalog](../games/linden/character/accessories/headwear.lua) ordnet
jedem Schnitt seine gespeicherte ID zu. Bei `look.headwear = 1` („Standard“)
oder fehlendem Feld entscheidet wie bisher `look.hat` zwischen keiner
Kopfbedeckung, Cap, Mütze und Hut. Die IDs 2 bis 17 haben Vorrang vor
`look.hat` und verwenden `look.hatColor` von 1 bis 16. Die alten Modelle
behalten ihre Farben.

[Hats](../games/linden/character/accessories/hats.lua) passt das Modell an
Körper, Kopfprofil, Kopfform und die zurückgelegten Haare an. Ein rasierter
Kopf bekommt eine engere Passform. Die Geometrie hängt am Kopfgelenk und
folgt der Figur beim Drehen und Nicken. Gleiche Kombinationen teilen sich
ein Modell. Ab zwölf Metern entfallen feine Details wie Ösen und Nieten.
Das Papierboot behält in beiden Stufen seine 74 Dreiecke.

## Prüfung

```sh
luajit tests/headwear.lua
luajit tests/accessories.lua
./build/roleplaycity check3d headwear
```

Der [Lua-Test](../tests/headwear.lua) prüft Maße, Brillenfreiheit an den
Schläfen und am Rahmen, Farben, Modellwechsel und die alte Hutauswahl.
Der [Grafiktest](../tests/headwear_graphics.lua) braucht eine grafische
Sitzung. Er öffnet ein unsichtbares Fenster und schreibt pro Figur drei
Tafeln nach `build/headwear-<Körper>-<Ansicht>.png`. Ansicht 1 zeigt alle
Schnitte schräg von vorne, Ansicht 2 rasierte Köpfe mit Brille im Profil
und Ansicht 3 die Rückseiten in allen 16 Stofffarben.
