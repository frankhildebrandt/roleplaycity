# Brautmode für Linden

Die Abendmode umfasst 20 zusätzliche Brautkleider für beide erwachsenen
Grundkörper. Ihre Nummern in [Look.dress](../games/linden/character/bridal.lua)
bleiben auch beim Wechsel der Kategorie erhalten. Die Nummern 38–47 gehören
zur Clubmode. Alle Brautkleider nutzen die [16 Farben und 64 Stoffmuster](stoffe.md)
einschließlich Uni. Elfenbein eignet sich für die erste Anprobe. Borten,
Schnürungen und Schmuck setzen eigene Akzente auf dem gewählten Grundstoff.

| Nr. | Name | Schnitt und Besatz |
| ---: | --- | --- |
| 26 | Morgenlicht | Schlichtes, knöchellanges Kleid mit Rundhals und kleiner Schleife am Rücken |
| 27 | Standesamt | U-Boot-Ausschnitt, halblange Ärmel, drei seitliche Knöpfe und schräger Kniesaum |
| 28 | Schwanensee | Hoher Hals, überlappende Spitzenpasse, lange Ärmel und elf Rückenknöpfe |
| 29 | Seidenfächer | Ein Ärmel, vier zur Schulterblüte geraffte Bänder und schwingender Schrägsaum |
| 30 | Sirene | Trägerlose Herzkorsage mit vier Stäben, Rückenschnürung und ausgestelltem Meerjungfrauenrock |
| 31 | Flammenkuss | Schmale Träger, tiefer V-Rücken, seitliche Raffung und hoher Beinausschnitt |
| 32 | Rosengarten | Karree, gefältelte Puffärmel, Blütengürtel, Rückenschleife und gestufte Bogenspitze |
| 33 | Perlentanz | Ärmelloses Karree, zwei Perlenbögen, große Rückenschleife und dreistufiger Rock |
| 34 | Wolkenschloss | Ballonärmel, geschnürtes Mieder, breite Schleife und fünf Spitzenstufen |
| 35 | Pfauenrad | Rückenfächer mit 14 Augen, kurzer Vorderrock und lange Schleppe mit eingesetzten Keilen |
| 36 | Konfetti | Sehr kurzer Glockenrock, Rüsche, Spitzensaum und Schleife vorn |
| 37 | Mitternacht | Enger Mini mit einem langen Ärmel, Blütenraffung und geschnürtem Rücken |
| 48 | Kristallbruch | Trägerlose Zackenlinie, elf ungleiche Kristallspitzen am Rücken und gezackter Rock |
| 49 | Wirbelsturm | Einseitiger Ärmel, gewundenes Schulterband und verdrehte Rockstufen |
| 50 | Feuerlilie | Trägerloses Blütenmieder, neun gewölbte Rückenblätter und geschwungener Blütensaum |
| 51 | Sonnenfinsternis | Hoher Kragen, Strahlenring hinter dem Kopf und breiter Kontrastsaum |
| 52 | Fächerkragen | Zwei hochstehende Fächer mit je sieben Falten, Blütenschließe und schmalen Ärmeln |
| 53 | Blütenmantel | Schulterfreier Bardot-Ausschnitt mit 17 Blüten an Ärmeln, Ausschnitt und Rücken |
| 54 | Bandgeflecht | Gekreuzte Träger, offener Rücken und acht erhaben verflochtene Bänder am Mieder |
| 55 | Flügelschlag | Drei gewellte Flügel pro Oberarm, dreifaches V auf der Brust und seitlich hochgezogener Saum |

## Aufbau und Prüfung

Die [Schnitte](../scripts/characters/bridal/cuts.py) sind eigene Entwürfe.
Gelenke und Passform folgen dem CC0-Grundkörper von MakeHuman. Jedes
`bridal-*.glb` enthält pro Nummer den Stoff `dressN` und die zugehörige
freie Haut `dressTrimN`. Die [Kleiderbibliothek](kleider.md) stellt für
alle Schnitte einmal je Körper die Beine `dressLegs` und die blickdichten,
einfarbigen `danceShorts` bereit. Der Saum bleibt offen und ist schmal
nach innen umgeschlagen. Die Hüft- und Kniehöhen für die Drapierung teilen
sich im GLB denselben Datenblock. Beide Brautbibliotheken belegen 25,85 MiB.

Bei Standesamt, Mitternacht, Wirbelsturm und Blütenmantel läuft die Haut
vier Zentimeter unter dem offenen Ärmel weiter. Am Blütenmantel reicht der
Ärmel dafür bis knapp vor den Ellbogen. Bei Mitternacht und Wirbelsturm
bleibt der linke Arm frei.

Mit vorbereiteten Charakterdaten und der Python-Umgebung aus dem
[Kleiderbau](kleider.md) lassen sich die Modelle neu erzeugen und prüfen.

```sh
build/characters/venv/bin/python -B scripts/characters/bridal/build.py
build/characters/venv/bin/python -B tests/bridal.py
build/characters/venv/bin/python -B tests/drape_fit.py
build-gl/roleplaycity check3d bridal
build-gpu/roleplaycity check3d bridal
```

Der Generator schreibt nur die beiden Brautbibliotheken. Mit `--output`
kann die Ausgabe in ein separates Verzeichnis gehen. Der Python-Test
prüft unter anderem die Hautnähte, die unterschiedlichen Saumkonturen
und die Abdeckung von Becken und Rumpf an 63 Körperformen im Stand und
bei gebeugter Hüfte. `drape_fit.py` prüft den [Stofffall](kleider.md#lokaler-bau-und-prüfung)
aller Kleider und Röcke.

Der Grafiktest prüft die gespeicherten Looks und die Materialwahl aller
40.960 Kombinationen aus Körper, Schnitt, Farbe und Muster. Er rendert
eine Auswahl als Bildtafeln unter `build/bridal-*.png`. Die Reihen
`front`, `back` und `color` zeigen die Schnitte mit gleicher Kamera.
`seat`, `lap-heights`, `walk` und `sprint` zeigen den Stoff in Bewegung
und im Sitzen. Für Details am Oberkörper gibt es die Nahaufnahmen
`corset`, `creative` und `shoulder`. Bei extremen Proportionen und Gesten
sind wie bei den übrigen Kleidern einzelne Stoffkontakte möglich.
