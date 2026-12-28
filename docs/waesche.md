# Wäsche für erwachsene Figuren

Die beiden Grundformen teilen sich die Schnittnummern. Die 15 Stoffoberteile
und die stilisierte Studioform passen jeweils zu allen 12 Unterteilen.
Gewicht und Fitness bleiben unabhängig einstellbar. Die erste Position
behält die bisherige Grundschicht mit ihren eigenen Farben.

| ID | Oberteil | Unterteil |
| --- | --- | --- |
| 1 | Grundschicht | Grundschicht |
| 2 | Bustier | Boxer |
| 3 | Sport-BH | Shorts |
| 4 | Bralette | Hipster |
| 5 | Bügel-BH | Klassikslip |
| 6 | Longline | Hoher Beinausschnitt |
| 7 | Bandeau | Taillenslip |
| 8 | Racerback | String-Optik |
| 9 | Trägerhemd | Radler |
| 10 | Wickel-BH | Spitzenslip |
| 11 | Neckholder | Retroshorts |
| 12 | Balconette | V-Bund |
| 13 | Sporttop | Laufshorts |
| 14 | Studiocover | – |
| 15 | Plunge | – |
| 16 | Herzform | – |
| 17 | Frei · Stilisiert | – |

Für den Alltag lassen sich etwa Bustier und Hipster kombinieren. Unter
Businesskleidung passen ein schlichtes Trägerhemd und ein Taillenslip zusammen.
Der Racerback hat einen schmalen Rückensteg, die Radler breite Beinabschlüsse.
Bralette, Longline, Balconette und Spitzenslip tragen Spitzenborten. Bei der
String-Optik laufen Kontrastbänder über einen vollständig geschlossenen Slip.
Auch die Spitze bleibt blickdicht.

## Ausschnitte und Vorbilder

Die Auswahl reicht vom hoch geschlossenen Sporttop über den runden Ausschnitt
des Bustiers und die breite, fast gerade Balconette bis zum tiefen V des
Plunge. Für die eigenen Schnitte dienten freigestellte Produktansichten als
Orientierung. Schnittmuster und Bilder der Hersteller sind im Spiel nicht enthalten.

