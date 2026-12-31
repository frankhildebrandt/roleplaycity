# Dienstkleidung

Mit **K** wechselst du in der Umkleide deiner Fraktion zwischen Uniform und deinem letzten privaten Outfit. Der Spielserver prüft Position, Etage, Zugehörigkeit und Rang. Der Wechsel ist nur im Stehen und mit freien Händen möglich. Die Geschäfte führen keine Uniformen. Während des Diensts zeigt **I** das private Outfit als Liste, die Vorschau zeigt die Uniform.

- In der **Stadtwache** geht es am Haupteingang links über den Treppenabsatz in den ersten Stock zur Umkleide mit 15 Spinden und zwei Bänken.
- Auf **Klint** liegt der **Locker Room** im ersten Obergeschoss des KCPD-Hauptquartiers gegenüber der **Armory**.
- In **Ironhook Field** führt der Eingang **Staff Only** am Polizeischalter zum **Locker Room**. Figuren mit Polizeizuweisung und [Whitelist](teamrechte.md#whitelist-und-einreise) können dort auch in Zivil hinein. Der Zugang zur Waffenkammer setzt zusätzlich den aktiven Dienst oder allein die Teamrolle voraus. Die Schränke sind Kulisse.
- Im **Krankenhaus** biegst du vor dem Empfang rechts in den Ostflügel ab. Links hinter dem Pflanzkübel liegt Raum **05 Umkleide** mit drei Spinden und Spiegel.

## KCPD auf Klint

Mit **K** trittst du in einer der beiden Klinter Umkleiden den Polizeidienst an. **Umschalt+K** wechselt dort nacheinander zur gelben Warnweste, zur dunklen Kugelschutzweste, zur Kugelschutzweste mit Warnbezug und zurück zur Uniform ohne Weste. Mit **I** kannst du deine Figur drehen und die Ausrüstung ansehen. **K** beendet den Dienst und legt auch die Weste ab.

Für die fünf Stufen der bestehenden Polizeizuweisung zeigt Klint **Cadet**, **Officer**, **Sergeant**, **Deputy Chief** und **Chief of Police**. Unter den Westen tragen die beiden Führungsränge ein Diensthemd anstelle der offenen Jacke. Die Schutzwesten tragen Funkgerät, Körperkamera und Taschen. Aus dem Gerät an der Weste hörst du den [Funk](#funk). Die übrige Ausstattung dient dem Rollenspiel. Sie zeichnet nichts auf und ändert keinen Schaden.

Die Weste bleibt beim erneuten Anmelden und bei Rangwechseln innerhalb der Polizei erhalten. Außerhalb Klints erscheint die bisherige Polizeiuniform. Bei Rückkehr nach Klint ist die gewählte Weste wieder sichtbar.

## Funk

Im Dienst hältst du **Y** gedrückt und sprichst. Auf einer amerikanischen Tastatur ist das die Taste **Z**, links neben dem X. Polizei, Klinik und [Werkstatt](#werkstatt) haben je einen Kanal. Er reicht über beide Inseln und verbindet alle, die gerade in dieser Fraktion Dienst tun. Wer neben dir steht, hört deinen Funkspruch nicht, genau wie beim Telefonieren.

Mit einer Kugelschutzweste des KCPD kommt der Funk aus dem Gerät rechts auf der Brust. Zu jeder anderen Dienstkleidung gehört ein Headset am linken Ohr. Am Modell ist es noch nicht zu sehen. Während eines Anrufs hörst du beides getrennt: das Telefon rechts, das Headset links. Solange du funkst, hört dich die Person am Telefon nicht.

Beim Loslassen endet der Funkspruch. Nach einem Fensterwechsel oder einem Wechsel der Fraktion musst du die Taste neu drücken. Eine noch gehaltene Taste **V** sendet erst nach erneutem Drücken wieder in den Raum. Der [Server](../games/linden/duty/radio.lua) prüft für jedes Paket Dienst und Fraktion.

## Dienstakten auf dem Tablet

Im Dienst liegt auf dem Tablet zusätzlich **Rookfold Files**. Mit der Uniform verschwindet auch die App. Polizei und Klinik führen getrennte Akten. Keine Seite kann die der anderen öffnen, auch die eigene Suche verrät nichts davon.

![Personenakte der Polizei in Rookfold Files](dienstakten.png)

| Bereich | Inhalt |
| --- | --- |
| Lage | Aushang, offene Notrufe, alle im Dienst mit Rufzeichen und Status. Die Polizei fährt als **Linde**, die Klinik als **Lotse**. Wer einen Notruf übernimmt, steht automatisch auf **Unterwegs**. |
| Einsätze | Die offenen Notrufe der eigenen Abteilung wie in der App [Notruf](geraete.md#die-übrigen-apps) |
| Personen | Suche nach Name, Nummer oder Merkmal. Die Akte zeigt Merkmale, eine Notiz und alle Einträge, in denen die Person vorkommt. Die Polizei kommt von dort zur Anrufliste. |
| Berichte, Fälle, Fahndungen, Behandlungen | Einträge nach Vorlage mit Beteiligten, Stichworten, Kennzeichen und Verweisen aufeinander. Die Suche liest den ganzen Text. |
| Haft | Wer noch wie lange einsitzt. Die Zeit läuft nach der Uhr weiter, auch wenn die Figur abgemeldet ist. |
| Bußgeld | Der Katalog mit 24 Verstößen. Nachlass senkt nur den Betrag. |
| Dienstchat | Die letzten 64 Zeilen der Abteilung, bis der Server neu startet |
| Protokoll | Wer wann was angelegt, geändert oder gelöscht und wessen Anrufliste gelesen hat |

Fälle, Fahndungen, Haft und Bußgeld gibt es nur bei der Polizei, Behandlungen nur in der Klinik.

Ein Bescheid erscheint auf dem Telefon der Person in **Langford Pay**. Sie [bezahlt ihn dort](wirtschaft.md#geld-und-zahlungen), abgebucht wird nichts von selbst. Offene Beträge stehen in der Akte. Auch die Haft ist eine Absprache: Das Tablet zeigt die Restzeit, Einsperren und Freilassen spielt ihr aus.

| Ab Stufe | Zusätzliche Rechte |
| ---: | --- |
| 1 | Alles lesen und schreiben, eigene Einträge ändern |
| 2 | Bescheide ausstellen, vorzeitig entlassen |
| 3 | Fremde Einträge ändern, Aushänge schreiben, bei der Polizei Anruflisten lesen |
| 4 | Löschen, fremde Bescheide zurücknehmen, vertrauliche Einträge und das Protokoll lesen |

Die Anrufliste zeigt die letzten 64 Anrufe der Figur mit Nummer, Richtung, Dauer und Zeitpunkt. Was gesprochen oder geschrieben wurde, steht nirgends. Jedes Öffnen kommt mit Name ins Protokoll. Die Person selbst erfährt davon nichts.

Wer einen Bescheid ausgestellt hat, kann ihn zurücknehmen, solange er nicht bezahlt ist. **Vertraulich** verbirgt einen Eintrag vor allen außer der schreibenden Person und Stufe 4 und 5. Die Stufen stehen in [rights.lua](../games/linden/records/rights.lua), Vorlagen und Stichworte in [kinds.lua](../games/linden/records/kinds.lua), Beträge und Zeiten in [offences.lua](../games/linden/records/offences.lua).

Es gibt immer nur einen offenen Entwurf. Er bleibt liegen, bis du ihn speicherst oder verwirfst oder der Dienst endet. Hat inzwischen jemand anderes gespeichert, fragt das Tablet nach, bevor deine Fassung die andere ersetzt.

Akten überdauern einen Neustart nur mit einer [Datenbank](betrieb.md#datenbank). Beginnt jemand mit einer neuen Figur, verschwinden die Einträge, die sie betreffen, ihre Merkmale und Bescheide. Aus der Liste der Beteiligten fällt sie heraus.

## Werkstatt

Die Mechaniker von **Tiefgang 12** arbeiten in der 23 Pilot Avenue auf Klint. Den Dienst beginnen und beenden sie mit **K** im Büro hinter der Halle. Sie behalten ihre eigene Kleidung. Im Dienst erscheint auf dem Tablet die App [Tiefgang 12](autos.md#umbauten-durch-die-werkstatt), und in Autos öffnet **K** den Umbau. Beides endet mit dem Dienst.

Ab Stufe 4 liest die Werkstatt das ganze [Protokoll](autos.md#protokoll). Alles andere darf jede Stufe. Auch die Werkstatt hat einen eigenen Funkkanal. Dienstakten führt sie nicht.

## Ränge

| Stufe | Polizei | Klinik | Werkstatt |
| ---: | --- | --- | --- |
| 1 | Anwärter | Pflegeausbildung | Aushilfe |
| 2 | Polizeimeister | Pflegefachkraft | Schrauber |
| 3 | Kommissar | Stationsleitung | Mechaniker |
| 4 | Hauptkommissar | Ärztlicher Dienst | Meister |
| 5 | Wachleitung | Klinikleitung | Werkstattleitung |

Die fünf Stufen pro Haus sind eine Spielregel. Die Zuteilung gewährt Kleidung und Rangabzeichen. [Teamrechte](teamrechte.md) und die Discord-Rolle für die einmalige Charakterzurücksetzung sind davon unabhängig.

## Fraktionsliste verwalten

Der Server liest `RPC_ROSTER` oder ohne diese Variable `fraktionen.txt` im Verzeichnis `RPC_PROFILES`. Auf dem Spielserver ist das `/var/lib/roleplaycity-game/fraktionen.txt`. Die Datei liegt außerhalb des veröffentlichten Weltpakets. Die mitgelieferten Voreinstellungen vergeben keine Ränge.

Pro Zeile stehen eine stabile Spielkennung, der Schlüssel der Fraktion und eine Stufe. Die Kennung ist das vom Gateway zugewiesene Pseudonym, das auch im Fenstertitel erscheint. Die Zahl nach der Kennung bezeichnet die Figur auf diesem Konto. Vor der einmaligen Zurücksetzung gilt `:0`, danach `:1`.

```text
# Beispiel für drei verschiedene Konten
BEISPIEL:0 polizei 2
MUSTER:1 klinik 3
PROBE:0 werkstatt 3
```

Speichere die vollständige neue Liste mit einem atomaren Dateiaustausch und erhalte die Leserechte des Spielservers. Ein ungültiges Format oder ein doppelter Eintrag sperrt die gesamte Zuordnung. Der Server prüft sie alle fünf Sekunden und vor dem Umziehen. Ein höherer oder niedrigerer Rang ändert eine aktive Uniform. Bei Fraktionswechsel, fehlender Datei oder gestrichener Zuteilung kehrt die Figur zur Zivilkleidung zurück. Beim nächsten Login bleibt der Dienststatus erhalten, sofern die Berechtigung noch besteht.

Die Westenauswahl ist seit [Protokoll 31](../engine/protocol.lua) verfügbar. Rang und Weste teilen sich das vorhandene Zeichen für den Dienst. Spielstände ohne Weste bleiben lesbar.

## Bau und Prüfung

`build/roleplaycity test records` prüft Rechte, Trennung der Abteilungen, Bescheide und Haft auf dem Server. `build/roleplaycity check3d files` bedient alle Seiten im Client und legt Bilder unter `build/akten-*.png` ab.

`python3 scripts/characters/kcpd.py` erzeugt aus den ausgelieferten Figuren und Diensthemden beide Westenbibliotheken und die KCPD-Texturen. Der Bau nutzt NumPy, SciPy und Pillow. `build/roleplaycity test duty` prüft auch die [Klinter Dienstwechsel](../tests/kcpd_duty.lua). `build/roleplaycity check3d kcpd_duty` rendert die Ränge, Westen und Bewegungsproben für beide Körper nach `build/kcpd-duty-*.png`.

Die [Prüfung der Zuteilung](../tests/duty.lua), die [Raumgrenzen](../tests/duty_rooms.lua) und die [zehn Modelle](../tests/duty_graphics.lua) lassen sich getrennt prüfen.
