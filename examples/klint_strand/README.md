# Strandliege

Die Liege an den [South Sands](../../docs/klint-orte.md#am-wasser-und-in-den-vierteln) ist aus Teak und hat zwei Sitzpolster und eine um 26,5° geneigte Lehne. [lounger.py](lounger.py) beschreibt Maße, Kollision und alle drei Detailstufen. Holz, Stoff und Polsterform kommen aus dem [Terrassensessel](../eigenheim/terrace.py).

Das Kopfende zeigt im Spiel nach lokal −Z. Die Auflage liegt 42 cm über dem Ursprung. Die Beine reichen 13,5 cm darunter, damit die Liege auch auf leicht geneigtem Sand aufsteht. Ändern sich Auflage oder Lehne, auch die [Auflagepunkte](../../games/linden/rest/beds.lua) anpassen.

Neu bauen mit Python 3.12 und `greenware` 0.1.7:

```sh
python examples/klint_strand/build.py
./build/roleplaycity test rest
```

## Barhocker von Saltlight

[stool.py](stool.py) beschreibt den Hocker an der Bar des Beach Clubs in dessen Hausfarben. Er hat die Sitzhöhe von 47 cm und die Kollision des Kneipenhockers, damit Figuren auf beiden gleich sitzen.

```sh
python examples/klint_strand/build.py saltlight_barhocker
./build/roleplaycity test klint_saltlight
```
