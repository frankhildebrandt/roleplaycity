# Uhrzeit und Wetter auf Lindenholm

Der Server bestimmt Uhrzeit und Wetter für die gesamte Insel. Das gilt auch für später beitretende Spieler. **P** öffnet das Smartphone, **T** das Tablet. Beide zeigen die Uhrzeit der Spielwelt. Neue Nachrichten erhalten beim Empfang diese Zeit. Es gibt keine zusätzliche Uhr im HUD.

Der Marktturm, die Wachen, das Café, die Klinik und das Autohaus zeigen dieselbe Zeit. Die [Zeiger](../games/linden/scenery/clocks.lua) entstehen im Spiel aus der gemeinsamen Uhrzeit. Die Zifferblätter in den Quelldateien bleiben dafür ohne Zeiger. Für ein eigenes Uhrenmodell trägst du in `dials` die Höhe und den Wandabstand des Drehpunkts sowie den Radius des Zifferblatts in Metern ein. Die Platzierung in Lua legt Drehung und Maßstab fest.

![Fassadenuhr und Handy zeigen auf Lindenholm 16:45 Uhr](wetter/fassadenuhr.png)

| Lindenkai um 18:15 Uhr | Dieselbe Straße um 22 Uhr bei Regen |
| --- | --- |
| ![Abendlicht am Kanal](wetter/daemmerung.png) | ![Licht der Laternen auf regennasser Straße](wetter/regennacht.png) |

## Zeit für einen Serverstart wählen

Ersetze in [config.lua](../games/linden/environment/config.lua) die Zeile `time = ...` durch eine der folgenden Varianten und starte den Server neu. Beim lokalen Spiel liest der gemeinsame Startprozess die Datei. Änderungen an Lua erfordern keinen neuen C++-Build.

| Gewünschte Zeit | Zeile in der Konfiguration |
| --- | --- |
| Ein Spieltag in zwei Stunden, Beginn um 17 Uhr | `time = {mode = "cycle", startHour = 17, startMinute = 0, dayMinutes = 120},` |
| Echtzeit am Standort des Servers | `time = {mode = "realtime"},` |
| Drei Stunden hinter der lokalen Serverzeit | `time = {mode = "realtime", offsetMinutes = -180},` |
| Festes UTC+02:00 | `time = {mode = "utc", offsetMinutes = 120},` |
| Festes UTC−03:30 | `time = {mode = "utc", offsetMinutes = -210},` |

**Zyklus.** `dayMinutes` ist die Dauer von 24 Spielstunden in echten Minuten, einschließlich der Nacht. Bei 120 entsprechen fünf echte Minuten einer Spielstunde. Der Zyklus startet bei jedem Serverstart am lokalen Kalenderdatum des Servers zur gewählten Uhrzeit. Mit `dayMinutes = 5` kannst du einen ganzen Tag in fünf Minuten durchspielen. Zulässig sind 1 bis 525600 Minuten.

**Echtzeit.** `realtime` folgt der lokalen Zeitzone des Servers einschließlich ihrer Sommerzeit. Für deutsche Ortszeit mit automatischer Umstellung stelle den Server auf `Europe/Berlin` und verwende `realtime` ohne Versatz. Läuft der Server in UTC, bleibt `realtime` auch im Sommer auf UTC.

**Fester Versatz.** `utc` rechnet ab UTC und bleibt von der Sommerzeit des Servers unabhängig. Beide Echtzeitmodi akzeptieren `offsetMinutes` in ganzen Minuten von −1440 bis +1440, auch über Mitternacht und Jahresgrenzen. Positive Werte gehen vor. Bei `cycle` zählt die eingestellte Startzeit.

## Wetter einstellen

Die Reihenfolge steht unter `weather` in derselben Datei. Jeder Eintrag enthält die Wetterart und ihre Dauer in **echten Sekunden**. Die letzten `fadeSeconds` jeder Phase gehören bereits zum Übergang. Der Zeitfaktor der Spieluhr verändert diese Dauer nicht.

```lua
weather = {
    fadeSeconds = 45,
    sequence = {{"sun", 210}, {"clouds", 120}, {"rain", 150, 0.3}, {"fog", 120}, {"clouds", 90}},
},
```

In dieser Voreinstellung ziehen nach 2 Minuten und 45 Sekunden Wolken auf. Nach 4 Minuten und 45 Sekunden setzt der Regen allmählich ein. Die Straße bleibt im anschließenden Nebel feucht. Nach 11 Minuten und 30 Sekunden beginnt die Folge von vorn. Für dauerhaft sonniges Wetter reicht ein einzelner Eintrag `sequence = {{"sun", 120}}`. Jede Phase muss mindestens so lang wie der positive Übergang sein.

### Gewitter

Aus Regen kann ein Gewitter werden. Das entscheidet der Server bei jeder Regenphase neu, nach jedem Start in anderer Folge. Die dritte Zahl im Eintrag ist der Anteil: Mit `{"rain", 150, 0.3}` gewittert es im Schnitt etwa alle 40 Minuten. `0` oder keine Zahl schaltet Gewitter ab.

Mit der Wetterart `storm` legst du ein Gewitter fest auf einen Zeitpunkt. Zwischen zwei Regenphasen baut es sich weich auf und zieht wieder ab:

```lua
sequence = {{"sun", 210}, {"clouds", 120}, {"rain", 90}, {"storm", 150}, {"rain", 60}, {"fog", 120}, {"clouds", 90}},
```

Es wird dunkler, die Bäume biegen sich stärker, und der Regen fällt in Böen schräg. Alle sechs Sekunden entlädt sich ein Blitz. Er erhellt Wolken, Häuser und nasse Straßen, und bei etwa jedem zweiten ist der Blitz selbst am Himmel zu sehen. Der Donner folgt mit Schallgeschwindigkeit: aus der Nähe als Krachen, aus der Ferne als Grollen.

