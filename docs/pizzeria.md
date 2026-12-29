# Pizzeria Glutmöwe

Wähle auf der Inselkarte unter **Gebäude** die **Pizzeria Glutmöwe**.
Der Klinkerweg führt von der Färbergasse durch die automatische Doppeltür.
An den vier Fenstertischen sitzen jeweils vier Gäste, an den beiden runden
Tischen jeweils zwei. Mit **E** setzt du dich hin, stehst auf und bedienst
die fünf Schiebetüren von beiden Seiten.

Links von der Theke liegt die Küche. Beim Ausgeben der Pizza hast du den
Holzofen hinter dir und die Speisekarte neben dem Durchgang. Von der
Küche kommst du in den Kühlraum, die Umkleide und das Büro. Das Gäste-WC
erreichst du direkt vom Gastraum aus.

Zwischen WC und Küche führen 15 Stufen hinunter in den Weinkeller. Unten
geht es nach rechts um den Pfeiler zur Fassprobe. Vier Gäste haben am
Tisch zwischen den Flaschenregalen Platz. Zusammen mit den beiden Plätzen
auf der Umkleidebank, dem Bürostuhl und dem WC gibt es 28 Sitzplätze.

## Pizza mitnehmen

Stell dich im Gastraum vor die Holztheke mit den Pizzen. Öffne mit **I** die Garderobe
und mit **B** die Taschen. Ziehe die Pizza in den Warenkorb und bestätige den Einkauf.
Du kannst bar oder vom Konto zahlen. Ein Karton belegt zwei Felder nebeneinander.
Mit Rechtsklick im Inventar kannst du die Pizza essen oder auf eine Schnelltaste legen.

| Pizza | Belag | Preis |
|---|---|---:|
| Möwenrot | Tomate, Mozzarella, Basilikum | 9,50 € |
| Sturmflut | Scharfe Salami, Chili, Oliven | 12,50 € |
| Deichgrün | Zucchini, Pesto, Rucola | 11,00 € |
| Leuchtfeuer | Paprika, Salsiccia, Knoblauch | 13,00 € |

Die Uhrzeit auf der Tafel ist für das Rollenspiel gedacht. Die Kasse bleibt den ganzen Tag offen.

## Lage und Ebenen

Der [Karteneintrag](../games/linden/island/venues.lua) setzt die Türmitte auf
X = 41, Z = 188 und dreht das Haus um −90°. Der Ankunftspunkt liegt 6,8 m
vor der Tür. Im [Gebäudeplan](../games/linden/placements/pizzeria/init.lua)
führt die lokale negative Z-Achse ins Haus. Im Modellbau entspricht das
der positiven Y-Achse.

Die [Treppe](../games/linden/placements/pizzeria/cellar.lua) fällt auf
4,50 m um 2,70 m ab. Die [Etagensteuerung](../games/linden/levels.lua)
verwendet für die zweite Ebene und die Treppe dieselben Kennungen wie
beim Motel. Den Höhenunterschied mit Vorzeichen liefert die jeweilige
Geschossfläche. Damit funktionieren gespeicherte Positionen, Sitzplätze
und Kollision im Keller mit dem bestehenden Spielformat.

Der [Aushub](../games/linden/island/cellar.lua) senkt das sichtbare
Geländeraster unter der Bodenplatte ab und lässt die Kamera ins Gewölbe
blicken. Die ebene Lauffläche im Erdgeschoss bleibt erhalten. Bei einem
Umbau den westwärts gerichteten Grundriss, die Deckenaussparung und den
Aushub im Zwei-Meter-Raster zusammen prüfen.

## Modelle und Tests

Die [Rezepte](../examples/pizzeria/build.py) erzeugen 34 einzeln im
Baukatalog verfügbare Modelle. Am Standort sind sie mit dem Haus fest
verbunden. Die Schiebetüren und den Etagenwechsel richtet die Lua-Gruppe ein.
Die Tische und Stühle sowie ein Teil der Küchenausstattung kommen aus
[Kutter & Klee](restaurant.md).

| Bereich | Objekt-IDs |
| --- | --- |
| Haus und Fensterfront | `pizzeria_haus`, `pizzeria_ausbau`, `pizzeria_tuer`, `pizzeria_markise` |
| Hausmarke und Karten | `pizzeria_moewe`, `pizzeria_schild`, `pizzeria_tafel`, `pizzeria_karte` |
| Wegweiser | `pizzeria_schild_wc`, `pizzeria_schild_keller`, `pizzeria_schild_kueche`, `pizzeria_schild_kuehlraum`, `pizzeria_schild_umkleide`, `pizzeria_schild_buero` |
| Service | `pizzeria_theke`, `pizzeria_laeufer`, `pizzeria_kerze`, `pizzeria_rotwein`, `pizzeria_moewenrot`, `pizzeria_karton` |
| Küche und Personal | `pizzeria_ofen`, `pizzeria_schieber`, `pizzeria_zutaten`, `pizzeria_teiglinge`, `pizzeria_basilikum`, `pizzeria_kuehlregal`, `pizzeria_aggregat`, `pizzeria_spinde`, `pizzeria_schuerzen` |
| Weinkeller | `pizzeria_treppe`, `pizzeria_keller`, `pizzeria_weinregal`, `pizzeria_fass`, `pizzeria_fassprobe` |

Für den Neubau benötigst du Python ab 3.11 mit NumPy und den Paketen aus
[requirements.txt](../examples/shop/requirements.txt). Als letztes Argument
kannst du eine einzelne Objekt-ID angeben.

```sh
python3 examples/pizzeria/build.py --work build/pizzeria/work
./build/roleplaycity test pizzeria
./build/roleplaycity check3d pizzeria build/pizzeria/views
```

Der [Spieltest](../tests/pizzeria.lua) prüft den Straßenanschluss und die
Kollisionskörper, geht durch alle Türen und steigt im Gehen und Laufen
beidseitig die Treppe hinunter und wieder hinauf. Ein Raster mit 10 cm
Abstand prüft die freien Flächen und die Nutzung aller Plätze. Der
[3D-Test](../tests/pizzeria_graphics.lua) speichert die Ansichten aus
Augenhöhe einschließlich der Sitzproben im Gastraum und im Keller.
