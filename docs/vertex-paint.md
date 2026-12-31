# Farbverläufe auf Dreiecken

`g:triangle` nimmt wie bisher eine Farbe an. Für einen Verlauf liefert
`g:vertexColors(a, b, c)` die Farben der drei Ecken in Zeichenreihenfolge.
Die Gruppe lässt sich für mehrere Dreiecke wiederverwenden.

```lua
local g = Geometry.new()
local concrete = require("games.linden.scenery.materials").concrete
local wear = g:vertexColors(concrete + 0x574b3e, concrete + 0x948775, concrete + 0xb0a796)
g:triangle(0,0,0, 0,0,1, 1,0,0, wear)
```

Jede Farbe ist eine Ganzzahl `0xRRGGBB` oder `0xMMRRGGBB`. Ohne Material
gilt wie bisher `0xff`. Alle drei Ecken müssen dasselbe Material haben.
Nur RGB wird interpoliert. In C++ nimmt `Geometry::triangle` dafür
`Geometry::TriangleColors{a, b, c}` als letztes Argument an.

Ein nachträgliches `cut` oder `crumple` übernimmt an neuen Schnittpunkten
die Farbe eines Kantenendes. Dort wird der Verlauf derzeit nicht interpoliert.

Bei [Paint.spot](../games/linden/scenery/traces/paint.lua) kann nach den Radien
die Farbe des Untergrunds folgen. Damit läuft der Fleck wie beim
[Pizzakarton](../games/linden/scenery/traces/models/wrappers.lua) von der Mitte
zum Rand aus. Ohne Randfarbe oder mit einem älteren Geometrieobjekt bleibt
der Fleck einfarbig.

`./build/roleplaycity test vertex_paint` prüft Farbwerte und Geometrie der
Flecken. `./build/roleplaycity check3d vertex_paint` vergleicht die RGB-Werte
nahe den drei Ecken eines gerenderten Dreiecks mit denen am Schwerpunkt.
