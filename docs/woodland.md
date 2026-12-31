# Fünf Spielorte im Westen von Lindenholm

Die fünf Gruppen stehen fest in der Spielwelt. Alle 33 neuen Modelle sind auch
einzeln im Baukatalog verfügbar. Honigverkauf, Säge und Bäder sind RP-Kulissen
ohne Warenwirtschaft. Die Sitzplätze verwenden die normale Benutzen-Aktion.

| Ort | ID | Zugang | Sitze |
|---|---|---|---:|
| Sägewerk Balkenbruch | `saege` | Alte Forststraße, beide Hallentore | 4 |
| Waldkiosk Letzte Runde | `rast` | Vom Weidenring auf den Alten Kurweg, zwei Einstiege am Bus | 9 |
| Imkerei Wabengold | `wabe` | Südspange, Verkauf unter der Markise und Schleuderraum rechts | 6 |
| Waldtheater Farnbogen | `farn` | Vom Westbogen über den Farnstieg durch die Ränge zur Bühne | 56 + 1 hinter der Bühne |
| Kurklinik Blassquell | `quelle` | Ende des Alten Kurwegs, Wintergarten auch über die Aufnahme | 10 |

Die [Ankunftspunkte](../games/linden/places/woodland.lua) verwenden Radiant.
In den [Platzierungen](../games/linden/places/woodland) weist die lokale
positive Z-Achse zurück zum Weg. Drehungen einzelner Objekte stehen in Grad.
`grounds.lua` definiert Wege, Beläge und Geländehöhen einschließlich der Ränge.

## Modelle

| Gruppe | IDs |
|---|---|
| Sägewerk | `wald_halle`, `wald_saegewerk`, `wald_abscheider`, `wald_rundholz`, `wald_gatter` |
| Kiosk und Bus | `wald_kiosk`, `wald_letzte_runde`, `wald_haltestelle`, `wald_linienbus` |
| Imkerei | `wald_imkerei`, `wald_wabengold`, `wald_stock_gelb`, `wald_stock_blau`, `wald_schleuder`, `wald_wabe`, `wald_honig` |
| Theater | `wald_buehne`, `wald_rangbank`, `wald_rampe`, `wald_leuchtfeuer`, `wald_spielplan` |
| Klinik | `wald_kurklinik`, `wald_badehaus`, `wald_wintergarten`, `wald_eisenbett`, `wald_sole`, `wald_baederplan`, `wald_akten`, `wald_ranken`, `wald_farn` |
| Mehrfach verwendet | `wald_kasse`, `wald_efeu`, `wald_blumen` |

## Bauen und prüfen

Der [Builder](../examples/woodland/build.py) braucht Python ab 3.11, NumPy
und die [Pakete des Shops](../examples/shop/requirements.txt). Er schreibt
die Quellmodelle mit drei Detailstufen und Kollisionsboxen nach
`build/woodland/work`. Mit `--output` landet der Probeimport in einem eigenen
Verzeichnis. Ohne diese Option aktualisiert er Modell und Manifest unter
`assets/objects`. Ohne Modell-ID baut er alle 33 Modelle.

```sh
python3 examples/woodland/build.py --output build/woodland/probe
python3 examples/woodland/build.py wald_rangbank
./build/roleplaycity test woodland
./build/roleplaycity check3d woodland build/woodland/views
```

Der Spieltest prüft Anreisen, Laufwege mit geparkten Fahrzeugen, Hindernisse,
Sitzen, Aufstehen und die freie Sicht der 56 Gäste auf die Bühnenmitte. Der
Grafiktest erstellt 41 Ansichten mit dem Spielclient und meldet die gezeichneten
Objekte, Materialgruppen und Dreiecke pro Aufnahme. Eine zusätzliche Orts-ID
wie `farn` am Ende des Grafikbefehls beschränkt den Durchlauf auf diesen Ort.

Für das Sägewerk gibt es zwei Vergleiche aus derselben Kamera, jeweils um 14 und
21:30 Uhr mit 840 × 540 Punkten oder einem ganzzahligen Vielfachen:

```sh
./build/roleplaycity check3d woodland build/woodland/views saege referenz
./build/roleplaycity check3d woodland build/woodland/views saege spiel
```

`referenz` zeichnet ohne Grafikprofil. Leuchten, Oberflächenglanz und HDR sind
aus, das Bild zeigt Form und Farbtextur. `spiel` nimmt über
[film.lua](../tests/film.lua) die Voreinstellung des Spiels, das Profil
**Mittel**. Leuchten, Oberflächenglanz, Sonnen- und Lampenschatten sind an. Die
gespeicherten Einstellungen bleiben unberührt. Variablen wie `RPC_FILM` dürfen
nicht gesetzt sein. Vor jeder Aufnahme laufen 64 Bilder, bis Lampenschatten,
Gras und Belichtung fertig sind.

**Ultra** schaltet für diese Ansicht keine weitere Materialwirkung ein. Es
verfeinert Sonnenschatten, Kontaktschatten, Lichtschein, Spiegelungen und die
prozeduralen Materialien des Geländes und zeigt mehr Ferne. Halle und Säge
stehen in beiden Profilen auf der feinsten Stufe. Mittel zeigt deshalb, was
neue Spieler ohne Änderung sehen.
