# Smartphone und Tablet auf Lindenholm

Wer gerade telefoniert, hält das Gerät ans Ohr. Wer die Karte liest, nimmt das Tablet in beide Hände. Im normalen Spiel bleiben Türen und Stühle ohne Einblendung mit **E** bedienbar. Es gibt keine Namen über den Figuren.

![Smartphone mit Uhrzeit, Standort und eigener Rufnummer](telefon.png)

## In zwei Fenstern ausprobieren

Starte das [Spiel](../README.md) und klicke jeweils in das Fenster, das du bedienen willst. Frank und Mira starten bereits nah genug beieinander.

1. Drücke bei Frank **P**. Wähle **Kontakte → Nummer anbieten**. Der Eintrag zeigt die Richtung relativ zur Kamera und den Abstand. Klicke auf die Person. Die Anfrage lässt sich zurückziehen.
2. Bei Mira erscheint kurz die Oberkante des Telefons. Klicke darauf oder drücke **P**. **Annehmen** speichert beide Nummern. **Ablehnen** beendet die Anfrage. Beide müssen beim Anbieten und beim Annehmen in Sichtweite und höchstens 3,25 m voneinander entfernt sein. Die Anfrage verfällt nach 30 Sekunden.
3. Klicke auf den Kontakt, tippe eine Nachricht und drücke **Eingabe**. Alternativ sendet der Pfeil unten rechts. Beim Tippen sind die Buchstaben für die Texteingabe reserviert. Mit dem Mausrad kannst du zurückblättern. Deine Leseposition bleibt bei neuen Nachrichten erhalten. **Zur neuesten Nachricht** springt ans Ende des Chats. **F2** und **F4** funktionieren auch im Chat.
4. Reise mit Mira per **Tab** an den Silbersee. Öffne den Chat mit Frank und drücke auf die Stecknadel. Frank kann den geteilten Standort im Chat anklicken. Die Karte öffnet sich auf dem Tablet.
5. Drücke im Chat auf den grünen Hörer. Die andere Person nimmt mit **P** und dem grünen Hörer an. Der rote Hörer lehnt ab oder beendet das Gespräch. Nach 25 Sekunden ohne Antwort erscheint ein verpasster Anruf.

![Direkter Anruf im Spiel](anruf.png)

## Sprechen und auflegen

**V** überträgt deine Stimme, solange du die Taste im aktiven Fenster hältst. Bei einem angenommenen Anruf geht sie ausschließlich an dein Gegenüber, auch wenn neben dir jemand steht. Die Umgebung hörst du weiterhin. Mit **M** im freien Spiel oder **Ton aus** beim Telefonat schaltest du die gesamte Sprachwiedergabe um. Unter **O → Sprache** lässt sich Sprachaktivierung wählen. Das Mikrofon prüft dann den Pegel während des freien Spiels und im aktiven Gespräch. **B** schaltet die Aufnahme stumm.

Am Ohr klingt der Anruf nach Telefon und kommt nur von rechts, denn die Figur hält das Gerät in der rechten Hand. **Lautsprecher** in der Anrufansicht nimmt das Telefon vom Ohr. Du hörst die Stimme dann unverändert auf beiden Seiten. Personen neben dir hören nicht mit. **Ans Ohr** schaltet zurück. Jedes Gespräch beginnt am Ohr.

Mit **Esc**, **Einstecken** oder einem Klick neben das Gerät läuft das Gespräch weiter. Du kannst dich wieder bewegen und mit **V** sprechen. **P** bringt dich zum aktiven Gespräch zurück. Die Anrufansicht und das freie Spiel erlauben das Sprechen. Während du schreibst, die Karte liest oder deine Figur bearbeitest, pausiert die Aufnahme. Nach Fokusverlust oder Wechsel zwischen Raum und Telefon erst **V** loslassen und neu drücken.

## Nachrichten und Treffpunkte

Beide Geräte zeigen dieselben Kontakte und Unterhaltungen. Der Balken am unteren Rand führt zum Startbildschirm. Die Zahl am Nachrichtensymbol zählt ungelesene Einträge. Pro Nachricht sind bis zu 180 Zeichen möglich, einschließlich Umlauten und ß. Es gelten die druckbaren Zeichen der eingebauten Schriften aus ASCII und Latin-1. Erst die Bestätigung des Servers leert den Entwurf.

