# Schuhe

Mit **K** öffnest du in einem der vier Läden die Anprobe. Unter **Schuhe → Schuhmodell**
stehen für beide erwachsenen Grundkörper 34 Möglichkeiten zur Wahl. Den Anfang machen
„Ohne Schuhe“, „Klassisch“, „Weiß“ und „Braun“. Es folgen die 30 Modelle aus der Tabelle.
Mit **I** öffnest du dein Inventar. Dort kannst du die Schuhe ausziehen oder zwischen
deinen eigenen Paaren wechseln. Mit den Pfeiltasten **↑/↓** springst du zwischen Schuhmodell,
Socken und Farben. Die Vorschau folgt der Zeile. Der Knopf unter der Figur wechselt
zwischen **Nahansicht** und **Ganzkörper**.

Bei den neuen Paaren wählst du **Hauptfarbe** und **Akzentfarbe** unabhängig aus jeweils
16 [Stofffarben](../games/linden/character/fabrics.lua). Je nach Modell färbt der Akzent
etwa die Schnürung, einen Riemen oder die Flügelkappe. Socken und Strümpfe schließen
einander aus. Für nackte Füße wählst du „Ohne Schuhe“ und ziehst auch die Socken oder
Strümpfe aus. Die Nahansicht zeigt den ganzen Stiefelschaft und blendet dafür
lange Hosen, Kleider und Kostüme aus. In der Sockenansicht verschwinden auch
Schuhe und Strümpfe. Wechsle zur Ganzkörperansicht, um die Kombination zu prüfen.
Deine Auswahl bleibt dabei erhalten.

| Gruppe | Modelle in der Reihenfolge der Anprobe |
| --- | --- |
| Sport und Straße | Laufschuh, Hallenschuh, Basketballschuh, Skateschuh, Stadtsneaker |
| Halbschuhe | Mokassin, Bootsschuh, Pennyloafer, Oxford, Budapester |
| Arbeit und Freizeit | Friesenstiefel, Arbeitsschuh, Wanderstiefel, Chelsea-Boot, Westernstiefel |
| Weitere Stiefel | Reitstiefel, Schnürstiefel, Stiefelette, Polarstiefel |
| Sommer | Sandalen, Flipflops, Pantoletten, Römersandalen, Ballerinas, Espadrilles |
| Absatz und Plateau | Slingbacks, Pumps, Stilettos, Keilsandalen, Plateausandalen |

![Sport- und Halbschuhe, Friesenstiefel bis Westernstiefel](schuhe-halb.png)

![Reitstiefel bis Polarstiefel, Sommersandalen und Absatzschuhe](schuhe-hoch.png)

## Passform und Schichten

Der [Generator](../scripts/characters/footwear/build.py) passt jedes Paar an das Skelett
des jeweiligen Grundkörpers an. Die Sohle steht im Ruhezustand auf dem Boden. Bei offenen
und tief ausgeschnittenen Schuhen folgt der Fuß dem Fußbett. Beim Stiletto steigt die
Ferse an, während der Ballen vorne aufliegt. Beim Abrollen bewegen sich der Schuh und
der sichtbare Fuß mit den Gelenken von Wade, Fuß und Ballen. Beim Aufsetzen und
Abdrücken berücksichtigt die [Beinanimation](../games/linden/character/animation/foot.lua)
für jedes Paar die Position des Absatzes, die Länge der Spitze und die Wölbung
der Laufsohle. Das gilt auch für den Bodenschatten an der Ferse.

[Footwear.fit](../games/linden/character/footwear.lua) ergänzt das Paar und gibt den
sichtbaren Haut- oder Sockenabschnitt an die Garderobe zurück. Geschlossene Halbschuhe
nutzen `shoeAnkles`, Stiefel `shoeShins`. Die übrigen Modelle haben eigene Fußformen
`shoeFeet21` bis `shoeFeet31`. Die Haut behält ihre UV-Koordinaten für Tätowierungen und
durchscheinende Strümpfe. Jede Form hat außerdem eine Variante mit der Endung `Sock`.
Unter langen Hosen verkürzt und verjüngt das Formziel `tucked` den Schaft am Saum.

