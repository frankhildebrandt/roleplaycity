# Geräusche auf Lindenholm

Öffne **O → Ton** und stell die Lautstärke mit den Pfeilen ein. **Übernehmen**
speichert die Mischung auf diesem Gerät. **Abbrechen** oder **Esc** holt die
vorige Einstellung zurück. Die Seite **Sprache** regelt das Mikrofon getrennt.

| Regler | Zu hören | Vorgabe |
| --- | --- | --- |
| Spielgeräusche | Insel & Wetter, Schritte, Fahrzeuge und Aktionen gemeinsam | 75 % |
| Insel & Wetter | Wind, Regen, Donner und Brandung | 62,5 % |
| Schritte | Eigene Schritte, Landungen und Personen in der Nähe | 75 % |
| Fahrzeuge | Türen, Motor, Fahrt, Bremsen und der eigene Blinker | 62,5 % |
| Aktionen | Gebäudetüren, Gegenstände, Inventar und Zahlungen | 75 % |
| Sprachchat in der Nähe | Stimmen in deiner Umgebung | 100 % |
| Telefon und Funk | Stimmen aus dem Telefon und dem Funkgerät | 100 % |

Die beiden [Sprachregler](sprache.md) wirken unabhängig voneinander und von den
Spielgeräuschen. Mit **M** schaltest du beide zusammen stumm und wieder ein.
Die gewählten Lautstärken bleiben dabei erhalten.

Am Strand kommen die Wellen aus Richtung Wasser. Innenräume dämpfen Wetter und
Außengeräusche. Die Kamera bestimmt, was links und rechts zu hören ist. Der
Abstand zur eigenen Figur bestimmt die Lautstärke. Zoomen verändert sie nicht.
Bei Fokusverlust verstummt die Szene. Beim Zurückkehren werden verpasste
Schritte, Türen und Zahlungen nicht nachgeholt.

## Wie die Geräusche entstehen

