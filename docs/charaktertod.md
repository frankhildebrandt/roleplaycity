# Wenn eine Figur stirbt

In Lindenholm stirbt niemand aus Versehen. Kämpfe, Überfälle, Hunger und Überdosen enden in [Bewusstlosigkeit](erste-hilfe.md#bewusstlos). Endgültig stirbt eine Figur nur auf zwei Wegen: weil ihr eigener Spieler es so will, oder unter dem Permadeath-Flag der Projektleitung.

## Die eigene Figur sterben lassen

Liegt deine Figur bewusstlos am Boden, steht unter der Zeit **Figur sterben lassen**.

1. Drücke **X**, am Gamepad **Y**. Das Spiel fragt nach.
2. Wähle mit den Pfeilen oder der Maus **Figur sterben lassen** und bestätige mit **Enter**. Vorgewählt ist **Weiterleben**.

**Esc** oder **Weiterleben** bricht ab. Dann ändert sich nichts, auch die Zeit läuft normal weiter. Nur du siehst diese Auswahl. Niemand kann sie für dich treffen oder dich im Spiel dazu auffordern.

## Das Permadeath-Flag

Die Projektleitung kann eine Figur freigeben, zum Beispiel für eine Geschichte, auf die ihr euch geeinigt habt. Du erfährst es sofort und bei jeder Anmeldung. Im [Pausenmenü](pausenmenue.md) steht dann **Permadeath-Flag: Gesetzt**.

Mit Flag stirbt die Figur nach einer schweren Verletzung, wenn beides zutrifft:

- Als sie umfiel, war jemand von der Klinik im Dienst und bei Bewusstsein.
- Zehn Minuten lang hat niemand sie wiederbelebt oder in der Klinik versorgt. Hat eine Wiederbelebung durch Klinik oder Polizei rechtzeitig begonnen, darf sie zu Ende gehen.

Auf dem Bildschirm steht, wie viel Zeit bleibt. Selbst aufstehen geht in diesem Fall nicht. Ausloggen hält die Zeit an, ändert aber nichts. Ohne Klinik im Dienst wachst du wie immer nach zwei Minuten auf. Hunger, Durst und Überdosis enden auch mit Flag nie tödlich.

Nimmt die Projektleitung das Flag zurück, gelten sofort wieder die normalen Regeln, auch für eine Figur, die gerade am Boden liegt. Ein Flag, das erst kommt, während sie schon liegt, zählt ab der nächsten Bewusstlosigkeit.

## Was bleibt und wie es weitergeht

- **Akten:** In den [Dienstakten](dienst.md#dienstakten-auf-dem-tablet) steht die Figur als verstorben. Einträge, Bescheide, Spuren, Asservate und Waffennummern bleiben erhalten.
- **Der Körper** bleibt in seiner Kleidung liegen, solange du nicht weitergehst. Die Klinik kann ihn auf die Trage legen, die Polizei ihn durchsuchen. Steht die Trage danach zehn Minuten lang herum, liegt er wieder daneben.
- **Eigentum:** Geld und Sachen bleiben bei der toten Figur. Ihre Autos lassen sich nicht mehr öffnen oder abholen, verliehene und geliehene Schlüssel gelten nicht mehr. Ihre Jobs ist sie los, und noch nicht ausgezahlter [Lohn](jobs.md#gehalt) verfällt. Was das für einen Betrieb heißt, steht unter [Betriebe führen](betriebe.md#wenn-eine-figur-stirbt).
- **Wohnung, Garage und Container:** Alle ihre [Mietverträge](klint-wohnen.md#wohnung-mieten) enden sofort. Alles fällt an die Stadt zurück, und kein Schlüssel passt mehr. Ein Auto in einer gemieteten [Garage](lager.md#garage) stellt Berth auf seinen nächsten Parkplatz, es gehört weiter der toten Figur. Die Sachen in den Schränken und Regalen bekommt niemand, auch nicht am Schalter der City Hall.
- **Deine nächste Figur** legst du mit **Neue Figur anlegen** gleich im Spiel an. Sie beginnt am Flughafen mit eigener Nummer, leerem Telefon und dem normalen Startgeld. Sie erbt nichts.

Der [einmalige Neuanfang](charaktere.md#einmaliger-neuanfang) über die Discord-Rolle ist etwas anderes: Er nimmt Geld und Autos mit und löscht die alte Figur. Eine neue Figur nach einem Tod braucht ihn nicht und verbraucht ihn nicht.

## Für die Projektleitung

Der Reiter **Figuren** im [Adminmenü](admin.md) (**F5**) ist nur für die Rolle `leadership` da.

1. Tippe einen Namen, eine Nummer oder ein Konto ein. Figuren mit Flag stehen oben. **Enter** öffnet die ausgewählte.
2. Schreib eine Begründung mit höchstens 160 Zeichen.
3. Drücke **Flag setzen** oder **Flag entfernen** und bestätige ein zweites Mal.

Das geht auch, wenn die Person nicht online ist. Sie erfährt dann bei der nächsten Anmeldung vom Flag, aber nicht, wer es gesetzt hat und warum. Name, Zeit und Begründung stehen im **Protokoll**, ebenso jeder Todesfall. Nach dem Tod lässt sich nichts mehr zurücknehmen. Ein Flag gilt für genau eine Figur, nicht für ihre Nachfolgerin. Auch ein [einmaliger Neuanfang](charaktere.md#einmaliger-neuanfang) beendet es, das Protokoll vermerkt ihn als Grund.

Setz ein Flag nur mit Einverständnis oder wenn es die Regeln des Projekts vorsehen.

## Für den Betrieb

- Flags und Todesfälle stehen in der Tabelle `fates` der [Datenbank](betrieb.md#datenbank). Ohne Datenbank vergisst der Server die Flags beim Neustart, und niemand stirbt mehr daran.
- Der Tod gilt, sobald er im Profil steht. Schlägt das Schreiben fehl, lebt die Figur. Unter dem Flag versucht der Server es jede Sekunde erneut, bei der eigenen Entscheidung fragt das Spiel noch einmal. Bricht der Server direkt nach dem Tod ab, holt er den Rest beim nächsten Start oder bei der nächsten Anmeldung nach.
- Das Profil der toten Figur bleibt neben dem neuen liegen, mit dem Zusatz `.dead-` und dem Zeitpunkt des Todes. Dasselbe gilt für ihre Tattoos mit `.ink.dead-` und für die Datei mit ihren Schränken.
- Ein Profil mit Verletzungen oder einer Nachfolgefigur hat am Ende Zeilen mit `@`. Ein älterer Server lehnt es ab, statt es zu überschreiben. Betroffene können sich dort erst wieder anmelden, wenn der neue Server läuft.

## Für die Entwicklung

- [fate/service.lua](../games/linden/fate/service.lua) entscheidet über den Tod und regelt, was danach geschieht. [office.lua](../games/linden/fate/office.lua) beantwortet die Projektleitung, [register.lua](../games/linden/fate/register.lua) führt das Protokoll.
- [succession.lua](../games/linden/character/succession.lua) lässt auf eine Figur die nächste folgen. `Succession.follow(player, former)` macht aus einer frisch angelegten Figur die Nachfolgerin, ohne dass sie etwas erbt. Ob jemand ohne neue Anmeldung wechselt oder erst beim nächsten Beitritt, läuft über dieselbe Funktion. Voraussetzung ist `player.dead` an der bisherigen Figur. Für einen anderen Abschied ergänzt du seine Ursache in `Succession.causes`.
- [lineage.lua](../games/linden/character/lineage.lua) zählt die Figuren eines Kontos. Der Schlüssel `Konto:Nummer` gehört für immer zu einer Figur. Bilde ihn nur mit `Lineage.figure`.
- `player.dead` steht an einer toten Figur. Ihre Bewusstlosigkeit endet nie. Wer `economy.rest` ändert, muss vorher danach fragen.

`roleplaycity-server test fate` prüft beide Wege, Rettung, Ausloggen, Neustart, Nachlass und die Rechte. `roleplaycity test fate` ergänzt Dialog und Adminmenü. `roleplaycity-server test database` wiederholt den Ablauf über Neustarts mit PostgreSQL, wenn `RPC_TEST_DATABASE` gesetzt ist.