- Die breiten Träger und die abgerundete Einfassung des
  [Freya Dynamic](https://www.freyalingerie.com/en-row/products/dynamic-jet-soft-cup-crop-top-sports-bra-ac4014jet)
  zeigen die zurückhaltende Sportform.
- Beim [Freya Tailored High Apex](https://www.freyalingerie.com/en-row/products/tailored-black-high-apex-bra-aa401121blk)
  führt die Einfassung vom tiefen Steg zu den Trägern. Beim Plunge verläuft
  sie über blickdichtem Stoff. Das Unterbrustband steigt zur Mitte leicht an.
- Die zwei Bögen des [Freya Deco Strapless](https://www.freyalingerie.com/row/en/lingerie/bras/moulded-bras/deco-u-w-moulded-strapless-bra/p/aa4233blk/)
  zeigen die trägerlose Linienführung. Die Herzform ergänzt eine Spitzenkante.
- Die gerundeten, selbsthaftenden Flächen des
  [NuBra Seamless](https://nubra.com/products/seamless) waren das Vorbild für
  die freien Seiten des Studiocovers. Ein breiter Stoffsteg verbindet die
  beiden Seiten ohne Verschluss.

## Tätowierstudio

Das selbsthaftende Studiocover (`bra = 14`) bedeckt die Vorderseite. Es hat
keine Träger, Schleife oder Rückenbänder. Schultern, Rücken, Flanken und Bauch
bleiben frei. Mit Hipster, Klassikslip oder hohem Beinausschnitt
(`briefs = 4`, `5` oder `6`) sind bei freien Füßen alle 48 Tattoo-Anker auf
beiden Grundformen sichtbar. Für den Studiobesuch eignet sich besonders der
Klassikslip. Die bisherigen Texturgrenzen gelten auch hier, sodass große
oder stark verschobene Motive dort enden können.

### Stilisierte Studioform

`bra = 17` wählt das geschlossene Schaufensterpuppenmodell `torso17`. Die
Vorderseite folgt einer glatten, durchgehenden Wölbung. Ihre Tiefe verändert
sich bei Gewicht und Fitness gleichmäßig. Der [Generator](../scripts/characters/underwear/mannequin.py)
übernimmt die UV-Dreiecke für Tätowierungen und formt die Fläche aus der
geglätteten Schneiderform. Das neue Mesh hat eine einfarbige, blickdichte
Grundfläche ohne Fototextur. Der Unterkörper bleibt mit einem Slip, Shorts
oder einer Hose bedeckt.

Die Garderobe entscheidet, wann diese Variante sichtbar ist. Nur bei
`top = true` und `bra = 17` braucht `fit` als neuntes Argument die Funktion
`studioMask()`. Sie liefert eine reine Tattoo-Maske, bei fehlenden Motiven
eine leere Maske. Fehlt die Funktion oder liefert sie keinen Wert, bricht
die Auswahl vor dem Anfügen der Teile ab.

Oberkörper, Arme und Taillenübergang verwenden dieselbe Maske, die Grundfarbe
aus `parts[1].color` und ausschließlich `kind = 17` mit `variant = 0` für
die flächige Schattierung. Die Stoffauswahl für den BH bleibt dabei ungenutzt.
Das Unterteil behält seine eigenen Farben. Nur der Beinteil verwendet in
dieser Kombination `lowerSkin()` und bleibt für die Strumpffärbung verfügbar.

## Einbindung

Das [Lua-Modul](../games/linden/character/underwear.lua) liefert die Namenslisten
`bras` und `briefs`. Die Felder `bra` und `briefs` wählen den Schnitt. Für jedes
Teil gibt es eine eigene [Stoffauswahl](stoffe.md) mit `braColor`, `braPrint`,
`briefsColor` und `briefsPrint`. Die Stoffteile verwenden Material 15. Ihre
`variant` entspricht der jeweiligen Drucknummer.

`Underwear.fit(look, add, parts, targets, animated, lowerSkin, top, bottom, studioMask)`
wird nach der Haut und vor dem Schuhwerk aufgerufen. Die aufrufende Garderobe
entscheidet, welche Teile sichtbar sind.

- `top` ersetzt beim sichtbaren BH die bisherigen Teile `trim` und `upper`.
  Unter einem ausgeschnittenen Top oder Unterhemd bleibt die Stofffläche der
  Wäsche erhalten. [Badetops und Badehosen](bademode.md) nutzen dieselben Plätze.
- `bottom` ersetzt bei Hose 8 mit neuem Unterteil die bisherigen `shorts` und
  `legs`. Die Funktion gibt dann den zuletzt angefügten Hautteil für die Beine
  zurück. Nur dieser und die passenden Füße erhalten die Strumpffarbe.
- Beide Schalter können einzeln gesetzt werden. Die [Unterhemden](schichten.md)
  haben einen eigenen Platz über BH oder Badetop.

## Passform und Material

Der [Generator](../scripts/characters/underwear/build.py) verwendet dieselben
[lokalen MakeHuman-Daten](../assets/characters/README.md) und Gelenke wie
`layers.py`. Er verbindet die sichtbaren Körperflächen mit dem
`helper-tights`-Netz und schneidet daraus die einzelnen Teile. Unter dem
Grundstoff bleiben keine verdeckten Körperdreiecke. Jede neue Schnittkante
übernimmt Gelenkgewichte und Körperverformung von beiden Enden der alten
Kante. Der umgeschlagene Saum endet genau an der Haut. Alle Schnitte teilen
sich den Taillenring und die Beine schließen an die Knöchelringe aus
`layers_feet.py` an.

`underShirt` zieht den Bund unter die bisherigen Hemden. `backEase` folgt der
Rückenkontur der bisherigen Hosen und der separaten Oberteile. Beide
Anpassungen gelten nur während der Zusammenstellung der Wäsche.

Nähte, Bänder und Borten bestehen aus eigenen Dreiecken. Bei der Spitze
verläuft `secondary.y` von der freien Kante bis zur Ansatznaht. Schleifen und
Knöpfe sind geschlossene kleine Körper, die sich mit dem vorderen Stoffstück
bewegen.

Die vorhandenen Hauttexturen enthalten nur die für die bisherigen Schichten
freigegebenen Bereiche. Wo ein neuer Schnitt über diese Grenze hinausreicht,
folgt der Farbton einem kurzen Verlauf in einem tätowierungsfreien Bereich
derselben Textur.
Dort kann ein leichter Farbübergang sichtbar sein. Tätowierungen enden an der
bisherigen Texturgrenze. Bei stark gebeugten Gelenken können sich die
eng anliegenden Stoffflächen stauchen.

## Neu bauen und prüfen

Nach der Vorbereitung der Quelldaten in `build/characters` genügen im
Projektverzeichnis die folgenden Befehle. Mit `--output` akzeptiert der
Generator auch ein separates Zielverzeichnis.

```sh
build/characters/venv/bin/python -B scripts/characters/underwear/build.py
luajit tests/underwear.lua
build/characters/venv/bin/python -B tests/underwear_assets.py
build/characters/venv/bin/python -B tests/underwear_waist.py
```

Die Tests prüfen beide Bibliotheken in `assets/characters`, alle 180
Stoffpaarungen und die 12 Kombinationen der Studioform, die 9 × 7 Körperformen,
die Materialrollen und die Übergänge zu den bisherigen Hemden und Hosen.
Sie prüfen außerdem den Abstand der Farbproben
zu allen 48 Tätowierungsbereichen. Die [Studioform](../tests/underwear_mannequin.py)
wird ausschließlich in den Meshdaten und mit einem Lua-Test der Materialauswahl
geprüft. Der [Grafiktest](../tests/underwear_graphics.lua) beschränkt sich auf
die IDs 1 bis 16. Er öffnet ein unsichtbares Fenster und zeichnet bekleidete Figuren von vorne,
von hinten, in gemischten Outfits, beim Laufen und im Sitzen. Er ist für
den Aufruf über `check3d underwear` vor dem Start des Spielclients vorgesehen.
