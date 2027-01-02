<img src="assets/roleplaycity.png" width="96" height="96" alt="RoleplayCity">

# RoleplayCity

[Änderungen](CHANGELOG.md) · [Grafik](docs/grafik.md) · [GPL-3.0-only](LICENSE) · [Lizenzen und Quellen](NOTICE.md) · [Architektur](docs/architektur.md) · [Bauen mit Blender und Lua](docs/bauen.md)

Auf **Lindenholm** treffen sich zwei Spieler am Lindenkai. Sie können sich zuwinken, das Café öffnen, am selben Tisch Platz nehmen und sich unterhalten. Wer draußen bleibt, hört das Gespräch bei geschlossener Tür nicht mehr. Über ihr Handy können sie Nummern austauschen, schreiben, einen Treffpunkt teilen, einander anrufen und [vieles mehr](docs/geraete.md). Von der Altstadt führen Straßen zum Tannenpass, nach Mühlgrund und an die Küste.

![Frank und Mira vor dem Café Linde im nativen 3D-Client](docs/lindenkai.png)

Ein Prototyp für macOS, Windows und Linux mit C++20 als nativer Basis, LuaJIT für die Engine und einem austauschbaren [Lua-Spielpaket](games/linden/init.lua). Die [Architektur](docs/architektur.md) beschreibt die Schnittstellen, das Netzwerk und den vorgesehenen Übergang vom Lua-HUD zu CEF.

## Gemeinsam auf Lindenholm spielen