Das gemeinsame Feld `shoePair` im [Editor](../games/linden/editor/dressing.lua) ordnet
die Auswahl den vorhandenen Inventarplätzen zu. Bei `shoeCut = 1` bestimmt `shoes`
das klassische Paar oder die bloßen Füße. Die neuen Modelle haben die internen Nummern
2 bis 31. Ihre Farben stehen in `shoeColor` und `shoeAccent`. Im Dienst hat die Uniform
Vorrang.

## Herstellung und Prüfung

Die [Python-Schnittstelle](../scripts/characters/footwear/__init__.py) beschreibt einen
Schuh in Millimetern. Der Export spiegelt ihn und fasst beide Schuhe mit allen Details
in einem blickdichten Mesh zusammen. Der [Shader](../shaders/footwear.glsl) für
Oberfläche 18 liest die Flächenklasse aus `TEXCOORD_1.x`. Die Werte 0 bis 9 stehen
der Reihe nach für Obermaterial, Akzent, Laufsohle, Naht, Metall, Futter, helle Einlage,
Naturgummi, dunklen Besatz und Gold.

Zum Erzeugen der beiden Bibliotheken werden die [lokalen Quelldaten der Figuren](../assets/characters/README.md)
benötigt. Der Schalter `--output` wählt ein anderes Zielverzeichnis. Die Prüfungen
verwenden die fertigen Dateien `assets/characters/footwear-male.glb` und
`assets/characters/footwear-female.glb`.

```sh
build/characters/venv/bin/python -B scripts/characters/footwear/build.py
build/characters/venv/bin/python -B tests/footwear_fit.py
build/characters/venv/bin/python -B tests/footwear_steps.py ./build-gpu/roleplaycity
LUA_PATH='./?.lua;./?/init.lua' luajit tests/footwear.lua
./build-gl/roleplaycity check3d footwear
```

Der [Schritttest](../tests/footwear_steps.py) liest die Gelenkbewegungen aus
dem Spiel und wendet sie auf die ausgelieferten Schuhe an. Er prüft beide Füße
aller 30 Paare auf ebenem Grund, für beide Grundkörper in drei Größen, mit sechs
Gehstilen und vier Geschwindigkeiten. Über 96 Bilder je Kombination ergeben sich
829 440 Fußstellungen. Beim Abrollen darf kein Sohlenpunkt mehr als 1,5 mm einsinken.
In der Standphase darf der tiefste Punkt höchstens 5,5 mm über dem Boden liegen.

Der [Geometrietest](../tests/footwear_fit.py) prüft pro Grundkörper 63 Körperformen,
13 Beinanschlüsse, 44 Fersenkontakte sowie die Dreiecksrichtung beim Beugen von
Knöchel und Ballen. Der [Lua-Test](../tests/footwear.lua) prüft 15.360 Kombinationen
aus Grundkörper, Modell und Farben sowie Inventar, Dienstkleidung und alte Profile.

Der [Grafiktest](../tests/footwear_graphics.lua) schreibt pro Grundkörper zwei
beschriftete Übersichten nach `build/schuhregal-1-2.png`, `build/schuhregal-1-17.png`,
`build/schuhregal-2-2.png` und `build/schuhregal-2-17.png`. Die Bilder
`build/schritte-1.png` und `build/schritte-2.png` zeigen die Schuhe in Bewegung.
Die Aufnahmen `build/abrollen-1.png` und `build/abrollen-2.png` vergleichen
Römersandalen, Espadrilles, Slingbacks, Stilettos und Plateausandalen mit
knöchelhohen [Strümpfen](struempfe.md). Für jede Spalte geht die Figur mindestens
eine Sekunde in Schritten von 1/60 s. Die drei Reihen liegen jeweils zehn Bilder auseinander.
Die [Editorprobe](../tests/character_graphics.lua) zeigt in
`build/schuhprobe-29-1240.png` die Stilettos in der Anprobe.
