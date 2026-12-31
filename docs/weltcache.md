# Weltcache

Der Client muss die feste Welt nicht bei jedem Besuch neu berechnen. Ein eigener
Prozess baut Häuser, Boden, Pflanzen und ferne Landschaft im Hintergrund und legt
sie auf die Platte. Beim nächsten Mal liest das Spiel sie von dort.

Der Cache ist reine Beschleunigung. Fehlt er, ist er beschädigt oder veraltet, baut
der Client wie bisher selbst. Türen, umgefallene Gegenstände, Licht, Wetter und
Spieler gehören nicht dazu. Eine Kachel, die sich im Spiel verändert hat, kommt nie
wieder von der Platte.

## Einschalten und abschalten

Ein installiertes Spiel nutzt `../world` neben seinen Versionsordnern. So überlebt
der Cache jedes Update. In einer Arbeitskopie ist er aus.

| `RPC_WORLD_CACHE` | Wirkung |
|---|---|
| nicht gesetzt | installiert `../world`, sonst aus |
| `off` | aus |
| ein Verzeichnis | dieses Verzeichnis |

Den Ordner kannst du jederzeit löschen. Quadrate und Modelle belegen zusammen höchstens
3 GiB. Sind auf der Platte weniger als 5 GiB frei, legt der Bäcker keine neuen Dateien
mehr an, auch keinen Index.

Ist kein Platz mehr, prüft der Bäcker trotzdem alle Quadrate, deren Kennung er noch nicht
kennt. Unveränderte bleiben so in Gebrauch. Was nicht mehr hineinpasst, baut der Client
live. Der nächste Spielstart versucht es mit höchstens drei Quadraten noch einmal.

Lässt sich eine neu gelesene Quelle nicht im Index festhalten, hört der Bäcker sofort auf.
Was er schon verglichen hat, bleibt gültig. Der nächste Spielstart macht dort weiter.

## Ablauf im Spiel

1. Beim Laden startet der Bäcker als eigener Prozess mit niedriger Priorität. Er
   wartet, bis die erste Ansicht steht.
2. Er bäckt zuerst, was vom aktuellen Ort aus am größten erscheint. Nach 192 Metern
   sortiert er neu.
3. Ein eigener Thread im Client liest Dateien und baut die Eckpunkte auf. Der
   Spielthread fragt nur, ob etwas fertig ist. Bleibt eine Antwort länger als eine
   Viertelsekunde aus, baut er selbst, bis die Platte wieder antwortet.
4. Beim ersten Bild und nach einem Sprung baut der Client die leichten Teile selbst,
   während die Platte die aufwendigen Teile liefert.

Endet das Spiel, endet auch der Bäcker. Startet er nicht oder bricht er ab, läuft das
Spiel ohne ihn weiter. Der nächste Spielstart versucht es erneut. Laufen zwei Spiele
auf einem Rechner, bäckt nur eines, das andere übernimmt später.

## Was auf der Platte liegt

| Pfad | Inhalt |
|---|---|
| `blocks/<Größe>/<x>/<z>` | alle Meshes eines Quadrats von 48 bis 768 Metern |
| `shared/<Prüfsumme>` | ein Modell, das viele Quadrate verwenden, etwa ein Baum oder Fahrrad |
| `index` | die gültige Kennung jedes Quadrats auf diesem Rechner |
| `extras` | Quellen, die der Generator hier gelesen hat und die ein Release nicht nannte |

Gespeichert sind die Aufrufe des Generators, keine fertigen Eckpunkte. Beim Lesen
laufen sie durch denselben C++-Code und ergeben dieselben Eckpunkte. Jeder Teil trägt
eine Prüfsumme. Eine neue Datei ersetzt die alte erst, wenn sie vollständig ist.

## Wann eine Datei gilt

Die Kennung eines Quadrats folgt aus seinem Inhalt, einschließlich der verwendeten
Modelle. Ein Index gilt nur, wenn alle Quelldateien, die der Generator gelesen oder
gesucht hat, Byte für Byte gleich sind. Dazu zählt auch der C++-Code, der Formen
in Dreiecke zerlegt.

