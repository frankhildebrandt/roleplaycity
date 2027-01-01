# Mikrodetails auf Augenhöhe

`check3d microdetails` fotografiert 13 Außenansichten und zwölf
Motive in sieben Betrieben im unsichtbaren Spielclient.
Die Probe nutzt die Weltkacheln und die geparkten Fahrzeuge, läuft ohne
Server und Benutzerprofil und zeichnet kein HUD.

```sh
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --target roleplaycity --parallel 5
./build/roleplaycity check3d microdetails build/bezug
./build/roleplaycity check3d microdetails build/aussen outdoors
./build/roleplaycity check3d microdetails build/betriebe shops tag,nacht
./build/roleplaycity check3d microdetails build/auswahl lindesalon,sockel,klint-rohr tag,nass
./build/roleplaycity check3d microdetails build/licht lichtkegel,klint-licht nacht,nachtnass
```

Nach dem Ausgabeordner folgen Motive und Varianten. Beide Filter erlauben
`all` oder ganze Namen mit Komma ohne Leerzeichen. Weglassen wählt alle.
Motive aus beiden Kameralisten lassen sich frei kombinieren.
Für eine ganze Liste steht `outdoors` für die bisherigen 13 Außenansichten
(52 Bilder mit allen Varianten) und `shops` für die zwölf Motive in
den Betrieben (24 Bilder mit `tag,nacht`).
Leere, doppelte und unbekannte Namen brechen vor der Aufnahme ab.
Ohne Argumente entstehen 100 Bilder unter `build/mikrodetails`.
Für jeden Stand einen eigenen Ordner verwenden, da die Probe gleichnamige
PNGs wie `sockel-nass.png` überschreibt.

| Motiv | Worauf achten? |
| --- | --- |
| `sockel`, `fallrohr`, `pflanzen` | Übergang von der Fassade zum Gehweg, Wasser am Rohrauslauf und Kontakt der Kübel zum Boden |
| `bordstein`, `pflaster` | Gully und Bordsteinkante am Stadtring West, Wiederholungen und Flimmern entlang der Altstadtstraße |
| `laternenfuss`, `lichtkegel` | Fuß und ganze Leuchte am Lindenkai, Licht auf Baum, Gehweg und nasser Straße |
| `fels` | Verlauf der Materialgrenze zwischen Waldboden und steilem Fels am Adlerkamm |
| `klint-sockel`, `klint-rohr` | Verwitterte Ziegel, Plattenanschluss und Rohrhalterungen in Press Lane |
| `klint-mast`, `klint-licht`, `klint-bordstein` | Mastfuß am Leitsystem, Kreuzung bei Nacht und abgenutzter Bordstein in Ashbank |
| `lindesalon`, `lindefenster` | Bistrotische im Café Linde, Tassen, Vasen und Licht am Fenster |
| `wattfeintheke`, `wattfeinbuegeltisch` | Annahmetheke und Bügeltisch der Wäscherei Wattfein |
| `motellobby` | Gästebuch, Klingel und Schlüsselbrett im Motel Strandläufer |
| `autohausmusterost`, `autohausmusterwest` | Lackfächer auf den beiden Beratungstischen im Autohaus |
| `tiefgangwerkbank` | Schraubstock und Werkzeug auf der offenen Werkbank bei Tiefgang 12 |
| `kuttermondzapfhahn`, `kuttermondglaeser` | Zapfanlage und Gläser an der Bar im Kuttermond |
| `klinikempfang`, `klinikarbeitsplatz` | Empfang der Klinik Lindenholm von beiden Seiten |

`tag` und `nass` zeigen 15 Uhr, `nacht` und `nachtnass` 22 Uhr.
Die nassen Varianten setzen die Bodenfeuchte auf 1. Himmel und Uhrzeit
bleiben jeweils gleich, es fällt kein Regen. Die Animation steht bei Sekunde 12.
Das Bild hat 1440 × 900 Pixel bei Grafikstufe Hoch, 100 % Auflösung und
SMAA. Hitzeflimmern, Belichtungsanpassung, Bewegungs- und Tiefenunschärfe
sowie weiche Detailwechsel sind abgeschaltet.

Die Kameralisten für [Außenansichten](../tests/microdetails_views.lua)
und [Betriebe](../tests/microdetails_shops.lua) enthalten je Motiv eine Zeile.
`x, z` sind der Standpunkt mit 1,62 m Augenhöhe, `tx, tz` das Ziel und `h`
dessen Höhe über dem lokalen Boden in Metern. `fov` ist der vertikale
Öffnungswinkel in Grad. Pro Standort werden Detailstufen neu ermittelt.
Erst nach dem Laden von Kacheln und Horizont sowie dem Aufbau der
Lampenschatten speichert die Probe das Bild.

## Auswerten

Nach jeder Aufnahme verschiebt die Probe die Kamera über acht Bilder in
Schritten von 0,05 mm in X und 0,04 mm in Z. Ein Pixel zählt als instabil,
wenn mindestens dreimal ein Farbkanal um mehr als 40 von 255 springt.
Ab 130 instabilen Pixeln oder ganz ohne Bildänderung schlägt die Probe fehl.

Für einen zweiten Stand denselben Aufruf mit neuem Ordner wiederholen.
Der optionale Vergleich braucht Python 3 und Pillow.

```sh
./build/roleplaycity check3d microdetails build/neu
python3 tests/microdetails_pixels.py build/bezug build/neu
```

Der Vergleich verlangt zwei nichtleere Serien mit gleichen Dateinamen und
Bildgrößen. Er zeigt die mittlere absolute RGB-Abweichung und die Zahl der
Pixel mit mehr als 8 bzw. 40 Stufen Unterschied in mindestens einem Kanal.
Für kleine Änderungen denselben Grafiktreiber und dieselbe Auswahl verwenden.
Auch Wiederholungen können einzelne abweichende Pixel zeigen. Ob die
Oberflächen überzeugender wirken, lässt sich an den PNGs im direkten
Vergleich beurteilen.

## Rundgang über beide Inseln

`check3d rundgang` fotografiert alle 139 Ankunftsorte der Inselkarten auf Augenhöhe in vier Richtungen, mit der
Grafikstufe Ultra. So zeigt sich, was Spieler nach jeder Schnellreise und vor jedem Laden sehen.

```sh
./build/roleplaycity check3d rundgang build/rundgang
./build/roleplaycity check3d rundgang build/rundgang-nacht klint 14,22 rain klintc
python3 tests/arrivals_sheet.py build/rundgang build/rundgang/bogen
```

Nach dem Ordner folgen Insel (`lindenholm`, `klint`, `all`), Uhrzeiten, Wetter (`sun`, `clouds`, `rain`) und ein Teil
der Ortskennung. Ein voller Durchgang mit einer Uhrzeit dauert etwa sieben Minuten.
