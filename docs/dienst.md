# Dienstkleidung

Mit **E** wechselst du in der Umkleide deines [Jobs](jobs.md) zwischen Uniform und deinem letzten privaten Outfit. Der Spielserver prüft Position, Etage, Job und Rang. Der Wechsel ist nur im Stehen und mit freien Händen möglich. Die Geschäfte führen keine Uniformen. Während des Diensts zeigt **P** das private Outfit als Liste, die Vorschau zeigt die Uniform.

- In der **Stadtwache** geht es am Haupteingang links über den Treppenabsatz in den ersten Stock zur Umkleide mit 15 Spinden und zwei Bänken.
- Auf **Klint** liegt der **Locker Room** im ersten Obergeschoss des KCPD-Hauptquartiers gegenüber der **Armory**.
- In **Ironhook Field** führt der Eingang **Staff Only** am Polizeischalter zum **Locker Room**. Figuren mit Polizeizuweisung und [Whitelist](teamrechte.md#whitelist-und-einreise) können dort auch in Zivil hinein. Der Zugang zur Waffenkammer setzt zusätzlich den aktiven Dienst oder allein die Teamrolle voraus. Die Schränke sind Kulisse.
- Im **Krankenhaus** biegst du vor dem Empfang rechts in den Ostflügel ab. Links hinter dem Pflanzkübel liegt Raum **05 Umkleide** mit drei Spinden und Spiegel.

Im Dienst kann die Klinik Bewusstlose wiederbeleben, Überdosen behandeln und Wunden versorgen. Sie fährt die Rettungswagen und bedient deren Trage. Wie das geht, steht unter [Erste Hilfe](erste-hilfe.md).

## KCPD auf Klint

Mit **E** trittst du in einer der beiden Klinter Umkleiden den Polizeidienst an. **Umschalt+K** wechselt dort nacheinander zur gelben Warnweste, zur dunklen Kugelschutzweste, zur Kugelschutzweste mit Warnbezug und zurück zur Uniform ohne Weste. Mit **P** kannst du deine Figur drehen und die Ausrüstung ansehen. **E** beendet den Dienst und legt auch die Weste ab.

Jeder Rang der Polizei trägt eine von fünf Uniformen. Unter den Westen tragen die beiden Führungsränge ein Diensthemd anstelle der offenen Jacke. Die Schutzwesten tragen Funkgerät, Körperkamera und Taschen. Aus dem Gerät an der Weste hörst du den [Funk](#funk). Die übrige Ausstattung dient dem Rollenspiel. Sie zeichnet nichts auf und ändert keinen Schaden.

Die Weste bleibt beim erneuten Anmelden und bei Rangwechseln innerhalb der Polizei erhalten. Außerhalb Klints erscheint die bisherige Polizeiuniform. Bei Rückkehr nach Klint ist die gewählte Weste wieder sichtbar.

## Funk

Im Dienst hältst du **Y** gedrückt und sprichst. Auf einer amerikanischen Tastatur ist das die Taste **Z**, links neben dem X. Polizei, Klinik und [Werkstatt](#werkstatt) haben je einen Kanal. Er reicht über beide Inseln und verbindet alle, die dort gerade im Dienst sind. Jobs ohne Dienststelle funken auf einem eigenen Kanal. Wer neben dir steht, hört deinen Funkspruch nicht, genau wie beim Telefonieren.

Mit einer Kugelschutzweste des KCPD kommt der Funk aus dem Gerät rechts auf der Brust. Zu jeder anderen Dienstkleidung gehört ein Headset am linken Ohr. Am Modell ist es noch nicht zu sehen. Während eines Anrufs hörst du beides getrennt: das Telefon rechts, das Headset links. Solange du funkst, hört dich die Person am Telefon nicht.

Beim Loslassen endet der Funkspruch. Nach einem Fensterwechsel oder einem Wechsel des Jobs musst du die Taste neu drücken. Eine noch gehaltene Taste **V** sendet erst nach erneutem Drücken wieder in den Raum. Der [Server](../games/linden/duty/radio.lua) prüft für jedes Paket Dienst und Job.

## Dienstakten auf dem Tablet

Im Dienst liegt auf dem Tablet zusätzlich **Rookfold Files**. Mit der Uniform verschwindet auch die App. An den Rechnern im KCPD, in der Stadtwache und in den Kliniken öffnet **F** dieselben Akten. Polizei und Klinik führen getrennte Akten. Keine Seite kann die der anderen öffnen, auch die eigene Suche verrät nichts davon.

![Personenakte der Polizei in Rookfold Files](dienstakten.png)

| Bereich | Inhalt |
| --- | --- |
| Lage | Aushang, offene Nachrichten, alle im Dienst mit Rufzeichen und Status. Die Polizei fährt als **Linde**, die Klinik als **Lotse**. Wer eine Nachricht übernimmt, steht automatisch auf **Unterwegs**. |
| Einsätze | An der [Hotline](jobs.md#hotline) an- und abmelden und die offenen Nachrichten bearbeiten |
| Personen | Suche nach Name, Nummer oder Merkmal. Die Akte zeigt Merkmale, eine Notiz und alle Einträge, in denen die Person vorkommt. Die Polizei kommt von dort zur Anrufliste. |
| Berichte, Fälle, Fahndungen, Behandlungen | Einträge nach Vorlage mit Beteiligten, Stichworten, Kennzeichen und Verweisen aufeinander. Die Suche liest den ganzen Text. |
| Haft | Wer noch wie lange einsitzt. Die Zeit läuft nach der Uhr weiter, auch wenn die Figur abgemeldet ist. |
| Bußgeld | Der Katalog mit 24 Verstößen. Nachlass senkt nur den Betrag. |
| Register | Alle Fahrzeuge mit Halter, alle Waffen mit Seriennummer. [Mehr dazu](polizeiarbeit.md#register-und-erlaubnisse) |
| Asservate | Was sichergestellt oder am Boden gefunden wurde, mit [Beschriftung](polizeiarbeit.md#spuren-und-asservate) |
| Abschleppen | [Eigene Autos](autos.md#eigenes-auto) im Umkreis von 30 Metern mit Halter und alle Autos auf dem [Abschlepphof](autos.md#abschlepphof) |
| Dienstchat | Die letzten 64 Zeilen der Abteilung, bis der Server neu startet |
| Protokoll | Wer wann was angelegt, geändert oder gelöscht und wessen Anrufliste gelesen hat, welcher Wagen abgeschleppt oder freigegeben wurde |

Fälle, Fahndungen, Haft, Bußgeld, Register, Asservate und Abschleppen gibt es nur bei der Polizei, Behandlungen nur in der Klinik.

Ein Bescheid erscheint auf dem Telefon der Person in **Langford Pay**. Sie [bezahlt ihn dort](wirtschaft.md#geld-und-zahlungen), abgebucht wird nichts von selbst. Offene Beträge stehen in der Akte. Auch die Haft ist eine Absprache: Das Tablet zeigt die Restzeit, Einsperren und Freilassen spielt ihr aus.

Zum **Abschleppen** wählst du einen Grund, der die Gebühr bestimmt, und bei Bedarf **Bis zur Freigabe sperren**. Der Wagen muss stehen und leer sein. **Hookline beauftragen** bringt ihn sofort auf den Hof. Auf der Straße geht das auch im [Polizeimenü](polizeiarbeit.md#abschleppen-und-absperren). Einen gesperrten Wagen gibt die Polizei dort mit **Freigeben** wieder heraus. Beides steht mit Name im Protokoll. Frei fahrbare Stadtwagen, Mietwagen und Dienstwagen schleppt nur das Polizeimenü ab.

Was jemand darf, hängt vom [Rang im Job](jobs.md#rechte) ab. Zum Start gilt:

| Ab Stufe | Zusätzliche Rechte |
| ---: | --- |
| 1 | Alles lesen und schreiben, eigene Einträge ändern, Hotline, bei der Polizei fesseln und durchsuchen |
| 2 | Bescheide ausstellen, vorzeitig entlassen, abschleppen, freigeben und absperren |
| 3 | Fremde Einträge ändern, Aushänge schreiben, bei der Polizei Anruflisten lesen, Führerschein und Waffenschein ändern |
| 4 | Löschen, fremde Bescheide zurücknehmen, vertrauliche Einträge und das Protokoll lesen |
| 5 | Leute einstellen und befördern |

Die Anrufliste zeigt die letzten 64 Anrufe der Figur mit Nummer, Richtung, Dauer und Zeitpunkt. Bei einem Anruf aus einer [Telefonzelle](telefonzellen.md) fehlen Ort und Name. Was gesprochen oder geschrieben wurde, steht dort nicht. Nachrichten und Mails lesen nur die beiden Beteiligten. Bei einem Anruf an eine Hotline steht deren Name statt der Person, die abgehoben hat. Jedes Öffnen kommt mit Name ins Protokoll. Die Person selbst erfährt davon nichts.

Wer einen Bescheid ausgestellt hat, kann ihn zurücknehmen, solange er nicht bezahlt ist. **Vertraulich** verbirgt einen Eintrag vor allen außer der schreibenden Person und Rängen mit dem passenden Recht. Vorlagen und Stichworte in [kinds.lua](../games/linden/records/kinds.lua), Beträge und Zeiten in [offences.lua](../games/linden/records/offences.lua).

Es gibt immer nur einen offenen Entwurf. Er bleibt liegen, bis du ihn speicherst oder verwirfst oder der Dienst endet. Hat inzwischen jemand anderes gespeichert, fragt das Tablet nach, bevor deine Fassung die andere ersetzt.

Akten überdauern einen Neustart nur mit einer [Datenbank](betrieb.md#datenbank). Nach einem [einmaligen Neuanfang](charaktere.md#einmaliger-neuanfang) verschwinden die Einträge, die die alte Figur betreffen, ihre Merkmale und Bescheide. Aus der Liste der Beteiligten fällt sie heraus. Nach einem [Tod](charaktertod.md) bleibt alles erhalten.

Was die Polizei auf der Straße tut, steht unter [Polizeiarbeit](polizeiarbeit.md).

## Werkstatt

Die Mechaniker von **Tiefgang 12** arbeiten in der 23 Pilot Avenue auf Klint. Den Dienst beginnen und beenden sie mit **E** im Büro hinter der Halle. Sie behalten ihre eigene Kleidung, deshalb sieht ihnen niemand den Dienst an. Im Dienst erscheint auf dem Tablet die App [Tiefgang 12](autos.md#umbauten-durch-die-werkstatt), und in Autos öffnet **K** den Umbau. Am Rechner im Büro öffnet **F** die App. Alles endet mit dem Dienst.

Zum Start liest die Werkstatt ab Stufe 4 das ganze [Protokoll](autos.md#protokoll). Alles andere darf jede Stufe. Auch die Werkstatt hat einen eigenen Funkkanal. Dienstakten führt sie nicht.

## Ränge

Mit diesen Rängen startet ein neuer Server. Namen, Reihenfolge, Rechte und Lohn ändert die Serverleitung in der App [Jobs](jobs.md).

| Stufe | Polizei | Klinik | Werkstatt |
| ---: | --- | --- | --- |
| 1 | Anwärter | Pflegeausbildung | Aushilfe |
| 2 | Polizeimeister | Pflegefachkraft | Schrauber |
| 3 | Kommissar | Stationsleitung | Mechaniker |
| 4 | Hauptkommissar | Ärztlicher Dienst | Meister |
| 5 | Wachleitung | Klinikleitung | Werkstattleitung |

[Teamrechte](teamrechte.md) und die Discord-Rolle für die einmalige Charakterzurücksetzung sind davon unabhängig.

Ein anderer Rang im selben Haus ändert eine aktive Uniform sofort. Wer das Haus wechselt oder entlassen wird, trägt wieder Zivil. Beim nächsten Login bleibt der Dienst erhalten, solange der Rang ihn erlaubt.

Die Westenauswahl ist seit [Protokoll 31](../engine/protocol.lua) verfügbar. Rang und Weste teilen sich das vorhandene Zeichen für den Dienst. Spielstände ohne Weste bleiben lesbar.

## Bau und Prüfung

`build/roleplaycity test records` prüft Rechte, Trennung der Abteilungen, Bescheide und Haft auf dem Server. `build/roleplaycity check3d files` bedient alle Seiten im Client und legt Bilder unter `build/akten-*.png` ab.

`python3 scripts/characters/kcpd.py` erzeugt aus den ausgelieferten Figuren und Diensthemden beide Westenbibliotheken und die KCPD-Texturen. Der Bau nutzt NumPy, SciPy und Pillow. `build/roleplaycity test duty` prüft auch die [Klinter Dienstwechsel](../tests/kcpd_duty.lua). `build/roleplaycity check3d kcpd_duty` rendert die Ränge, Westen und Bewegungsproben für beide Körper nach `build/kcpd-duty-*.png`.

Die [Prüfung der Zuteilung](../tests/duty.lua), die [Raumgrenzen](../tests/duty_rooms.lua) und die [zehn Modelle](../tests/duty_graphics.lua) lassen sich getrennt prüfen.
