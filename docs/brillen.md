# Brillen aus Lindenholm

Beide erwachsenen Figuren tragen dieselben 44 Katalogmodelle. Bei fehlendem
`look.eyewear` oder dem Wert 1 bleibt die bisherige Auswahl aus
`look.glasses` (1 bis 4) aktiv. Die Nummern 2 bis 17, 34–35, 38–39 und
42–43 haben klare Gläser. Die Nummern 18 bis 33, 36–37, 40–41 und 44–45
haben getönte Gläser. `look.frameColor` wählt
die Farbe der Fassung und der Bügel aus `Fabrics.palette`. Gläser,
Scharniere und Einlagen behalten ihre Farbe.

## Werkstätten und Modelle

Der [Markenkatalog](../games/linden/brands/optics.lua) liefert je Werkstatt
`id`, `name`, `story`, `colors`, `slogan` und `logo`. Die erste Farbe ist der
Grundton, die zweite der Akzent. Die transparenten Zeichen sind 512 × 512 Pixel
groß. Aus der Modellnummer liefert `Eyewear.brand` die stabile Marken-ID und
`Eyewear.names` den vollständigen Anzeigenamen.

| Zeichen | Werkstatt und ID | Klare Gläser | Sonnenbrillen |
| --- | --- | --- | --- |
| <img src="../assets/brands/kaimetrik.png" width="72" alt="Sextant"> | Kaimetrik · `kaimetrik` | 2 Lot, 3 Wabe, 4 Feder, 5 Peilung, 38 Kleindruck, 42 Grenzlot | 18 Lotse, 19 Pegel, 20 Echolot, 21 Zenit, 36 Spätkurs |
| <img src="../assets/brands/bogenkoje.png" width="72" alt="Doppelbogen"> | Bogenkoje · `bogenkoje` | 6 Kontor, 7 Luke, 8 Lesedeck, 9 Klinker, 34 Flicksteg, 43 Kurzwelle | 22 Dampfer, 23 Kutter, 24 Bernstein, 25 Promenade, 40 Ofenexpress |
| <img src="../assets/brands/flutlauf.png" width="72" alt="Welle"> | Flutlauf · `flutlauf` | 10 Aufwind, 11 Kehrwasser, 12 Strömung, 13 Durchzug, 35 Spanflug, 39 Gischtfang | 26 Sprint, 27 Brecher, 28 Riff, 29 Leuchtspur, 44 Firnkante |
| <img src="../assets/brands/faltlicht.png" width="72" alt="Schmetterling"> | Faltlicht · `faltlicht` | 14 Fächer, 15 Prisma, 16 Silhouette, 17 Theater | 30 Bass, 31 Diva, 32 Loge XL, 33 Zugabe, 37 Rang Eins, 41 Samstagsball, 45 Nachhall |

Kaimetrik baut schmale Drahtfassungen und verschraubte, randlose Gläser.
Bei Bogenkoje sitzen Doppelnieten in kräftigen Bügeln. Die Brauen von
Kontor und Kutter laufen unten in einen dünnen Metallrand aus. Flutlauf
verwendet griffige Bügelenden und gebogene Sportgläser. Sprint, Brecher,
Leuchtspur, Spanflug und Nachhall haben eine durchgehende Scheibe mit Nasenausschnitt.
Faltlicht kombiniert Flügel, Facetten und Herzbögen mit einem kleinen Stern
am Bügel.

## Passform und Zeichenreihenfolge

[Eyewear.fit](../games/linden/character/accessories/eyewear.lua) erhält
`look, add, parts, targets, animated` aus der Garderobe. Vollmasken und
Maskottchen blenden die Brille aus. Bei den übrigen Figuren kommt die neue
Brille nach den Haarspitzen, wenn `targets.opening` zurückgesetzt ist. So
bleibt das Haar hinter transparenten Gläsern sichtbar.

Die gemeinsame Bibliothek lädt erst bei der ersten neuen Brille. Zwei Teile
pro Modell trennen die färbbare Fassung von Glas und Beschlägen. Beide
nutzen Oberfläche 9 und denselben Texturatlas. Für klare Gläser aktiviert
`variant = 1` die winkelabhängige Transparenz im rechten unteren Quadranten.
Die obere Hälfte enthält 16 getrennte Tönungen. Spätkurs nutzt die
Tönung von Echolot, Rang Eins die von Pegel, Ofenexpress die von Bernstein
und Samstagsball die von Lotse. Firnkante nutzt die Tönung von Sprint,
Nachhall die von Leuchtspur. Ein Farbwechsel benötigt keine neue Geometrie.

Fünf Formziele passen Höhe und Tiefe des Kopfes, Profil, Breite, Nasensteg
und Ohrhöhe an. Die Bügelenden bleiben beim Verschieben des Nasenstegs an
den Ohren. `Eyewear.rim(look)` gibt für die Maskennaht den Abstand unter
Augenhöhe in Millimetern vor. Die Maskengeometrie braucht daher auch die
Modellnummer im Cache-Schlüssel.

## Erzeugen und prüfen

Der [Generator](../scripts/characters/eyewear/build.py) liest die beiden
ausgelieferten Grundkörper aus `assets/characters`. Die
[Konturen](../scripts/characters/eyewear/profiles.py) sind in Millimetern
gezeichnet. Die [Zeichen](../scripts/characters/eyewear/logos.py) verwenden
den Vektorstift des Tattoostudios und die Farben aus dem Markenkatalog.

```sh
build/characters/venv/bin/python -B scripts/characters/eyewear/build.py
build/characters/venv/bin/python -B scripts/characters/eyewear/logos.py
luajit tests/eyewear.lua
build/characters/venv/bin/python -B tests/eyewear.py
build-gpu/roleplaycity check3d eyewear
```

Mit `--output build/brillen` schreibt der erste Befehl GLB und Materialatlas
separat. Der Lua-Test prüft die Marken, die Formziele und alle verfügbaren
Farben. Der Python-Test liest das fertige GLB und prüft Gelenke, Bügel,
Glasflächen, Tönungen und das Budget von 8 MiB.

Der [Grafiktest](../tests/eyewear_graphics.lua) wird mit dem Renderer des Studios
als `require("tests.eyewear_graphics")(renderer)` aufgerufen. Er schreibt
`build/brillen-klar.png` und `build/brillen-sonne.png` mit Namen und Nummern.
`build/brillen-sitz-klar.png` und `build/brillen-sitz-sonne.png` zeigen jedes
der ursprünglichen 32 Modelle auf dem jeweils anderen Kopf mit starken
Gesichtsvarianten, Masken, Kopfbedeckungen und Profilansichten.

Die [vier Ergänzungen](../scripts/characters/eyewear/editions.py) für Werkstatt
und Nachtleben zeigt `build/roleplaycity check3d jewellery brillen`. Mit
`brillensitz` am Ende erscheinen sie zusätzlich mit Cap und Maske.
[Hier stehen die Kombinationen und Fotoreferenzen](rollenmode-schmuck.md).

Die [Betriebsmodelle](betriebsmode-details.md) tragen die Nummern 38–41.
Die vier Fassungen für [Revierwechsel](reviermode-schmuck.md) mit den Nummern
42–45 zeigen `revierbrillen` und `reviermasken` im selben Grafiktest.