1. Lade den [Launcher für macOS auf Apple Silicon, Windows x64 oder Linux x64](https://roleplaycity.hildebrandt.io/) herunter. Entpacke die ganze ZIP-Datei und öffne **RoleplayCity**. Unter Linux brauchst du einen Vulkan-Treiber, GTK 3 und glibc ab 2.39, etwa Ubuntu 24.04 oder ein aktuelles Arch.
2. Klicke **Mit Discord anmelden** und bestätige im Browser den Zugriff mit deinem Konto auf dem Discord-Server RoleplayCity. Der Launcher prüft den Spielstand und lädt fehlende oder geänderte Dateien.
3. Klicke auf **Spielen**. Das Launcher-Fenster schließt sich beim Spielstart und öffnet sich wieder, sobald du das Spiel beendest. Die verschlüsselte Verbindung für Spiel und Sprache bleibt im Hintergrund aktiv. Mit **H** findest du im Spiel das Handbuch. Beim ersten Besuch gibst du deiner Figur einen Rollenspielnamen und ein Alter. Später kehrst du zu deiner gespeicherten Figur zurück.

Die Testpakete haben noch keine Apple-Notarisierung oder Windows-Herausgebersignatur. macOS oder Windows können den Start blockieren. Der [Quellcode](#aus-dem-quellcode-starten) lässt sich auch für lokale Spielrunden ohne Discord bauen. Für den Zugang zum betriebenen Server gelten die [Spielregeln](https://roleplaycity.hildebrandt.io/terms) und die [Datenschutzhinweise](https://roleplaycity.hildebrandt.io/privacy).

Die [Betriebsanleitung](docs/betrieb.md) erklärt, wie eine Änderung an Lua, Modellen oder Client auf die Insel gelangt und wann laufende Sitzungen enden.

## Uhrzeit und Wetter

Lindenholm startet um **17 Uhr**. Ein Tag mit Nacht dauert zunächst **120 echte Minuten**. Die Uhr auf Smartphone und Tablet, der Sonnenstand und das Wetter richten sich für alle nach dem Server. Am Kai spiegeln sich bei Regen die Laternen und Fassaden im Asphalt.

In [config.lua](games/linden/environment/config.lua) wählst du den Tageszyklus, die lokale Serverzeit oder UTC mit einem festen Minutenversatz. Die [Anleitung zu Uhrzeit und Wetter](docs/wetter.md) zeigt auch, wie Lua während des Spiels die Zeit umstellt und Regen oder Nebel aufziehen lässt.

## Ein Treffen verabreden

Oben rechts erscheinen [Statushinweise](docs/wirtschaft.md) nur bei Bedarf. Hunger und Durst melden sich ab 75 %, ab 95 % wird die Warnung rot. Ein aktiver Rausch zeigt seine Restzeit. **I** öffnet das Smartphone, **T** das Tablet. Eine Anfrage, Nachricht oder ein Anruf lässt das Telefon kurz unten rechts erscheinen. Unter **Ton → Telefon einblenden** oder mit `notifications = false` in [config.lua](games/linden/devices/config.lua) lässt sich das abschalten.

1. Geht auf ungefähr drei Meter mit freier Sicht zueinander. Wähle **I → Kontakte → Mit AirShare tauschen** und die passende Richtung. Die andere Person nimmt mit **I → Annehmen** an. Welchen Namen sie dabei sieht, bestimmt dein [Handyprofil](docs/geraete.md#handyprofil-und-airshare).
2. Klicke beim Kontakt auf die Sprechblase und schreibe mit **Eingabe** eine Nachricht. Die Stecknadel sendet deine aktuelle Position. Ein Klick auf die Nachricht öffnet den Treffpunkt auf dem Tablet.
3. Der grüne Hörer startet einen direkten Anruf. Nach der Annahme **V** zum Sprechen halten. Mit **Esc** steckst du das Telefon ein und kannst weiterlaufen. **I** bringt dich zum roten Hörer zurück.

![Nachrichten und geteilter Standort am Lindenkai](docs/chat.png)

[Bedienung, Gesprächsregeln und eigene Lua-Apps](docs/geraete.md)

## Die Insel erkunden und bebauen

Mit **M** öffnest du die [Inselkarte](docs/insel.md). Unter **Gebäude** findest du [die begehbaren Ziele](docs/insel.md#gebäude-auf-lindenholm). Wähle eines aus und drücke **Eingabe**. Vom Ankunftspunkt aus gehst du mit **W** zum Eingang. Mit **E** setzt du dich oder öffnest eine Tür. Öffentliche Türen reagieren auf den Weg zur Schwelle. Durchgänge bleiben offen, solange jemand darin steht.

Unter **Sehenswürdigkeiten** und **Unterhaltung** findet ihr 45 [Ausflugsziele](docs/ausflugsziele.md). **← →** wechselt den Reiter, **↑ ↓** das Ziel. Die Schnellreise bleibt auf deiner Insel. Nach Klint und zurück bringt euch die Fähre am Südhafen. Für eine erste Szene reist gemeinsam zu **Radio Nullwelle** im Westhafen. Ein Gast will nur hinter verschlossener Tür sprechen. Was hat er den Leuten im Studio zu erzählen?

In den [Tauchrevieren](docs/tauchen.md) leiht ihr mit **E** am Kielgrund-Stand ein Tauchset aus. Schwimmt zur rot-weißen Boje. Haltet **Strg** zum Abtauchen oder die **Leertaste** zum Auftauchen. Unter Wasser zeigt die Anzeige Tiefe und Luftvorrat. Mit **E** könnt ihr in der Nähe eines anderen Tauchers Luft teilen.

Für eine Studiosession findet ihr am Oststrand **Lichtflut** und im Westhafen **Speicher 7**. In der [Studioausstattung](docs/tontechnik.md) stehen unter anderem zwei Mischpulte, Schlagzeug, Mikrofon und Filmkamera. Die Geräte dienen dem Rollenspiel. Die Sprachfunktion bleibt davon unabhängig.

Am **Autohaus** könnt ihr 16 [Fahrzeugmodelle](docs/autos.md) kostenlos ausprobieren. Mit **F** steigt ihr ein und aus. Im Stand bewegt **N** das Cabrioverdeck. [Umbauten](docs/autos.md#umbauten-durch-die-werkstatt) von der Lackierung bis zur Fahrphysik macht die Werkstatt **Tiefgang 12** auf Klint, jede Änderung steht mit Namen im Protokoll. Fahrt zum Tanken, Laden oder Reparieren an eine der sieben [Fjordfunke-Stationen](docs/tankstellen.md). Drückt im Stand auf dem Fahrersitz **E** und bestätigt die Zahlung mit **Eingabe**. Alle drei Leistungen kosten Spielgeld. Bei einem schweren Unfall bleibt das Fahrzeug stehen. Über **E** ruft ihr dann die Pannenhilfe.

Im [Motel und in der Klinik](docs/liegen.md) könnt ihr euch mit **E** hinlegen. In [Stich & Sturm und Mohn & Tinte](docs/tattoo-studios.md) öffnet **E** den Tattooeditor. [Dienstkleidung](docs/dienst.md) gibt es nur in der zugehörigen Umkleide mit einem passenden [Job](docs/jobs.md). Jobs, Ränge und Rechte verwaltet die Serverleitung auf dem Tablet.

Die [Stadtwache](docs/polizei.md#rundgang-durch-die-stadtwache) hat drei begehbare Geschosse. Vom Empfang aus führt links die Treppe zur Personaletage und weiter zum Besprechungsraum mit 15 Plätzen und zum Leitungsbüro. Mit **C** wechselst du in engen Räumen in die Ich-Perspektive.

Unter **Orte** gibt es zwölf weitere Ziele, darunter den Lindenkai mit Café Linde und den Silbersee mit Seehaus. Unter **Bauflächen** bleiben alle acht Grundstücke für eigene Projekte frei. Die Hauptstraße vom Nordkap zum Südhafen ist 12,96 km lang.

![Bauansicht am Seehaus mit den fünf Einträgen des Modellkatalogs](docs/bauansicht.png)

**Lokal bauen** geht mit `./build/roleplaycity workshop` oder unter Windows mit `.\build\Release\roleplaycity.exe workshop`. Im fertigen Paket öffnet **Bauansicht.command** bzw. **Bauansicht.cmd** diesen Modus. Per Klick platzieren, mit **Q/E** drehen, **F3** für Kollisionen und **F5** zum Neuladen. **Lua speichern** schreibt den Bauplan für den nächsten Spielstart.

[Bauanleitung mit Lua-Beispiel und Blender-Export](docs/bauen.md) · [Café Linde mit 28 Einzelmodellen](docs/cafe-linde.md) · [Blender-Vorlagen](examples/blender/) · [Add-on](scripts/objects/roleplaycity_blender.py)

**[Lua-Werkstatt](docs/lua-pakete.md)** lässt dich am Beispiel eines Cafés Deko, Öffnungszeiten und ein Handymenü ausprobieren. Die Serverleitung kann einen lokal geprüften Stand im laufenden Spiel für alle freigeben.

## Deine Figur gestalten

Beim ersten Verbinden öffnet sich der Editor. Wähle einen erfundenen Namen und das Alter deiner Figur (18–99). Das Erscheinungsalter kannst du unabhängig davon gestalten. Auf **Basis** kannst du eine von 32 Vorlagen wählen, zur eigenen Figur zurückblättern oder mit **Alles würfeln** neu anfangen. Auf den anderen Reitern ändert der Würfel nur den jeweiligen Bereich. Mit **Nur Gesicht** behältst du zum Beispiel deine Statur, Frisur und Kleidung.

![Gesichtsregler im nativen Client mit der Vorlage Nora](docs/augen.png)

| Reiter | Auswahl |
| --- | --- |
| [Basis](docs/charakter.png) | Zwei Grundkörper, drei Gesichtsprofile, drei Altersstufen für Erwachsene und sechs Hauttöne |
| [Körper](docs/charaktere.md#körper-und-passform) | Neun Größen je Grundkörper, Statur, Muskulatur, Brustkorbumfang, Volumen, Dekolleté und getrennte Feinregler für links und rechts |
| [Gesicht](docs/gesichter.png) | 102 Regler für Kopf, Augen, Nase, Mund und Ohren, dazu Brauen und Sommersprossen. [Make-up](docs/charaktere.md#make-up) aus Lidschatten, Lidstrich, Wimpern, Lippen, Teint, Rouge und Bemalung, frei kombinierbar |
| Haare | 72 Frisuren oder rasierter Kopf, neun Naturfarben, [128 Färbungen und Farbverläufe](docs/charaktere.md#haare-färben), 31 Bartvarianten oder glattrasiert, Bart und Brauen einzeln färbbar |
| [Stil](docs/charaktere.md#kleidung-kombinieren) | Oberteile, Hosen, Kleider, Jacken, Wäsche, Bademode, Kostüme, Strümpfe, Socken, [Schuhe](docs/schuhe.md), Handschuhe, Hals, Kopf, Brille, Maske, Handgelenke, Ohren und alle zehn Finger |

Für die Nase lohnt sich ein Blick ins **Profil**. **Freie Sicht** oder **F** blendet beim Bearbeiten des Gesichts Haare, Brille und Bart aus. Die Auswahl bleibt erhalten. Ziehe die Figur mit der Maus, um sie zu drehen, und zoome mit dem Mausrad. Ein **Rechtsklick** auf einen Regler setzt ihn auf die Mitte zurück.

- **F** öffnet im Haarreiter den [Frisurenkatalog](docs/charaktere.md#frisuren). Unter **Bart & Brauen** öffnet **F** die Bartauswahl. **Q/E** filtern beide Kataloge nach Länge und Stil, **R** entfernt die Filter. **1/2/3** wechseln zwischen Vorderansicht, Profil und Rückseite.
- **Tab** wechselt den Reiter, **Q/E** den Bereich für Körper, Gesicht und Haare oder unter **Stil** den Platz an der Figur. Mit **↑ ↓** wählst du die Zeile und mit **← →** änderst du den Wert. **R** setzt den gewählten Regler zurück.
- **A/D** dreht die Figur. Die **Leertaste** wechselt zwischen Porträt und Ganzkörperansicht.
- **Z/Y** oder die beiden Pfeile über der Vorschau machen Änderungen rückgängig oder wiederholen sie.
- **Eingabe** speichert. Erst dann sehen andere Spieler die Änderung. **Esc** verwirft den Entwurf. Im Editor steht deine Figur still. Umgebungsgeräusche und Mikrofon pausieren.

Später öffnet **E** bei **Küstenschnitt** den Friseureditor. Kaufe bei **[Zweitfaden](docs/zweitfaden.md)** am Kanalweg, **Fundstück**, **Wind und Wetter**, **Saum & Seide** oder **Atelier Havn** [fertige Markenstücke](docs/kleidung.md). Im Nähzimmer des Zweitfadens näht **Nadelöhr** eigene Entwürfe. **G** öffnet am Zeichenbrett die Galerie mit 43 Rollenlooks aus [Szene](docs/rollenmode.md), [Betriebe](docs/betriebsmode.md), [Reviere](docs/reviermode.md) und [Herren](docs/herrenmode.md). Mit **Q/E** wechselst du die Kollektion, mit **R** holst du deinen Entwurf zurück. **Beauftragen** bezahlt deine Auswahl.

**P** öffnet die eigene [Kleiderschrank mit 20 Plätzen](docs/schichten.md). Klicke neben deiner Figur auf einen Platz und wähle rechts eines deiner Stücke. Das Kreuz legt ein Teil ab. **Eingabe** speichert das Outfit. Der Server prüft Standort und Besitz und speichert auch die letzte Position.

Mit **Tab** öffnest du [Taschen, Geldbörse und Schlüsselbund](docs/wirtschaft.md). Geh zum ersten Einkauf an die Kasse im Café Linde oder in der [Pizzeria Glutmöwe](docs/pizzeria.md). Ziehe Waren in den Korb. Nach dem Bezahlen kannst du sie in der Tasche verschieben, per Rechtsklick benutzen oder auf **1 bis 8** ziehen. Bei **Korn & Koje** kannst du Geld einzahlen und abheben. Überweisungen an deine Kontakte gehen von überall. Ohne Job kannst du auf Klint [Pakete ausliefern](docs/auslieferung.md). Nach einem Kampf helfen Verband und Wundsalbe aus der [Lindwurm-Apotheke](docs/lindwurm.md). Im Inventar siehst du auch das nächste Grundgehalt, Hunger, Durst und die Wirkung von Konsumgütern. Ein [Rausch](docs/rausch.md) verändert Gang und Sicht.

[Spielstand und einmaliger Neuanfang](docs/charaktere.md#lokale-profile) · [MakeHuman-Quellen und Lizenzen](assets/characters/README.md)

## Die erste Begegnung

Ohne Argumente öffnet das Programm einen lokalen Server und zwei Fenster für **Frank** und **Mira**. Neu erstellte Figuren starten am Flughafen **Ironhook Field** in Klint. Vorhandene lokale Spielstände werden wie gewohnt geladen und sind unabhängig von der Discord-Anmeldung.

Für die folgenden Schritte am Café gibt es den [Spielabend in Klint](docs/spielabend.md) mit zwei temporären Beispielfiguren am Lindenkai. Starte ihn unter macOS nach dem [Build](#aus-dem-quellcode-starten) im Projektordner mit `python3 examples/klint/spielabend.py`. Klicke ins Fenster der Figur, die du steuern möchtest. Wenn du beide Fenster schließt, endet die lokale Runde.

1. Drücke bei Frank **G**. Die Figur dreht sich zum nächsten sichtbaren Mitspieler und winkt.
2. Laufe mit **W** auf das Café zu. Die Tür öffnet sich bei der Annäherung. Du kannst sie auch mit **E** bedienen.
3. Warte hinter der Schwelle, bis die Tür zugeschwungen ist. Halte **V** gedrückt. Mira hört dich draußen nur noch leise und dumpf. Beim Flüstern hört sie nichts. Öffne wieder, bringe beide Figuren an einen Tisch und setze sie mit **E** auf freie Stühle.
4. Wechsle mit **C** in die Egoperspektive. Mit **R** wechselst du zwischen Flüstern (4 m), Sprechen (12 m) und Rufen (26 m).

[So sieht das Gespräch am Cafétisch aus.](docs/cafe.png)

Unter **O → Ton** regelst du [Spielgeräusche](docs/klang.md), [Sprachchat in der Nähe, Telefon und Funk](docs/sprache.md) unabhängig voneinander. Du hörst die Änderung sofort. **Übernehmen** speichert die Mischung auf diesem Gerät. **Esc** stellt die bisherige Mischung wieder her.

Mit zwei Fenstern empfiehlt sich ein Headset. Standardmäßig öffnet **V** das Mikrofon bei gedrückter Taste im aktiven Fenster. Unter **O → Sprache** lässt sich alternativ die Sprachaktivierung mit fünf Empfindlichkeitsstufen wählen. Bestätige mit **Übernehmen**. Geräusche können die Übertragung auslösen. **B** schaltet das Mikrofon stumm. Beim Tippen, in der Charakteransicht und bei Fokusverlust pausiert die Aufnahme.

Unter **O → Ton → Stimmen im Raum** wählst du zwischen 3D-Kopfhörern und Lautsprechern. Die [räumliche Wiedergabe](docs/sprache.md) folgt der Blickrichtung und der Höhe der sprechenden Person. Einen Anruf hörst du rechts am Ohr, den Funk am Headset oder an der Weste.

| Taste | Aktion |
| --- | --- |
| W A S D | Gehen, im Auto Gas geben, lenken und bremsen |
| Strg, Umschalttaste, beide zusammen | Joggen, rennen, sprinten. Im Auto öffnet die Umschalttaste das Lachgas. |
| Leertaste | Springen. Im Sitzen und Liegen wechselt sie die [Haltung](docs/emotes.md#haltungen-im-sitzen), mit der Umschalttaste zurück. Im Auto zieht die Leertaste die [Handbremse](docs/fahrphysik.md). |
| X | Gesten und Tänze abbrechen, aufstehen. Mit der Umschalttaste lässt du dich fallen. |
| E, dann W oder S | Eine [Hafenleiter](docs/stege.md) greifen und hinauf- oder hinunterklettern |
| Pfeiltasten oder rechte Maustaste ziehen | Umsehen |
| Rechte Maustaste halten, linke Maustaste | Gezogene [Waffe](docs/waffen.md) heben, damit zuschlagen oder schießen |
| C, Mausrad | Perspektive wechseln, zoomen |
| I oder F2, T oder F4 | Smartphone oder Tablet öffnen. Beim Schreiben funktionieren die F-Tasten. |
| M, Pfeiltasten, Eingabe | Karte auf dem Tablet öffnen, Ziel wählen, reisen |
| Strg, Leertaste im Wasser | Abtauchen, auftauchen |
| Tab | Taschen, Geld und Schlüssel öffnen |
| 1 bis 8 | Belegten Schnellplatz benutzen, Waffe ziehen oder wegstecken |
| 0 | Nächste Waffe der Schnellleiste ziehen, nach der letzten wegstecken |
| 1, 2, 3 im Auto | Links blinken, rechts blinken, Warnblinker |
| P | Eigene Garderobe |
| O oder F3 | Grafik, Effekte, Licht, Steuerung, Sprache und [Ton](docs/klang.md) |
| F7 | Maus für freie Sicht einfangen oder freigeben |
| B | Mikrofon stummschalten oder freigeben |
| E | Tür, Sitz oder Bett benutzen, am Tresen und im Laden einkaufen, beim Friseur, im Studio und in der Umkleide bedienen lassen |
| F am Auto | Ein- und aussteigen, [mitfahren](docs/autos.md#mitfahren), umgekippten Wagen aufrichten |
| Z (US-Tastatur: Y) | Zündung am Steuer aus- und einschalten, zu Fuß im Polizeidienst das Menü für die [Polizeiarbeit](docs/polizeiarbeit.md) |
| L | Auto mit eigenem Schlüssel auf- oder zuschließen |
| F, Q | Gegenstand oder Tasche aufheben, Gegenstand abstellen, beim Tragen drehen |
| F an Verletzten | [Erste Hilfe](docs/erste-hilfe.md) leisten, nochmals F bricht ab |
| X bewusstlos am Boden | Die eigene Figur [sterben lassen](docs/charaktertod.md), mit zweiter Bestätigung |
| X beim Essen oder Trinken | [Essen, Trinken oder Rauchen](docs/konsum.md) abbrechen, der Artikel bleibt |
| E im stehenden Auto | Tanken, laden, reparieren oder Pannenhilfe rufen |
| J | [Gesten](docs/emotes.md) und [Tanzen](docs/tanzen.md), Gehstil oder Sitzhaltung wählen |
| Beim Tanzen: 1 bis 9, Q, Leertaste, F, G, Eingabe | [Tanz und Stil wechseln, Akzent setzen, antanzen, mittanzen, Choreografie bauen](docs/tanzen.md#tasten-beim-tanzen). Umschalttaste + G steigt zu Fuß bei jemandem ein. |
| G, U | Winken, auf die Uhr schauen |
| V halten, R | Sprechen, Reichweite ändern |
| Y halten (US-Tastatur: Z) | Im Dienst [funken](docs/dienst.md#funk) |
| F8 | Wiedergabe anderer Stimmen an- oder ausschalten |
| H oder F1 | Handbuch auf dem Tablet |
| F6 | [Fotomodus](docs/fotomodus.md) bis 8K und 400 % öffnen. WASD bewegt die Kamera, Q und E rollen sie, R setzt sie zurück |
| F12 | Direkt ein PNG ohne Anzeigen speichern. Im Fotomodus gelten die gewählten Aufnahmeoptionen |
| F5 | [Adminmenü für die eigene Figur](docs/admin.md) öffnen oder schließen, nur für die bestätigte Serverleitung |
| F5 oder Umschalt + F5 | [Werkzeuge für die Spielleitung](docs/spielleitung.md) öffnen oder schließen, nur mit der bestätigten Rolle Spielleitung |
| F5 oder Umschalt + F5 | [Weitere Figuren](docs/figuren.md) anlegen und wechseln, nur mit der bestätigten Rolle Team |
| Esc | Dialog schließen, sonst das [Pausenmenü](docs/pausenmenue.md) mit Einstellungen, Karte und **Spiel beenden** öffnen |
| Eingabe | Nach Verbindungsabbruch erneut verbinden |

Ein [Gamepad](docs/gamepad.md) funktioniert zu Fuß, am Steuer und in Menüs.

## Aus dem Quellcode starten

Die Befehle im Projektverzeichnis ausführen. Der erste Build braucht CMake ab 3.26 und Internetzugang für die in [CMake](cmake/dependencies.cmake) festgelegten Quellarchive. Der Spielclient nutzt [Metal auf macOS und Vulkan auf Windows und Linux](docs/grafik.md). Auf Windows und Linux braucht ihr zum Spielen einen Vulkan-fähigen Grafiktreiber. Das Startfenster verwendet GDI+ unter Windows und AppKit auf macOS und braucht kein OpenGL. Die vorbereiteten Shader liegen im Repository.

### macOS auf Apple Silicon

Vorausgesetzt sind die Xcode Command Line Tools und Homebrew.

```sh
brew install cmake ninja luajit sdl3 opus
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
./build/roleplaycity
```

### Windows x64

Visual Studio 2022 mit „Desktopentwicklung mit C++“, CMake und vcpkg installieren. In PowerShell muss `VCPKG_ROOT` auf das vcpkg-Verzeichnis zeigen. Die Abhängigkeiten stehen in [vcpkg.json](vcpkg.json).

```powershell
cmake -S . -B build -G "Visual Studio 17 2022" -A x64 "-DCMAKE_TOOLCHAIN_FILE=$env:VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
cmake --build build --config Release --parallel
.\build\Release\roleplaycity.exe
```

### Linux x64

Der Client ist unter Arch Linux mit Wayland erprobt. Er braucht SDL ab 3.2 und einen Vulkan-Treiber für die Grafikkarte, zum Beispiel `vulkan-radeon` oder `vulkan-intel`.

```sh
sudo pacman -S --needed base-devel cmake pkgconf gtk3 sdl3 luajit opus vulkan-icd-loader mesa libx11 libxrandr libxinerama libxcursor libxi
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
./build/roleplaycity play --lan 127.0.0.1
```

Der letzte Befehl startet einen lokalen Server und ein Fenster. Ohne Argumente öffnen sich zwei Fenster für Frank und Mira. Unter Wayland ordnet der Fenstermanager sie an.

Die Pakete für andere Distributionen entstehen unter Ubuntu 24.04 mit `-DRPC_PORTABLE=ON`. SDL3, LuaJIT und Opus stecken dann in den Programmen. Die nötigen Entwicklungspakete stehen im [Workflow](.github/workflows/build.yml).

## Zwei Geräte im selben LAN

Installiere auf beiden Geräten dieselbe Spielversion einschließlich Bauplan und Objekten. Für die Verbindung muss die [Protokollversion](engine/protocol.lua) übereinstimmen. Ersetze in beiden Befehlen `192.168.1.20` durch die lokale IPv4-Adresse des ersten Geräts. Unter Windows den Programmpfad wie oben anpassen.

```sh
# Gerät 1 startet Server und Frank
./build/roleplaycity play --lan 192.168.1.20

# Gerät 2 verbindet Mira
./build/roleplaycity client --host 192.168.1.20 --name Mira
```

Der Server läuft, solange das Fenster auf Gerät 1 geöffnet ist. Für einen separaten Server verwende `server --host 192.168.1.20` und starte beide Clients einzeln. Standard ist UDP-Port 27180. Bei Bedarf denselben freien Port auf beiden Seiten mit `--port` einstellen. Namen dürfen 1 bis 16 ASCII-Buchstaben, Ziffern, Bindestriche oder Unterstriche enthalten.

**Direkte Verbindungen nur lokal oder in einem vertrauten LAN betreiben.** Direkte ENet-Verbindungen verwenden UDP ohne Anmeldung oder Transportverschlüsselung. Den UDP-Port nicht ins Internet weiterleiten. Auf dem betriebenen Server dürfen nur angemeldete Spielclients über das HTTPS-Gateway beitreten. Der Server verwirft den Spielstand nach der Sitzung. Die Figur wird lokal gespeichert. Lua-Pakete laufen lokal mit den Rechten des Prozesses.

## Prüfen ohne echtes Mikrofon

```sh
ctest --test-dir build -L core -j 6 --output-on-failure  # Kern, für jede Änderung
ctest --test-dir build -j 6 --output-on-failure          # Full Suite
./build/roleplaycity check
./build/roleplaycity check3d
./build/roleplaycity check3d devices
./build/roleplaycity check3d weather
./build/roleplaycity check3d station
./build/roleplaycity check3d workshop
./build/roleplaycity check3d benchmark
python3 -B -m unittest discover -s scripts/objects
```

Der Kern sichert Spielstände, Geld, Rechte, Verbindung und die Mechanik, die alle nutzen. Die Full Suite prüft zusätzlich einzelne Orte, Kollektionen, Animationen und Modelle. Sie läuft in der CI bei jedem Push auf `main` unter Linux und damit vor jeder Veröffentlichung. macOS, Windows und Pull Requests prüfen den Kern und die C++-Tests mit dem Label `native`. Nach Optimierungen und nach Änderungen an Orten, Kleidung oder Fahrzeugmodellen die Full Suite auch lokal starten. Neue Suiten gehören zunächst nur dorthin. Den Kern legt das Label `core` in [CMakeLists.txt](CMakeLists.txt) fest.

CTest prüft unter anderem den Editor, die Fußbewegungen, Sitzplätze, Kollisionen, Opus, drei Teilnehmer bei einem Telefonat und 128 simulierte Plätze ohne Netzlasttest. Unter Windows bei CTest `-C Release` ergänzen. `check` startet zwei unsichtbare 3D-Clients, ändert beide Figuren und prüft mit synthetischen Sprachdaten auch die Mundbewegung vor und nach dem Schließen der Tür. `check3d` speichert Ansichten von Stadt, Editor, Mimik, Frisuren, Gesten, Schritten und Kleidung unter `build/`. `check3d clipping` würfelt Outfits und [sucht durchstechende Kleidung](docs/clipping.md). `overlap-scan` geht ohne Fenster über die Insel und [listet flimmernde und ineinanderragende Flächen](docs/ueberlappungen.md) auf. `check3d station` prüft die Wache auf Lindenholm mit zwei Spielern und einer anschließenden Besprechung mit 16 Testpersonen. Die Grafiktests brauchen eine grafische Sitzung und lassen die gespeicherten Profile unberührt.

Nach dem Café reisen beide Testspieler zum Tannenpass und gehen gemeinsam ins Seehaus. Dort tauschen sie Nummern aus, teilen einen Standort und telefonieren anschließend zwischen Nordkap und Silbersee. `check3d devices` bedient die Geräte per simulierten Eingaben, prüft den Mikrofonwechsel, die Anrufannahme und eine zusätzliche Lua-App. `check3d workshop` prüft Platzieren, Auswählen, Verschieben, Löschen, F5 und Speichern an einer temporären Datei. `check3d benchmark` misst fünf Szenen inklusive einer Ansammlung aus zehn Häusern und 500 Stühlen. Die Python-Tests überprüfen den GLB-Import ohne Blender.

Für einen visuellen Vergleich erzeugt `./build/roleplaycity check3d portraits` zehn Bildtafeln mit je 100 Startfiguren in `build/`. Der Test rendert `Spieler1` bis `Spieler1000` nacheinander. In `build/Auswahl.tsv` stehen die Bildposition und alle 40 Einstellungen jeder Figur. Für eine bestimmte Figur starte zum Beispiel `./build/roleplaycity play --name Spieler37`. Ohne gespeichertes Profil für diesen Namen siehst du die Figur aus Zeile 4, Spalte 7 der ersten Tafel.

Für den automatisierten Test auf zwei Geräten auf dem ersten Gerät `check --lan 192.168.1.20` starten. Sobald der erste Client verbunden ist, auf dem zweiten Gerät innerhalb von vier Minuten `pair --host 192.168.1.20 --slot 2 --name Mira` ausführen. Beide Clients melden am Ende `PASS pair`.

## Umfang

Der Prototyp umfasst rund 56,5 km² Land. Spieler laufen auf dem Gelände, in ausgewählten Gebäuden und über die Treppen der Stadtwache, des Ausgucks und der Hafenstege. Die möblierten Wohnziele stehen allen offen. Viele weitere Fassaden zeigen [angedeutete Innenräume](docs/fenster.md). Für Probefahrten stehen 25 [Fahrzeuge](docs/autos.md) bereit. Freie Etagenplanung beim Import, Live-Baurechte, Nachbarinseln und die CEF-Einbettung sind offen. Der Server hat 128 Plätze. Die Erprobung mit zwei grafischen Clients und einer simulierten vollen Lobby erlaubt noch keine Aussage über MMO-Last.
