# Café Linde am Lindenkai

![Café Linde mit Gästen an einem der beiden Außentische](cafe-linde.jpg)

Direkt am Startpunkt steht das Café mit fünf Tischen und zehn benutzbaren Stühlen. Geh zur grünen Tür und benutze die Interaktion. Innen kannst du dich an einen Tisch setzen oder an beiden Enden der Theke in den Servicebereich gehen. Die Tür, die Sitzbelegung und die Sprachreichweite regelt das Spiel. An der Kasse kannst du über [**I → B**](wirtschaft.md) Croissants, Cappuccino und Wasser kaufen. Die Maschinen bleiben Requisiten.

Hinten links stehen noch die ausgetrunkene Tasse und ein zweiter Cappuccino. Neben der geknickten Serviette liegen ein paar Croissantkrümel. Am rechten Tisch ist das Wasserglas ein Stück vom feuchten Abdruck weggerückt. Zwischen Kasse und Mühle wartet ein frischer Cappuccino auf dem Tablett.

## Einen Tisch an einem anderen Ort decken

1. Starte die [Bauansicht](bauen.md), wähle **Bistrotisch** im Katalog und setze ihn auf eine freie Fläche.
2. Zoome mit dem Mausrad heran. Wähle **Cappuccino**, zeige von oben auf die Mitte der Tischplatte und drücke **T**. Die Vorschau übernimmt die Höhe der getroffenen Kollisionsbox.
3. Schalte mit **G** das Raster aus und platziere die Tasse per Klick. **R/F** ändern die Höhe um 10 cm, mit **Shift** um 1 cm. **0** setzt die Vorschau auf den Boden zurück. Die Höhe bleibt für weitere Kopien erhalten. Bei einem Modellwechsel beginnt die Platzierung wieder am Boden.
4. Wähle **Bugholzstuhl**, drehe ihn mit **Q/E** zum Tisch und platziere ihn. Speichere mit **Strg/Cmd + S**. Nach dem Neustart ist auch der neue Stuhl im Spiel benutzbar.

**T** trifft die vereinfachte Kollision. Eine Vase oder ein Regalboden ohne eigene Kollisionsbox kann so keine Höhe liefern. In diesem Fall helfen die Feineinstellung oder `lift` in Lua. Die Position eines einmal gesetzten Gegenstands bleibt unabhängig vom Tisch. Wenn sich eine ganze Tischgruppe gemeinsam bewegen soll, verwende eine Lua-Gruppe.

## In Lua platzieren

In einem eigenen Platzierungsmodul mit dem vorhandenen Objektkatalog lassen sich die Stücke frei kombinieren. Die folgenden Maße passen zum Café. Die Position der Gruppe kommt vom Aufrufer.

```lua
return function(objects, origin)
    local site = objects:group(origin)
    site:place("bistrotisch", {})
    site:place("bugholzstuhl", {x = -0.86, yaw = 90})
    site:place("bugholzstuhl", {x = 0.86, yaw = -90})
    site:place("cappuccino", {x = 0.34, z = -0.08, lift = 0.779})
    site:place("dessertteller", {z = 0.21, lift = 0.779})
    site:place("croissant", {z = 0.21, lift = 0.791, yaw = 26})
end
```

Der [Aufbau am Lindenkai](../games/linden/placements/cafe.lua) enthält alle 131 Platzierungen. Die Gruppe akzeptiert als zweiten Parameter einen Ursprung mit `x`, `z` und optional `yaw` in Grad. Die Hülle `cafe_linde` ist ein leeres Erdgeschoss mit einem zwei Meter breiten Eingang. Der lokale Ursprung sitzt in der Türmitte, der Innenraum liegt bei negativem Z. Die oberen Stockwerke, die interaktive Tür und der Sprachraum gehören zum Grundstück am Lindenkai. Beim Kopieren der Gruppe an einen anderen Ort bleibt der Durchgang offen.

| Art | Unabhängig platzierbare Modell-IDs |
| --- | --- |
| Laden und Straße | `cafe_linde`, `markise`, `schild_linde`, `ausleger`, `aufsteller` |
| Gastraum | `bistrotisch`, `bugholzstuhl`, `pendelleuchte`, `bild_lindenkai`, `bild_silbersee`, `wanduhr` |
| Theke | `tresenmodul`, `bogenschrank`, `tortenvitrine`, `speisekarte` |
| Kaffeebar | `siebtraeger`, `kaffeemuehle`, `kasse`, `kaffeedose`, `kaffeepaket` |
| Speisen und Geschirr | `cappuccino`, `croissant`, `beerentarte`, `dessertteller` |
| Nach dem Frühstück | `linde_tasse_leer`, `linde_serviette`, `linde_kruemel`, `linde_untersetzer`, `linde_wasserglas`, `linde_tablett` |
| Pflanzen | `blumenvase`, `tulpen`, `pflanzkuebel`, `zitrusbaum` |

