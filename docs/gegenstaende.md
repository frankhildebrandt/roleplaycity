# Eigene Gegenstände der Projektleitung

Die Projektleitung legt im Spiel neue Gegenstände an. Das Recht dazu gibt die Rolle [Serverleitung](teamrechte.md). Sie gelten sofort für alle auf dem Server und bleiben nach einem Neustart erhalten. Ob es dafür ein Modell oder eine Funktion gibt, entscheidet sich später.

## Anlegen und ausgeben

1. Öffne mit **F5** das [Adminmenü](admin.md) und wechsle zum Reiter **Gegenstände**.
2. Wähle **Neuer Gegenstand**. Mit **↑ / ↓** oder der Maus gehst du durch die Felder, mit **← / →** änderst du Zeichen, Farbe, Größe und **Stapelbar**. Name, Beschreibung, Notiz und Zahlen tippst du.
3. **Für alle anlegen** speichert den Gegenstand. Er bekommt eine feste Kennung wie `neuaaa`.
4. Öffne ihn in der Liste und wähle **Ein Stück ins eigene Inventar**. Dasselbe geht im Reiter **Inventar**, dort stehen eigene Gegenstände oben.

| Feld | Grenze | Nach der ersten Ausgabe |
| --- | --- | --- |
| Name | 24 Zeichen | Änderbar |
| Beschreibung | 80 Zeichen, darf fehlen | Änderbar |
| Gewicht | 1 bis 30.000 g | Steht fest |
| Breite und Höhe | 8 × 6 Felder | Steht fest |
| Stapelbar | Acht Stück je Stapel | Steht fest |
| Zeichen und Farbe | 15 Zeichen, 12 Farben | Änderbar |
| Stand | Offen, Modell geplant, Umgesetzt, Bleibt ohne Modell | Änderbar |
| Notiz | 200 Zeichen, darf fehlen | Änderbar |

Name, Beschreibung, Gewicht, Größe und Zeichen sehen alle Spieler. Kennung, Stand, Notiz und Protokoll sieht nur die Projektleitung. Schreibe in die Notiz, was aus dem Gegenstand werden soll.

