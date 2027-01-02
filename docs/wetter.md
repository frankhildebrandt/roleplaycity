# Uhrzeit und Wetter auf Lindenholm

Im laufenden Spiel stellt die Spielleitung Wetter und Uhrzeit in ihrem [Menü](spielleitung.md#wetter-und-uhrzeit).

Der Server bestimmt Uhrzeit und Wetter für alle Inseln. Schauer, Gewitter und Nebelbänke ziehen darüber hinweg, deshalb kann es am Hafen regnen, während am Strand die Sonne scheint. Alle Spieler am selben Ort haben dasselbe Wetter, auch wer später beitritt. **I** öffnet das Smartphone, **T** das Tablet. Beide zeigen die Uhrzeit der Spielwelt. Neue Nachrichten erhalten beim Empfang diese Zeit. Es gibt keine zusätzliche Uhr im HUD.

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

![Ein Gewitter zieht über eine Straße in Lindenholm: Wolken, erste Tropfen, Gewitter, abziehende Wolken und Sonne auf nassem Asphalt](wetter/schauer.jpg)

### Himmel über allen Inseln

Die Reihenfolge steht unter `weather` in derselben Datei. Jeder Eintrag enthält die Wetterart und ihre Dauer in **echten Sekunden**. Die letzten `fadeSeconds` jeder Phase gehören bereits zum Übergang. Der Zeitfaktor der Spieluhr verändert diese Dauer nicht.

```lua
weather = {
    fadeSeconds = 45,
    sequence = {{"sun", 420}, {"clouds", 180}},
},
```

Möglich sind `sun`, `clouds`, `rain`, `fog` und `storm`. Sie gelten überall zugleich. Jede Phase muss mindestens so lang wie der positive Übergang sein.

### Ziehende Schauer, Gewitter und Nebelbänke

Unter `fronts` stehen die Wetterzellen, die mit dem Wind über die Inseln ziehen:

| Wert | Bedeutung |
| --- | --- |
| `every` | Sekunden zwischen zwei neuen Zellen. Weniger Sekunden machen das Wetter wechselhafter. |
| `life` | Kürzeste und längste Lebensdauer in Sekunden. In den ersten und letzten 90 Sekunden baut sich die Zelle auf und ab. |
| `speed` | Zuggeschwindigkeit in Metern pro Sekunde |
| `radius` | Radius in Metern. Die Wolken reichen 60 % weiter und kündigen den Regen an. |
| `power` | Stärke von 0 bis 1 |
| `turn` | Größte Abweichung von der Windrichtung im Bogenmaß |
| `stray` | Größter Abstand in Metern, in dem die Zelle an der Mitte ihrer Gegend vorbeizieht, je Achse |

[regions.lua](../games/linden/environment/regions.lua) legt fest, welche Gegend wie oft ein Ziel ist. Am Tannenpass liegt häufiger Nebel, am Nordkap gewittert es öfter. Eine leere Liste schaltet die Zellen ab. Es gibt keine Bezirksgrenzen: Eine Zelle trifft alles, was auf ihrem Weg liegt.

Mit der Voreinstellung regnet es in Lindenholm in etwa einem Viertel der Zeit und zieht viermal pro Stunde ein Schauer durch. Die übrigen Gegenden liegen darunter, Klint etwas darüber. Der Test `fronts` gibt die Anteile für jede Gegend aus. Nach jedem Serverstart ist die Folge anders.

Hinter einem Schauer bleibt die Straße nass und trocknet in vier Minuten. Wer ihm im Auto entkommt, fährt aus dem Regen auf nassen und dann auf trockenen Asphalt. Nasse Kleidung, Wind und Seitenwind richten sich nach dem Ort der Figur oder des Autos.

Einen Schauer siehst du kommen: Unter seiner dunklen Wolke hängt ein Regenvorhang, Nebelbänke liegen über dem Wasser, und nass ist die Straße nur dort, wo es geregnet hat. Mit **O → Welt → Wetter in der Ferne: Aus** gilt überall im Bild das Wetter am eigenen Standort. Wie das gezeichnet wird, steht unter [Grafik](grafik.md#wetter-in-der-ferne). Nur die Höhe der Wellen bleibt auch dann für alle gleich, Farbe und Schaum des Wassers folgen dem eigenen Standort.

![Links ein Schauer vor dem Oststrand, rechts der Rand eines Schauers über einer Straße, die weiter hinten trocken ist](wetter/ferne.jpg)

**Gleichlauf.** Der Server sendet zweimal pro Sekunde alle Zellen mit Ort, Zugrichtung, Größe, Stärke und Lebensdauer. Diese Zahlen ändern sich nicht, solange die Zelle lebt. [cells.lua](../games/linden/environment/cells.lua) berechnet daraus und aus der gemeinsamen Uhr das Wetter an jedem Ort, auf dem Server und auf allen Clients mit demselben Code. Die Wetterzellen erfordern [Protokoll 33](../engine/protocol.lua). Server und Clients müssen denselben Stand verwenden.

### Regenbogen

Scheint die Sonne am eigenen Standort und zieht gegenüber ein Schauer vorbei, steht darin ein Regenbogen. Er liegt 42° um den Punkt, der der Sonne genau gegenübersteht, mit Rot außen. Morgens und abends reicht er deshalb hoch in den Himmel, mittags gibt es keinen. In kräftigem Regen kommt bei 51° ein schwacher zweiter Bogen mit umgekehrter Farbfolge dazu. Der Bogen reicht nur so weit wie der Regen und liegt hinter nahen Häusern.

![Regenbogen über dem Oststrand um 17 Uhr](wetter/regenbogen.jpg)

[view.lua](../games/linden/environment/view.lua) berechnet aus Sonnenstand und Wetter am Standort, wie kräftig er ist. Ziehen Wolken auf, verblasst er allmählich. [rainbow.glsl](../shaders/rainbow.glsl) färbt damit das Licht des Regenvorhangs. Alles folgt aus der gemeinsamen Uhr und den Wetterzellen. Wer am selben Ort steht, sieht denselben Bogen zur selben Zeit, ohne dass der Server etwas zusätzlich überträgt. In etwa zwölf Prozent eines Spieltags passen Sonnenstand und Wolken in Lindenholm, dann fehlt nur noch der Schauer auf der richtigen Seite.

Mit **O → Welt → Regenbogen** lässt er sich abschalten. Er braucht **Wetter in der Ferne**. Mit Blick auf den Bogen stieg die Bildzeit bei 2.560 × 1.600 Pixeln von 34,8 auf 35,1 ms. Gemessen am Oststrand auf einem gedrosselten M5 Pro mit Metal, abwechselnd mit und ohne Bogen. Ohne Schauer im Bild rechnet der Shader nichts davon.

### Gewitter

Es wird dunkler, die Bäume biegen sich stärker, und der Regen fällt in Böen schräg. Alle sechs Sekunden entlädt sich ein Blitz. Er erhellt Wolken, Häuser und nasse Straßen, und bei etwa jedem zweiten ist der Blitz selbst am Himmel zu sehen. Der Donner folgt mit Schallgeschwindigkeit: aus der Nähe als Krachen, aus der Ferne als Grollen.

Zeit und Ort jedes Blitzes berechnet [lightning.lua](../games/linden/environment/lightning.lua) aus der gemeinsamen Uhr und den Wetterzellen. Die Blitze schlagen im Kern der Gewitterzelle ein. Aus der Ferne sieht man sie schwächer und hört den Donner später. Alle sehen denselben Blitz, ohne dass der Server ihn einzeln überträgt. In keiner Sekunde blitzt es mehr als dreimal. Mit **O → Effekte → Blitzlicht: Gedämpft** wird daraus ein ruhiges Glimmen, und die [Blinker der Autos](autos.md) leuchten dauerhaft.

### Winter

![Winter in Lindenholm: geparktes Auto in einer Allee, Schneefall über derselben Straße, der Kai bei Nacht und das Dorf Tannengrund](wetter/winter.jpg)

Mit `winter` in [config.lua](../games/linden/environment/config.lua) bestimmt der Server, ob Schnee liegt:

| Wert | Bedeutung |
| --- | --- |
| `"never"` | Kein Winter. Das ist die Voreinstellung. |
| `"season"` | Schnee von Dezember bis Februar nach dem Kalender der Spielwelt |
| `"always"` | Schnee das ganze Jahr |

Solange Schnee liegt, fällt auch aus den ziehenden Schauern Schnee, und es gewittert nicht. Jeder Tag hat eine eigene Schneehöhe. Bei wenig Schnee schauen Gras und Pflaster durch, unter einem Schauer wird die Decke dichter. Auf den Straßen bleiben die Fahrspuren frei und feucht. Unter Dächern, Markisen und in Räumen bleibt es trocken, am Strand spülen die Wellen den Schnee fort.

- Schritte und Räder hinterlassen vier Minuten lang Spuren, Schritte knirschen, und der Atem ist zu sehen.
- Ein geparktes Auto schneit ein. Fährt es los, weht der Schnee in 25 Sekunden herunter.
- Nachts und am frühen Morgen liegt Reif auf Rasen, Bänken und Dächern.

Der Schnee ist reine Darstellung. Niemand rutscht aus, und Autos bremsen wie sonst. Die Laubbäume behalten ihre Blätter.

**Gleichlauf.** Der Server berechnet die Schneehöhe aus dem Kalender ([winter.lua](../games/linden/environment/winter.lua)) und sendet sie als eine Zahl mit dem Himmel. Alle Spieler sehen dieselbe Decke, auch wer später beitritt. Nur wie viel Schnee auf einem Auto noch liegt, das gerade gefahren ist, zählt jeder Client selbst.

**Bildzeit** bei 2.560 × 1.600 auf gedrosselter GPU, abwechselnd gemessen: Im Forst und in der Stadt kostet die geschlossene Decke 1,6 ms, am Kai mittags 3,7 ms, nachts mit sechs Personen 1,0 ms. Ohne Winter ist das Bild unverändert.

### Lichtstimmungen

Kein Abend sieht aus wie der vorige. Morgen, Mittag, Abend und Nacht bekommen an jedem Tag eine eigene Mischung aus sechs Charakteren:

| Name | Eindruck |
| --- | --- |
| `klar` | Luft nach einer Kaltfront: scharfe Sonne, schmaler gelber Rand, rosa Band gegenüber |
| `gold` | Staubige Luft, alles nimmt die warme Farbe an |
| `glut` | Schäfchenwolken und Wolkenunterseiten glühen, wenn die Straßen schon im Schatten liegen |
| `violett` | Orange am Horizont, darüber Purpur |
| `pastell` | Feuchte, milchige Luft, blasse Farben |
| `silber` | Dichter Schleier aus Eiswolken, kaum Farbe |

![Sechs Abende am selben Strand zur selben Uhrzeit](wetter/abende.jpg)

[mood.lua](../games/linden/environment/mood.lua) mischt zu jedem Charakter die Spur eines zweiten, dazu wechseln die Kraft der Farben und die Menge der hohen Wolken. In sechs Tagen kommt jeder einmal dran, danach in neuer Reihenfolge. Eine Stimmung gilt von zwei Stunden vor bis zwei Stunden nach ihrem Höhepunkt um 0, 6, 12 und 18 Uhr, dazwischen geht sie weich über. Alles folgt aus der gemeinsamen Uhr und dem Datum darin. Deshalb sehen alle Spieler denselben Himmel, und der Server überträgt nichts zusätzlich. Startet der Server am selben Kalendertag neu, beginnt auch die Folge von vorn.

Farben, Dunst und Wolken stehen in [moods.lua](../games/linden/environment/moods.lua). Ein neuer Eintrag kommt von selbst in die Auswahl. Unter Regenwolken und im Nebel bleibt das Licht grau wie bisher. Mit **O → Welt → Wechselnde Lichtstimmung: Aus** sind alle Tage gleich gefärbt.

### Mond, Sterne und Milchstraße

![Zunehmende Sichel mit Erdlicht, Vollmond und die Milchstraße über dem Seehaus](wetter/nachthimmel.jpg)

Der Mond nimmt in 29,5 Inseltagen zu und ab. Seine Phase folgt aus dem Datum der gemeinsamen Uhr und passt auf etwa einen Tag genau zum echten Mond. Alle Spieler sehen dieselbe, ohne dass der Server etwas zusätzlich überträgt. Bei zwei Stunden pro Inseltag dauert ein Monat knapp 60 echte Stunden. Startet der Server neu, gilt wieder die Phase des Kalendertags.

[calendar.lua](../games/linden/environment/calendar.lua) lässt den Mond der Sonne auf ihrer Bahn hinterherlaufen, bei Vollmond genau gegenüber. Der zunehmende Halbmond steht abends hoch und geht um Mitternacht unter, der abnehmende geht dann auf. Tagsüber ist der Mond blass zu sehen. [night.glsl](../shaders/night.glsl) beleuchtet ihn als Kugel von dort, wo die Sonne steht. Die helle Seite zeigt deshalb immer richtig, und die dunkle schimmert schwach.

- **Mondlicht und Schatten** kommen aus der Richtung des Mondes. Ihre Stärke folgt der Phase und der Höhe. Abends und morgens wechselt die Richtung, während weder Sonne noch Mond Licht geben.
- **Mondlose Nächte** bleiben spielbar. Fehlt das Mondlicht, wird das Licht des Himmels am Boden heller. Bei Neumond erreicht der Boden im Bild etwa 80 Prozent der Helligkeit von Vollmond, nur ohne Schatten. Wolken bleiben dann dunkel.
- **Sterne** haben verschiedene Helligkeiten und Farben und drehen sich mit der Nacht um denselben Pol wie Sonne und Mond.
- **Die Milchstraße** tritt nur in klaren Nächten ohne helles Mondlicht hervor. In Lindenholm, Klint, Westhafen und Südhafen überstrahlen sie die Laternen. Orte und Reichweiten stehen in [night.lua](../games/linden/environment/night.lua).

Wolken, Regen und Nebel verdecken alles davon. Mit **O → Welt → Milchstraße** lässt sich das Band abschalten. Mond, Phasen und Sterne bleiben, damit die Nacht für alle gleich hell ist.

Gemessen bei 2.560 × 1.600 Pixeln auf einem gedrosselten M5 Pro mit Metal, in jeder Reihe abwechselnd. Der Blick ging am Silbersee steil nach oben, der Himmel füllte also fast das ganze Bild. Der frühere Nachthimmel brauchte in zwei Reihen 10,9 und 7,1 ms, der neue 11,1 und 7,6 ms, mit Milchstraße 12,1 und 7,8 ms. In einer Straße in Lindenholm lag der Unterschied im Messrauschen.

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

-- Bring in rain everywhere over 20 seconds.
env:setWeather("rain", 20)

-- Run the clock to 21:30 within two minutes, and later back to the calendar.
env:setHour(21.5, 120)
env:setHour(nil, 120)

-- Let it snow for an event. The cover grows over five minutes.
env:setWinter("always", 300)

-- Return to the schedule and the drifting showers over the next minute.
env:setWeather("auto", 60)
```

`setWinter` nimmt dieselben Werte wie `winter` und lässt den Schnee ohne Zeitangabe in zehn Minuten kommen oder tauen. `setClock` setzt den gewählten Modus neu. `setHour` legt einen Versatz darüber. Die Uhr läuft ohne Sprung auf dem kürzeren Weg zur gewählten Stunde, auch rückwärts, und behält dann ihr Tempo. Der Weg dauert mindestens so lange, dass im Mittel höchstens 15 Spielminuten pro Sekunde vergehen. `setWeather` legt ein einziges Wetter für alle Inseln fest und löst die ziehenden Zellen auf. Es wechselt vom aktuellen Zustand aus, auch mitten in einem Übergang. Ohne Zeitangabe gilt `fadeSeconds`. Mit `0` schaltet der Server sofort um. Die Clients erhalten die Änderung mit der nächsten Aktualisierung und glätten das Wetter noch etwa eine halbe Sekunde lang. Ein manuell gewähltes Wetter bleibt bis zum nächsten Aufruf oder Neustart aktiv.

## Wellen und Strand

Der Seegang folgt dem Wetter an der jeweiligen Stelle im Wasser. Unter einer Gewitterzelle ist die See rau, zwei Kilometer weiter läuft sie ruhig, und dazwischen geht beides ohne Kante ineinander über. Bei Sonne läuft eine flache Dünung ein, Wolken und Regen bringen höhere Windwellen, Schaumkronen und Gischt. Weil die Dünung auch von der Nässe abhängt, klingt sie nach dem Regen erst allmählich ab. Auf dem Sand läuft jede Welle unterschiedlich weit auf und fließt zurück. Der nasse Streifen trocknet über die nächsten Wellen.

| Oststrand bei Sonne | Dieselbe Stelle bei Regen |
| --- | --- |
| ![Brandung und nasser Sand bei Sonne](wetter/brandung.png) | ![Hoher Seegang mit Schaum bei Regen](wetter/brandung-regen.png) |

Alle Wellen berechnet der Shader aus der gemeinsamen Uhr, dem Ort und den ersten vier Wetterwerten an diesem Ort. Alle Spieler sehen dieselbe Welle gleich hoch, egal wo sie stehen und welche Grafikstufe sie gewählt haben. Der Server überträgt dafür nichts zusätzlich. [waves.lua](../games/linden/diving/waves.lua) rechnet für Schwimmer, Bojen und Boote mit denselben Formeln. Die Wellenformen stehen in [sea_waves.glsl](../shaders/sea_waves.glsl), das Auflaufen auf den Sand in [swash.glsl](../shaders/swash.glsl) und die Wasserfarbe in [sea.glsl](../shaders/sea.glsl).

[exposure.lua](../games/linden/island/exposure.lua) legt fest, wie viel Seegang eine Stelle erreicht. An der offenen Küste ist der Wert 1, in den beiden Häfen, am Anleger von Klint und am Silbersee höchstens 0,2. Buchten liegen dazwischen. [sea.lua](../games/linden/scenery/sea.lua) legt das Wasser auf dasselbe Raster wie das Gelände. Nur unbebauter Boden bis 80 cm über dem Meer kann nass werden. Der Test `sea` prüft, dass dort kein Haus und kein Ankunftspunkt steht.

Die Wellen sind reine Darstellung. Spieler und Fahrzeuge bleiben wie bisher am Ufer stehen.

### Boote an den Anlegern

Die Boote am West- und Südhafen heben, senken und neigen sich mit den Wellen, ihre Leinen gehen mit. [moorings.lua](../games/linden/scenery/coast/moorings.lua) liest dafür einmal je Bild die Wasserhöhe an Bug, Heck und beiden Seiten. Im geschützten Hafen sind das bei Sonne 3 cm Hub und bei Regen oder Gewitter 9 cm mit knapp einem Grad Neigung. An der offenen Küste hebt dieselbe Rechnung ein Boot im Gewitter um mehr als einen Meter. Der feste Körper für Spieler und Kamera bleibt an seinem Platz.

Die beiden Fähren zwischen Südhafen und Klint schwimmen genauso. Ihr Steg dreht sich am Tor um ein Scharnier und liegt mit dem anderen Ende immer auf dem Deck, im Gewitter sind das weniger als 0,3°. Fahrgäste steigen vor dem Tor ein, das fest steht. Der Anleger in Klint gilt jetzt wie die beiden Häfen als geschützt, sonst stünde die Fähre dort in der offenen See. Übungsboot und Beiboot liegen an Land.

Ein weiteres Boot braucht nur einen Eintrag in `Moorings` mit Ort, Rumpf, Länge und Breite sowie seinen Leinen oder einem Steg, siehe [ropes.lua](../games/linden/scenery/coast/ropes.lua) und [ferry_port.lua](../games/linden/klint/ferry_port.lua).

Das Wetter je Stelle und die Boote haben keinen eigenen Schalter, weil sich ihre Kosten nicht messen lassen. Auf einem Mac mit Apple M5 Pro (Metal, 1920 × 1200, Szenen Westhafen, Oststrand und offene See) lag die Bildzeit ohne Wetterzellen im Wasser bei 10,50, 10,06 und 10,65 ms, mit neun Zellen bei 10,45, 10,15 und 10,55 ms. Der Median aus je 260 abwechselnd gemessenen Bildpaaren unterscheidet sich um höchstens 0,06 ms. Mit und ohne Boot im Westhafen lag der Unterschied mit 0,2 ms unter dem Rauschen der Messung.

## Darstellung und Prüfung

Regen macht auch [die Figuren](charaktere.md#nasse-figuren) und [die Fahrzeuge](unfallschaeden.md#schmutz-und-nässe) nass. Auf [Scheiben](grafik.md#regen-auf-scheiben) bleiben Tropfen liegen, Fahrzeuge schalten ihre Wischer ein. Von Dächern und Markisen [läuft das Wasser ab](grafik.md#ablaufender-regen) und im Rinnstein zum Gully.

Die Sonne läuft auf einer festen Bahn. In der Dämmerung werden Straßenlaternen und einzelne Wohnungsfenster hell. Nachts übernehmen [Mond und Sterne](#mond-sterne-und-milchstraße). Die Bahn ist eine gestalterische Vorgabe für Lindenholm und berücksichtigt keine geografische Jahreszeit. Das Wetter kommt aus der Lua-Folge und den ziehenden Zellen.

Die [Regenberechnung](../games/linden/scenery/rain.lua) sucht über jedem Tropfenstandort die höchste feste Kollisionsfläche. Bei eigenen Blender-Gebäuden braucht ein dichtes Dach dafür einen passenden flachen Kollisionskörper über dem Innenraum. Ein rein sichtbares Dach genügt dafür nicht. Auf ebenen Straßen wird die Umgebung über eine gespiegelte Kamera bis 640 Pixel Breite gerendert. Auf Gefällen kommt der Glanz aus Himmel und Lichtquellen.

```sh
./build/roleplaycity test environment
./build/roleplaycity test fronts
./build/roleplaycity test winter
./build/roleplaycity test moods
./build/roleplaycity test night
./build/roleplaycity test network
./build/roleplaycity check3d weather
./build/roleplaycity check3d fronts
./build/roleplaycity check3d snow
./build/roleplaycity check3d rainbow
./build/roleplaycity check3d night
./build/roleplaycity test sea
./build/roleplaycity check3d sea
./build/roleplaycity test swell
./build/roleplaycity check3d swell
```

Unter Windows verwende `.\build\Release\roleplaycity.exe`. Die Grafikprüfung schreibt 16 Aufnahmen unter `build/wetter-*.png`, darunter Tageslicht, Dämmerung, Regen, Nebel am Pass, eine geschützte Innenansicht und beide Geräte. Sie prüft auch die Winkel beider Zeiger der Fassadenuhr um 16:45 Uhr. Die lokale Bauansicht arbeitet mit einer festen Nachmittagsbeleuchtung.
