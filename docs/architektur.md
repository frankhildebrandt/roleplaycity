# Architektur von RoleplayCity

Ein C++20-Programm kann Server, Client oder beides mit getrennten Prozessen starten. Jeder Prozess besitzt eine eigene LuaJIT-VM. Der native Einstiegspunkt [main.cpp](../native/main.cpp) stellt Bibliotheksfunktionen per sol2 bereit und lädt [engine/main.lua](../engine/main.lua). Von dort an steuert Lua die Abläufe.

| Schicht | Verantwortung |
| --- | --- |
| [native/](../native/) | Prozesse, Zeit, Fenster, Eingaben, lokale Profildateien, glTF, GPU-Puffer, Zeichenaufrufe, ENet, SDL3 und Opus. C++ verwaltet die Lebensdauer der nativen Ressourcen. |
| [engine/](../engine/) | Start und Taktung, Sitzungen, Netzwerkprotokoll, räumliche Suche, Kollision, Streaming, Kamera, Darstellung und Sprachkanäle in Lua. |
| [games/linden/](../games/linden/) | Orte, Charaktereditor, Animation, Bewegung, Türen, Sitzen, [Gesten](emotes.md), [Spielgeräusche](klang.md), Hörweite, Kontakte, Telefonie, Tablet, Tastaturbelegung und UI des Spielpakets in Lua. |
| [shaders/](../shaders/) | GLSL für Skelettanimation, Mimik, [erzeugte Materialien](grafik.md), Beleuchtung, Schatten, Wasser und Entfernungseffekt. Lua legt Kamera, Lichtquellen und die Durchgänge eines Bildes fest. |

## Leistung messen

Lua legt die Regeln fest und steuert den Ablauf. Wird Lua zum Engpass, übernimmt
C++ die rechenintensive Arbeit über eine kleine Schnittstelle. Ein Aufruf übergibt
zum Beispiel einen Satz Platzierungen für die ganze Kachel. So muss die Engine
die Sprachgrenze nur einmal pro Satz überqueren. Die Messung vor und nach
dem Umbau verwendet die gleiche Szene, Kameraposition und Detailstufe.
Serverzeiten, Aufbau der Geometrie und Zeichnen werden getrennt ausgewertet.

## Eine Interaktion vom Tastendruck bis zum Bild

1. [controls.lua](../games/linden/controls.lua) meldet bei **E** die Absicht `use`. Der Client sendet keine gewünschte Zielposition.
2. [server.lua](../engine/server.lua) ordnet die Nachricht dem Teilnehmer zu. [simulation.lua](../engine/simulation.lua) begrenzt die Aktionsrate. [Game.action](../games/linden/init.lua) ermittelt am Server die Tür oder den freien Sitzplatz und prüft beim Schließen, ob der Durchgang frei ist.
3. Der Server simuliert mit 60 Hz. Für die Spieler im Umkreis von 84 m sendet er bei Bewegung bis zu 30 Zustandsbilder pro Sekunde. Die [Sichtbereiche](../native/sync/audience.hpp) und [Bewegungsänderungen](../native/sync/delta.hpp) berechnet der Server gemeinsam für alle Empfänger. Fahrzeuge und bewegliche Gegenstände behalten ihren eigenen Takt von 20 Hz. Die Teilnehmerzahl gilt für den ganzen Server.
4. [session.lua](../engine/client/session.lua) verwirft veraltete Zustände. [playback.lua](../engine/client/playback.lua) puffert bei 30 Zustandsbildern pro Sekunde rund 40 ms plus eine halbe Bilddauer und bewegt Figuren nur zwischen bestätigten Orten. Bleiben Zustände aus, hält die Figur am letzten bestätigten Ort. [actors.lua](../engine/client/actors.lua) zählt die zurückgelegte Strecke. Sprünge zum Sitzplatz oder nach einer Positionskorrektur über zwei Meter zählen dabei nicht mit.
5. [scene.lua](../engine/client/scene.lua) ruft pro Figur und Bild einmal das optionale `avatar:animate(actor, time, actors, world)` auf. Kamera, Schatten, Spiegelung und Farbbild verwenden dieselbe Pose. Beim Hinsetzen kann `viewpoint(camera, player, avatar)` die Kamera an der sichtbaren Figur ausrichten. Die Spielerposition auf dem Server gilt sofort.