Ein Stück lässt sich tragen, verstauen, in Taschen ablegen, weitergeben und von der Polizei beschlagnahmen wie jeder andere Artikel. In der Hand ist es ein neutrales Päckchen. Benutzen lässt es sich nicht. Läden verkaufen es nicht, [Betriebe](betriebe.md#lager) können es weder bestellen noch zurückgeben, und der Pfandleiher nimmt es nicht an. Was 8 kg oder 8 × 4 Felder überschreitet, passt nicht in die Hosentaschen. Nimm dafür vorher einen Rucksack oder Koffer mit.

## Zurückziehen

**Zurückziehen** beendet die Ausgabe. Vorhandene Stücke bleiben mit Name und Zeichen erhalten. **Freigeben** nimmt das zurück. Löschen lässt sich ein Gegenstand nicht, denn seine Nummer steht in Spielständen.

Insgesamt gibt es Platz für 2048 eigene Gegenstände. Auch zurückgezogene zählen mit.

## Liste und Protokoll

Die Liste zeigt zu jedem Gegenstand den Stand und die ausgegebene Menge. Die neuesten stehen oben, das Suchfeld findet Name und Kennung. **Protokoll** zeigt, wer wann was angelegt, geändert, ausgegeben, zurückgezogen oder freigegeben hat. Auf der Seite eines Gegenstands erscheint nur sein eigenes. Ohne das Spiel liest du beides [aus der Datenbank](betrieb.md#eigene-gegenstände-auslesen).

Ändern zwei Personen gleichzeitig denselben Gegenstand, gilt die erste Änderung. Die zweite Person sieht den neuen Stand, behält ihre Eingaben und speichert erneut.

Jede Änderung und jede Ausgabe steht zusammen mit ihrem Eintrag im Protokoll in der Datenbank. Solange das für einen Gegenstand noch läuft, gibt es davon kein weiteres Stück. Ist die Datenbank nicht erreichbar, lässt sich nichts anlegen, ändern oder ausgeben. Auf einem Server ohne Datenbank bleibt das gesperrt.

## Modell und Funktion ergänzen

Diese Schritte gehen nur im Code. Sie wirken auf alle Stücke, die es schon gibt, und brauchen ein Release für Server und Client. Umwandeln musst du nichts.

1. Lies die Kennung in der Liste ab, zum Beispiel `neuaab`.
2. **Funktion:** Trage sie in [`extras.lua`](../games/linden/creations/extras.lua) ein. Die Felder sind dieselben wie in der [Artikelliste](../games/linden/economy/goods.lua), zum Beispiel `return {neuaab = {food = 20, use = "Aufessen"}}`. Sie gehen den Angaben aus dem Spiel vor. Trage alles, was sich verbrauchen lässt, auch in [`kinds.lua`](../games/linden/consume/kinds.lua) und [`servings.lua`](../games/linden/consume/servings.lua) ein, sonst nimmt die Figur es [wie eine Tablette](konsum.md) ein. Zu `seconds` gehört immer `speed`. Ein eigener [Gang oder eine eigene Sicht](rausch.md) gehört nicht dazu.
3. **Modell in der Hand:** Ergänze einen Eintrag in [`gear/goods.lua`](../games/linden/gear/goods.lua), zum Beispiel `neuaab = object("flugblatt", {grip = "upright", at = {0, 0.04, 0}, round = 0.03})`. Das Modell liegt dann unter `assets/objects/flugblatt/model.glb`.
4. **Eigenes Bild:** Zeichne es als `art.neuaab()` in [`icons.lua`](../games/linden/economy/ui/icons.lua). Ohne Eintrag bleibt das gewählte Zeichen.
5. Führe `creations`, `economy`, `consume` und `gear` aus. Setze danach im Spiel den Stand auf **Umgesetzt**.

Ändere dort keine Größe, kein Gewicht und kein `stack`, wenn schon Stücke im Umlauf sind. Ein `price` macht den Gegenstand beim Pfandleiher zu Geld. Nimm ein Feld `seconds` nicht wieder heraus und verkürze es nicht. Wer unter der Wirkung abgemeldet ist, behält die Restzeit im Spielstand und käme sonst nicht mehr ins Spiel. Eine Tasche kann aus einem eigenen Gegenstand nicht werden.

## Nummern und Spielstände

Im Spielstand steht nur eine Nummer. Eigene Gegenstände belegen [2048 bis 4095](../games/linden/creations/numbers.lua), jede Nummer gehört für immer zu einem Gegenstand. Die Suite `creations` scheitert, sobald die feste Artikelliste in diesen Bereich hineinwächst.

Der Server liest alle Gegenstände aus der Datenbank, bevor er ein Profil, einen Schrank oder eine Tasche am Boden öffnet. Der Client bekommt sie vor seinem Inventar. Fehlt zu einer Nummer die Angabe, heißt das Stück **Unbekannter Gegenstand**. Es bleibt liegen, lässt sich bewegen und wird unverändert gespeichert. Nummern außerhalb des Bereichs machen ein Profil weiterhin unlesbar.

**Zurück auf eine ältere Version:** Ein Server ohne eigene Gegenstände kann ein Profil nicht lesen, in dem ein solches Stück liegt. Er lehnt die Anmeldung dieser Figur ab und lässt die Datei unberührt. Bodenfelder und Schränke mit solchen Stücken bleiben ebenso gesperrt. Mit der neuen Version geht alles wieder auf. Sichere Datenbank und Profile deshalb immer zusammen.

## Prüfen

```sh
./build/roleplaycity-server test creations
./build/roleplaycity test creations
./build/roleplaycity check3d creations
```

Mit `RPC_TEST_DATABASE` prüft `test database` zusätzlich Neustart, Absturz und verlorene Zeilen an einem echten PostgreSQL. Die Bilder liegen danach in `build/creations/`, auch für 560 × 420.
