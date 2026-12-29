# Rollenmode 01 · Wäsche und Strick

Im Laden findest du die Gruppe **Rollenmode** unter **Wäsche → BHs**,
**Wäsche → Slips**, **Beine → Strümpfe** und **Beine → Socken**. Mit
**Übernehmen** probierst du das Teil im Entwurf an. **Mitnehmen** schaltet
die gewählten Teile einzeln frei. Wie bei der bisherigen Kleidung bleiben
Bargeld und Konto unverändert. Alle 13 Modelle passen auf beide erwachsenen
Grundformen und lassen sich unabhängig färben und kombinieren.

![Deichfaden, Krachgarn und Taktstrom in der verdeckten Studioaufnahme, jeweils auf beiden Grundformen](rollenmode-waesche.png)

## Drei Kombinationen

Die Nummern sind die gespeicherten IDs. Im Auswahlfenster steht etwa
Oberteil 24 an Position 23, weil die Studioform einen eigenen Platz hat.
Die Fotogalerien zeigen jeweils das untersuchte Schnitt- oder Materialdetail.
Schnitte, Muster und fiktive Namen sind Eigenentwürfe. Es wurden keine
externen Bilder, Texturen oder Logos übernommen.

| Platz und ID | Modell | Details und Fotoreferenz |
| --- | --- | --- |
| Oben 24 | Deichfaden · Knopfleiste | Langes Thermohemd mit drei modellierten Knöpfen und seitlichem Flicken. [Waffelstrick und Leiste](https://shoplizardthicket.com/products/julia-blue-waffle-knit-henley-tank) |
| Unten 19 | Deichfaden · Thermohose | [Dreiviertelbein](https://www.ridgemerino.com/products/mens-inversion-heavyweight-merino-wool-base-layer-bottoms-3-4-length) mit rostfarbenem Einsatz am rechten Knie und hellen [Reparaturstichen](https://www.overstorymending.co.uk/visible-mends). |
| Strümpfe 24 | Deichfaden · Schienbein | Der gerippte [Schienbeineinsatz](https://www.sidas.com/products/938-ski-protect-evo) läuft zum Knöchel schmal zu. Eine feine orange Linie fasst ihn ein. |
| Oben 25 | Krachgarn · Karree | Kurzes [Rippstricktop](https://oldnavy.gap.com/browse/product.do?pid=416556012) mit eckigem Ausschnitt, schräger Passe und breiten Querstreifen. |
| Unten 20 | Krachgarn · Rippboxer | [Hoch sitzende Strickshorts](https://www.asos.com/us/asos-design/asos-design-striped-rib-knit-shorts-in-blue-part-of-a-set/prd/208952907) mit dunklen Seitenteilen und schrägem Beinsaum. |
| Strümpfe 25 | Krachgarn · Versatz | [Blockringel](https://sockdreams.com/collections/thigh-highs-otks/products/super-stripes-knee-socks) im Grobstrick, je Bein um eine halbe Reihe versetzt. Kreuzstiche schließen die Außenseite. |
| Oben 26 | Taktstrom · Blitz | [Hoch geschlossene Front](https://www.asos.com/us/4505/4505-active-slightly-cropped-high-neck-tank-top-in-white/prd/209845957), [Racerback](https://athleta.gap.com/browse/product.do?pid=6590322120002), schräger Saum und zwei mintfarbene Paspeln im V. |
| Unten 21 | Taktstrom · Sprint | Radler mit geschwungenen Seitenbahnen. Die [Kontrastpaspeln](https://www.anna-kaci.com/products/jn8703) folgen der äußeren Oberschenkellinie. |
| Strümpfe 26 | Taktstrom · Laserspur | Zwei feine Winkel laufen vom Schienbein um den [Sportschaft](https://uk.stance.com/products/run-light-over-the-calf-sock-black) bis zur Wade. |

Die drei Schäfte bleiben auch mit gespeicherten Feinstrumpf- und Netzgeweben
blickdicht. Die Gewebewahl bleibt beim Wechsel zurück zu den bisherigen
Strümpfen erhalten. Der feine Standardabschluss ist bei diesen Modellen
10 mm breit. Alle 16 Abschlüsse sind weiterhin wählbar.

## Vier Paar Socken

![Bootssocke, Ska, Puls und Raute auf beiden Grundformen ohne Schuhe](rollenmode-socken.png)

| ID | Modell | Details und Fotoreferenz |
| --- | --- | --- |
| 5 | Deichfaden · Bootssocke | [Melierte Wolle](https://campagnard.ca/products/al00164_bas_duray_laine_gris_noir), heller Rippbund und rostfarbene [Verstärkungen an Spitze und Ferse](https://darntough.com/products/mens-merino-wool-stanley-k-boot-cushioned-lightweight-work-socks). |
| 6 | Krachgarn · Ska | [Schachbrett](https://www.vans.com/en-us/p/accessories/socks-5510/ticker-socks-VN0A49ZDBKC) am Schaft, dunkle Kappe und rote Ferse mit passender Linie am Bund. |
| 7 | Taktstrom · Puls | Zwei schräge Leuchtstreifen, helle Spitze und dunkles [Stützband über dem Rist](https://darntough.com/products/womens-merino-wool-element-quarter-cushioned-lightweight-running-socks). |
| 8 | Molenklub · Raute | Petrolfarbene [Argyle-Rauten](https://sockologie.com/products/argyle-mens-crew-socks-socksmith) mit gekreuzten hellen Fäden und ockerfarbener Ferse und Spitze. |

Socken liegen außen auf dem Strumpf. Unter der langen Hose oder einem
Stiefel kann das Bündchen verdeckt sein. Die Nahansicht nimmt die Schuhe
nur für die Vorschau ab. Bei der Thermohose zeigt sie auch den Knieflicken.

## Technik und Prüfung

Die [Schnitte](../scripts/characters/underwear/shifts.py) liegen in zwei
eigenen Bibliotheken. Arme und Übergänge zur bisherigen Kleidung kommen
weiterhin aus den ursprünglichen Bibliotheken. Die [Strümpfe](../shaders/stocking_knits.glsl)
folgen der Beinform. Die [Socken](../shaders/knitwear.glsl) verwenden die
vorhandenen Fußformen für den jeweiligen Schuh.

Bei Socken bleiben die beiden niedrigen Bits neben Hals und Hut. Das
zusätzliche Bit im Detailanhang unterscheidet 5–8 von 1–4. Bei altem
Spielstand ist es null. Alle acht Paare nutzen die bereits reservierten
Besitzbits. Die beiden Strumpfhosen behalten die IDs 22 und 23.

Mit vorbereiteten [Quelldaten](waesche.md#neu-bauen-und-prüfen) baut
`--shifts` nur die neue Kollektion. Die Passformtests brauchen NumPy, der
Bildvergleich zusätzlich Pillow.

```sh
build/characters/venv/bin/python -B scripts/characters/underwear/build.py --shifts
build/characters/venv/bin/python -B tests/underwear_assets.py
build/characters/venv/bin/python -B tests/underwear_waist.py
build/characters/venv/bin/python -B tests/stockings_fit.py
./build/roleplaycity test underwear
./build/roleplaycity test stockings
./build/roleplaycity test stockings_wardrobe
./build/roleplaycity check3d underwear shifts
python3 -B tests/shifts_pixels.py build
```

Der [Ladentest](../tests/shifts_wardrobe.lua) prüft die Anprobe, die
Einzelfreigabe, beide Speicherformate und den unveränderten Kontostand.
Der [Grafiktest](../tests/shifts_graphics.lua) zeichnet bekleidete Figuren
im unsichtbaren Fenster. Unter `build/rollenmode-*.png` liegen Vorder- und
Rückansichten, Bewegung, vier Anproben und die Bildpaare für den
[Vergleich von Muster und Deckkraft](../tests/shifts_pixels.py).
