# Einrichtung von Tidebound

Bogen, Stühle, Festtafel, Theke, Torte, Pult, Blumenschalen und Windlichter für den [Hochzeitsort am Westkap](../../docs/klint-orte.md#am-wasser-und-in-den-vierteln). Alles ist eigens für The Breakers entworfen. Der Traubogen besteht aus zwei Fächern gebogener Eschenrippen, die wie Wellen aufeinander zulaufen.

| Datei | Inhalt |
| --- | --- |
| [prints.py](prints.py) | Hausfarben und Eschenholz |
| [flora.py](flora.py) | Rosen, Blätter und Pampasgras |
| [arch.py](arch.py) | Traubogen |
| [seating.py](seating.py) | Stuhl, auch mit Strauß für den Mittelgang |
| [feast.py](feast.py) | Tafel, Theke und Torte |
| [accents.py](accents.py) | Pult, Blumenschale und Windlicht |

Der Ursprung von Tafel und Theke liegt in der Mitte des Festdecks. Die Teller richten sich nach `seat()` in [feast.py](feast.py), die Stühle nach [seats.lua](../../games/linden/klint/tides/seats.lua). Beide müssen dieselben Winkel verwenden.

Neu bauen mit Python 3.12 und `greenware` 0.1.7, einzelne Teile mit ihrem Namen dahinter:

```sh
python examples/gezeiten/build.py
python examples/gezeiten/build.py gezeiten_bogen
./build/roleplaycity test klint_tides
```
