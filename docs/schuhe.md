# Schuhe

Mit **K** öffnest du im Modeladen die Anprobe. Unter **Beine → Schuhe → Schuhmodell**
stehen für beide erwachsenen Grundkörper 196 Möglichkeiten zur Wahl. Den Anfang machen
„Ohne Schuhe“, „Klassisch“, „Weiß“ und „Braun“. Die weiteren Paare sind nach
Schnitten wie **Sneaker**, **Stiefel**, **High Heels** und **Sandalen** geordnet.
Wechsle zu den [Kollektionen](modemarken.md), um nach Marken zu stöbern.
Unter **Viertel** findest du dort die sechs [Klinkertritt-Modelle](rollenmode-zubehoer.md#klinkertritt).
Mit **I** öffnest du dein Inventar. Dort kannst du die Schuhe ausziehen oder zwischen
deinen eigenen Paaren wechseln. Mit den Pfeiltasten **↑/↓** springst du zwischen Schuhmodell,
Socken und Farben. Die Vorschau folgt der Zeile. Der Knopf unter der Figur wechselt
zwischen **Nahansicht** und **Ganzkörper**.

Bei den 192 färbbaren Paaren wählst du **Hauptfarbe** und **Akzentfarbe** unabhängig aus jeweils
128 [Stofffarben](../games/linden/character/fabrics.lua). Je nach Modell färbt der Akzent
etwa die Schnürung, einen Riemen oder die Flügelkappe. Socken liegen über den
[Strümpfen oder Strumpfhosen](struempfe.md). Für nackte Füße wählst du „Ohne Schuhe“
und ziehst Socken und Strümpfe aus. Die Nahansicht zeigt den ganzen Stiefelschaft und
blendet lange Hosen, Kleider und Kostüme aus. Die Sockenansicht blendet die Schuhe aus.
Wechsle zur Ganzkörperansicht, um die Kombination zu prüfen. Deine Auswahl bleibt dabei erhalten.

Beim **Plateau-Zehentrenner Seepromenade** färbt die Hauptfarbe das Plateau und den
Blockabsatz, die Akzentfarbe den V-Riemen und den Zehensteg. Unter **Riemen & Absatz**
wählst du für dasselbe Paar zwischen Uni, Blütenbatik, Holzmaserung und Holz & Batik.
Beide Farben lassen sich unabhängig vom Muster ändern.

Der **Lammfellstiefel Leopard** hat einen dicken, umgeschlagenen Schaft ohne Schnürung.
Die Hauptfarbe färbt das Fell, die Akzentfarbe wärmt es rund um die Flecken. Die Flecken
bleiben immer dunkelbraun. Der Shader setzt sie räumlich um den Fuß, damit sie sich an
Spitze und Schienbein nicht verziehen.

| Ursprüngliche Gruppe | Modelle in der Reihenfolge der gespeicherten Schnitte 2 bis 47 |
| --- | --- |
| Sport und Straße | Laufschuh, Hallenschuh, Basketballschuh, Skateschuh, Stadtsneaker |
| Halbschuhe | Mokassin, Bootsschuh, Pennyloafer, Oxford, Budapester |
| Arbeit und Freizeit | Friesenstiefel, Arbeitsschuh, Wanderstiefel, Chelsea-Boot, Westernstiefel |
| Weitere Stiefel | Reitstiefel, Schnürstiefel, Stiefelette, Polarstiefel |
| Sommer | Sandalen, Flipflops, Pantoletten, Römersandalen, Ballerinas, Espadrilles |
| Absatz und Plateau | Slingbacks, Pumps, Stilettos, Keilsandalen, Plateausandalen |
| Alltag und Zuhause | Spangenschuhe, Doppelschnaller, Holzclogs, Hüttenschuhe |
| Sport und Streetwear | Boulderschuhe, Kletttrainer, Plateausneaker, Schnür-High-Tops |
| Stiefel mit Schließen | Schnallenboots, Gamaschenstiefel |
| Abend und Bühne | Herzabsätze, Schleifenpumps, Tanzsandaletten, Fächerpumps, Schnürplateaus, Blütenmules |

Die Herzabsätze erkennst du von der Seite am offenen, goldgerahmten Herz unter der
Ferse. Vorne sitzt ein kleiner passender Schmuckstein. Bei den Schleifenpumps färbt
der Akzent die gefaltete Schleife, bei den Blütenmules die acht Blütenblätter.
Die Fächerpumps tragen außen einen gefalteten Fächer und einen geriffelten Absatz.
Bei den Schnürplateaus läuft die Schnürung über den offenen Spann bis zum Knöchel.

![Sport- und Halbschuhe, Friesenstiefel bis Westernstiefel](schuhe-halb.png)

![Reitstiefel bis Polarstiefel, Sommersandalen und Absatzschuhe](schuhe-hoch.png)

## Passform und Schichten

Mit höheren Schuhen stehen deine Figur und ihre Augen höher. Bei mittlerer Körpergröße
gewinnt sie gegenüber barfuß in Ballerinas rund 1 cm, im klassischen Schuh rund 3 cm,
in Stilettos 6 bis 7 cm und in Schnürplateaus rund 8 cm. Der genaue Wert hängt vom
Grundkörper und der Größe ab.
Beim Hinsetzen sinkt die Hüfte auf dieselbe Sitzfläche wie barfuß. Die Kamera
und die Blicke anderer Figuren folgen der veränderten Augenhöhe.

Der [Generator](../scripts/characters/footwear/arch.py) misst die Sohle am Ballen
und den Höhenunterschied zur Ferse. Daraus berechnet er für jedes Paar und jeden
Grundkörper die Fußneigung und den Anstieg des Knöchels. Die Knochen behalten ihre
Länge. Die [Beinanimation](../games/linden/character/animation/foot.lua) dreht den Fuß
am Knöchel und gleicht die Neigung im Ballengelenk aus. Absatz und Vorderfuß stehen
gemeinsam auf dem Boden. Je steiler der Fuß steht, desto kürzer, schmaler und
schneller werden die Schritte. Die Knie bleiben stärker gebeugt, das Becken kippt nach
vorn und dreht sich weiter, die Sohle setzt flacher auf und rollt weniger ab. Das Tempo
bleibt gleich. Die [Referenzen](gangreferenzen.md#absätze) nennen Studien und Videos dazu.
Beim Abrollen bestimmen Absatz, Ballen und Schuhspitze den Bodenkontakt und die
Position der Kontaktschatten. Der Generator bestimmt zusätzlich die Auflagepunkte
der abgerundeten Schuhspitze bei mehreren Neigungen. Die Darstellung verwendet
die vorhandene Modellnummer.

[Footwear.fit](../games/linden/character/footwear.lua) ergänzt das Paar und gibt den
sichtbaren Haut- oder Sockenabschnitt an die Garderobe zurück. Die Modelle 2 bis 11
nutzen `shoeAnkles`, die Modelle 12 bis 20 `shoeShins`. Ab Modell 21 heißt das Fußteil
`shoeFeet` mit der jeweiligen Nummer. Bei den 74 offenen oder tief ausgeschnittenen
Paaren folgt der ganze Fuß dem Schuh. Geschlossene Modelle mit gleichem Beinanschluss
teilen sich die Geometriedaten. Die Haut behält ihre UV-Koordinaten für Tätowierungen
und durchscheinende Strümpfe. Jede Form hat eine Variante mit der Endung `Sock`.
Unter langen Hosen verkürzt und verjüngt das Formziel `tucked` den Schaft am Saum.
Es zieht auch den Fächer und die hohe Schnürung unter eng anliegende Hosenbeine.

Das gemeinsame Feld `shoePair` im [Editor](../games/linden/editor/dressing.lua) ordnet
die Auswahl den vorhandenen Inventarplätzen zu. Bei `shoeCut = 1` bestimmt `shoes`
das klassische Paar oder die bloßen Füße. Die Modelle mit `shoeCut` 2 bis 258 stehen
in der Auswahl jeweils drei Plätze weiter hinten. Die bisherigen Nummern bleiben
erhalten. Die Farben stehen in `shoeColor` und `shoeAccent`. Im Dienst hat die Uniform Vorrang.

## Herstellung und Prüfung

Die [Python-Schnittstelle](../scripts/characters/footwear/__init__.py) beschreibt einen
Schuh in Millimetern. Der Export spiegelt ihn und fasst beide Schuhe mit allen Details
in einem blickdichten Mesh zusammen. Der [Shader](../shaders/footwear.glsl) für
Oberfläche 18 liest die Flächenklasse aus `TEXCOORD_1.x`. Die Werte 0 bis 9 stehen
der Reihe nach für Obermaterial, Akzent, Laufsohle, Naht, Metall, Futter, helle Einlage,
Naturgummi, dunklen Besatz und Gold.

Zum Erzeugen der Bibliotheken werden die [lokalen Quelldaten der Figuren](../assets/characters/README.md)
benötigt. Ohne Schalter erzeugt der Generator die Modelle 2 bis 31, mit `--extra` nur
die Modelle 32 bis 47. Für beide Grundkörper liegen die Dateien getrennt in
`assets/characters` als `footwear-<Körper>.glb` und `footwear-extra-<Körper>.glb`.
Die weiteren Bibliotheken entstehen jeweils mit `--pack <Paket>`.
Das Paket `boardwalk` enthält den [Plateau-Zehentrenner](../scripts/characters/footwear/boardwalk.py)
mit der Nummer 257, dem offenen Fuß und seiner Sockenvariante. Das Paket `plush` enthält
den [Lammfellstiefel](../scripts/characters/footwear/plush.py) mit der Nummer 258.
Die Kimmnaht-Overknees tragen die Nummern 58 bis 67 und 148. Ihr Schaft ist zusätzlich
an den Oberschenkel gebunden. Die Anprobe zeigt den gesamten Schaft, auch in der Kachel.
Das Spiel lädt die jeweils benötigte Bibliothek beim ersten Anziehen. Nach Änderungen
an den Schuhen erzeugt `--profiles` die [Kontaktmaße](../games/linden/character/animation/lasts.lua)
für beide Grundkörper in Millimetern und Milliradiant. Der [klassische Schuh](../scripts/characters/layers_shoes.py)
liegt mit eingenähten Socken im Grundmodell und ohne Socken in der Schichtbibliothek.
Die beiden Varianten entstehen zusammen mit den [Grundkörpern](../assets/characters/README.md).

```sh
build/characters/venv/bin/python -B scripts/characters/footwear/build.py
build/characters/venv/bin/python -B scripts/characters/footwear/build.py --extra
for pack in harbour overknees elegance platforms track salon breeze quarter service kaje docklauf boardwalk plush; do
    build/characters/venv/bin/python -B scripts/characters/footwear/build.py --pack "$pack"
done
build/characters/venv/bin/python -B scripts/characters/footwear/build.py --profiles games/linden/character/animation/lasts.lua
build/characters/venv/bin/python -B tests/footwear_fit.py
build/characters/venv/bin/python -B tests/footwear_steps.py ./build-gpu/roleplaycity
LUA_PATH='./?.lua;./?/init.lua' luajit tests/footwear.lua
./build-gl/roleplaycity test footwear heels
./build-gl/roleplaycity check3d footwear
./build-gl/roleplaycity check3d footwear heels
```

Mit `--output` lässt sich ein zweiter Export bytegenau mit den ausgelieferten Dateien vergleichen.

```sh
build/characters/venv/bin/python -B scripts/characters/footwear/build.py --extra --output build/schuhe
for body in male female; do
    cmp "build/schuhe/footwear-extra-$body.glb" "assets/characters/footwear-extra-$body.glb"
done
```

Der [Haltungstest](../tests/heel_posture.lua) prüft alle neun Größen im Stand sowie
Schritte, Steigungen, Sitzen, Gesten und Blickhöhe. Mit `check3d footwear heels`
entstehen in `build` die Bildreihen `absatzhoehe`, `klassisch`, `fussbett`, `absatzhaltung`
und `brunnenplatz` jeweils für beide Grundkörper. Auf dem [Brunnenplatz](../tests/heel_square.lua)
zeigt die Bank die gemeinsame Sitzhöhe, die beiden stehenden Figuren den Unterschied
zwischen barfuß und Stilettos. Die Vergleichsbilder verwenden dieselbe Kamera,
Kleidung und Standphase. Die eingeblendete Augenhöhe stammt aus den beiden
animierten Augengelenken.

Der [Schritttest](../tests/footwear_steps.py) liest die Gelenkbewegungen aus
dem Spiel und wendet sie auf die ausgelieferten Schuhe an. Er vergleicht Absatz,
Spitze und Wölbung mit den [Sohlenprofilen](../games/linden/character/animation/soles.lua)
und prüft beide Füße aller 192 Paare sowie die beiden Varianten des klassischen
Schuhs auf ebenem Grund. Für beide Grundkörper in
drei Größen, mit sechs Gehstilen, vier Geschwindigkeiten und 96 Bildern je Kombination
ergeben sich 5 363 712 Fußstellungen. Beim Abrollen darf kein Sohlenpunkt mehr als 1,5 mm einsinken.
In der Standphase darf der tiefste Punkt höchstens 5,5 mm über dem Boden liegen.

Der [Geometrietest](../tests/footwear_fit.py) prüft pro Grundkörper 63 Körperformen,
175 Beinanschlüsse, 296 Fersenkontakte sowie die Dreiecksrichtung beim Beugen von
Knöchel und Ballen. Beim Paar Seepromenade prüft er zusätzlich, dass der Zehensteg
im Fußbett ansetzt und im V-Riemen endet. [Querschnitte](../tests/footwear_clearance.py) prüfen bei allen
63 Körperformen, ob der Sockenbund im Stiefel und der eingezogene Schaft unter der
Laufleggings bleiben. Die beiden Bibliotheken für die Modelle 32 bis 47 dürfen zusammen höchstens
16 MiB belegen. Der [Lua-Test](../tests/footwear.lua) prüft 6.291.456 Kombinationen aus
zwei Grundkörpern, 192 Modellen und je 128 Haupt- und Akzentfarben sowie Inventar, Dienstkleidung und alte Profile.

Der [Grafiktest](../tests/footwear_graphics.lua) schreibt pro Grundkörper acht
beschriftete Übersichten nach `build/schuhregal-<Körper>-<Startnummer>.png`.
Für den Körper steht 1 oder 2, für die Startnummer 2, 17, 32, 48, 68, 83, 98 oder 149.
`absaetze-<Körper>.png` zeigt die Paare 42 bis 47 aus der Nähe.
`schuhschritte-<Körper>.png` zeigt die 16 zusätzlichen Paare mit Strümpfen in Bewegung.
`schuhsaum-<Körper>.png` vergleicht Laufleggings, Baggy-Jeans und Schlaghose mit
gemusterten Socken über fünf unterschiedlich hohen Schuhen. Die Bilder
`build/schritte-1.png` und `build/schritte-2.png` zeigen die Schuhe in Bewegung.
Die Aufnahmen `build/abrollen-1.png` und `build/abrollen-2.png` vergleichen
Römersandalen, Espadrilles, Slingbacks, Stilettos und Plateausandalen mit
knöchelhohen [Strümpfen](struempfe.md). Für jede Spalte geht die Figur mindestens
eine Sekunde in Schritten von 1/60 s. Die drei Reihen liegen jeweils zehn Bilder auseinander.
Die [Editorprobe](../tests/character_graphics.lua) zeigt in
`build/schuhprobe-29-1240.png` die Stilettos in der Anprobe.
