# Zweitfaden am Kanalweg

Auf der [Inselkarte](insel.md#gebäude-auf-lindenholm) führt **Tab → Gebäude → Zweitfaden**
vor die grüne Doppeltür. Zu Fuß geht es vom Lindenkai über die westliche Kanalbrücke.
Folge der Klinkergasse am Schild mit der Garnrolle vorbei. Hinter den gestreiften
Markisen stehen Schaufensterpuppen auf alten Schubladenpodesten.

Die Eingangstür öffnet sich beim Herantreten. Mit **E** bedienst du die drei
Schiebetüren, setzt dich auf die Bank, den Stuhl am Nähtisch oder das WC und
stehst wieder auf. **K** öffnet im Laden und in der Umkleide die bestehende
[Anprobe](charaktere.md#kleidung-kombinieren). **Mitnehmen** übernimmt Stücke
und Farben kostenlos in die Garderobe. Die Auslage, die Kasse und der
Nähplatz dienen dem Rollenspiel. Die Anprobe verwendet den gemeinsamen
Kleiderkatalog. Lager und WC haben keinen Zugriff auf die Ladenauswahl.

<details>
<summary>Verstecktes Lager</summary>

Gehe im Lager an den Nähtisch. Stelle dich rechts vor das zweite Sortierregal
auf Höhe der Schachtel „Leinen“. Mit **E** schiebst du es zur Rückwand. Der
Durchgang bleibt offen, bis du das Regal wieder schließt. Aus dem Nebenraum
funktioniert **E** am selben Durchgang. Auch bei geschlossener Rückwand
kommst du so wieder heraus.

</details>

## Einbau und Quellen

Das [Kartenziel](../games/linden/island/venues.lua) ersetzt den Kulissenblock
bei X = −54 und Z = 43. Die Schwelle liegt bei X = −54 und Z = 51,5, der
Ankunftspunkt 4,7 m davor. Die Waschküchenrequisiten des Blocks stehen eine
Fassade weiter bei X = −79. Das Geschäft ist ebenerdig. Die Obergeschosse
gehören zur Stadtkulisse.

Der [Ladenaufbau](../games/linden/placements/zweitfaden/init.lua) stellt
[Verkaufsraum](../games/linden/placements/zweitfaden/sales.lua) und
[Nebenräume](../games/linden/placements/zweitfaden/rooms.lua) fest auf die Insel.
Positive Tiefe im [Gebäudeplan](../examples/zweitfaden/shell.py) entspricht
negativem lokalem Z im Spiel. Die drei Innentüren fahren je 1,38 m in eine
Wandtasche. Das Regal bewegt sich mit Inhalt und Kollisionskörper um 1,78 m
entlang der Wand. Die Doppeltür nutzt die gemeinsame Eingangssteuerung.

Die folgenden 19 Modelle sind einzeln im Objektkatalog verfügbar. Der
[Generator](../examples/zweitfaden/build.py) zeichnet die Garnrolle, die
[Textilien mit Nähten, Flicken und abgetragenen Säumen](../examples/zweitfaden/textiles.py)
und die übrigen Texturen lokal.

| Teil | Objekt-IDs |
| --- | --- |
| Hülle und Schiebetür | `zweitfaden_haus`, `zweitfaden_tuer` |
| Schilder und Bilder | `zweitfaden_schriftzug`, `zweitfaden_ausleger`, `zweitfaden_aufsteller`, `zweitfaden_schilder`, `zweitfaden_stoffbilder` |
| Kleiderständer und Pullover | `zweitfaden_jeans`, `zweitfaden_kleider`, `zweitfaden_strick`, `zweitfaden_stapel` |
| Möbel und Teppich | `zweitfaden_theke`, `zweitfaden_podest`, `zweitfaden_tisch`, `zweitfaden_laeufer`, `zweitfaden_truhe` |
| Lager und Werkstatt | `zweitfaden_sortierregal`, `zweitfaden_naehmaschine`, `zweitfaden_spenden` |

Die 19 neuen Modelle kommen 42-mal vor. Dazu kommen 51 Platzierungen
bestehender Modelle, darunter die Puppen der Modehäuser, die Lampen,
Kassengeräte, Pflanzen und Sanitärobjekte. Alle 93 Platzierungen zusammen
haben je nach Detailstufe 112.214, 44.294 oder 9.444 Dreiecke vor der
Sichtprüfung. Jeder bestückte Kleiderständer belegt eine Materialgruppe.

## Bauen und prüfen

Das Projekt verwendet Python mit NumPy und den [Modellbaupaketen](../examples/shop/requirements.txt).
Die Quell-GLBs mit drei Detailstufen und separaten Kollisionskörpern entstehen
im Arbeitsordner. Der Import aktualisiert die Modelldatei und das Manifest
jeder ID in `assets/objects`. Mit `--output build/zweitfaden/objects` lässt sich
der Katalog zunächst getrennt erzeugen.

```sh
python3 examples/zweitfaden/build.py --work build/zweitfaden/source
./build/roleplaycity test zweitfaden
./build/roleplaycity test doors
./build/roleplaycity test venues
./build/roleplaycity test alleys
./build/roleplaycity test gardens
./build/roleplaycity check3d zweitfaden
```

Der [Laufwegtest](../tests/zweitfaden.lua) prüft Pflaster, Türen, alle drei
Sitzplätze, Anprobe, Besitz und beide Seiten des Regals. Der
[Grundrisstest](../tests/zweitfaden_plan.lua) prüft die fünf Räume im
10-cm-Raster mit Spielerradius. Der [Grafiktest](../tests/zweitfaden_graphics.lua)
speichert 18 Spielansichten unter `build/zweitfaden`, darunter Tag und Abend,
das geschlossene und geöffnete Regal und ein Gast am Nähtisch.
