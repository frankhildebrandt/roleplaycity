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
folgen dem Aufsetzen der Füße. 38 Aufnahmen wechseln je nach Untergrund,
Schuh und Tempo. Innenräume verwenden derzeit Holz als gemeinsamen Boden.
Die Wetter- und Motorgeräusche folgen der Szene mit 20 Aktualisierungen pro
Sekunde. Das Verdeck und jede Wand einzeln werden akustisch nicht simuliert.

Der [Mischer](../native/audio/mixer.hpp) spielt über SDL3 mit 48 kHz in Stereo.
Er verarbeitet bis zu 24 einzelne Geräusche gleichzeitig und hält für Wind,
Wellen, Regen, Fahrzeuge und den Klingelton 50 Plätze für Schleifen frei. Die 75 Effekte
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

Die neun Ausgangsaufnahmen wurden für dieses Spiel mit OpenAI Sound erzeugt.
[Der Zuschnitt](../scripts/sounds/bake.py) benötigt NumPy und die separaten
48-kHz-Originale. Für Spiel, Build und Tests genügen die eingecheckten WAVs.

## Prüfung ohne Lautsprecher

```sh
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity test sound
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity check3d sound
SDL_AUDIO_DRIVER=dummy ./build-gpu/roleplaycity test sound build/hoerprobe.pcm
ffmpeg -f s16le -ar 48000 -ac 2 -i build/hoerprobe.pcm build/hoerprobe.wav
```

Der erste Test prüft unter anderem die Schrittzeitpunkte, den Wechsel im
Café, Fahrzeuggeräusche, Stummschalten und parallele Sprachausgabe. Der
Grafiktest prüft zwei Fenstergrößen, Fokuswechsel und den Abbruch einer
Änderung. Die letzten beiden Befehle erzeugen eine 27 Sekunden lange
Hörprobe direkt aus dem Spielmischer. Sie öffnen kein Mikrofon.