Waren frühere Kennungen womöglich falsch vergeben, zählt `rules` in
[index.cpp](../native/world/index.cpp) hoch. Dann gilt kein älterer Index mehr. Jeder
Rechner vergleicht seine Quadrate einmal neu und schreibt nur die falschen.

Nach einem Update vergleicht der Client deshalb Kennungen. Unveränderte Quadrate
bleiben liegen, nur geänderte werden neu geschrieben. Eine andere Haushöhe betrifft
fünf von 55.481 Quadraten, eines je Größe.

Prozessoren und Systembibliotheken runden manche Zahlen verschieden. Ein auf x86
erzeugter Index nannte für 45 % der geprüften Quadrate eine andere Kennung als Apple
Silicon. Jede Plattform bringt deshalb ihren eigenen Index mit. Passt ein Quadrat
trotzdem nicht dazu, merkt sich der Rechner die eigene Kennung im lokalen `index`, und
die geht vor.

Liest der Generator auf einem Rechner eine Datei, die der Index des Releases nicht nennt,
kann dieser Index ihre Änderungen nicht bemerken. Der Bäcker hält den Namen in `extras`
fest. Ab dann gilt nur der eigene Index, bis ein Release alle diese Dateien nennt. Das
gilt auch, wenn der eigene Index schon da war und erst danach ein Release seinen ersten
mitbringt. Lässt ein späteres Release die Datei wieder weg, gilt es wieder nicht.

In dieser Zeit vergleicht der Bäcker alle Quadrate selbst und schreibt nur die geänderten.
Hat er alle verglichen, streicht er Namen, die der Generator nicht mehr braucht. Sagt der
eigene Index dann dasselbe wie das Release, entfällt er.

Fehlt der Index im Release, muss der Bäcker nach jeder Quelländerung alle Quadrate
nachrechnen. Nur so ist sicher, welche gleich geblieben sind, denn jede Datei kann jedes
Quadrat beeinflussen. Geschrieben werden auch dann nur die geänderten. Bis dahin baut der
Client die ungeprüften Quadrate live. Mit passendem Index entfällt das Nachrechnen.

## Befehle

```sh
# Bäckt, bis alles fertig ist oder die Eingabe endet. Die Zahlen nennen den Ort.
(echo "0 10"; cat) | build/roleplaycity bake /tmp/welt

# Schreibt den Index dieser Plattform nach build/stage
build/roleplaycity index build/stage --shares 4

# Vergleicht Bilder und Zeiten mit und ohne Cache, zuletzt die Grafikstufe
RPC_WORLD_CACHE=/tmp/welt build/roleplaycity check3d world_cache 4
```

Der Build ruft `index` auf jeder Plattform auf. `release.py pack` legt die Dateien
unter `games/linden/baked/` ab. Ein Index bekommt seinen Namen erst, wenn er jedes Quadrat
kennt. Schlägt der Schritt fehl, erscheint das Release ohne diesen Index.

## Regeln für Generatoren

- Zeichne in fester Reihenfolge. `pairs` über Namen kann bei jedem Lauf anders
  sortieren, dann gilt ein unverändertes Quadrat als neu.
- Lies Dateien über `io.open` oder `require`. Nur dann bemerkt der Index eine Änderung.
- Eine neue Zeichenfunktion auf `Geometry` braucht in
  [geometry.cpp](../native/graphics/geometry.cpp) die Hülle `noted`. Ohne sie fehlt der
  Aufruf im Cache.
- Neue C++-Dateien für Formen gehören in die Liste in
  [world_cache.cmake](../cmake/world_cache.cmake).
- Ändert sich nur die Bedeutung eines Arguments, gib dem Aufruf einen neuen Namen.

## Grenzen

- Beschädigte Dateien ersetzt erst der nächste Spielstart.
- Dateien aus einer früheren Kartenaufteilung bleiben liegen, bis du den Ordner löschst.
- Der erste Besuch nach der Installation ist nicht schneller als bisher.

Tests: `world_cache`, `world_cache.parity`, `world_cache.stream`, `world_cache.turns`,
`world_cache.profiles`, `world_cache.silence`, `world_cache.baker`, `world_cache.repair`,
`world_cache.extras`, `world_cache.full`, `world_cache.shortage`, `world_cache.merge` und `world_cache.tools`.