[Lua](../games/linden/sound/init.lua) wertet vorhandene Spielzustände aus.
Der Client braucht dafür keine weiteren Netzwerknachrichten. Schritte
folgen dem Aufsetzen der Füße. Jede [Schuhart](#schritte) klingt anders, dazu
kommen Boden und Tempo.
Die Wetter- und Motorgeräusche folgen der Szene mit 20 Aktualisierungen pro
Sekunde. Das Verdeck und jede Wand einzeln werden akustisch nicht simuliert.

Der [Mischer](../native/audio/mixer.hpp) spielt über SDL3 mit 48 kHz in Stereo.
Er verarbeitet bis zu 24 einzelne Geräusche gleichzeitig und hält für Wind,
Wellen, Regen, Fahrzeuge und den Klingelton 50 Plätze für Schleifen frei. Die 240 Effekte
liegen als Mono-WAV mit 24 kHz und 16 Bit im Spiel. Der Client lädt sie vor
dem Start der Wiedergabe. Fehlende Dateien betreffen nur das jeweilige Geräusch.
Bei fehlender Audioausgabe bleibt das Spiel bedienbar.

Bei Verbrennern folgt die Tonhöhe der Motordrehzahl. Das Abrollen folgt
der Geschwindigkeit und bleibt auch beim Schalten oder Ausrollen hörbar.
Elektrofahrzeuge verwenden eine eigene, rechnerisch erzeugte Motorschleife,
die im Stand verstummt. Das Fahrrad hat kein Motorgeräusch.

[chase.lua](../games/linden/sound/chase.lua) ergänzt die Verfolgungsjagd. Reifen
quietschen, sobald sie auf festem Boden rutschen, bei Nässe leiser. Turbo und
NOS sind im eigenen Wagen zu hören, NOS auch bei anderen. Der Lader bläst ab, wenn das Gas
weggeht. Laute Auspuffanlagen knallen beim Hochschalten, ein Aufprall scheppert.
Diese sechs Geräusche berechnet der Zuschnitt ohne Aufnahme.

Das Telefon klingelt mit einem von vier Tönen, bis jemand abnimmt oder auflegt. Zur Wahl stehen
Fordham 68 (altes Telefon), Crown Chimes (Glockenspiel), Side B (Disko) und Mist Wharf (Möwe).
Nachrichten melden sich mit zwei kurzen Stäben, Wecker und Timer mit einem
Piepen. Nur die eigene Figur hört sie. Auch diese sechs Klänge sind berechnet.

Auch Donner, Elektromotor, Schwung, Schlag, Schuss und den Alarm der Flughafenkontrolle berechnet der Zuschnitt ohne Aufnahme. Der Donner
addiert die Druckwellen eines gezackten Blitzes und das Echo der Landschaft.

Die sieben Ausgangsaufnahmen wurden für dieses Spiel mit OpenAI Sound erzeugt.
[Der Zuschnitt](../scripts/sounds/bake.py) benötigt NumPy und die separaten
48-kHz-Originale. Für Spiel, Build und Tests genügen die eingecheckten WAVs.

## Schritte

| Schuhart | Zu hören | Modelle |
| --- | --- | --- |
| Stiletto und schmaler Absatz | heller, sehr kurzer Klick, danach der Ballen | 24 |
| Blockabsatz | hohles, kräftiges Klacken, danach der Ballen | 47 |
| Lederschuh | mittelhoher Schlag mit etwas Schleifen, danach der Ballen | 33 |
| Stiefel | dumpfer, schwerer Tritt in zwei Teilen | 57 |
| Sneaker | leises Reiben der Gummisohle, ein Kontakt | 66 |
| Sandale | flaches Klatschen in zwei Teilen | 28 |
| Barfuß, Strümpfe, Filz | dumpf und leise, ein Kontakt | 3 |

[shoes.lua](../games/linden/sound/shoes.lua) leitet die Art aus der Abteilung im Modeladen
und den [Maßen der Sohle](../games/linden/sound/treads.lua) ab. Ein Absatz ab 30 mm gilt
als Stiletto, wenn er auf weniger als 8 cm² steht, sonst als Blockabsatz. Sechs Paare stehen
als Ausnahme in der Datei, etwa der Filzpantoffel. Ein neues Paar braucht einen Platz in der
Abteilung und einen neuen Lauf des Generators:

```sh
build/characters/venv/bin/python -B scripts/characters/footwear/build.py --treads games/linden/sound/treads.lua
```

[ground.lua](../games/linden/sound/ground.lua) unterscheidet Asphalt, Pflaster, Fliesen, Holz,
Metall, Gras, Sand, Kies, Schnee und Wasser. Bei Nässe spritzt es auf festem Boden zusätzlich
zum Schuh. Auf losem Grund bestimmt der Boden den Klang, der Schuh nur die Lautstärke.
Klinter Wohnungen nennen ihren Bodenbelag selbst. Für die Häuser auf Lindenholm
steht er in [floors.lua](../games/linden/sound/floors.lua), je Haus mit einem Belag. Teppiche und
einzelne Räume mit anderem Belag werden dort nicht unterschieden.

Der erste Kontakt fällt mit dem sichtbaren Aufsetzen zusammen. Der Ballen folgt im Gehen nach
rund 90 ms, im Lauf schneller. Fünf Fassungen je Klang sowie kleine Unterschiede in Tonhöhe und
Lautstärke verhindern Wiederholungen. Der rechte Fuß klingt etwas tiefer als der linke.

[steps.py](../scripts/sounds/steps.py) berechnet alle 195 Schritte ohne Aufnahme. Ein kurzer
Stoß regt die Eigentöne von Boden und Sohle an, dazu kommen Körpergewicht und Reibung.
Je härter und kleiner der Absatz, desto kürzer der Stoß und desto heller der Klang.
Loser Grund besteht aus vielen einzelnen Körnern. Nur das Wasser stammt aus einer Aufnahme.

```sh
build/characters/venv/bin/python -B scripts/sounds/bake.py --steps
```

Als Anhalt dienten veröffentlichte Messungen:

- [Turchet u. a., What do your footsteps sound like?](https://discovery.ucl.ac.uk/id/eprint/1489922/),
  Tabelle 1. Der spektrale Schwerpunkt liegt auf Beton bei rund 1150 Hz für Lederschuhe und
  2000 Hz für Sneaker, auf Holz bei 800 und 1700 Hz. Sneaker sind auf festem Boden rund 17 dB leiser.
- Ekimov und Sabatier, Vibration and sound signatures of human footsteps in buildings,
  JASA 120 (2), 2006, zitiert nach einer Zusammenfassung. Unter 500 Hz wirkt das Gewicht, darüber die Reibung.

Für Stilettos, Blockabsätze, Stiefel, Sandalen und nackte Füße lagen keine Messwerte vor.
Ihre Werte sind Annahmen aus Masse, Härte und Auflagefläche. Im Spiel sind Sneaker weniger
stark abgesenkt als gemessen, damit sie hörbar bleiben.

## Prüfung ohne Lautsprecher

```sh
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity test sound
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity test footsteps
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity check3d sound
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity test sound build/hoerprobe.pcm
ffmpeg -f s16le -ar 48000 -ac 2 -i build/hoerprobe.pcm build/hoerprobe.wav
```

Der Test `sound` prüft unter anderem die Schrittzeitpunkte, den Wechsel im
Café, Fahrzeuggeräusche, Stummschalten und parallele Sprachausgabe. Der
Grafiktest prüft zwei Fenstergrößen, Fokuswechsel und den Abbruch einer
Änderung. Die letzten beiden Befehle erzeugen eine 27 Sekunden lange
Hörprobe direkt aus dem Spielmischer. Sie öffnen kein Mikrofon.

[footsteps](../tests/footsteps.lua) prüft die Zuordnung aller Schuhmodelle, bekannte Böden,
die messbaren Unterschiede zwischen den Schuharten und die Aussteuerung. Mit einem Dateinamen
schreibt der Test acht Schritte je Schuhart auf Asphalt, Stein und Holz als PCM und nennt die Zeiten.
