# Schwimmen und Tauchen auf Lindenholm

Geh am Strand ins Wasser. Die Figur watet, schwimmt ab 1,24 m Wassertiefe
und findet auf dem Rückweg unter 1,05 m wieder Halt. Du kannst direkt mit
angehaltenem Atem tauchen. Für einen längeren Ausflug steht an jedem der
fünf Einstiege ein **Kielgrund**-Verleih. Die rot-weiße Boje und das
markierte Seil weisen den Weg zum Grund.

| Taste | Im Wasser |
| --- | --- |
| W A S D | In Blickrichtung der Kamera und seitlich schwimmen |
| Umschalt | Schneller schwimmen |
| Strg halten | Abtauchen |
| Leertaste halten | Auftauchen |
| E | Am Verleih das Set kostenlos ausleihen oder zurückgeben, im Wasser Luft teilen |
| F1 | Tastenhilfe |

Lass die Höhentasten los, um zu schweben. Die letzten 42 cm bis zur
Oberfläche legt die Figur selbst zurück. Die Anzeige nennt Richtung und
Entfernung zur nächsten Boje. Unten findest du Hinweise zur Geschichte des Orts.

## Zurück an Land

Auf Lindenholm führt fast jedes Ufer flach aus dem Wasser. Die Küste von Klint
besteht aus Kaimauern und Klippen, an denen niemand hochkommt. Dort stehen 88
Ufertreppen mit Geländer, höchstens 165 m auseinander. Die unterste Stufe liegt
so tief, dass du hinaufschwimmen kannst. Am Süd- und Ostufer von The Breakers
stehen keine Treppen, dort ist der Strand der Ausstieg. Die Standorte
stehen in der [Treppenliste](../games/linden/klint/waterfront/stairs/sites.lua).
Der [Hangtest](../tests/slopes.lua) schwimmt jede Treppe hinauf und hinunter.

## Das Sielwerk-Set

Die Maske vergrößert die Sichtweite von etwa 7–10 auf 20–23 m. Eine Lampe
leuchtet den Weg vor dir aus. Die Flossen kommen im Wasser dazu. Mit ihnen
schwimmst du bis zu 2,95 m/s schnell, ohne sie bis zu 2,1 m/s. Brille,
Kopfbedeckung und Gesichtsmaske sind während der Ausleihe verstaut.
Kleidung und Tattoos bleiben erhalten. Du kannst das Set an jedem der fünf
Stände zurückgeben und dort eine volle Flasche leihen.

Der Server verbraucht zuerst die Flaschenluft, dann den Atemvorrat. Die
Grundwerte sind 240 und 36 Sekunden. Tiefe, Tempo und Auf- oder Abstieg
verkürzen diese Zeiten. An der Oberfläche erholt sich der Atem innerhalb
von neun Sekunden. Die Flasche behält ihren Füllstand.

Bei 25 % Atem erscheint eine Warnung. Wer noch mindestens 10 % Flaschenluft
hat, kann innerhalb von 2,25 m mit **E** helfen. Das kostet zehn Prozentpunkte
und bringt den Atem der anderen Person auf 75 %. Fels und Wrackteile können
den Weg versperren. Bei 12 % Atem lässt die Kraft nach. Ohne Luft beginnt
ein Notaufstieg. Lass Strg los, bevor du erneut abtauchst. Wer nach
3,5 Sekunden noch unter Wasser ist, wird ans Ufer gerettet und erholt sich
dort vier Sekunden lang.

## Fünf Tauchorte

Öffne **M → Unterhaltung**, wähle eines der letzten fünf Ziele
und bestätige mit **Eingabe**. Du startest am Ufer nahe dem Verleih.

Die [Ortsliste](../games/linden/places/dives.lua) enthält die trockenen
Anreisepunkte mit Blickrichtung und jeweils unter `dive` die freie
Abstiegsposition mit der Tiefe bis zum Grund. Die Leine liegt von Land aus
1,90 m rechts davon. Alle Angaben sind in Metern.

| Tauchort | Gewässer | Ufer X / Z | Abstieg X / Z | Grund |
| --- | --- | --- | --- | --- |
| Tangwald am Rotriff | Oststrand | 3287 / −2119 | 3358 / −2119 | 3,8 m |
| Glocke der Nordwacht | Nordkap | −1038 / −6778 | −1038 / −6870 | 5,2 m |
| Viehkahn Wiesenfähre | Westhafen | −3671 / −840 | −3795 / −840 | 7,2 m |
| Seekabel Südfaden | Südhafen | 305 / 3631 | 305 / 3778 | 8,8 m |
| Steinbruch Sieben | Silbersee | 1331 / −2358 | 1440 / −2358 | 10,8 m |

Wer als Serverleitung den Schutz im F5-Menü einschaltet, verbraucht auch
unter Wasser keine Luft. Nach dem Ausschalten zählt wieder die verbleibende
Flaschenfüllung. Flug und Noclip lassen sich an Land aktivieren.

## Server und Darstellung

Die Tiefe bezieht sich auf den örtlichen Ruhewasserspiegel bei −3 m im Meer
und −2,55 m im Silbersee. Wetter, Wind und Brandung bewegen Bojen, Figur und
Kamera auf demselben Wellengitter. Beim Abstieg bleiben 94 cm Abstand zum
Grund. Das Profil speichert die letzte sichere Stelle am Ufer. Leihset und
Atemvorrat gelten für die laufende Sitzung.

Das Tauchsystem kam mit **Protokoll 26** ins Spiel. Client und Server
brauchen dieselbe [Protokollversion](../engine/protocol.lua). Der gewöhnliche
Zustand an Land belegt durch das Tauchen keine zusätzlichen Zeichen. Eine Ausleihe oder Erholung an Land ergänzt vier
Zeichen. Im Wasser ersetzen acht Zeichen die optionale Körperhaltung.
Der Gang und der aktive Rausch teilen sich dabei ein Zeichen. Das Limit
bleibt bei 152 Zeichen. Die beiden bisherigen
Bewegungsmodifikatoren übertragen Tempo, Ab- und Aufstieg.

## Lokal prüfen

```sh
./build/roleplaycity test diving
./build/roleplaycity-server test diving
./build/roleplaycity test sea
./build/roleplaycity check3d diving alle build/tauchen
./build/roleplaycity check3d diving zeit
```

Die Netzwerkprüfung verbindet zwei lokale Clients mit einem Server.
Die Bildprüfung nutzt beide Figurenmodelle, die echte Garderobe und den
nativen Renderer. Für eine Einzelansicht ersetzt die Orts-ID, zum Beispiel
`tauchbruch`, das Wort `alle`. Der Zeitlauf misst den Aufbau der Geometrie
und je 90 Bilder bei 1280 × 720 Pixeln einschließlich GPU-Synchronisation.
