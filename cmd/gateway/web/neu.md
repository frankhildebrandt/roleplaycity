# Flüssiger durch Lindenholm

**Unterwegs auf der Insel**
• Beim Fahren bereitet das Spiel die Umgebung für den nächsten Abschnitt vor, während die Grafikkarte das aktuelle Bild zeichnet. Bei einem großen Sprung über die Karte wird das Ziel schon vor der ersten Schattenberechnung geladen.
• Kürzlich besuchte Straßen und Landschaften bleiben ein Stück weit im Speicher. Beim Zurückfahren muss euer Rechner sie seltener neu aufbauen.
• Wenn viele Figuren zusammenkommen, prüft das Spiel für die Kamera und jede Schattenansicht einzeln, wen es tatsächlich zeichnen muss.

**Gemeinsam spielen**
• Bei Bewegung sendet der Server bis zu 30 Positionsstände pro Sekunde. Wer stehen bleibt, erzeugt weniger Verkehr. Beim Betreten einer großen Gruppe kommen die ersten Daten in gesicherten Teilen an.
• Im lokalen Test mit 128 bewegten Figuren und 5 % simuliertem Nachrichtenverlust brauchte die Bewegungssynchronisation rund 71 % weniger Daten. Die angezeigte Position wich im Mittel noch 33 cm von der aktuellen Serverposition ab. Vorher waren es 47 cm.

**Maus und Tastatur auf dem Mac**
• Mit **L** fangt ihr die Maus ein, **Esc** gibt sie frei. Nach einem Fensterwechsel versucht das Spiel erneut, die Maus einzufangen. Die Kamera ignoriert dabei den ersten Sprung des Mauszeigers.
• Ein gehaltenes **E** soll beim Spielen keine macOS-Akzentauswahl mehr öffnen. Namensfelder und Nachrichten nehmen weiter Text an.

**So haben wir gemessen**
• Auf einem MacBook Pro mit M5 Pro und Metal sank die mittlere Bildzeit auf einer festen Stadt- und Waldstrecke von 4,01 auf 2,40 ms. Auflösung und Grafikstufe blieben bei 2.560 × 1.600 und Stufe 3. Je nach Szene, Hardware und parallelen Programmen fällt der Unterschied anders aus.
• Die Tests mit 128 Figuren liefen offline. Sie messen Darstellung und Synchronisation getrennt. Wie viele Menschen gleichzeitig online spielen können, ist damit noch offen.

**Nach dem Update**
• Startet über den Launcher, damit euer Spiel zum neuen Netzwerkprotokoll passt. Eure Figuren bleiben erhalten.