Zeit und Ort jedes Blitzes berechnet [lightning.lua](../games/linden/environment/lightning.lua) aus der gemeinsamen Uhr. Alle in der Gegend sehen deshalb denselben Blitz, ohne dass der Server ihn überträgt. In keiner Sekunde blitzt es mehr als dreimal. Mit **O → Effekte → Blitzlicht: Gedämpft** wird daraus ein ruhiges Glimmen.

Während eines Gewitters enthält das Wetterpaket eine Zahl mehr. Ältere Clients behalten so lange das letzte Wetter, bis es abzieht.

## Im laufenden Spiel per Lua umstellen

Serverseitiger Spielcode hat über die Simulation `sim` Zugriff auf `sim.environment`. Liegt dir die Serverinstanz vor, ist es `server.sim.environment`. Die folgenden Aufrufe sind einzelne Beispiele für verschiedene Situationen.

```lua
local env = sim.environment

-- Start a 90-minute cycle at 19:30.
env:setClock({mode = "cycle", startHour = 19, startMinute = 30, dayMinutes = 90})

-- Follow the server's clock with a two-hour delay.
env:setClock({mode = "realtime", offsetMinutes = -120})

-- Use UTC+05:45 throughout the year.
env:setClock({mode = "utc", offsetMinutes = 345})

-- Bring in rain over 20 seconds.
env:setWeather("rain", 20)

-- Rejoin the running schedule over the next minute.
env:setWeather("auto", 60)
```

`setClock` setzt den gewählten Modus neu. `setWeather` wechselt vom aktuellen Zustand aus, auch mitten in einem Übergang. Ohne Zeitangabe gilt `fadeSeconds`. Mit `0` schaltet der Server sofort um. Die Clients erhalten die Änderung mit der nächsten Aktualisierung und glätten das Wetter noch etwa eine halbe Sekunde lang. Ein manuell gewähltes Wetter bleibt bis zum nächsten Aufruf oder Neustart aktiv.

## Wellen und Strand

Der Seegang folgt dem Wetter. Bei Sonne läuft eine flache Dünung ein, Wolken und Regen bringen höhere Windwellen, Schaumkronen und Gischt. Weil die Dünung auch von der Nässe abhängt, klingt sie nach dem Regen erst allmählich ab. Auf dem Sand läuft jede Welle unterschiedlich weit auf und fließt zurück. Der nasse Streifen trocknet über die nächsten Wellen.

| Oststrand bei Sonne | Dieselbe Stelle bei Regen |
| --- | --- |
| ![Brandung und nasser Sand bei Sonne](wetter/brandung.png) | ![Hoher Seegang mit Schaum bei Regen](wetter/brandung-regen.png) |

Alle Wellen berechnet der Shader aus der gemeinsamen Uhr, dem Ort und den ersten vier Wetterwerten. Alle Spieler sehen dieselbe Welle, ohne dass der Server etwas zusätzlich überträgt. Die Wellenformen stehen in [sea_waves.glsl](../shaders/sea_waves.glsl), das Auflaufen auf den Sand in [swash.glsl](../shaders/swash.glsl) und die Wasserfarbe in [sea.glsl](../shaders/sea.glsl).

[exposure.lua](../games/linden/island/exposure.lua) legt fest, wie viel Seegang eine Stelle erreicht. An der offenen Küste ist der Wert 1, in den beiden Häfen und am Silbersee höchstens 0,2. Buchten liegen dazwischen. [sea.lua](../games/linden/scenery/sea.lua) legt das Wasser auf dasselbe Raster wie das Gelände. Nur unbebauter Boden bis 80 cm über dem Meer kann nass werden. Der Test `sea` prüft, dass dort kein Haus und kein Ankunftspunkt steht.

Die Wellen sind reine Darstellung. Spieler und Fahrzeuge bleiben wie bisher am Ufer stehen, und die Boote an den Anlegern schaukeln nicht.

## Darstellung und Prüfung

Regen macht auch [die Figuren nass](charaktere.md#nasse-figuren).

Die Sonne läuft auf einer festen Bahn. In der Dämmerung werden Straßenlaternen und einzelne Wohnungsfenster hell. Die Nacht zeigt Mond und Sterne. Die Bahn ist eine gestalterische Vorgabe für Lindenholm und berücksichtigt keine geografische Jahreszeit. Das Wetter kommt aus der Lua-Folge.

Die [Regenberechnung](../games/linden/scenery/rain.lua) sucht über jedem Tropfenstandort die höchste feste Kollisionsfläche. Bei eigenen Blender-Gebäuden braucht ein dichtes Dach dafür einen passenden flachen Kollisionskörper über dem Innenraum. Ein rein sichtbares Dach genügt dafür nicht. Auf ebenen Straßen wird die Umgebung über eine gespiegelte Kamera bis 640 Pixel Breite gerendert. Auf Gefällen kommt der Glanz aus Himmel und Lichtquellen.

```sh
./build/roleplaycity test environment
./build/roleplaycity test network
./build/roleplaycity check3d weather
./build/roleplaycity test sea
./build/roleplaycity check3d sea
```

Unter Windows verwende `.\build\Release\roleplaycity.exe`. Die Grafikprüfung schreibt 16 Aufnahmen unter `build/wetter-*.png`, darunter Tageslicht, Dämmerung, Regen, Nebel am Pass, eine geschützte Innenansicht und beide Geräte. Sie prüft auch die Winkel beider Zeiger der Fassadenuhr um 16:45 Uhr. Die lokale Bauansicht arbeitet mit einer festen Nachmittagsbeleuchtung.
