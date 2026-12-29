# Kopfbedeckungen auf Lindenholm

Beide Figuren können jeden der 28 färbbaren Schnitte tragen. Die Farbe stammt aus der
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
| 18 | Baseballcap | Geschlossene Krone aus sechs Bahnen, gebogener Schirm und bezogener Knopf |
| 19 | Dad Cap | Flache, weiche Krone mit zwei gestickten Wellen und verstellbarem Band |
| 20 | Snapback | Hohe Stirn, breiter, fast flacher Schirm und Druckverschluss |
| 21 | Trucker-Cap | Verstärkte Kontrastfront und Rautenmuster auf den vier hinteren Bahnen |
| 22 | Sportcap | Langer Schirm mit heller Einfassung und zwei geschwungenen Streifen |
| 23 | Fünf-Panel-Cap | Breite Stirnbahn mit gebogener Quernaht und kurzem Schirm |
| 24 | Cordcap | Gerippte Krone und leicht gewölbter Schirm mit zwei Steppnähten |
| 25 | Cap rückwärts | Schirm im Nacken, halbrunde Öffnung und Verschluss über der Stirn |
| 26 | Dockermütze | Enger Sitz über den Ohren, doppelter Umschlag und genietete Lederlasche |
| 27 | Feldkappe | Flacher Deckel, seitliche Ösen und kurzer gebogener Schirm |
| 28 | Langbeanie | Weicher, nach hinten gefalteter Rippstrick mit breitem Bund |
| 29 | Porkpie | Eingedrückte Krone, schmale hochgebogene Krempe und Schleife am Hutband |

Die [Rollenmode](rollenmode-masken.md) zeigt die vier Alltagsschnitte zusammen mit Masken und Brillen.

## Auswahl und Passform

Der [Katalog](../games/linden/character/accessories/headwear.lua) ordnet
jedem Schnitt seine gespeicherte ID zu. Bei `look.headwear = 1` („Standard“)
oder fehlendem Feld entscheidet wie bisher `look.hat` zwischen keiner
Kopfbedeckung, Cap, Mütze und Hut. Die IDs 2 bis 29 haben Vorrang vor
`look.hat` und verwenden `look.hatColor` von 1 bis 128. Die alten Modelle
behalten ihre Farben.

[Hats](../games/linden/character/accessories/hats.lua) passt das Modell an
Körper, Kopfprofil, Kopfform und die zurückgelegten Haare an. Ein rasierter
Kopf bekommt eine engere Passform. Die Geometrie hängt am Kopfgelenk und
folgt der Figur beim Drehen und Nicken. Bei einer Katalogbrille (`look.eyewear > 1`)
kippt der Hut je nach Schnitt leicht nach hinten, damit der Schirm über
der Fassung bleibt. Beim Brillenwechsel bleibt dasselbe Modell im Einsatz.

Die [Hutprofile](../games/linden/character/accessories/hat_loft.lua)
bekommen in der Nähe zusätzliche Punkte entlang der Rundungen. Bei den
[Baseballcaps](../games/linden/character/accessories/hat_baseball.lua)
teilen sich Bahnen und Nähte dieselben Kanten. Die
[Schirme](../games/linden/character/accessories/hat_bill.lua) haben eine
gewölbte Oberseite, eine Unterseite und eine abgerundete Einfassung.
Vor dem Hochladen glättet `Geometry:smooth(44)` die Beleuchtung an
gemeinsamen Kanten derselben Farbe. Ab zwölf Metern entfallen feine
Details wie Ösen und Steppnähte. Das Papierboot behält seine scharfen
Falten und in beiden Stufen seine 74 Dreiecke.

## Prüfung

```sh
luajit tests/headwear.lua
luajit tests/accessories.lua
./build/roleplaycity check3d headwear
```

Der [Lua-Test](../tests/headwear.lua) prüft Maße, Schirmrichtung und
Wölbung, Brillenfreiheit an Schläfen und Rahmen, alle Farben, Modellwechsel
und die alte Hutauswahl.
Der [Grafiktest](../tests/headwear_graphics.lua) braucht eine grafische
Sitzung. Er öffnet ein unsichtbares Fenster und schreibt die folgenden
Ansichten in `build/`.

| Dateien | Inhalt |
|---|---|
| `headwear-<Körper>-<Ansicht>.png` | IDs 2 bis 17 schräg von vorne, im Profil mit Brille und von hinten |
| `caps-<Körper>-<Ansicht>.png` | IDs 18 bis 25 von vorne, im Profil mit hoher Fassung, schräg mit klassischer Brille und von hinten |
| `hats-<Ansicht>.png` | Die drei ursprünglichen Modelle auf beiden Figuren von vorne und im Profil mit hoher Fassung |
| `alltag-<Ansicht>.png` | IDs 26 bis 29 auf beiden Figuren von schräg vorne, im Profil und von hinten |