[SDL GPU](grafik.md) zeichnet die Welt über Metal oder Vulkan. Die [Shader-Werkzeuge](../scripts/shaders/README.md) übersetzen die gemeinsamen GLSL-Quellen einschließlich [Haut](../shaders/skin.glsl) und [Haaren](../shaders/hair.glsl) vor dem Packen. Nur der optionale OpenGL-Vergleichsbuild löst Includes mit [shader.lua](../engine/client/shader.lua) zur Laufzeit auf. Das [Spielpaket](charaktere.md) wählt die Materialien, Gelenkwinkel und Gewichte für die Mimik in Lua.

[ENet](../native/transport.cpp) verwendet drei UDP-Kanäle. Beitritt und Aktionen laufen zuverlässig über Kanal 0. Kanal 1 trägt Bewegung und Zustandsbilder, Kanal 2 Sprache. Beide verwenden keine erneute Übertragung veralteter Pakete. Bleiben Eingaben länger als 250 ms aus, beendet der Server die Bewegung.

## Öffentlicher Zugang

Lokal kann der Client direkt mit dem Server sprechen. Beim [Online-Betrieb](betrieb.md) stehen an beiden Enden kleine Go-Dienste zwischen ENet und dem Internet. Der [Launcher](../cmd/launcher/controller.go) steuert sein eigenes natives Fenster, die Anmeldung und die [Spieldateien](../internal/update/install.go). Der [Zugangsdienst](../cmd/gateway/main.go) liefert die Dateien aus und prüft die Mitgliedschaft bei Discord. Diese Prozesse führen keine Spielregeln aus.

Der Launcher reicht den ENet-Verkehr seines Spielprozesses über eine [verschlüsselte WebSocket-Verbindung](../internal/access/bridge.go) an den Zugangsdienst weiter. Dieser verwendet pro Spieler einen eigenen lokalen UDP-Port. [Lua](../engine/admissions.lua) prüft beim Beitritt und während der Sitzung, ob Port und Spielerkennung noch zusammengehören. Die Discord-Freigabe bleibt beim Zugangsdienst. Änderungen an einer Spielfigur erreichen andere Spieler über denselben Weg wie in der lokalen Runde.

Das schützt auch die Sprachpakete auf dem Weg zum Server. Der Server verteilt die Pakete weiterhin selbst. Bei Paketverlust kann eine TCP-Wiederholung im WebSocket spätere Nachrichten aufhalten. Dieser Kompromiss betrifft insbesondere die Sprachlatenz.