Ein Modul der Theke ist 6,4 / 3 m breit. Die Arbeitsfläche liegt bei 1,08 m, die Tischplatte bei 0,779 m. Die Böden der Vitrine liegen 0,15 und 0,441 m über deren Standpunkt. Der Baum beginnt 0,55 m über dem Kübelboden.

Die [Vase](../examples/cafe/vase.py) ist 21 cm hoch. Die Schnittflächen der fünf [Tulpen](../examples/cafe/tulpen.py) sitzen auf ihrem Innenboden, 84 mm über der Standfläche. Setze beide Teile bei gleichem X und Z. Auf dem Bistrotisch erhält die Vase `lift = 0.779` und der Strauß `lift = 0.863`. Die Blüten tragen in den ersten beiden Detailstufen je sechs dünne, beidseitig sichtbare Blätter. Aus der Ferne bleibt der offene Kelch erhalten.

Beide Tassenmodelle enthalten ihre Untertasse und belegen jeweils 20 cm Durchmesser. Die übrigen Teile lassen sich einzeln setzen. Der Untersetzer ist 4 mm dick, das Glas darauf steht bei `lift = 0.783`. Beim 44 × 30 cm großen Tablett liegt die ebene Ablage 9 mm über der Standfläche. Für die Tasse auf dem Tablett an der Theke gilt daher `lift = 1.089`. Alle sechs neuen Stücke haben ihren Ursprung auf der Standfläche und kommen ohne Kollisionsbox aus.

## Modelle neu erzeugen

Die [fertigen Modelle](../assets/objects) liegen mit eingebetteten Texturen und je einem Lua-Manifest im Projekt. Der Spielbetrieb benötigt nur diese Dateien. Der Client bündelt gleiche Instanzen, der Server verwendet die vereinfachten Kollisionskörper. Die zehn Stühle teilen sich ein Modell und die [Sitzdefinition](../games/linden/placements/catalog.lua).

Die [Modellrezepte](../examples/cafe) verwenden Python 3.12 mit Greenware 0.1.7, NumPy und Pillow. Für die Siebträgermaschine wird zusätzlich Marmor 0.7.0 im Suchpfad benötigt. Die Schilder nutzen nach Verfügbarkeit Georgia und Arial, mit Ersatzschriften auf anderen Systemen. Der erste Aufruf erzeugt das Frühstück zur Prüfung unter `build/cafe-detail`, der zweite aktualisiert alle 34 Modelle im Projekt.

```sh
python examples/cafe/build.py bistrotisch blumenvase tulpen \
    cappuccino linde_tasse_leer linde_serviette linde_kruemel \
    linde_untersetzer linde_wasserglas linde_tablett \
    --work build/cafe-detail --output build/cafe-detail/objects
python examples/cafe/build.py
```

Die Zwischenstufe `build/cafe/<id>.glb` enthält benannte Detailstufen und gegebenenfalls `COL_`-Boxen für den [regulären Import](bauen.md). Zeige in Blender jeweils nur eine Detailstufe an. Beim Neuaufbau werden die erzeugten Dateien überschrieben. Individuelle Änderungen am besten als eigene Quelle unter einer neuen ID aufbewahren.

Die [Glasur](../examples/cafe/spuren.py) und das [Tablett](../examples/cafe/tablett.py) nutzen für Verschattung, Rauheit und Metall eine gemeinsame [ORM-Karte](bauen.md#rauheit-metall-und-relief) je Modell. So teilen sich etwa Messinglöffel, Porzellan und Milchschaum eine Materialgruppe. Das Tablett trägt zusätzlich eine Normalenkarte für die Walnussmaserung. Das [Glas](../examples/cafe/wasser.py) hat eine offene Mulde und eine deckende Textur mit Lichtstreifen und Wasserlinie.

Die [Marmorplatte](../examples/cafe/stein.py) nutzt einen einzigen Ausschnitt bis über die Fase. Über den Durchmesser der ebenen Fläche von 1,066 m erstrecken sich rund 942 Texel. Die Wischspuren ändern nur die Rauheit. Glanz und feine Vertiefungen am Messingrand teilen sich mit der Platte einen Atlas. Tisch, Vase und Tulpen benötigen je eine Materialgruppe pro Detailstufe.

`python -m unittest discover -s tests -p 'cafe*.py'` prüft die installierten Spielmodelle in allen drei Detailstufen auf Durchdringungen, Auflagehöhen und Materialwerte. Die [Tests für den Salon](../tests/cafe_salon.py) erkennen auch wiederkehrende Marmormuster, fehlerhafte UVs und geschlossene Blüten beim Detailwechsel. `./build/roleplaycity test cafe` prüft Tür, Thekengang, alle zehn Plätze und die Abstände der Gedecke. Der Test läuft auch mit `LUA_PATH='./?.lua;./?/init.lua;;' luajit tests/cafe.lua`. `./build/roleplaycity check3d workshop` prüft das Platzieren, Speichern und Verschieben auf Tischhöhe.
