# Stimmen auf Lindenholm

Mit **V** sprichst du in der Nähe und mit **B** schaltest du dein Mikrofon stumm. Deine Wahl unter
**O → Sprache** gilt auch am Telefon. Du kannst dort die Sprachaktivierung und ihre Empfindlichkeit
einstellen.

Unter **O → Ton** regelst du **Sprachchat in der Nähe** und **Telefon** jeweils von
**Aus** bis **100 %**. Beide starten bei der bisherigen Lautstärke. So kannst du
während eines Anrufs die Stimmen auf der Straße leiser stellen. Dein Mikrofon
und die Spielgeräusche bleiben gleich laut. **Übernehmen** speichert die Mischung,
**Esc** verwirft die Vorschau. **M** schaltet beide Sprachkanäle zusammen stumm.

Unter **Stimmen im Raum** wählst du die Wiedergabe für Gespräche in der Nähe.

| Wiedergabe | Was du hörst |
| --- | --- |
| 3D-Kopfhörer | Richtung, Entfernung und Höhenunterschied relativ zum Kamerablick. Ein gewöhnlicher Stereo-Kopfhörer reicht. |
| Lautsprecher | Links und rechts über die Lautstärke der beiden Kanäle. |
| Anruf | Beide Ohren bekommen unabhängig von deiner Position dasselbe Signal. |

Zum Vergleichen bleibt eine Person stehen und spricht, während die andere die Kamera dreht.
Probiert anschließend die Treppe und eine Tür. Die räumliche Wirkung hängt von den Ohren und den
Kopfhörern ab. Die Messwerte stammen von einem Kunstkopf. Bei einer zusätzlichen Raumklangfunktion
des Betriebssystems kann der Vergleich mit ausgeschalteter zweiter Verarbeitung helfen.

## Vom Mikrofon zum Ohr

1. Der [Client](../engine/voice/input.lua) bündelt 960 Mono-Samples bei 48 kHz zu 20 ms.
   Der [Opus-Encoder](../native/audio/codec.cpp) arbeitet im Sprachmodus mit variabler Bitrate,
   Zielwert 48 kbit/s und Komplexität 10. Das sind bei durchgehendem Sprechen ungefähr 6 kB/s
   vor den Transportdaten. Stille bei geschlossener Sprachaktivierung erzeugt keine Pakete.
2. Der [Spielserver](../engine/simulation.lua) bestimmt, wer wen hören darf. Er begrenzt die Rate,
   prüft Mono und Dauer und versendet die komprimierten Sprachdaten ohne erneute Kodierung.
   Die Reichweite für Flüstern, Sprechen und Rufen beträgt 4, 12 und 26 Meter.
   Geschlossene Raumtüren und getrennte Etagen sperren die Umgebungsstimme. Die Verbindung zum
   Server ist geschützt. Der Spielserver sieht die Sprachpakete und vermittelt auch Telefonate.
3. Protokoll 29 überträgt vor dem Opus-Paket eine Nummer. Null startet einen neuen Encoder,
   danach folgen 1 bis 255 und wieder 1. Der [Empfänger](../engine/voice/track.lua) startet mit
   zwei Paketen oder nach 40 ms. Fehlen ein oder zwei Pakete derselben Äußerung, erzeugt der
   jeweilige Decoder bis zu 40 ms Ersatzton aus seiner Vorgeschichte. Bei voller Warteschlange
   entfällt der zusätzliche Ton. Bei längeren Lücken oder einer neuen Äußerung beginnt der
   Decoder von vorn. Ein neuer Anruf besitzt einen eigenen Wiedergabepuffer.
4. Die [Spielregel](../games/linden/voice.lua) ermittelt die Höhe beider Köpfe und prüft Türen
   erneut. Die [Kamera](../engine/voice/init.lua) liefert Drehung und Neigung. Pro Spieler
   verarbeitet der [Kopfhörerfilter](../native/audio/binaural.cpp) einen ganzen Block in C++.
   Er interpoliert die gemessenen Antworten beider Ohren für die aktuelle Richtung, blendet
   Änderungen in 5 ms über und übernimmt den Nachhall des Filters in den nächsten Block.
   Unterhalb von −40° gilt der unterste Messring. Fehlt die Tabelle, greift die
   Lautsprechermischung. Es gibt keine allgemeine Schallsimulation für jedes Hindernis.

## Prüfen ohne Mikrofon

```sh
ctest --test-dir build -R '^(spatial|audio|phone|activation|settings|capacity)$' --output-on-failure
SDL_AUDIO_DRIVER=dummy ./build/roleplaycity check3d sound
./build/roleplaycity check --port 35784
```

Der [räumliche Test](../tests/spatial.lua) prüft Impulsantworten, Links-Rechts-Spiegelung,
Kamerabewegung, Höhenwinkel, Überblendung, Paketverlust und den Wechsel ins Telefonat.
Der Rundgang nutzt zwei Testspieler mit synthetischen Stimmen und prüft die hörbare
Reichweite, Türen und Anrufe über den Spielserver.

Für einen wiederholbaren Vergleich dienen LuaJIT, Python mit NumPy und SciPy und eine
lokale 16-Bit-Mono-WAV von 1 bis 30 Sekunden. Gemessen wurde mit der
[deutschen Sprachprobe von Thorsten Müller](https://commons.wikimedia.org/wiki/File:Thorsten-tts-originalaufnahme-01.wav)
unter CC0. Die Aufnahme ist kein Bestandteil des Spiels.

```sh
python3 tests/voice_sample.py build/roleplaycity sample.wav --headphones build/rundgang.wav
```

Auf dem M5 Pro dauerte der Referenzfilter in LuaJIT im mittleren von drei Durchläufen
93,25 µs pro 20-ms-Block. Der native Aufruf aus Lua dauerte mit demselben Eingang
14,03 µs. Bei 476.160 Ausgangswerten betrug der größte Unterschied eine Stufe des
16-Bit-Formats. Die Messung gilt für den Filter eines Sprechers bei 90° rechts.

Für die Sprachprobe mit 248 Paketen stieg die gemessene Bitrate von 24,13 auf 48,24 kbit/s.
Nach Laufzeit- und Pegelabgleich sank die mittlere absolute Abweichung im Spektrum unter
10 kHz von 3,30 auf 2,32 dB. Bei Verlust jedes zwanzigsten Pakets waren es 2,85 dB.
Das beschreibt diese Aufnahme und erlaubt keinen direkten Qualitätsvergleich mit TeamSpeak.

## Messdaten neu erzeugen

Die [KEMAR-Messungen von Bill Gardner und Keith Martin](https://sound.media.mit.edu/resources/KEMAR.html)
vom MIT Media Laboratory sind im [Quellennachweis](../NOTICE.md) aufgeführt.
Der [Generator](../scripts/sounds/kemar.py) prüft die Prüfsumme des lokalen Archivs
`diffuse.tar.Z`, rechnet 368 Messpunkte auf 48 kHz um und interpoliert ein Raster mit
14 Höhenwinkeln und 37 horizontalen Winkeln. Jede Antwort umfasst 140 Werte je Ohr.

```sh
python3 scripts/sounds/kemar.py diffuse.tar.Z --out build/kemar.bin
cmp assets/sounds/kemar.bin build/kemar.bin
```