Den Hinweis vor einem Neustart verschickt der Spielserver als Ereignis `restart` mit den verbleibenden Sekunden. Der Zeitpunkt kommt aus einer [Datei des Auslieferungsdienstes](betrieb.md#ankündigung-vor-dem-neustart), nie aus einer Nachricht. Ältere Clients übergehen das Ereignis, die Protokollversion bleibt deshalb gleich.

[Protokoll 13](../engine/protocol.lua) überträgt die [Figurenmerkmale](charaktere.md#vom-entwurf-zum-mitspieler) ab 29 Zeichen. Optionale Werte für die [Kleidungsschichten](schichten.md) folgen den bisherigen Merkmalen. Drei weitere Zeichen codieren Geschoss bzw. Treppenlauf, Sitzstatus, Sprachmodus, Gerätehaltung und die verbleibende Zeit der Geste. Bei Bedarf kommen ein Trennzeichen und neun Zeichen für [Haltung, Geste, Bewegung und Dienstkleidung](../games/linden/posture.lua) hinzu. Ein [Rausch](rausch.md) hängt ein weiteres Zeichen an und setzt Version 18 voraus. Eine gezogene [Waffe](waffen.md) braucht zwei weitere Zeichen. Protokoll 36 überträgt die [Sitzhaltung](emotes.md) bei eigener Wahl im dreizehnten Zeichen. Fehlende Effekte und Waffen belegen dann Nullstellen. Den Sitzplatz im Fahrzeug speichert der Server unabhängig davon. Der [Kleidungstest](../tests/separates.lua) prüft den längsten Zustand gegen die Grenze von 1.024 Zeichen pro Figur. Seit Protokoll 34 gilt diese Grenze auch für die Anfrage zum Erstellen der Figur. Eine zusätzliche Seite für die Kleidungscodes lässt pro Katalog bis zu 1.024 Schnitte zu. Bereits gespeicherte Kombinationen behalten ihr bisheriges Format. Protokoll 35 nummeriert die Eingaben und liefert dem Fahrer seinen vollständigen [Fahrzustand](fahrphysik.md#vorhersage-im-eigenen-fenster) zurück. [Tätowierungen](../games/linden/tattoos/service.lua) werden bei Eintritt, Änderung und Verlassen separat übertragen. Der Server verschickt [Zustandsbilder](../engine/snapshots.lua) in Teilen unter 1.200 Byte und nutzt bestätigte Referenzen für Veränderungen. Der Client übernimmt nur vollständige Bilder. Die [Messungen der Synchronisation](synchronisation.md) prüfen 128 Plätze, unterschiedliche Sichtbereiche und verlorene Nachrichten offline. Der Durchsatz im öffentlichen Betrieb ist ungemessen.

Die Meldungen für [Geld, Inventar und Bedürfnisse](wirtschaft.md) setzen Version 12 voraus. Das Bewegungsformat aus Version 11 bleibt gleich. Nur die betroffene Sitzung bekommt Kontostände und Bedarfswerte. Andere Spieler sehen bei Bewusstlosigkeit die vorhandene Fallanimation.
Die [Garderobe](schichten.md) verlangt Version 13, damit der Empfänger alle getragenen Schichten darstellen kann.

Der Server sendet [Profil und Kleiderbesitz](../games/linden/character/service.lua) ausschließlich an die zugehörige Sitzung. Er prüft die einmalige Erstellung, Anprobe, Garderobe und den Neuanfang. [ProfileSessions](../engine/profile_sessions.lua) verteilt die Kontrollspeicherungen über mehrere Sekunden und schreibt beim Verlassen und beim regulären Herunterfahren. Die stabilen Kontoschlüssel kommen im Online-Betrieb vom Gateway.

## Bewegung und Physik

Der [Server](../engine/simulation.lua) simuliert mit 60 Schritten pro Sekunde. Pro Figur verarbeitet er die Richtung und die gehaltenen Tasten. Ein [räumliches Raster](../engine/world/occupants.lua) begrenzt die Kollisionsprüfung auf benachbarte Spieler mit überlappender Höhe. Damit können sich zwei Figuren auch direkt übereinander auf getrennten Stockwerken aufhalten.

Die [Objektliste](../engine/world/dynamics.lua) verbindet jedes bewegliche Möbel mit seinem Bauplaneintrag. Der [Lua-Code](../games/linden/props/solver.lua) ermittelt nach dem ersten Anstoß die beteiligten Hindernisse und übergibt Formen und Impulse an [ReactPhysics3D](../native/physics/world.cpp). Berührungen in Schulterhöhe können einen Gegenstand kippen. Ein besetzter Stuhl bleibt stehen. Beim Tragen bleibt die Kollision auf dem Server. Die sichtbare Last folgt innerhalb enger Grenzen den Händen der Figur.

[Fahrzeuge und bewegliche Objekte](../games/linden/replication.lua) haben eigene Zustandsmeldungen. Neue Teilnehmer erhalten die aktuellen Positionen. Der Client interpoliert die Bewegung und ersetzt die Darstellung am ursprünglichen Bauplatz. Nach dem Serverneustart gilt der Bauplan. Die [Haltung](../games/linden/posture.lua) einer Figur nennt Auto und Sitz. Daraus leitet jeder Client ab, wer mitfährt und was die Insassen [wiegen](fahrphysik.md#insassen-und-gewicht). Ein Auto auf Rädern meldet seine Lage als `C`, eines im Überschlag als `T` mit Nicken und Wanken. Das [Gamepad](gamepad.md) speist dieselben Tasten und Wege ein wie Tastatur und Maus. Die [Schwerkraft](../games/linden/gravity.lua) für Figuren entscheidet serverseitig über Sprung, Landung und einen Sturz. Die einzelnen Gliedmaßen simuliert der Client.

## Gemeinsame Spielzeit und Wetter

Ein Spielpaket kann `game.environment` bereitstellen. Auf Lindenholm erstellt der Server daraus [eine gemeinsame Uhr und Wetterfolge](../games/linden/environment/init.lua). Beim Beitritt und danach etwa zweimal pro Sekunde sendet er ein eigenes `env`-Ereignis über Kanal 0. Es enthält die Laufzeit des Servers, Kalenderzeit, Zeitfaktor, Bewölkung, Niederschlag, Nebel, Bodenfeuchte und Gewitter für alle Inseln, dazu die [ziehenden Wetterzellen](wetter.md#ziehende-schauer-gewitter-und-nebelbänke). Die Nachricht ist für alle Spieler gleich und liegt außerhalb der räumlich begrenzten Spielerzustände.

Clients rechnen die Zeit zwischen Paketen mit ihrer monotonen Uhr weiter und blenden die gemeinsamen Wetterwerte über eine halbe Sekunde ineinander. Das Wetter an einem Ort berechnen Server und Clients mit demselben Code aus den Zellen und der gemeinsamen Zeit. Die Kalenderzeit transportiert das Datum und die Uhrzeit der Spielwelt auf einer UTC-Skala. Geräte formatieren sie mit `os.date("!...")`, damit die lokale Zeitzone des Clients keinen zweiten Versatz addiert. Die Simulation, Bewegung und Sprachübertragung behalten ihren eigenen Takt.

Die Lua-Szene bestimmt Sonnenrichtung, Lampen, Regenschutz und die Spiegelebene. Der native Renderer sortiert die Zeichenaufrufe und hält Schatten, Himmelslicht und Spiegelbild bereit. Wie Lampen und Materialien eingesetzt werden, steht unter [Licht, Schatten und Materialien](grafik.md). [Himmel](../shaders/sky.glsl) und [Wetter](../shaders/weather.glsl) verwenden dieselben Werte wie die übrigen Materialien. Details und Beispiele stehen in [Uhrzeit und Wetter](wetter.md).

## Insel, Objekte und Sprache

Der [Inselplan](insel.md) definiert die Küstenlinie, das Höhenprofil, 38 Straßen- und Wegeabschnitte, Ankunftspunkte und künftige Verbindungen. Bei einer Schnellreise prüft das Spiel die Ziel-ID gegen eine serverseitige Liste. Ziele auf der anderen Insel lehnt der Server ab. Das Höhenraster ist lokal reproduzierbar. Über das Netz gehen weiterhin horizontale Positionen. Kamera, Avatar, Schallweg und Kollision berechnen ihre Höhen vor Ort.

Die [Bauansicht](bauen.md) nutzt eine eigene Weltinstanz und dieselbe Szenendarstellung wie der Client. Sie schreibt die lokale Platzierungsliste auf ausdrücklichen Wunsch. Die normale Sitzung liest sie beim nächsten Start. Das [Blender-Add-on](../scripts/objects/roleplaycity_blender.py) und die Kommandozeile führen denselben Offline-Import aus. Die [Objektbibliothek](../engine/world/objects.lua) setzt sichtbares Mesh, Sitzplätze und Kollisionsformen in dasselbe lokale Koordinatensystem. Der Server verwendet nur die Lua-Beschreibung. Der Client hält Modell und Texturen im Speicher, solange die zugehörigen Objekte in der Nähe sind.

Server und Client erzeugen dieselben 48-m-Kacheln aus [layout.lua](../games/linden/layout.lua). Kollision und Sichtprüfung benutzen die erzeugten Hindernisse. Der Client hält je nach Sichtweite 5 × 5 bis 13 × 13 Kacheln in drei Detailstufen bereit. Eine Kachel behält ihr altes Mesh, bis der Ersatz fertig ist. Der Server steuert die [Türbewegung](../games/linden/doors/init.lua). Sichtlinien und Durchgänge verwenden die Position der bewegten Flügel. Die vier Treppenläufe am Ausguck führen zur Plattform.

**O → Grafik und Effekte** steuert Sichtweite, LOD, Bildrate, Spiegelungen, Sichtfeld und die [Bildfilter](../engine/client/lens.lua). Die [Grafikprofile](grafik.md#grafikstufen) steuern auch Materialauflösung und Schatten. Die Fernansicht zeichnet die Silhouetten der Gebäude, Baumgruppen und Straßen bis zu 12 km weit. Die Kamera nutzt Kollisionsstrahlen für Wandabstand und Autofokus. Die GPU verfolgt kurze Strahlen im sichtbaren Tiefenbild für Kontaktschatten. Außerhalb des Bilds fehlen dafür Daten. Das Verfahren braucht keine Hardware-Raytracing-Einheiten. Bewegungsunschärfe folgt der Kamera. Der Fokusfilter nutzt die Entfernung zu einer Figur oder einem Hindernis. Ohne Unterstützung für die Filter bleibt der direkte Renderpfad erhalten.

Die [Stadtwache](polizei.md) hat zwei zusätzliche [Etagen](../games/linden/levels.lua). Server und Client teilen sich die Berechnung der Laufhöhe aus Etage und örtlicher Position auf der Treppe. Die Raumgeometrie und die sechs Schiebetüren haben Höhenangaben. Die Sitzplätze sind je Etage indiziert. Nähe, Sprachreichweite, Blickkontakt und Türblockaden berücksichtigen das aktuelle Geschoss. Auf der Treppe zählt jeder der beiden Aufstiege als eigener Bereich. Telefonate sind davon unabhängig.

Der Client öffnet bei **V** das Standardmikrofon über [SDL3](https://wiki.libsdl.org/SDL3/SDL_OpenAudioDeviceStream) und codiert jeweils 20 ms Mono bei 48 kHz und einer Zielrate von 48 kbit/s über [Opus](https://opus-codec.org/docs/opus_api-1.5/group__opus__encoder.html). Optional ist [Sprachaktivierung](../engine/voice/input.lua) verfügbar. Ein explizites Opt-in schaltet sie für das Spiel und das aktive Gespräch ein. Bei Fokusverlust und in Menüs stoppt die Aufnahme. Nach dem Auflegen stellt eine kurze Pause den Übergang zur Umgebung sicher. Der Server prüft Paketlänge und Dauer, begrenzt die Rate und leitet die komprimierten Daten nur an hörberechtigte Spieler weiter.

[voice.lua](../games/linden/voice.lua) bestimmt je Sprecher die Reichweite und Dämpfung. Geschlossene Türen und Wände verlängern den Schallweg rechnerisch und machen die Stimme dumpf. Der Server kennt dafür die Türen der Läden, die [Wände](../games/linden/acoustics.lua) prüft jeder Client für die Stimmen in seiner Nähe. Da Sprache und Türzustand in unterschiedlicher Reihenfolge eintreffen können, prüft der Client den Schallweg vor dem Dekodieren nochmals anhand seines letzten Zustandsbilds. Es gilt die kleinere der beiden Lautstärken.

[Protokoll 29](../engine/protocol.lua) nummeriert die Pakete innerhalb jeder Äußerung. [engine/voice](../engine/voice/track.lua) hält je Sprecher einen Decoder und überbrückt bis zu zwei fehlende Pakete. Die [räumliche Wiedergabe](sprache.md) filtert die Mono-Stimme für beide Ohren nach Blickrichtung und Höhe oder verteilt sie auf die Lautsprecher. Telefon und Funk bleiben an der Körperseite des Geräts und erhalten in [C++](../native/audio/tone.cpp) ihren eigenen Klang.

## Kontakte und Telefonie

Der optionale [Dienst des Spielpakets](../games/linden/social/exchange.lua) erhält vom Server die Simulation und eine Funktion zum gezielten Senden. Das [Verzeichnis](../games/linden/social/directory.lua) gibt jeder Figur eine feste Nummer und führt ihr Kontaktbuch. Rooftalk und Kleinanzeigen liegen im [Board](../games/linden/social/board.lua), offene Notrufe in der [Hotline](../games/linden/social/hotline.lua). Die Dienstakten führt [service.lua](../games/linden/records/service.lua). Er prüft bei jeder Anfrage Abteilung und Dienstgrad und antwortet mit höchstens 14 KB, denn der Transport nimmt Pakete bis 16 KB an. Nur Akten dürfen in Gegenrichtung länger als 416 Byte sein. Der Dienst verarbeitet Angebote, Nachrichten, Standorte und [Anrufe](../games/linden/social/calls.lua) auf Kanal 0. Die Zustandsbilder für die Umgebung enthalten nur die Haltung der Figur. Die [lokale Inbox](../games/linden/social/inbox.lua) enthält Kontakte, Nachrichten und den aktuellen Anruf.

Jedes Sprachpaket trägt beim Senden eine Zielart. Bei direkter Sprache kommt eine Gesprächskennung hinzu. [Simulation:voice](../engine/simulation.lua) verlangt eine Übereinstimmung mit der aktuell angenommenen Verbindung. Der Gesprächspartner erhält diese Pakete. Seit Protokoll 44 gehen sie zusätzlich an Umstehende, wenn er den Lautsprecher eingeschaltet hat. Diese Pakete nennen die Figur mit dem Telefon statt der sprechenden. Das funktioniert außerhalb der Sichtweite und über geschlossene Türen hinweg. Die [Sitzung](../engine/client/session.lua) prüft die Kennung ein zweites Mal. Der eigene Audiokanal des Telefons wird beim Auflegen geleert. Seit Protokoll 40 gibt es als drittes Ziel den [Funk](dienst.md#funk). Der Server verteilt ihn an alle im selben Kanal und nennt dabei die sprechende Person, auch wenn sie außerhalb der Sichtweite ist. Bei einem Wechsel des Ziels muss eine schon gehaltene Sprechtaste erst losgelassen werden. Diese Trennung verhindert versehentliches Weitersprechen in den Raum. Das LAN-Protokoll ist unverschlüsselt.

## Datenbank

Der Server spielt aus dem Arbeitsspeicher und wartet nie auf eine Datenbank. Beim Start lesen die Dienste ihre Tabellen einmal ein. Danach legt [database.lua](../engine/database.lua) jede Änderung in eine Warteschlange, und [database.cpp](../native/database.cpp) schickt sie einzeln und ohne Blockieren an PostgreSQL. Bricht die Verbindung ab, läuft das Spiel weiter und die Schlange wartet. Das Ergebnis der letzten Anweisung ist dann unbekannt, deshalb muss jede Anweisung beim zweiten Mal dasselbe bewirken. Beim Herunterfahren schreibt der Server den Rest.

Die Tabellen des Telefons stehen in [schema.lua](../games/linden/social/schema.lua) als Liste von Schritten, die der Dienstakten in einem [eigenen Schritt](../games/linden/records/schema.lua). Ein veröffentlichter Schritt ändert sich nie. Neue ergänzen nur, was der vorherige Stand ignorieren kann, denn nach einem Rollback arbeitet der ältere Server mit derselben Datenbank weiter.

Ohne `RPC_DATABASE` bleibt alles im Arbeitsspeicher. So laufen LAN-Runden und Tests ohne Installation. Der Server lädt libpq erst bei Bedarf. Charakterprofile und Tattoos liegen weiterhin in [Dateien](charaktere.md#lokale-profile).

## Eigenes Lua-Paket

Mit `--game name` laden alle Prozesse lokal `games/name/init.lua`. Paket-ID und Ordnername müssen übereinstimmen. Änderungen am Lua-Code werden beim nächsten Start geladen. Der Server überträgt keinen Programmcode. Die Versionsprüfung vergleicht Protokollversion und Paket-ID. Für identische Inhalte müssen beide Geräte denselben Stand verwenden.

- Das Spiel liefert `id`, `title`, `capacity`, `visibility`, `layout`, `spawn` und `step`. Optional sind `action`, `voice`, `state`, `service` und `inbox`. [Der Protokolltest](../tests/protocol.lua) enthält ein minimales Serverpaket ohne diese Module.
- [state.lua](../games/linden/state.lua) kodiert die zusätzlichen Spielerdaten für den Transport. Ein Paket kann dafür bis zu 32 ASCII-Zeichen aus Buchstaben, Ziffern, Unterstrich, Bindestrich und Doppelpunkt verwenden.
- [client.lua](../games/linden/client.lua) wählt Eingaben, Szenerie, Avatar, Kameraanpassung und HUD. Ein einfaches erstes Experiment ist eine Änderung von `Voice.modes` in [voice.lua](../games/linden/voice.lua). Dieselbe Tabelle speist die serverseitige Hörweite und die Anzeige im Client.
- Optional implementiert das Paket einen [Charaktereditor](charaktere.md). `editor.new(config, fonts)` liefert ein Objekt mit `open(player)`, `control(dt)`, `sync(session)`, `render(renderer, time)` und dem Schalter `active`. Während der Vorschau laufen Netzwerk und Sprachwiedergabe weiter. Der Server erhält die Auswahl als gewöhnliche Spielaktion.

## Austauschbare Inhalte

Die [Lua-Werkstatt](lua-pakete.md) übersetzt ein lokales Paket in einen begrenzten Satz von Einträgen. Der [Server](../engine/packages/server.lua) veröffentlicht eine Revision für die gesamte Insel. Befehle, Apps, Interaktionen und zeitgesteuerte Angebote gehören zur jeweiligen [Registrierung](../engine/packages/library.lua). Ein vollständiger Wechsel gibt die alte Registrierung frei. Die Simulation läuft mit denselben Spielern und Fahrzeugen weiter.

## HUD und CEF

[view.lua](../games/linden/view.lua) stellt dem [Lua-HUD](../games/linden/hud.lua) den aktuellen Spieler, Kontakte und Sprachstatus bereit. Der Client erzeugt es mit `hud.new(fonts, dispatch, config)`. Das HUD kann über `screens` und `launch` eigene Ansichten anbieten. `control(view, dt)` gibt zurück, ob die Eingabe verbraucht wurde und ob gesprochen werden darf. `present(view, time)` zeichnet nach der 3D-Szene. Im normalen Spiel bleiben Türen und Sitzplätze ohne Hinweis bedienbar. [Beispiel für eine weitere App](geraete.md).

Ein späterer CEF-Adapter kann die für eine App freigegebenen Felder in eine Nachricht an die HTML-Oberfläche kopieren und erlaubte Aktionen über `dispatch` zurückmelden. Weltobjekte, Skripte und Funktionen bleiben dabei in Lua. Dafür fehlen noch Browser-Hilfsprozesse, Eingabefokus und die Texturübernahme aus dem [Off-Screen-Rendering von CEF](https://github.com/chromiumembedded/cef/blob/master/docs/general_usage.md#off-screen-rendering). Keine Spielregel benötigt einen Browser.
