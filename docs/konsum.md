# Essen, Trinken und Rauchen

Was man verbraucht, braucht Zeit, und alle in Sichtweite sehen dabei zu. Derselbe Klick oder dieselbe Ziffer wie bisher beginnt, noch einmal gedrückt bricht ab, ebenso **X** oder der rechte Stick. Ein Balken am unteren Rand zeigt den Fortschritt.

## Regeln

Der Artikel ist erst am Ende verbraucht und wirkt erst dann. Wer vorher abbricht, behält ihn. Beginn, Dauer und Ende setzt der Server in [`games/linden/consume/init.lua`](../games/linden/consume/init.lua).

- Gehen, Sitzen, Reden und Mitfahren gehen nebenher.
- Rennen, Springen, Schwimmen, Fahren, Waffen, Handschellen, Tragen, Erste Hilfe und Bewusstlosigkeit brechen ab.
- Es braucht eine freie Hand, für Pommes, Eintopf und Pizza beide. Ein Handy belegt die rechte Hand, ein Tablet beide.
- Wer den Artikel währenddessen verkauft, weglegt oder weitergibt, hört auf zu essen. Ein zweites Stück derselben Art zählt weiter.

## Arten

[`kinds.lua`](../games/linden/consume/kinds.lua) ordnet jeden Artikel einer Art zu. Eine größere Portion wiederholt dieselbe Bewegung öfter.

| Art | Artikel | Dauer |
| --- | --- | --- |
| Flasche | Wasser, Bier, Likör | 9 bis 12 s |
| Becher | Kaffee | 7,5 s |
| Strohhalm | Cola | 9 s |
| Aus der Hand | Apfel, Croissant, Käsebrot, Burger | 10 bis 12,5 s |
| Mit beiden Händen | Pommes, Eintopf, Pizza | 12,5 bis 17,5 s |
| Rauchen | Hafennebel, Zigaretten | 48 bis 60 s |
| Salbe | Wundsalbe | 5 s |
| Pflaster | Tiefblau | 3,5 s |
| Tropfen | Seeruh | 4 s |
| Tablette | Leuchtstaub, Mondflut, Schmerztabletten, Antibiotikum, Windstille und alles ohne Eintrag | 3 s |

Ein neuer Artikel gilt ohne Eintrag als Tablette. Bekommt er eine andere Art, braucht er dort eine Anzahl und in [`servings.lua`](../games/linden/consume/servings.lua) die Form in der Hand. Haltung und Neigung stehen in [`poses.lua`](../games/linden/consume/poses.lua), zusammen mit den Aufnahmen, nach denen sie entstanden sind.

Was man öffnet, ist beim Verbrauch offen. Bier und Likör verlieren den Korken, die Wasserflasche ihren Deckel, und der Pizzakarton steht auf und zeigt die Lücke des Stücks in der Hand. Kaffee trinkt man durch den Deckel. Die offene Flasche `konsum_wasser` entsteht im [Rezept des Ladens](../examples/shop/recipes.py), der Karton `pizzeria_karton_offen` in dem der [Pizzeria](../examples/pizzeria/opened.py). Burger, Brot und Croissant näht [`food.lua`](../games/linden/consume/food.lua) aus wenigen Umrissen zusammen.

## Prüfen

`roleplaycity test consume` prüft Regeln, Übertragung und dass jede Art bei beiden Körpern die Lippen trifft. Einen Bildbogen erzeugt `roleplaycity check3d konsum NAME 3 1.5 "1 water;2 stew" "0.5 4.9" "0.5 1.5"`, eine Szene mit Balken und Rauch `check3d konsum-welt smokecrown 6`.

`check3d konsum-kosten 3` vergleicht im Wechsel 30 Menschen mit leeren Händen, mit dem Artikel in der Hand und beim Verbrauch. Drei Läufe auf einem Mac mit 1.600 × 1.000 Pixeln und Grafikstufe 4: Am Server bleibt der Schritt bei 0,11 bis 0,15 ms, es ändert sich eine Zeile je Bild mehr, und je Person gehen 9,2 statt 2,7 Byte je Bild hinaus. Am Client dauert ein Bild 17,3 bis 18,3 ms statt 16,3 bis 18,3 ms, gegenüber dem bloßen Tragen rund 0,6 bis 0,7 ms länger.
