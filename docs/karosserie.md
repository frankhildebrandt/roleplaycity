# Karosseriebau

Ein Pkw beschreibt seine Form in einer Datei aus Kurven und Maßen. Den Rest baut [coachwork](../games/linden/vehicles/coachwork/init.lua): Haut, Fugen, Scheiben, Lampen, Stoßstangen, Radhäuser, Sitze und die zwei einfacheren Stufen für die Ferne. Das erste Modell ist der [Lindenkai 4](../games/linden/vehicles/coachwork/models/lindenkai.lua), der [Kliffwerk Skar](../games/linden/vehicles/coachwork/models/skar.lua) zeigt die Bausteine für einen hohen Wagen, der [Reetwerft Luv S](../games/linden/vehicles/coachwork/models/luv.lua) einen kurzen Zweitürer mit lackierten Stoßstangen, die [Sielwerk Vesper](../games/linden/vehicles/coachwork/models/vesper.lua) eine lange Limousine mit Kofferraum, der [Sielwerk Förde](../games/linden/vehicles/coachwork/models/foerde.lua) den Kombi dazu, der [Sielwerk Tide](../games/linden/vehicles/coachwork/models/tide.lua) einen Van mit Schiebetüren und drei Sitzreihen, der [Riffwerft Kapp](../games/linden/vehicles/coachwork/models/kapp.lua) einen Pick-up mit offener Ladefläche und der [Kliffwerk Orkan](../games/linden/vehicles/coachwork/models/orkan.lua) einen Supersportwagen mit Mittelmotor. Der [Tordalk Säbler](../games/linden/vehicles/coachwork/models/saebler.lua) hat den Motor vorn, eine lange Haube zwischen erhabenen Kotflügeln und eine weit zurückgesetzte Kabine. Der [Tordalk Sterntaucher](../games/linden/vehicles/coachwork/models/sterntaucher.lua) ist ein kleiner Mittelmotorwagen mit runden Kotflügeln, Lampen obenauf und einem Dach, das ins Heck ausläuft. Zwei offene Wagen mit Stoffverdeck stehen in [Cabrios](cabrios.md). Der [Linienbus](fahrzeuge-gewerbe.md#aufbau-des-busses) nutzt Hülle, Leuchten und Fugen und setzt seine übrigen Baugruppen selbst zusammen.

## Wie die Form entsteht

[hull.lua](../games/linden/vehicles/coachwork/hull.lua) rechnet aus den Kurven eine rechte Wagenhälfte, [sheet.lua](../games/linden/vehicles/coachwork/sheet.lua) zeichnet sie gespiegelt dazu. Alle Teile fragen dieselbe Fläche nach ihren Punkten. Darum liegen Griffe, Lampen und Zierleisten immer auf dem Blech, auch wenn sich eine Kurve ändert.

| Fläche | Ort | Gehört zu |
| --- | --- | --- |
| `wall` | Weg um den Grundriss, Höhe | Flanken, Front, Heck |
| `crown` | Weg um den Grundriss, 0 bis 1 | runde Kante über der Wand |
| `wing` | Weg um den Grundriss, Abstand in Metern zur Oberkante der Wand: darüber auf der runden Kante, mit Minus auf der Wand | Lampen im Kotflügel |
| `deck` | X, Z | Motorhaube, Windlauf |
| `house` | Weg um die Kabine, 0 bis 1 nach oben | Säulen und Scheiben |
| `brow` | Weg um die Kabine, 0 bis 1 | runde Dachkante |
| `roof` | X, Z | Dach |

`hull:at(Fläche, a, b, Tiefe)` liefert einen Punkt, die Tiefe führt ins Blech hinein. Eine [Fuge](../games/linden/vehicles/coachwork/joint.lua) ist eine flache Mulde im selben Netz, deren Lack zur Mitte hin dunkel ausläuft. Eine tiefe, schmale Nut zerfällt auf Abstand in Punkte, weil ihre eigene Kante den Grund verdeckt und sie dünner als ein Bildpunkt wird. Die Mitte ist lackiert, weil nur Lack beim Schneiden einer Tür eine geschlossene Kante bekommt. Wo zwei Bleche ohne gemeinsames Netz aneinanderstoßen, brauchen beide dieselben Stützpunkte oder einen Streifen dahinter aus [seams.lua](../games/linden/vehicles/coachwork/seams.lua), sonst blitzt Tageslicht durch. Mit `sealed` teilen Dach, Dachkante, Windlauf und Haube die Ecken ihrer Nachbarn, für die übrigen Stöße sorgt [seal.lua](../games/linden/vehicles/coachwork/seal.lua). In der mittleren Stufe ersetzt `Joint.ribbon` die Mulde durch ein dunkles Band auf dem Blech.

## Ein neues Modell

1. Kopiere `models/lindenkai.lua` und setze zuerst die Außenmaße: `width`, `front`, `rear`, `corner`, `low`. Radstand, Spur und Radgröße stehen weiter im Fahrzeug selbst (`axle`, `track`, `radius`).
2. Zeichne die Seitenansicht: `top` ist die Oberkante der Wand, `hood` die Haube, `crease` der Falz, `eaves` die Dachkante, `camber` die Dachwölbung. Jede Kurve ist eine Liste `{Z, Wert}` und schwingt nie über ihre Punkte hinaus.
3. Zeichne die Querschnitte: `flank`, `nose` und `tail` geben zu jeder Höhe an, wie weit das Blech hinter der breitesten Stelle bleibt. `taper` zieht die Flanken zu den Enden hin ein, `bow` wölbt Front und Heck.
4. Setze Kabine und Türen: `cabin` mit Fußpunkt und Neigung der Frontscheibe, `doors` mit den Fugen an Schweller und Gürtellinie und den Fensterrändern, dazu `quarter` und `hatch`.
5. Setze Lampen, Grill, Stoßstangen, Spiegel, Griffe, Tankklappe, Auspuff und Sitze. Mit `trim` kommt auch das Armaturenbrett aus dem Karosseriebau.
6. Trage die Datei im Fahrzeug als `coach` ein und schließe es mit [car.lua](../games/linden/vehicles/coachwork/car.lua) ab, wie in [sielwerk.lua](../games/linden/vehicles/sielwerk.lua). Leuchten, Blinker, Kennzeichen, Folien und Dachaufbau folgen dann dem Blech. Selbst angeben musst du die Kennzeichenhöhen `plateY` und `plateRear` und die dritte Bremsleuchte `third`.
7. Nenne unter `signs` die Stellen für das [Herstellerzeichen](reklame.md#autohersteller) an Bug und Heck. Der Renderer setzt die Plaketten in der Nahstufe auf das Blech.
8. Ersetze den Eintrag in [mounts.lua](../games/linden/vehicles/custom/mounts.lua) durch `coachwork(spec)`. Spoilerkante, Unterkante, Radläufe, Stoßstangen und Auspuff kommen dann aus der Karosserie. Lass in [shapes.lua](../games/linden/vehicles/doors/shapes.lua) den Bauer `coach` die Türen schneiden.
9. Starte `test coachwork` und die [Wagenschau](autos.md#wagenschau). Vergleiche jede Runde mit echten Fotos.

Der Test erlaubt je Karosserie 20.000 Dreiecke aus der Nähe, 2.500 in der mittleren Stufe und 260 in der Ferne. [cast.lua](../games/linden/vehicles/coachwork/cast.lua) behält die fertige Form je Stufe, ein neuer Lack tauscht nur die Farben.

## Maße in der Modelldatei

| Feld | Bedeutung |
| --- | --- |
| `arch` | Radius des Radausschnitts, Höhe und Breite der Ausstellung, Abstand der inneren Radhauswand vorn und hinten. `haunch` stellt die hinteren Kotflügel stärker aus als `flare` die vorderen. `near` und `far` sind die Stücke des Bogens in der nahen und der mittleren Stufe, ohne Angabe 15 und 8. Mit `sparse` enden Zeilen der Flanke am Rand des Radausschnitts. So passen dort bei gleicher Dreieckszahl mehr Stücke hinein, und der Bogen wird runder |
| `shoulder` | Wie stark das Blech über dem Falz zur Scheibe hin einzieht |
| `ledge` | Breite der runden Kante zwischen Wand und Haube |
| `bonnet` | Vordere und hintere Breite der Haube, ihr Ende und ihre Wölbung `crown`. Ein negativer Wert senkt die Mitte zwischen die Kotflügel. Die Kurve `dome` sagt, wie viel der Wölbung an welcher Stelle gilt. An einer Fuge muss sie 0 erreichen, wenn das Blech dahinter flach ist. Mit `plain` reicht sie ohne Fuge bis an den Bug. `joint` setzt dann doch eine Fuge, in diesem Abstand von der Mitte und quer über den Bug. `sealed` legt Streifen unter ihren Rand und unter die Heckkante, falls dort bei stark gebogenem Blech Haarrisse aufblitzen. `line` zieht eine feine dunkle Linie um eine Haube mit `plain`. Sie beginnt bei diesem Anteil der runden Kante am Bug, etwa über der Lampe, und läuft bis zur Scheibe |
| `dense` | Mehr Stützpunkte für stark geschwungene Flanken und Kotflügel. Die runde Kante folgt dann der Neigung der Haube |
| `cabin.heel` | Wie weit der Bogen unter der hinteren Säule auf die Flanke und auf das Heck reicht |
| `cabin.arc` | Wie weit sich die Heckscheibe in der Mitte hebt. Damit läuft das Dach in einem Bogen ins Heck aus |
| `roof.flush` | Die runde Dachkante kommt mit der Neigung des Dachs an. Ohne dieses Feld endet sie waagerecht, was bei einem stark gewölbten Dach eine Stufe zeigt |
| `inner` | Ebene, bis zu der Türen ausgeschnitten werden: unter dem Gürtel, am Gürtel, am Dach |
| `cabin.bend`, `roof.rim` | Eckradius der Kabine und Breite der runden Dachkante. Beide müssen gleich sein, sonst klafft innen ein Spalt am Dachhimmel |
| `lining` | Abstand der Innenverkleidung von der Mitte, knapp außerhalb von `inner` |
| `sill`, `belt`, `lintel` | Höhe der Fuge am Schweller, der Gürtellinie und der Türoberkante |
| `glass`, `round` | Breite des Fensterrahmens je Kante und Radius der Ecken |
| `seats` | Farben und mit `bench` die halbe Breite der Rückbank und ihr Bodenpunkt `{Y, Z}` wie in [seating.lua](../games/linden/vehicles/seating.lua), dazu `headrests` für niedrige Kopfstützen hinten oder mit `rests` die Plätze freistehender. `pair` stellt zwei Einzelsitze in die Wagenmitte. Ohne `bench` schließt die Kabine am Ende des Bogens `boot.heel` mit einer Wand |
| `rail` | Abstand der Fensteroberkante zur Dachkante. Die Seitenfenster folgen damit dem Dachbogen. Ohne dieses Feld liegt ihre Oberkante waagerecht auf `lintel` |
| `gate`, `hatch` | Fuge der Heckklappe neben den Leuchten und um die Scheibe |
| `gate.reach` | Wie weit das Heckblech um die Ecke reicht. So passt ein Rücklicht hinein, das sich bis auf die Flanke zieht |
| `nosepiece` | Unterkante der Frontmaske, Grenze zwischen Grill und Lampe. `grille` nennt Höhen, obere und untere halbe Breite und Querlamellen `slats` oder Stäbe `posts` mit einer hellen Linie `line`. Ohne `grille` bleibt die Nase geschlossen. Mit einem `snout` bestimmt die Unterkante nur noch, wie hoch die Front nach einem Unfall aufreißt |

Reichen Lampen um die Ecke, müssen `top` und `hood` dort bis zur Fuge von Haube, Kofferraumdeckel oder Heckklappe waagerecht verlaufen. Sonst bleibt zwischen Wand und Deckel ein Schlitz.

## Bausteine zur Auswahl

Ein Modell bekommt diese Teile nur, wenn es ihr Feld nennt.

| Feld | Baustein |
| --- | --- |
| `boot` | Stufenheck: Vorderkante, Breiten und Wölbung des [Kofferraumdeckels](../games/linden/vehicles/coachwork/boot.lua), Ende des Bogens unter der hinteren Säule und mit `window` der Fußpunkt der Heckscheibe. `draw` über 1 zieht den Bogen ein, damit eine schmale Kanzel zwischen breiten Kotflügeln ausläuft. Ohne dieses Feld bekommt der Wagen eine Heckklappe |
| `bed` | Offene [Ladefläche](../games/linden/vehicles/coachwork/bed.lua) statt des Kofferraumdeckels: Vorder- und Hinterkante, halbe Breite `side`, Bodenhöhe, Abstand der Radkästen `wheel` und Höhe des Klappengriffs `grip`. Die Fugen der Klappe kommen aus `gate`. `boot` nennt weiter den Fuß der Rückwand, `boot.front` ist der Spalt zwischen Kabine und Ladefläche |
| `gear` | [Ausrüstung](../games/linden/vehicles/coachwork/gear.lua) für schlechte Wege: Überrollbügel `hoop`, Ansaugschnorchel `snorkel` und Trittbretter `steps` |
| `doors[2].slide`, `track` | Die zweite Tür gleitet um diesen Weg nach hinten statt aufzuschwenken. `track` zeichnet ihre Schiene: Höhe und beide Enden |
| `quarter.blind` | Blech statt des kleinen Fensters hinter der letzten Tür |
| `plastic` | Farbe für Stoßstangen und Anbauteile aus Kunststoff |
| `trim` | [Armaturenbrett](../games/linden/vehicles/coachwork/cockpit.lua), Mittelkonsole und Innenspiegel, dazu Hutablage oder Laderaumabdeckung und Türverkleidungen in diesen Farben für Leder und Holz |
| `soft` | [Stoffverdeck](cabrios.md#das-verdeck): Ränder der Seitenscheiben `pane` mit Stegen `posts`, Ende des Bogens `heel`, Fußpunkt der Heckscheibe `window`, Gelenk im Kasten `pivot` und Zahl der Spriegel `bows`. Der Wagen braucht dazu `boot` |
| `screen`, `hoops` | Eigene Farbe für den Scheibenrahmen eines offenen Wagens, Ort und Höhe von zwei Überrollbügeln |
| `seats.sport` | Schalensitze mit fester Kopfstütze, ohne Rückbank |
| `ridges` | [Erhebungen](../games/linden/vehicles/coachwork/ridges.lua) längs über Haube und Kofferraum, etwa Kotflügel, die über die Haube aufragen, oder ein Mittelgrat. Jede nennt als Kurven den Abstand `at` ihres Kamms von der Mitte und ihre Höhe `high`, dazu die Breite des Auslaufs nach innen `inner` und außen `outer`. Mit `sharp` fällt sie gerade ab, ihr Kamm ist dann eine Kante |
| `bonnet.fold` | Scharfe Kante vom Kotflügel zur Nase, mit denselben Angaben wie eine Erhebung in `ridges`. `at` nennt nur ihren Abstand von der Mitte an der Nase und an der Kabine. Die Spalten der Haube folgen ihr. Am Bug muss sie auf einem der zehn Schritte von `snout` liegen. Nicht zusammen mit `ridges` |
| `waist` | [Taille](../games/linden/vehicles/coachwork/waist.lua): eine Mulde in der Flanke, die scharf am Falz beginnt und nach unten weich ausläuft. `depth` ist ihre Tiefe als Kurve, `reach` ihre Höhe. Zusammen mit `scoop` folgen die Zeilen der Flanke dem Kanal, die Mulde muss dann flach sein und vor der Öffnung auslaufen |
| `skirt` | Dunkle [Schwellerblende](../games/linden/vehicles/coachwork/skirt.lua) am Fuß der Türen und daneben. `top` ist ihre Oberkante als Kurve und darf zum Hinterrad ansteigen, `out` sagt, wie weit sie unten absteht |
| `seats.seam`, `trim.line` | Farbe der Ziernähte an den Sitzen und der beiden Linien im Armaturenbrett |
| `quarter.frame` | Farbe des Rahmens um das kleine Fenster hinter der Tür und ohne `canopy` auch des Dachholms |
| `gills` | Aufgesetzter dunkler Lufteinlass mit Lamellen und lackierter Klinge in der Flanke zwischen vier Orten `{Z, Höhe}` |
| `bright` | Helle Fensterrahmen und schwarze Türsäulen |
| `stripe` | Zierleiste auf der Flanke: `below` folgt dem Falz, `height` und `color` legen sie gerade an den Schweller |
| `mirror.painted` | Spiegelgehäuse in Wagenfarbe |
| `headlamp.corners` | Breite Lampe zwischen vier Ecken, die um die Ecke des Wagens reichen darf: Spiegelschalen `units`, helle Linie `line` und Blinker `amber` hinter hellem Glas |
| `headlamp.wing` | Die breite Lampe sitzt oben im Kotflügel. Alle Höhen zählen dann ab der Oberkante der Wand. Eine [Schablone](../games/linden/vehicles/coachwork/stencil.lua) spart die Felder unter ihr aus und schließt das Blech bis an ihren Rand. Über dem Lufteinlass bleibt der Bug glatt. Braucht `snout` |
| `taillamp.lid` | Setzt das rote Band über den Deckel fort, `panel` ist der dunkle Grund. `smoked` tönt den Blinker. Am offenen Heck `stern` läuft das Band bis zur Mitte durch, `panel` ist dort der dunkle Grund unter den äußeren Enden |
| `bumper.painted` | Stoßfänger in Wagenfarbe mit Kantenradius `round`, auf Wunsch mit heller Leiste `strip` und aufgesetzten Feldern `fields` für Lufteinlässe und Rückstrahler |
| `mask` | Versenkte dunkle [Maske](../games/linden/vehicles/coachwork/mask.lua) über die ganze Front statt Grill und einzelner Lampe: Unterkante, Oberkante, Seite, Tiefe, Rippen mit eigener Farbe als drittem Wert und mit `lamps` weitere Lampen innen neben `headlamp`, mit `glass` auch in einer anderen Glasfarbe |
| `headlamp.width` | Halbe Breite einer eckigen Lampe mit Projektor. Ohne dieses Feld ist die Lampe rund |
| `bumper.face` | Eigener Querschnitt der Stoßstange: Höhe, Abstand hinter der Vorderkante und Farbe bis zur nächsten Zeile, auch `accent` für die Akzentfarbe. Zeilen mit `far` bleiben in der mittleren Stufe, `skid` gibt dem Mittelstück eine andere Farbe, etwa für einen Unterfahrschutz oder einen Lufteinlass. Reicht sie bis zur Unterkante, sagt `tuck`, wie weit sie dort zurückweicht, damit Anbausätze davor ansetzen |
| `bumper.fog` | Nebelleuchten in der Stoßstange |
| `cladding` | [Kunststoff](../games/linden/vehicles/coachwork/cladding.lua) um Radläufe und Schweller, dazu ein Band über die Türen von Radlauf zu Radlauf |
| `rails`, `visor` | [Dachreling](../games/linden/vehicles/coachwork/rails.lua) und [Blende](../games/linden/vehicles/coachwork/visor.lua) über der Heckscheibe. Mit `rails.color` bekommt die Reling eine eigene Farbe |
| `frames`, `roof.color` | Eigene Farbe für Türrahmen und Dach, die Akzentfarbe bleibt dann für die Reling |
| `electric`, `twin` | Kein Auspuff, ein Endrohr auf jeder Seite. Der dritte Wert von `pipe` ist das Ende der Rohre, wenn sie unter der Stoßstange hervorschauen |
| `snout` | Niedriger [Bug](../games/linden/vehicles/coachwork/snout.lua) ohne Grill: ein breiter Lufteinlass `mouth` mit Rippen und lackierten Stegen `strakes`, darüber die Lampen im Blech. `cut` ist die Höhe zwischen beiden, `split` der Abstand von der Mitte, an dem das Lampenfeld beginnt. `aside` setzt auf jede Seite eine zweite Öffnung. `mouth` bekommt dann sechs der zehn Schritte über den Bug, `aside` vier, und beide grenzen bei 60 % der vorderen Haubenbreite aneinander |
| `stern` | Offenes [Heck](../games/linden/vehicles/coachwork/stern.lua) statt der Stoßstange: dunkles Band `recess` mit Leuchten, lackierte Leiste ab `bar`, Blende `panel` für Kennzeichen und Endrohre und unter `low` ein Diffusor. Seine Finnen stehen bei `fins` und enden vor den Ecken. Bis zur Höhe `apron` sind die Ecken dunkel wie `plastic`. Mit `recess.side` endet das Feld des Bands an dieser Stelle, das Blech um die Ecke bleibt glatt |
| `pipe.pair` | Zwei Endrohre je Seite am offenen Heck, mit diesem Abstand ihrer Mitten |
| `scoop` | Kanal in der Flanke, der sich zum Lufteinlass hinter der Tür weitet: Beginn `from` mit Höhen `start`, Öffnung `mouth` von `low` bis `high`, Lage des Grunds `bed`, Breite der oberen Kante `lip` und Tiefe. Statt `start`, `low` und `high` können zwei Kurven `lower` und `upper` seine Kanten führen. `lean` neigt die Öffnung um so viel je Meter Höhe nach hinten, damit sie dem Radausschnitt folgt. Ein `rise` über 1 hält ihn in der Tür flach und gräbt ihn erst dahinter ein. `tone` färbt den Grund, die Öffnung hinter der Tür ist dann schwarz. An der Tür darf er nicht tiefer reichen als `inner`, sonst bleibt beim Öffnen ein Loch Ist der Bug niedriger als der Kanal, staucht `yields` die Zeilen dort unter den Falz |
| `vents` | Dunkle [Luftauslässe](../games/linden/vehicles/coachwork/vents.lua) mit Lamellen auf einer Fläche, je vier Ecken. Auf `deck` stehen die Ecken mit dem größeren Z am Schluss. `lift` hebt einen Auslass um dieses Maß über das Blech und stellt eine lackierte Klinge an seine hintere Kante. `tone` macht ihn matt und färbt die Lamellen, `proud` hebt ihn auf stark gewölbtem Blech knapp darüber |
| `blades` | Schmale [Klingen](../games/linden/vehicles/coachwork/blades.lua) in der Akzentfarbe auf der Flanke, je als Folge von Z, Höhe und Breite. An einer Türfuge endet die eine und beginnt die nächste. Neben einem Kanal liegen sie ganz auf dem Blech |
| `engine` | [Motor](../games/linden/vehicles/coachwork/engine.lua) unter der Heckscheibe: Bodenhöhe, Mitte und Farbe. Über großen Hinterrädern liegt die Ablage daneben mit `shelf` höher als der Boden |
| `airbox` | [Lufthutze](../games/linden/vehicles/coachwork/airbox.lua) auf dem Dach, die als Grat über die Heckscheibe zum Motor läuft. `line` nennt ihre Stationen von vorn nach hinten: Z, halbe Breite, Fuß und Scheitel |
| `canards` | [Luftleitbleche](../games/linden/vehicles/coachwork/canards.lua) an den Bugecken, je von `from` nach `to` als Weg um den Grundriss und Höhe. `out` ist ihre Breite, `accent` färbt die Kante |
| `wing` | [Werksflügel](../games/linden/vehicles/custom/factorywing.lua) auf Stelzen: Höhe, Z, halbe Spannweite, Tiefe `chord`, Fuß der Stelzen und Farbe der Kanten `edge` an Blatt und Endplatten. Ein Spoiler aus der Werkstatt ersetzt ihn, die Auswahl nennt ihn dort „Serie“. Seine Dreiecke zählen zur Grenze der Karosserie |
| `canopy`, `rocker` | Dunkle Farbe für Windlauf, Säulen und Dachholm der Kanzel. `sail` färbt auch die hintere Säule und den Rahmen der Heckscheibe. `rocker` färbt den unteren Rand der Flanke wie `plastic`, mit `"rear"` erst ab der Vorderachse |
| `cowl` | Eigene Farbe für den Windlauf |
| `sealed` | Dichte Stöße zwischen den Blechen in der Nahstufe. Braucht `boot` und `stern` |
| `doors[1].wing` | Die Tür schwingt um diesen Winkel nach oben |
| `headlamp.dark`, `headlamp.pieces` | Schwarzer Lampengrund und Zahl der Stützpunkte je Kante. Felder nebeneinander brauchen an der Ecke dieselben. `headlamp.facets` ist die Zahl der Ecken jeder Spiegelschale, ohne Angabe 16 |
| `belly` | Tiefster Punkt des Wagenbodens. Er schaut dann bei einem flachen Wagen nicht unter Bug und Schweller hervor |

## Andere Bauformen

Geprüft sind das viertürige Fließheck, der hohe Viertürer mit steilem Heck, der kurze Zweitürer, die lange Limousine, der lange Kombi, der Van, der Pick-up mit kurzer Kabine, der flache Zweisitzer mit Mittelmotor, der Hypersportwagen mit Werksflügel, das Coupé mit langer Haube und Frontmotor, der kleine Mittelmotorwagen mit runden Kotflügeln, der flache Roadster und das viersitzige Cabrio.

- **Lange Haube mit kräftigen Kotflügeln:** Haubenlänge, zurückgesetzte Kabine, spitzer Grundriss und knappes Heck gehen über Kurven. `arch.haunch` stellt die hinteren Kotflügel stärker aus, `ridges` zieht sie vorn wie hinten über Haube und Deckel hinaus, `waist` zieht die Flanke dazwischen ein. `snout` ersetzt Grill und Maske. Ohne `nosepiece.grille` bleibt der Bug geschlossen.
- **Runde Kotflügel und fallendes Dach:** `top` steigt über den Rädern über `hood`, `ledge` macht die Kante dort breit. `headlamp.wing` setzt die Lampen oben in den Kotflügel. `eaves`, `camber`, `roof.flush` und `cabin.arc` führen das Dach in einem Bogen ins Heck. Der Motor unter der Heckscheibe kommt aus `engine`. Vorlage ist der Sterntaucher. Ganz runde Lampen oben im Kotflügel gibt es noch nicht.
- **Rennwagen für die Straße:** Hohe Kotflügel neben einer tiefen Haube entstehen aus `ledge`, `top` und einem negativen `crown`, `bonnet.fold` zieht ihre Kante bis zur Nase. Am höchsten Punkt des Radausschnitts müssen `crease` und die Haube über dem Ausschnitt bleiben. Ein dunkler Kanal mit einer hellen Klinge darunter lässt die Flanke flacher wirken und endet als Öffnung vor dem Hinterrad. Lufthutze, Leitbleche und Werksflügel sind eigene Bausteine. Luft strömt nur scheinbar hindurch: Ein offener Spalt zwischen Kotflügel und Rumpf fehlt.

### Vorbilder für die nächsten Modelle

Geplant sind Wagen mit eigener erfundener Marke und eigenem Logo, angelehnt an diese Autos. Übernommen wird nur die Formensprache, keine fremde Marke und kein fremdes Logo.

| Gruppe | Vorbilder | Was dem Karosseriebau dafür noch fehlt |
| --- | --- | --- |
| Limousine | Audi A8 | nichts, siehe Sielwerk Vesper |
| Frontmotor, langes Coupé | BMW M4, ältere Corvette | nichts, siehe Tordalk Säbler |
| Heck- und Mittelmotor | Porsche 911, Porsche Cayman GTS | nichts für den Mittelmotor, siehe Tordalk Sterntaucher. Dem Heckmotor mit vier Sitzen fehlen runde Lampen im Kotflügel |
| Supersportwagen | McLaren F1, McLaren Senna, Ferrari 488 Pista, Noble M600, Bugatti Chiron, Koenigsegg Agera RS, Pagani Huayra Roadster, neue Corvette | nichts, siehe Kliffwerk Orkan und Tordalk Skua. Ganz vom Rumpf gelöste Kotflügel gibt es nicht |
