# Wäsche für erwachsene Figuren

Die beiden Grundformen teilen sich die Schnittnummern. Die Grundkollektion
umfasst 21 Stoffoberteile, die stilisierte Studioform und 17 Unterteile.
Die [Rollenmode 01](rollenmode-waesche.md) ergänzt drei Oberteile und drei Unterteile.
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
| 14 | Studiocover | Tanga |
| 15 | Plunge | String-Tanga |
| 16 | Herzform | Brasilslip |
| 17 | Ohne BH · Stilisiert | Doppelbund |
| 18 | Klebe-BH · Unsichtbar | Taillenpanty |
| 19 | Kreuz vorn | Deichfaden · Thermohose |
| 20 | Kreuz hinten | Krachgarn · Rippboxer |
| 21 | Neckholder · V | Taktstrom · Sprint |
| 22 | Einträger-BH | – |
| 23 | Schlüsselloch-BH | – |
| 24 | Deichfaden · Knopfleiste | – |
| 25 | Krachgarn · Karree | – |
| 26 | Taktstrom · Blitz | – |
| 103–112 | [Atelierkollektion](#atelierkollektion) | – |

Für den Alltag lassen sich etwa Bustier und Hipster kombinieren. Unter
Businesskleidung passen ein schlichtes Trägerhemd und ein Taillenslip zusammen.
Der Racerback hat einen schmalen Rückensteg, die Radler breite Beinabschlüsse.
Bralette, Longline, Balconette und Spitzenslip tragen Spitzenborten. Bei der
String-Optik laufen Kontrastbänder über einen vollständig geschlossenen Slip.
Auch die Spitze bleibt blickdicht.

## Schnitte und Träger

Die [27 zusätzlichen Slips](slips.md) belegen die Unterteil-IDs 22 bis 32 und 117 bis 132.
Im Kleiderladen haben Tangas und Stringtangas eigene Gruppen. Die Kacheln
zeigen das Rückenteil, damit sich die verschiedenen Stege vergleichen lassen.

Beim Tanga laufen die Seitenteile in etwa drei Zentimeter breite Bänder
aus. Der String-Tanga hat schmalere Bänder und einen kurzen Steg am Rücken.
Die Mitte bleibt bei beiden Schnitten blickdicht. Der Brasilslip sitzt
tiefer und schließt mit einer Spitzenborte ab. Beim Doppelbund laufen zwei
getrennte Bänder über die Hüfte. Die Taillenpanty reicht bis zur Taille
und hat einen kurzen Beinansatz.

Der Klebe-BH (`bra = 18`) lässt Schultern und Rücken frei. Seine beiden
seitlich ansteigenden Stoffflächen schließen vorn mit einem kleinen Knopf.
„Unsichtbar“ bezieht sich auf die Träger und das Rückenband. Für einen Look
ganz ohne sichtbaren BH gibt es die [stilisierte Studioform](#stilisierte-studioform)
unter der bisherigen ID 17.

Bei „Kreuz vorn“ und „Kreuz hinten“ treffen sich die Träger jeweils über
einer dreieckigen Öffnung. Der zweite Neckholder kombiniert einen tiefen
V-Ausschnitt mit einer Spitzenborte am unteren Rand. Beim Einträger-BH
verläuft die Kante schräg über eine Schulter. Der Schlüsselloch-BH hat
eine eingefasste, tropfenförmige Öffnung unter dem Ausschnitt.

## Atelierkollektion

Zehn BHs und zehn [Slips](slips.md) unterscheiden sich in der Silhouette statt
nur im Ausschnitt. Volants, Rüschen, Fransen und Schleifen sind eigene,
abstehende Stoffteile.

| ID | Oberteil | Form |
| --- | --- | --- |
| 103 | Volant-Bandeau | Trägerlos, mit einem breiten Volant am oberen Rand |
| 104 | Schößchen-Bustier | Bustier mit ausgestelltem Schößchen |
| 105 | Fransen-Neckholder | Im Nacken gehalten, Fransen am unteren Rand |
| 106 | Flügel-Bralette | Gekräuselte Flügel über den Trägern |
| 107 | Riemen-Bandeau | Bandeau mit Halsband und fünf Riemen |
| 108 | Schnür-Bustier | Vorn über einem Schlitz geschnürt |
| 109 | Rüschenhemd | Trägerhemd mit vier umlaufenden Rüschen |
| 110 | Einträger mit Volant | Schräge Kante über eine Schulter, vom Volant begleitet |
| 111 | Stehkragen-Top | Vorn bis zum Hals geschlossen, runde Öffnung im Rücken |
| 112 | Schleifen-Bandeau | Bandeau mit großer Schleife |

[`atelier.py`](../scripts/characters/underwear/atelier.py) enthält die Schnitte,
[`flounces.py`](../scripts/characters/underwear/flounces.py) die losen Teile.
Letztere liegen als `braTrimN` und `briefsTrimN` in der Bibliothek
`underwear-atelier-*.glb`. Das [Lua-Modul](../games/linden/character/atelier.lua)
nennt die Namen und die Schnitte mit losen Teilen. Unter einem Oberteil, einer
Weste, einem Mantel oder einer Jacke bleiben die losen Teile weg, damit sie
nicht durch den Stoff stoßen.

```sh
build/characters/venv/bin/python -B scripts/characters/underwear/build_atelier.py
build/characters/venv/bin/python -B tests/atelier_assets.py
```

## Tätowierstudio

Das selbsthaftende Studiocover (`bra = 14`) bedeckt die Vorderseite. Es hat
keine Träger, Schleife oder Rückenbänder. Schultern, Rücken, Flanken und Bauch
bleiben frei. Das Studiocover, die stilisierte Studioform und der Klebe-BH
lassen bei freien Füßen alle 48 Tattoo-Anker auf beiden Grundformen sichtbar,
wenn dazu eines der Unterteile 4 bis 6 oder 14 bis 17 getragen wird.
Der hohe Bund der Taillenpanty kann Motive an der Taille verdecken.

### Stilisierte Studioform

`bra = 17` wählt das geschlossene Schaufensterpuppenmodell `torso17`. Die
Vorderseite folgt einer glatten, durchgehenden Wölbung. Ihre Tiefe verändert
sich bei Gewicht und Fitness gleichmäßig. Der [Generator](../scripts/characters/underwear/mannequin.py)
übernimmt die UV-Dreiecke für Tätowierungen und formt die Fläche aus der
geglätteten Schneiderform. Das Mesh hat eine einfarbige, blickdichte
Grundfläche ohne Fototextur. Der Unterkörper bleibt mit einem Slip, Shorts
oder einer Hose bedeckt.

Typ A trägt mit `bra = 17` seinen eigenen Hautton statt der Puppenfläche.
Oberkörper, Arme und Taille benutzen dann `lowerSkin()` wie bei jedem anderen
Oberteil. Der Brustbereich der Textur ist einfarbig gefüllt und zeigt keine
Einzelheiten. Typ B und beide Figuren im Tätowierstudio (`studio = true`)
behalten die stilisierte Form mit der Tattoo-Maske.

Bei Wäsche und Badetops beträgt der Abstand zur Haut an der Kante jetzt
1,3 mm. Der Texturcompiler blendet im Bereich der Grundschicht die letzten
48 Pixel der freigegebenen Flächen zur Farbe der Schulter aus. Alle
abgedeckten Bereiche behalten den einfarbigen Füllwert.

Die Garderobe entscheidet, wann diese Variante sichtbar ist. Nur für die
stilisierte Form mit `top = true` und `bra = 17` braucht `fit` als neuntes Argument die Funktion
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

Die zusätzlichen Hautflächen teilen sich die UV-Karte der Figur.
[atlas.py](../scripts/characters/underwear/atlas.py) hält deren Randpunkte fest und
verteilt die neuen Punkte dazwischen. Dadurch bleiben Tattoos über Ausschnitte
und oberhalb des Bunds hinweg sichtbar. Das zusätzliche Netz `inkLining` unter dem Klassikslip führt die Tattoo-Fläche
über dessen Bund und Beinausschnitte hinaus. So kommen verdeckte Motive beim
Wechsel zu einem höheren Beinausschnitt wieder zum Vorschein. An den
Oberschenkeln kann ein Farbübergang der Hauttextur sichtbar sein. Bei stark
gebeugten Gelenken können sich die eng anliegenden Stoffflächen stauchen.

## Neu bauen und prüfen

Nach der Vorbereitung der Quelldaten in `build/characters` genügen im
Projektverzeichnis die folgenden Befehle. Mit `--output` akzeptiert der
Generator auch ein separates Zielverzeichnis.

```sh
build/characters/venv/bin/python -B scripts/characters/underwear/build.py
build/characters/venv/bin/python -B scripts/characters/underwear/build.py --shifts
luajit tests/underwear.lua
build/characters/venv/bin/python -B tests/underwear_assets.py
build/characters/venv/bin/python -B tests/underwear_waist.py
./build/roleplaycity check3d underwear
```

Die Tests prüfen die Bibliotheken in `assets/characters`, alle Stoffpaarungen
und Kombinationen der Studioform, die 9 × 7 Körperformen,
die Materialrollen und die Übergänge zu den bisherigen Hemden und Hosen.
Sie prüfen außerdem die [Schnittformen](../tests/underwear_cuts.py) und
die Sichtbarkeit aller 48 Tattoo-Anker. Die [Studioform](../tests/underwear_mannequin.py)
wird ausschließlich in den Meshdaten und mit einem Lua-Test der Materialauswahl
geprüft. Der [Grafiktest](../tests/underwear_graphics.lua) öffnet ein
unsichtbares Fenster und zeichnet bekleidete Figuren von vorne, von hinten,
in gemischten Outfits, beim Laufen und im Sitzen. Die Bilder liegen im
Ordner `build` des Projekts, in dem die ausführbare Datei liegt.