Das Teilen übermittelt einmalig die auf Meter gerundete Position des Absenders. Die Markierung folgt der Person anschließend nicht. Die Karte zeigt die Luftlinie und die Richtung. Für die Schnellreise wählt sie den nächsten Ankunftspunkt auf der Insel der Markierung. Bist du auf der anderen Insel, nennt die Karte den Anleger der [Fähre](insel.md#weitere-inseln). Nach der Ankunft führt **Tab** zur näheren Ansicht. **Entfernen** oder die Wahl eines anderen Ziels hebt die Markierung auf. Im Gespräch bleibt der Eintrag verfügbar.

![Geteilter Standort auf der Tablet-Karte](treffpunkt.png)

Der Server vergibt Nummern für die laufende Verbindung. Nur gegenseitig bestätigte Kontakte können sich schreiben oder anrufen. Ein getrennter Kontakt wird als unerreichbar angezeigt. Ein neuer Teilnehmer auf demselben Spielerplatz bekommt eine eigene Nummer. Der Client hält bis zu 32 Kontakte mit je 64 Einträgen im Speicher. Mit der eigenen Verbindung enden auch das Adressbuch und der Verlauf. Der persönliche Spielstand bleibt auf dem Server.

Das Spiel ist für ein vertrautes LAN ausgelegt. Der Server verteilt Gespräche gezielt, aber der Transport ist unverschlüsselt. Verwende Testdaten und ein Headset, wenn du beide Clients auf demselben Rechner hörst.

## Das Spielbild frei halten

![Tablet mit Karte, Nachrichten, Kontakten, Charaktereditor, Ton und Handbuch](tablet.png)

**P** oder **F2** öffnet das Telefon. **T** oder **F4** öffnet das Tablet. **Tab** führt zur Karte und **H** oder **F1** zum Handbuch. **I** öffnet die Garderobe, **K** beim Friseur oder im Laden den passenden Editor. Bei abgelegten Geräten gibt es nur kurze Hinweise unten rechts, zum Beispiel auf eine Kontaktanfrage, eine neue Nachricht, einen Anruf oder eine geänderte Hörweite. Die Vorschau zeigt keine Nachrichtentexte.

Über **Ton → Telefon einblenden** änderst du die Vorschau für die laufende Sitzung. Für einen anderen Startwert bearbeitest du [config.lua](../games/linden/devices/config.lua) und startest den Client neu.

```lua
return {
    notifications = false,
    previewSeconds = 4,
}
```

Auch bei ausgeschalteter Vorschau kommen Nachrichten und Anrufe an. **P** öffnet einen wartenden Anruf. Ist die Vorschau aktiv, bleibt ein eingehender Anruf sieben Sekunden sichtbar. Für andere Hinweise gilt `previewSeconds`.

## Eine eigene Lua-App einbauen

Öffne [apps.lua](../games/linden/devices/apps.lua). Die Listen `phone` und `tablet` bestimmen die Reihenfolge der Apps. Füge bei einem oder beiden Geräten den Eintrag `"treff"` hinzu. Ab der fünften App auf dem Handy und der siebten App auf dem Tablet erscheint eine weitere Seite. Klicke zum Blättern auf die Punkte über dem unteren Balken.

Unter `screens` erhält die App einen Eintrag. Dieses Beispiel zeigt den Ort der Figur an und lässt sie mit der vorhandenen Spielaktion winken.

```lua
treff = {
    title = "Treff",
    color = 0x236b79,
    icon = "contacts",
    draw = function(ui, view)
        ui:button("@hello", "Grüße aus " .. view.location, 28, 107, ui.w - 56, 48)
    end,
    press = function(action, view, hud)
        if action == "hello" then
            hud.dispatch("wave")
            hud:dismiss()
        end
    end,
},
```

Nach dem Neustart öffnet ein Klick auf **Treff** diese Ansicht. Für größere Apps kann der Eintrag auch `treff = require("games.linden.devices.treff")` lauten. Die eigene Datei gibt dann die Tabelle zurück.

- `draw(ui, view, hud, time)` zeichnet innerhalb des [Geräterahmens](../games/linden/devices/frame.lua). Nutze `ui.w` und `ui.h`. Der Bereich von y = 90 bis `ui.h - 28` steht unterhalb der Titelleiste zur Verfügung. Mausposition, Skalierung und Trefferflächen werden gemeinsam umgerechnet.
- Schaltflächen mit `@` am Anfang rufen `press(action, view, hud)` der geöffneten App auf. Die Kennung kommt ohne `@` an. Die Symbole stehen in [icons.lua](../games/linden/devices/icons.lua). Ein fehlendes Symbol erhält ein einfaches Raster.
- `hud.dispatch("wave")` nutzt die normale Spielaktion. Für neue Aktionen prüft der [Server](../games/linden/init.lua) die Regeln. Gezielte Nachrichten zwischen Personen verarbeitet der [Telefondienst](../games/linden/social/exchange.lua). Die Darstellung kennt weder Dateipfade des Gegenübers noch dessen Nachrichten an andere Spieler.

Der [Bedienungstest](../tests/devices_graphics.lua) führt eine solche App auf beiden Gerätearten aus. Zum Prüfen im Quellprojekt dient `./build/roleplaycity check3d devices`. Das Beispiel selbst belegt im ausgelieferten Spiel keinen Platz.
