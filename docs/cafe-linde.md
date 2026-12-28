# Café Linde am Lindenkai

![Café Linde mit Gästen an einem der beiden Außentische](cafe-linde.jpg)

Direkt am Startpunkt steht das Café mit fünf Tischen und zehn benutzbaren Stühlen. Geh zur grünen Tür und benutze die Interaktion. Innen kannst du dich an einen Tisch setzen oder an beiden Enden der Theke in den Servicebereich gehen. Die Tür, die Sitzbelegung und die Sprachreichweite regelt das Spiel. An der Kasse kannst du über [**I → B**](wirtschaft.md) Croissants, Cappuccino und Wasser kaufen. Die Maschinen bleiben Requisiten.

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

Der [Aufbau am Lindenkai](../games/linden/placements/cafe.lua) enthält alle 125 Platzierungen. Die Gruppe akzeptiert als zweiten Parameter einen Ursprung mit `x`, `z` und optional `yaw` in Grad. Die Hülle `cafe_linde` ist ein leeres Erdgeschoss mit einem zwei Meter breiten Eingang. Der lokale Ursprung sitzt in der Türmitte, der Innenraum liegt bei negativem Z. Die oberen Stockwerke, die interaktive Tür und der Sprachraum gehören zum Grundstück am Lindenkai. Beim Kopieren der Gruppe an einen anderen Ort bleibt der Durchgang offen.

| Art | Unabhängig platzierbare Modell-IDs |
| --- | --- |
| Laden und Straße | `cafe_linde`, `markise`, `schild_linde`, `ausleger`, `aufsteller` |
| Gastraum | `bistrotisch`, `bugholzstuhl`, `pendelleuchte`, `bild_lindenkai`, `bild_silbersee`, `wanduhr` |
| Theke | `tresenmodul`, `bogenschrank`, `tortenvitrine`, `speisekarte` |
| Kaffeebar | `siebtraeger`, `kaffeemuehle`, `kasse`, `kaffeedose`, `kaffeepaket` |
| Speisen und Geschirr | `cappuccino`, `croissant`, `beerentarte`, `dessertteller` |
| Pflanzen | `blumenvase`, `tulpen`, `pflanzkuebel`, `zitrusbaum` |

Ein Modul der Theke ist 6,4 / 3 m breit. Die Arbeitsfläche liegt bei 1,08 m, die Tischplatte bei 0,779 m. Die Böden der Vitrine liegen 0,15 und 0,441 m über deren Standpunkt. Für die Kombinationen aus den Beispielen beginnen die Tulpen 0,084 m über dem Vasenboden und der Baum 0,55 m über dem Kübelboden.

## Modelle neu erzeugen

Die [fertigen Modelle](../assets/objects) liegen mit eingebetteten Texturen und je einem Lua-Manifest im Projekt. Der Spielbetrieb benötigt nur diese Dateien. Der Client bündelt gleiche Instanzen, der Server verwendet die vereinfachten Kollisionskörper. Die zehn Stühle teilen sich ein Modell und die [Sitzdefinition](../games/linden/placements/catalog.lua).

Die [Modellrezepte](../examples/cafe) verwenden Python 3.12 mit Greenware 0.1.7, NumPy und Pillow. Für die Siebträgermaschine wird zusätzlich Marmor 0.7.0 im Suchpfad benötigt. Die Schilder nutzen nach Verfügbarkeit Georgia und Arial, mit Ersatzschriften auf anderen Systemen. Der erste Aufruf erzeugt zwei Modelle zur Prüfung, der zweite aktualisiert alle 28 Modelle im Projekt.

```sh
python examples/cafe/build.py bistrotisch bugholzstuhl --output build/probe
python examples/cafe/build.py
```

Die Zwischenstufe `build/cafe/<id>.glb` enthält benannte Detailstufen und gegebenenfalls `COL_`-Boxen für den [regulären Import](bauen.md). Zeige in Blender jeweils nur eine Detailstufe an. Beim Neuaufbau werden die erzeugten Dateien überschrieben. Individuelle Änderungen am besten als eigene Quelle unter einer neuen ID aufbewahren.

`./build/roleplaycity test cafe` prüft Tür, Thekengang, alle zehn Plätze und separat gedrehte Möbel. `./build/roleplaycity check3d workshop` prüft das Platzieren, Speichern und Verschieben auf Tischhöhe.
