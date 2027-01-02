# Smartphone und Tablet auf Lindenholm

Wer gerade telefoniert, hält das Gerät ans Ohr. Wer die Karte liest, nimmt das Tablet in beide Hände. Im normalen Spiel bleiben Türen und Stühle ohne Einblendung mit **E** bedienbar. Es gibt keine Namen über den Figuren.

![Smartphone mit Uhrzeit, Standort und eigener Rufnummer](telefon.png)

## In zwei Fenstern ausprobieren

Starte das [Spiel](../README.md) und klicke jeweils in das Fenster, das du bedienen willst. Frank und Mira starten bereits nah genug beieinander.

1. Drücke bei Frank **I**. Wähle **Kontakte → Mit AirShare tauschen**. Oben steht, [was du weitergibst](#handyprofil-und-airshare). Darunter zeigt der Eintrag die Richtung der Person relativ zur Kamera und den Abstand. Klicke auf die Person. Die Anfrage lässt sich zurückziehen.
2. Bei Mira erscheint kurz die Oberkante des Telefons. Klicke darauf oder drücke **I**. **Annehmen** speichert beide Nummern. **Ablehnen** beendet die Anfrage. Beide müssen beim Anbieten und beim Annehmen in Sichtweite und höchstens 3,25 m voneinander entfernt sein. Die Anfrage verfällt nach 30 Sekunden.
3. Klicke beim Kontakt auf die Sprechblase, tippe eine Nachricht und drücke **Eingabe**. Alternativ sendet der Pfeil unten rechts. Beim Tippen sind die Buchstaben für die Texteingabe reserviert. Mit dem Mausrad kannst du zurückblättern. Deine Leseposition bleibt bei neuen Nachrichten erhalten. **Zur neuesten Nachricht** springt ans Ende des Chats. **F2** und **F4** funktionieren auch im Chat.
4. Reise mit Mira per **M** an den Silbersee. Öffne den Chat mit Frank und drücke auf die Stecknadel. Frank kann den geteilten Standort im Chat anklicken. Die Karte öffnet sich auf dem Tablet.
5. Drücke im Chat auf den grünen Hörer. Die andere Person nimmt mit **I** und dem grünen Hörer an. Der rote Hörer lehnt ab oder beendet das Gespräch. Nach 25 Sekunden ohne Antwort erscheint ein verpasster Anruf.

![Direkter Anruf im Spiel](anruf.png)

## Sprechen und auflegen

**V** überträgt deine Stimme, solange du die Taste im aktiven Fenster hältst. Bei einem angenommenen Anruf geht sie ausschließlich an dein Gegenüber, auch wenn neben dir jemand steht. Die Umgebung hörst du weiterhin. Mit **F8** im freien Spiel oder **Ton aus** beim Telefonat schaltest du die gesamte Sprachwiedergabe um. Unter **O → Sprache** lässt sich Sprachaktivierung wählen. Das Mikrofon prüft dann den Pegel während des freien Spiels und im aktiven Gespräch. **B** schaltet die Aufnahme stumm.

Am Ohr klingt der Anruf nach Telefon und kommt nur von rechts, denn die Figur hält das Gerät in der rechten Hand. **Lautsprecher** in der Anrufansicht nimmt das Telefon vom Ohr. Du hörst die Stimme dann unverändert auf beiden Seiten. Wer höchstens sechs Meter neben dir steht, hört sie ebenfalls, und deine eigene Stimme geht wieder in den Raum. Wände und Türen dämpfen beides. Dein Gegenüber sieht dabei **Dein Gegenüber hat den Lautsprecher an**. **Ans Ohr** schaltet zurück. Jedes Gespräch beginnt am Ohr.

Mit **Esc**, **Einstecken** oder einem Klick neben das Gerät läuft das Gespräch weiter. Du kannst dich wieder bewegen und mit **V** sprechen. **I** bringt dich zum aktiven Gespräch zurück. Die Anrufansicht und das freie Spiel erlauben das Sprechen. Während du schreibst, die Karte liest oder deine Figur bearbeitest, pausiert die Aufnahme. Nach Fokusverlust oder Wechsel zwischen Raum und Telefon erst **V** loslassen und neu drücken.

## Nachrichten und Treffpunkte

Beide Geräte zeigen dieselben Kontakte und Unterhaltungen. Der Balken am unteren Rand führt zum Startbildschirm. Die Zahl am Nachrichtensymbol zählt ungelesene Einträge, die am Telefon verpasste Anrufe. Pro Nachricht sind bis zu 180 Zeichen möglich, einschließlich Umlauten und ß. Es gelten die druckbaren Zeichen der eingebauten Schriften aus ASCII und Latin-1. Erst die Bestätigung des Servers leert den Entwurf.

Nachrichten, Standorte und geteilte Kontakte erreichen auch jemanden, der gerade nicht auf der Insel ist. Der [Server](../games/linden/social/messages/init.lua) speichert sie. Beim nächsten Anmelden stehen sie in der Liste und zählen als ungelesen. Ohne erreichbare Datenbank meldet das Telefon **Der Server kann gerade nichts speichern** und der Entwurf bleibt im Feld. Solange die Störung dauert, lehnt der Server mit derselben Meldung auch ab, was nach einem Neustart wieder anders wäre: Verläufe, Kontakte und Mails löschen, Nummern und Adressen blockieren und den Namen im Handyprofil ändern.

Jede Seite hat ihre eigene Kopie mit den letzten 64 Einträgen je Unterhaltung. **Kontakt → Verlauf löschen** entfernt nur deine. Anrufe stehen bis zum Abmelden als Notiz dazwischen, danach nur noch in der Anrufliste.

Wer dich blockiert hat, bekommt deine Nachricht nicht. Das Spiel sagt es dir nicht: Bei dir steht sie wie jede andere im Verlauf. Ein Neuanfang löscht alle Unterhaltungen der alten Figur, die neue sieht nichts davon. Bei den anderen bleibt deren Kopie unter der alten Nummer stehen. Die Polizei kann Anruflisten lesen, aber keine Nachrichten.

Das Teilen übermittelt einmalig die auf Meter gerundete Position des Absenders. Die Markierung folgt der Person anschließend nicht. Die Karte zeigt die Luftlinie und die Richtung. Für die Schnellreise wählt sie den nächsten Ankunftspunkt auf der Insel der Markierung. Bist du auf der anderen Insel, nennt die Karte den Anleger der [Fähre](insel.md#weitere-inseln). Nach der Ankunft führt **M** zur näheren Ansicht. **Entfernen** oder die Wahl eines anderen Ziels hebt die Markierung auf. Im Gespräch bleibt der Eintrag verfügbar.

![Geteilter Standort auf der Tablet-Karte](treffpunkt.png)

## E-Mail mit Packet Row

**Packet Row** auf Telefon und Tablet ist für alles, was nicht in eine Kurznachricht passt. Beim ersten Öffnen wählst du eine Adresse mit 3 bis 20 Zeichen, zum Beispiel `kutter.7@packetrow.klint`. Jede gibt es nur einmal. Ändern lässt sie sich später nicht. Andere sehen nur die Adresse, weder Namen noch Nummer. Wer dir schreiben soll, muss sie von dir erfahren.

**Neue Mail** braucht Adresse, Betreff und Text. `@packetrow.klint` darfst du weglassen. **Tab** wechselt das Feld, **Eingabe** beginnt im Text eine neue Zeile. Der Betreff fasst 60 Zeichen, der Text 2.000. Zwischen zwei Mails liegen 20 Sekunden. Ein Entwurf bleibt bis zum Senden, Verwerfen oder Beenden des Spiels stehen, für jede Antwort ein eigener.

Mails erreichen auch jemanden, der nicht auf der Insel ist. Für sie gelten dieselben Regeln wie für [Nachrichten](#nachrichten-und-treffpunkte): Kann der Server nicht speichern, bleibt der Entwurf. Beide Seiten haben eine eigene Kopie und löschen nur diese. Der [Server](../games/linden/social/mail/init.lua) behält für jede Figur die neuesten 50 Mails im **Eingang** und 50 unter **Gesendet**.

**Blockieren** in einer geöffneten Mail sperrt die Adresse. Unter **Konto** hebst du das wieder auf. Auch wer in deinem Kontaktbuch blockiert ist, kann dir nicht mailen. Die andere Seite erfährt davon nichts, ihre Mail liegt wie gewohnt unter **Gesendet**. Ein Neuanfang löscht das Postfach. Die alte Adresse bleibt vergeben, damit sich niemand damit als deine Figur ausgibt.

Die Mails bleiben im Spiel. Nach draußen verschickt Packet Row nichts.

## Handyprofil und AirShare

Unter **Kontakte** führt ein Klick auf deinen Namen zu **Mein Profil**. Dort legst du fest, unter welchem Namen andere Handys dich kennenlernen. Am Anfang steht dort der Rollenspielname deiner Figur. Du kannst ihn ändern oder leeren. Der [Server](../games/linden/social/profile/init.lua) speichert den Namen zur Figur, bis sie neu anfängt.

**AirShare** gibt deine Nummer und diesen Namen an eine Person in der Nähe weiter und holt dafür ihre. Profil und AirShare gibt es auf Telefon und Tablet. Ohne Namen steht im anderen Kontaktbuch nur deine Nummer. Den echten Namen schickt der Server dem anderen Gerät nicht, auch nicht im Hintergrund. Eine Änderung gilt für neue Kontakte. Wer dich schon gespeichert oder selbst benannt hat, behält den alten Eintrag.

Die Kontrolle durch die Polizei, [Dienstakten](dienst.md#dienstakten-auf-dem-tablet) und Register zeigen weiter den echten Namen deiner Figur. Auch Rooftalk, Kleinanzeigen und Nachrichten an eine Hotline nennen ihn, ebenso die [Personalsuche](jobs.md) für die Leitung eines Jobs. Bei einer Überweisung steht nur deine Nummer oder dein Eintrag im anderen Kontaktbuch. Eine Kleinanzeige verrät ihn zusammen mit deiner Nummer.

## Nummer und Kontakte

Jede Figur hat eine sechsstellige Nummer. Sie bleibt über Abmeldungen hinweg gleich. Der [Server](../games/linden/social/directory.lua) führt für sie ein Kontaktbuch mit bis zu 512 Einträgen. Mit einer [Datenbank](betrieb.md#datenbank) überdauert beides auch einen Neustart des Servers, im LAN gilt es bis zu dessen Ende. Erst ein Neuanfang oder der [Tod](charaktertod.md) der Figur bringt eine andere Nummer und ein leeres Kontaktbuch. Die alte Nummer bekommt danach niemand mehr, auch wenn sie bei anderen noch gespeichert ist. Nachrichten und Mails an eine tote Figur gehen wie gewohnt ab. Lesen kann sie dort niemand mehr, auch deine nächste Figur nicht.

Ein Klick auf einen Kontakt öffnet seine Seite. Dort kannst du anrufen, schreiben, Geld überweisen, den Kontakt an jemanden weitergeben, umbenennen, blockieren und löschen. Den Namen siehst nur du.

Unter **Telefon → Tasten** erreichst du auch Nummern, die nicht im Kontaktbuch stehen. Die angerufene Person sieht dann nur deine Nummer. Ist eine Nummer blockiert, erfährt sie beim Anrufen lediglich, dass niemand erreichbar ist.

Ruft jemand aus einer [Telefonzelle](telefonzellen.md) an, steht dort nur **Telefonzelle**. Zurückrufen und speichern geht nicht. Unter **Telefon → Anrufe** schaltest du mit **Anrufe aus Telefonzellen** alle auf einmal ab.

Die [Anrufliste](../games/linden/social/history.lua) gehört wie Nummer und Kontaktbuch zur Figur. Sie behält die letzten 64 Anrufe mit Nummer, Richtung, Dauer und Zeitpunkt. Auch die [Nachrichten](#nachrichten-und-treffpunkte) gehören zur Figur. Im LAN gelten sie wie das Kontaktbuch bis zum Ende des Servers.

Das Spiel ist für ein vertrautes LAN ausgelegt. Der Server verteilt Gespräche gezielt, aber der Transport ist unverschlüsselt. Verwende Testdaten und ein Headset, wenn du beide Clients auf demselben Rechner hörst.

## Die übrigen Apps

Die Geräte stammen von Fordham aus Klint. Viele Apps tragen deshalb den Namen einer [Klinter Firma](reklame.md#dienste-auf-dem-telefon). In der geöffneten App steht unter dem Namen, wofür sie da ist.

![Apps auf der zweiten Seite des Telefons](telefon-apps.png)

Auf der ersten Seite liegen die vier wichtigsten Apps, auf dem Tablet sechs. Das Mausrad oder die Punkte unten führen zu den anderen.

| App | Das kannst du damit tun |
| --- | --- |
| Langford Pay | Zeigt dein Konto bei der Inselbank: Kontostand und Bewegungen seit der Anmeldung ansehen, von überall an erreichbare Kontakte überweisen, Bußgelder der Polizei und [Rechnungen von Betrieben](betriebe.md#rechnungen) bezahlen. Bargeld gibt es weiter nur am [Automaten](wirtschaft.md). |
| Berth | Zeigt deine [eigenen und geliehenen Autos](autos.md#eigenes-auto) mit Kennzeichen und Standort sowie alle [Parkplätze](autos.md#parken-bei-berth) der Insel, auch auf der Karte. Geparkte Autos gegen Gebühr [überführen](autos.md#überführung). Nach dem [Abschleppen](autos.md#abschlepphof) Grund und Gebühr sehen. Schlüssel an Kontakte in der Nähe geben und zurückholen. Einen eigenen Wagen [verkaufen oder verschenken](autos.md#an-andere-spieler-verkaufen). |
| Packet Row | [E-Mails](#e-mail-mit-packet-row) schreiben und lesen, auch an Figuren, die gerade nicht da sind. |
| AirShare | [Nummer und Profilname](#handyprofil-und-airshare) mit einer Person in der Nähe tauschen. |
| Wohnen | Freie [Wohnungen in Klint](klint-wohnen.md#wohnung-mieten), [Garagen und Container](lager.md) finden, vor Ort mieten und verlängern. Schlüssel geben und zurückholen, Besuch an der Tür einlassen. Zeigt auch, wo deine Sachen nach dem Ende eines Vertrags liegen. |
| Nash Lens | Kamera. Steckt das Telefon ein und öffnet den Fotomodus wie **F6**. |
| Novak Time | Wecker nach der Inselzeit, Timer und Stoppuhr. Alle drei laufen weiter, wenn das Telefon in der Tasche steckt. |
| Mistcast | Himmel über zehn Orten jetzt und bei dir in fünf Minuten. Grundlage sind dieselben Wolkenzellen wie [draußen](wetter.md). Ein Schauer, der erst noch entsteht, fehlt in der Aussicht. |
| Rooftalk | Kurze öffentliche Beiträge mit Herzen und Antworten. Die neuesten 200 bleiben stehen. |
| Ledger | Kleinanzeigen mit deiner Nummer, höchstens fünf pro Figur, jeweils für 14 Tage. |
| Rookfold Files | [Dienstakten](dienst.md#dienstakten-auf-dem-tablet) von Polizei und Klinik. Nur auf dem Tablet und nur im Dienst. |
| Jobs | [Dienst, Hotline, Fuhrpark und Personal](jobs.md), dazu Konto, Lager und Rechnungen eines [Betriebs](betriebe.md). Nur auf dem Tablet, für Figuren mit Job und die Serverleitung. |
| Tiefgang 12 | [Umbau, Tank, Reparatur und Protokoll](autos.md#umbauten-durch-die-werkstatt) für Autos in der Nähe. Nur auf dem Tablet, für Mechaniker im Dienst und die Serverleitung. |
| Notruf | Die [Hotlines](jobs.md#hotline) von Polizei, Klinik und allen anderen Jobs. Du rufst an oder schickst eine Nachricht mit deinem Standort. Vorher siehst du, wie viele Leute gerade erreichbar sind. |
| Marlow Notes | 20 Notizen mit je 1.000 Zeichen. Sie bleiben auf deinem Computer. |
| Rechner | Rechnet der Reihe nach, auch über die Tastatur. |
| Anzeige | Fünf Hintergründe, helle oder dunkle Darstellung und vier Klingeltöne. |

Eigene Beiträge löscht ihr selbst. Das Team kann bei Rooftalk und bei den Kleinanzeigen jeden Beitrag entfernen. Zwischen zwei Beiträgen liegen 20 Sekunden, zwischen zwei Nachrichten an eine Hotline 30.

Wer im [Dienst](dienst.md) an der Hotline sitzen darf, meldet sich unter **Meine Hotline** an und ab. Erst danach kommen Anrufe und die offenen Nachrichten. **Übernehmen** meldet der anrufenden Person, dass Hilfe unterwegs ist. Deinen Namen sehen nur die anderen an derselben Hotline. **Karte** führt zum Ort, **Erledigt** schließt die Nachricht für alle. Nach 30 Minuten verschwindet sie von selbst.

Ein Tippen auf die Uhrzeit öffnet die **Mitteilungen** mit den letzten 32 Ereignissen.

![Dunkle Darstellung, Rooftalk und Langford Pay](telefon-beispiele.png)

## Das Spielbild frei halten

![Tablet mit Karte, Nachrichten, Kontakten, Charaktereditor, Ton und Handbuch](tablet.png)

**I** oder **F2** öffnet das Telefon. **T** oder **F4** öffnet das Tablet. **M** führt zur Karte und **H** oder **F1** zum Handbuch. **P** öffnet die Garderobe, **E** beim Friseur oder im Laden den passenden Editor. Bei abgelegten Geräten gibt es nur kurze Hinweise unten rechts, zum Beispiel auf eine Kontaktanfrage, eine neue Nachricht, einen Anruf oder eine geänderte Hörweite. Die Vorschau zeigt keine Nachrichtentexte.

Über **Ton → Telefon einblenden** änderst du die Vorschau für die laufende Sitzung. Für einen anderen Startwert bearbeitest du [config.lua](../games/linden/devices/config.lua) und startest den Client neu.

```lua
return {
    notifications = false,
    previewSeconds = 4,
}
```

Mit der Vorschau verstummen auch der Klingelton und das Signal für Nachrichten. Auch bei ausgeschalteter Vorschau kommen Nachrichten und Anrufe an. **I** öffnet einen wartenden Anruf. Ist die Vorschau aktiv, bleibt ein eingehender Anruf sieben Sekunden sichtbar. Für andere Hinweise gilt `previewSeconds`.

## Eine eigene Lua-App einbauen

Öffne [apps.lua](../games/linden/devices/apps.lua). Die Listen `phone` und `tablet` bestimmen die Reihenfolge der Apps. Füge bei einem oder beiden Geräten den Eintrag `"treff"` hinzu. Die ersten vier auf dem Handy und die ersten sechs auf dem Tablet stehen fest unter der Uhr. Alle anderen folgen auf den nächsten Seiten.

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
- Farben kommen aus `ui.theme`, damit die App hell und dunkel funktioniert. Die Namen stehen in [theme.lua](../games/linden/devices/theme.lua). Listen, Reiter und Zeilen liefert [widgets.lua](../games/linden/devices/widgets.lua).
- Für Text gibt `field(hud, view)` ein Eingabefeld aus [field.lua](../games/linden/devices/field.lua) zurück. Solange es da ist, gehören die Buchstaben der App. **Eingabe** ruft `submit(view, hud)` auf.
- `hud:sheet("treff")` merkt sich Werte, auch wenn das Telefon zwischendurch eingesteckt wird. `open`, `leave`, `back` und `badge` sind freiwillig und stehen am Anfang von [apps.lua](../games/linden/devices/apps.lua).
- `hud.dispatch("wave")` nutzt die normale Spielaktion. Für neue Aktionen prüft der [Server](../games/linden/init.lua) die Regeln. Gezielte Nachrichten zwischen Personen verarbeitet der [Telefondienst](../games/linden/social/exchange.lua). Die Darstellung kennt weder Dateipfade des Gegenübers noch dessen Nachrichten an andere Spieler.

Der [Bedienungstest](../tests/devices_graphics.lua) führt eine solche App auf beiden Gerätearten aus. Zum Prüfen im Quellprojekt dient `./build/roleplaycity check3d devices`. `check3d apps` bedient alle mitgelieferten Apps und zeichnet sie auch im kleinsten Fenster. Das Beispiel selbst belegt im ausgelieferten Spiel keinen Platz.
