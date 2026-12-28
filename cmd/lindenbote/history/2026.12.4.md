# Auf der Küstenstraße mit Metal und Vulkan

**Was sich beim Start ändert**
• Der Mac-Client zeichnet Lindenholm jetzt mit Metal. Auf Windows übernimmt Vulkan. Der Launcher lädt das neue Spielprogramm und die passenden Grafikdateien beim nächsten Start herunter. Ihr müsst eure Figur nicht neu erstellen.
• Unter Windows braucht ihr einen Grafiktreiber mit Vulkan-Unterstützung. Falls der Launcher aufgeht, das Spiel aber vor dem ersten Bild abbricht, gebt im Support bitte Grafikkarte, Betriebssystem und die genaue Meldung an. Der Launcher verwendet weiterhin OpenGL.
• Beim ersten Aufbau der Szene bereitet der Client die Grafikprogramme für Gebäude, Schatten, Personen und Schilder vor. Das kostet Zeit beim Einstieg und entlastet den ersten Besuch eines neuen Viertels.

**Unterwegs auf der Insel**
• Auf dem Weg vom Lindenkai zum Baudi musste der Client stellenweise über 30 Texturen in einem einzigen Bild öffnen und aufbereiten. Er schaut jetzt in Fahrtrichtung voraus und verteilt die Arbeit auf mehrere Bilder.
• Für entfernte Schatten genügt die Form eines Gegenstands. Stoffe, Holz und andere Oberflächen werden vorbereitet, wenn sie für die Ansicht gebraucht werden. So erzeugt eine Lampe hinter einem Gebäude keine ganze Ladung ungenutzter Farbtexturen.
• Gräser und niedriger Bewuchs werden in C++ gebündelt aufgebaut. Die Platzierung folgt weiter demselben Bauplan. Wege, Sitzplätze und die acht freien Bauflächen bleiben erhalten.

**Was ihr ausprobieren könnt**
• Fahrt am Lindenkai mit einem Kleinwagen am Baumarkt vorbei. Probiert auch die Gegenrichtung und den Wechsel in einen Waldabschnitt. Die erste Durchfahrt ist für die Fehlersuche besonders interessant.
• Schaut euch die Schrift auf dem Schild an B08 auch von der Seite an. Unter **O → Grafik und Effekte** könnt ihr Sichtweite, Details und Bildfilter anpassen.
• Wenn es an einer Stelle weiter stockt, helfen uns der Ort, eure Blickrichtung, die Grafikstufe und der Hinweis, ob es bei der zweiten Fahrt wieder passiert.

**Was wir gemessen haben**
• Auf dem getesteten Apple-Silicon-Mac haben wir das Nachladen im bisherigen Grafikpfad vor und nach der Änderung verglichen. Bei 1280 × 800 und mittleren Details sank die längste Bildzeit der ersten Stadtfahrt in drei Vergleichsläufen von rund 38 auf 15 Millisekunden. Einzelne Verzögerungen bleiben bei hoher Auflösung möglich. Die Werte hängen von eurer Hardware ab.
• Der neue Grafikpfad wurde auf dem Mac mit zwei Spielfenstern, unterschiedlichen Wetterlagen, einem Rundgang über die Insel und automatisierten Fahrten geprüft. Die Vulkan-Probe auf dem Mac lief über MoltenVK. Rückmeldungen von echten Windows-Rechnern sind besonders willkommen.
