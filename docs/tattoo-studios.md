# Tätowierläden auf Lindenholm

| Ziel auf der Inselkarte | Adresse | Türmitte (X, Z) | Ausrichtung | Arbeitsplätze |
| --- | --- | --- | --- | --- |
| **Stich & Sturm** (`stich`) | Fischerweg, Westhafen | −3524, −711 | 0° | 2 |
| **Mohn & Tinte** (`mohn`) | Kaiweg, Südhafen | 525, 3484 | 180° | 1 |

Im Westhafen erkennst du das Backsteinhaus am Bullauge im blauen Giebel und am Anker über dem Eingang. Hinter der roten Wartebank beginnt die Motivwand mit der Schwalbe. Im Süden weisen gestreifte Markisen und eine Mohnblüte den Weg. Im hellen Atelier stehen zwei Sessel am Fenster und ein einzelner grüner Behandlungsstuhl unter der Ringleuchte.

Geh vom Ankunftspunkt gerade auf die Doppeltür zu. Sie öffnet sich beim Herantreten und schließt hinter dir. Mit **E** kannst du die Tür auch von Hand bedienen, dich setzen und wieder aufstehen. Das WC liegt hinter dem Empfang. Stell dich zum Öffnen oder Schließen mit **E** direkt vor die Schiebetür. Sie lässt sich von beiden Seiten bedienen und hat kein Schloss. Die Instrumente auf dem Arbeitsschrank und das Terminbuch sind Dekoration.

## Eine Tätowierung auswählen

Stell dich im Verkaufsraum hin und drücke **K**. Mit **Q** und **E** wechselst du zwischen 48 Körperstellen. Die sechs Reiter springen direkt zu einer Körpergruppe. Auf der Motivleiste blätterst du durch vier Seiten mit je acht eigenen Zeichnungen. Beide Studios führen die vollständige Auswahl. Alle Tinten sind für alle Figuren verfügbar.

Wähle ein Motiv und eine von acht Tinten. Die Felder darunter regeln Größe, Drehung und Lage. Mit der Maus drehst du die Vorschau und zoomst per Mausrad. Die Leertaste wechselt zwischen Detail und ganzer Figur. **V** zeigt das Motiv unter der eigenen Kleidung oder im blickdichten Studio-Outfit. Bei Kopf und Oberkörper blendet die Studioansicht störende Haare zeitweise aus.

Pro Stelle ist ein Motiv möglich. Rücktaste entfernt es, **Z** nimmt Änderungen zurück. **Esc** verwirft den Entwurf. Erst **Speichern** oder **Enter** bestätigt alle Änderungen. Der Server prüft den Standort und sichert das Ergebnis im Charakterprofil. Beim Verlassen des Studios bleiben die Motive auf der Haut. Ein vollständiger Charakterreset entfernt sie. Eine Preisabbuchung gibt es bisher nicht.

## Einbau und Schnittstelle

Die [Standorte](../games/linden/tattoos/studios.lua) enthalten die Schwellen und die Ankunftsabstände. Die Insel übernimmt beide als Ziele mit `service = "tattoo"`. Die [Gebäudegruppen](../games/linden/placements/tattoo/init.lua) platzieren Hüllen, Möbel, Türblätter und acht Lichtquellen je Standort. Die Eingangstüren nutzen die [Türliste](../games/linden/placements/eingangstueren.lua). Server und Client brauchen dieselben Platzierungen in derselben Reihenfolge. Die festen Gruppen bleiben außerhalb des vom Workshop erzeugten Bauplans.

`require("games.linden.tattoos.studios").at(player)` liefert im Hauptraum von Stich & Sturm `1`, bei Mohn & Tinte `2`. Auf der Schwelle, im WC, auf anderen Etagen und draußen liefert die Funktion `nil`. `center(1)` und `center(2)` geben jeweils eine neue freie Position mit `x`, `z`, `yaw` im Bogenmaß und `floor = 0` zurück. Das Modul lädt keine Spielinstanz.

## Modelle neu bauen

Der [Builder](../examples/tattoo/build.py) verwendet den Greenware-Export des Restaurants und den gemeinsamen Objektimport. [Wandmalerei](../examples/tattoo/paint.py), [Motivblätter](../examples/tattoo/flash.py), [Schilder](../examples/tattoo/signs.py) und [Oberflächen](../examples/tattoo/finishes.py) entstehen aus den lokalen Quellen. Für einen Neubau braucht die Python-Umgebung ab Version 3.11 NumPy und die Pakete aus [examples/shop/requirements.txt](../examples/shop/requirements.txt).

```sh
python3 examples/tattoo/build.py --work build-next-tattoo-shops/work
```

Der Befehl erzeugt je ID eine Quell-GLB im Arbeitsverzeichnis und aktualisiert im Objektkatalog das Paar `model.glb` und `manifest.lua`. Einzelne IDs können direkt nach `build.py` stehen. Mit `--output build-next-tattoo-shops/objects` lässt sich ein Probeimport getrennt vom Katalog ausführen.

| Teil | Westhafen | Südhafen |
| --- | --- | --- |
| Hülle | `tattoo_haus_stich` | `tattoo_haus_mohn` |
| Fassade | `tattoo_schild_stich` | `tattoo_schild_mohn` |
| Ausleger | `tattoo_ausleger_stich` | `tattoo_ausleger_mohn` |
| Motivrahmen | `tattoo_motive_stich` | `tattoo_motive_mohn` |
| Stuhl | `tattoo_stuhl_stich` | `tattoo_stuhl_mohn` |

Beide Studios nutzen `tattoo_leuchte`, `tattoo_schrank`, `tattoo_farben` und `tattoo_stift`. Im Süden kommt zweimal `tattoo_markise` dazu. Die 15 Modelle stehen einzeln im Workshop bereit. Die [Raumausstattung](../games/linden/placements/tattoo/rooms.lua) und die [Arbeitsplätze](../games/linden/placements/tattoo/work.lua) kombinieren sie mit vorhandenem Mobiliar aus Salon, Klinik, Kneipe, Motel und Wache.

## Lokal prüfen

```sh
./build-public/roleplaycity test tattoos
./build-public/roleplaycity check3d tattoos
./build-public/roleplaycity test tattoo_studios
./build-public/roleplaycity test venues
./build-public/roleplaycity test island
./build-public/roleplaycity test vehicles
./build-public/roleplaycity test doors
./build-public/roleplaycity check3d tattoo_studios build-next-tattoo-shops/views
```

Der [Spieltest](../tests/tattoo_studios.lua) tastet die Räume mit Spielerradius auf einem 10-cm-Raster ab. Bei geschlossenen Türen muss jeder freie Punkt vom Eingang oder von der Innenseite der WC-Tür erreichbar sein. Der Test prüft auch Belegung und Aufstehen für alle elf Sitzplätze. Der [verdeckte Grafiktest](../tests/tattoo_studio_graphics.lua) speichert je zwölf Ansichten mit Tag- und Abendlicht, offener Tür und Sitzprobe. Er benötigt keine Verbindung zum Server und startet keine Audioaufnahme.
