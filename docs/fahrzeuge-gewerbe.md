# Güterverkehr und Inselbus in Lindenholm

Der **Boddengut 72** ist ein zweiachsiger Frontlenker der Inselspedition Boddengut. Scheinwerfer und Nebelleuchten sitzen in der hohen, dunklen Stoßstange, darüber liegt eine lackierte Klappe mit dem Grill. Zwei Stufen vor dem Rad führen zur Tür. Über dem Fahrerhaus führt ein Windabweiser zum Koffer. Dessen Kanten sind mit Metall eingefasst, die beiden Hecktüren haben Scharniere und Drehstangenverschlüsse. Unter dem Koffer hängen links der Tank, rechts Batterie und Luftkessel, dahinter der seitliche Unterfahrschutz. Auf beiden Seiten fährt der Frachter vor der Sonne. Bug und rechte Hecktür tragen das [Herstellerzeichen](reklame.md#autohersteller).

Der **Dünensprung 86** fährt mit der Anzeige **7 WESTHAFEN**. Sie ist vorn und auf der Einstiegsseite zu lesen, am Heck steht die Liniennummer. Der niedrige Mittelgang führt bis zur Hinterachse. Drei Stufen verbinden ihn mit dem erhöhten Heckbereich. Neben den beiden Doppeltüren bleibt Platz für 18 Fahrgastsitze, Haltestangen und Haltewunschtasten.

Beide Fahrzeuge nutzen den Fahrersitz der [gemeinsamen Fahrzeugsteuerung](autos.md). Beifahrer- und Fahrgastsitze, Kartenleser, Anzeigen und Türen gehören zur festen Ausstattung. Die Linie 7 hat keinen Fahrplan.

Der **Boddengut 72 R** ist der [Rettungswagen](erste-hilfe.md#rettungswagen) der Klinik: ein Transporter mit kurzer, steiler Haube und einem Kofferaufbau. Länge, Breite, Radstand und Fahrwerte gleichen dem Frachter. Der Aufbau ragt als Haube über das Fahrerhaus, an ihren Ecken sitzen die Blaulichter. Schürzen verdecken den Rahmen, die Trittstufe am Heck ist zugleich Stoßfänger.

## Klint Transit

Die [Stellplätze](../games/linden/klint/transit/bus.lua) bestimmen Linie und Ziel für jeden Bus. Bei `park(74, 13031.94, -90, 3)` übernimmt die Anzeige **03 Slate Row** aus dem [Linienverzeichnis](../games/linden/klint/airport/destinations.lua). Mit `park(1059, 12096, 90, 4, "Ironhook Field")` fährt die 04 mit abweichender Zielanzeige. Ändere einen bestehenden Eintrag an Ort und Stelle, damit die Fahrzeugnummer erhalten bleibt.

Nummer und Ziel sind vorn und rechts lesbar. Die Heckanzeige zeigt die Linie. Die Beschriftung unterstützt englische Buchstaben, Ziffern, Leerzeichen, Punkt und Bindestrich. Fahrten und Werkstattumbauten behalten die Anzeige bei. Die Fahrgäste reisen weiterhin über das Haltestellenmenü.

## Maße und Einbau

Die [Karosserien](../games/linden/vehicles/transit/init.lua) entstehen in Lua aus `Geometry`. Eine Spieleinheit entspricht einem Meter. Der Ursprung liegt auf der Straße zwischen den Achsen. Die Front zeigt nach −Z, die Einstiegsseite des Busses nach +X.

| Maß in Metern | Boddengut 72 | Dünensprung 86 |
| --- | ---: | ---: |
| Kollisionslänge | 7,16 | 8,60 |
| Breite einschließlich Außenspiegeln im Kollisionsmodell | 2,68 | 2,73 |
| Höhe | 3,26 | 3,04 |
| Radstand | 4,12 | 4,36 |
| Spurweite | 1,82 | 1,88 |
| Reifenradius | 0,435 | 0,415 |
| Anhebung der sitzenden Figur | 0,82 | 0,49 |
| Länge des seitlichen Folienstreifens | 4,28 | 1,62 |

`require("games.linden.vehicles.transit")` liefert `truck`, `ambulance` und `bus`. Jeder Eintrag stellt `build(g, level, paint, accent)` bereit. Die beiden optionalen RGB-Farben ersetzen Hauptlack und Kontrastfarbe. Auf dem Lkw färbt der Akzent die Kofferwände, beim Bus unter anderem das Dach und die Dünen. Für einen zwölf Zentimeter hohen Streifen liegen die Montageflächen unter dem Frachter und zwischen den Bustüren. Auf dem Dach bleibt jeweils vor dem Windabweiser oder der Klimaanlage Platz für Aufbauten.

Die Flotte ergänzt Räder, Kennzeichen, Lenkrad, Zifferblätter, Zeiger und aktive Lampen. Die Karosserie enthält die festen Leuchten und die Lenksäule. Die Fenster sind in den beiden näheren Stufen offen. Aus der Ferne schließen getönte Flächen die Kabine. Die Radkästen bleiben in allen drei Stufen ausgeschnitten.

## Aufbau des Busses

Der Bus entsteht im [Karosseriebau](karosserie.md) auf derselben Hülle wie die Pkw. Alle Kurven und Plätze stehen in [shape.lua](../games/linden/vehicles/transit/bus/shape.lua), daneben liegt je Baugruppe eine Datei. Die Einstiege gibt es nur rechts, deshalb baut [half.lua](../games/linden/vehicles/transit/bus/half.lua) jede Seite für sich und spiegelt die linke.

| Datei | Inhalt |
| --- | --- |
| [nose.lua](../games/linden/vehicles/transit/bus/nose.lua), [tail.lua](../games/linden/vehicles/transit/bus/tail.lua) | Stoßfänger, Leuchten, Frontscheibe, Motorklappe, Heckscheibe |
| [flank.lua](../games/linden/vehicles/transit/bus/flank.lua), [arch.lua](../games/linden/vehicles/transit/bus/arch.lua), [window.lua](../games/linden/vehicles/transit/bus/window.lua) | Seitenwand mit Klappen, Radhäuser, verklebte Scheiben |
| [doors.lua](../games/linden/vehicles/transit/bus/doors.lua) | zwei Einstiege mit je zwei Flügeln, die [shapes.lua](../games/linden/vehicles/doors/shapes.lua) ausschneidet |
| [roof.lua](../games/linden/vehicles/transit/bus/roof.lua), [mirrors.lua](../games/linden/vehicles/transit/bus/mirrors.lua) | Dach mit Klimagerät und Luken, hängende Spiegel |
| [saloon.lua](../games/linden/vehicles/transit/bus/saloon.lua), [seats.lua](../games/linden/vehicles/transit/bus/seats.lua), [rails.lua](../games/linden/vehicles/transit/bus/rails.lua), [cabin.lua](../games/linden/vehicles/transit/bus/cabin.lua) | Boden, Decke, Sitze, Haltestangen, Fahrerplatz |
| [display.lua](../games/linden/vehicles/transit/bus/display.lua) | Linienanzeigen hinter dem Glas |
| [light.lua](../games/linden/vehicles/transit/bus/light.lua) | beleuchteter Fahrgastraum bei Nacht |
| [far.lua](../games/linden/vehicles/transit/bus/far.lua) | vereinfachter Bus für die Ferne |

Die fertige Form bleibt je Stufe im Speicher. Ein anderer Lack oder eine andere Linie ändert nur Farben und Anzeigen.

### Licht im Fahrgastraum

Nach Sonnenuntergang leuchtet der Fahrgastraum, solange jemand mit eingeschalteter Zündung am Steuer sitzt. Darüber entscheidet [saloon.lua](../games/linden/vehicles/saloon.lua) aus `car.driver`, `car.off` und dem Sonnenstand. Eine zweite Fassung der Form trägt das Licht der Deckenlampen fertig in ihren Farben. Sie hat gleich viele Dreiecke und gilt in allen drei Stufen. Hinter der Trennwand bleibt der Fahrerplatz dunkler, damit die Frontscheibe frei bleibt.

Figuren brauchen echtes Licht. Dafür stehen unter `saloon` die Plätze von zwei bewegten Lampen, die nur in der Nahstufe brennen. Sie werfen auch einen schwachen Schein neben den Bus.

## Fahrerhaus und Aufbau

Lkw und Rettungswagen nutzen die Bausteine des [Karosseriebaus](karosserie.md): Haut, Fugen, Fenster, Lampen, Grill, Armaturenbrett und Sitze. Ihre Formen stehen als Kurven in [truck/shape.lua](../games/linden/vehicles/transit/truck/shape.lua) und [ambulance/shape.lua](../games/linden/vehicles/transit/ambulance/shape.lua), getrennt für Fahrerhaus, Koffer und Aufsätze. [part.lua](../games/linden/vehicles/transit/part.lua) ergänzt, was beide Fahrgestelle gemeinsam haben.

| Datei | Aufgabe |
| --- | --- |
| [hull.lua](../games/linden/vehicles/transit/hull.lua) | Außenfläche eines aufrechten Aufbaus. Breite, Front und Heck folgen der Höhe, die Ecken sind rund. Die Fläche heißt wie beim Pkw `wall`, darum passen dessen Teile darauf |
| [cabin](../games/linden/vehicles/transit/cabin/init.lua) | Türseite mit Trittstufen, Fenster, Innenraum und Spiegel des Fahrerhauses |
| [nose.lua](../games/linden/vehicles/transit/cabin/nose.lua), [forward.lua](../games/linden/vehicles/transit/cabin/forward.lua) | Die Front mit Haube und die aufrechte Front des Lkw. Die Form nennt ihre im Feld `face` |
| [arch.lua](../games/linden/vehicles/transit/arch.lua), [roof.lua](../games/linden/vehicles/transit/roof.lua), [panels.lua](../games/linden/vehicles/transit/panels.lua) | Radläufe, Dach und ebene Wände für Fahrerhaus und Koffer |
| [truck](../games/linden/vehicles/transit/truck/init.lua) | `cargo` Koffer und Hecktüren, `crest` Windabweiser und Dachleuchten, `underbody` Tank, Unterfahrschutz und Kotflügel, `livery` Beschriftung |
| [box.lua](../games/linden/vehicles/transit/ambulance/box.lua) | Koffer des Rettungswagens von außen: Schürzen, Fenster, Schiebetür, Heck und Klimagerät |
| [crest.lua](../games/linden/vehicles/transit/ambulance/crest.lua) | Haube über dem Fahrerhaus und Lampenträger am Heck mit den Blaulichtern |
| [ward.lua](../games/linden/vehicles/transit/ambulance/ward.lua) | Krankenraum mit Schränken, Geräten und Sitzen |
| [fittings.lua](../games/linden/vehicles/transit/ambulance/fittings.lua) | Was sich bewegt oder blinkt: Hecktüren, Trage und Blaulicht |

Ein Fahrzeug trägt die Form seines Fahrerhauses im Feld `cab`. Daraus schneidet [shapes.lua](../games/linden/vehicles/doors/shapes.lua) die Türen, und die Scheinwerfer leuchten an der Stelle, an der das Blech sie hat. Die fertige Form bleibt je Detailstufe im Speicher, ein neuer Lack tauscht nur die Farben.

## Rundungen

Nach dem Aufbau glättet die Flotte mit `g:smooth(spec.smooth)` die Normalen an gemeinsamen Kanten. Lkw und Rettungswagen verwenden 40 Grad, der Bus 34. Bei größeren Winkeln oder Farbwechseln bleibt eine scharfe Kante erhalten.

## Prüfen

`test transit_hull` tastet die Haut beider Fahrerhäuser auf Löcher und verkehrt herum liegende Flächen ab und prüft Türschnitte und die Schwenkrichtung der Hecktüren am Rettungswagen. `luajit tests/transit.lua` baut alle drei Karosserien mit Standardfarben und mit einer zweiten Lackierung. Der Test prüft Geometriegrenzen, freie Sicht, Radkästen, Montageflächen und Dreieckszahlen. Am Bus vergleicht er die [Außenhaut](../tests/transit_bus.lua) mit der Hülle und sucht Löcher. Die Werte gelten für die Karosserie ohne die gemeinsam gezeichneten Teile.

| Modell | Nah | Mittel und Schatten | Fern |
| --- | ---: | ---: | ---: |
| Boddengut 72 | 18 582 | 2 444 | 386 |
| Boddengut 72 R | 19 584 | 2 532 | 428 |
| Dünensprung 86 | 23 531 | 3 185 | 522 |
