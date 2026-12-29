# Ein Nachmittag auf Lindenholm

Startet zwei Figuren am Lindenkai. In einem Fenster spielt ihr die Inhaberin eines neuen Lieferdienstes, im anderen ihren ersten Mitarbeiter. Die Fenster wechseln den Fokus per Mausklick. Haltet die Geräte geschlossen, bis ihr eine App braucht.

## Lokal starten

Öffne im entpackten Testpaket für Apple Silicon **Spielen.command**. Das startet einen Server auf diesem Mac und beide Clients. Beim ersten Mal bekommt jede Figur einen eigenen Namen und ein Aussehen. Zum Beenden beide Fenster schließen.

Im [Quellprojekt](../README.md#aus-dem-quellcode-starten) geht das nach dem Bauen mit demselben getrennten Spielstand.

```sh
RPC_PROFILES="$HOME/.roleplaycity/linden/inselleben" ./build/roleplaycity play --port 39865
```

Unter Windows in PowerShell mit dem Release-Build starten.

```powershell
$env:RPC_PROFILES = "$env:LOCALAPPDATA\.roleplaycity\linden\inselleben"
.\build\Release\roleplaycity.exe play --port 39865
```

## Am Café

1. Stellt euch in Sichtweite etwa einen Meter auseinander. Wählt **P → Kontakte → Nummer anbieten**. Die andere Figur nimmt auf ihrem Smartphone an. Legt unter **Nachrichten → Gruppen → + Neue Gruppe** die Gruppe „Hafenpost“ an und ladet den neuen Kontakt ein. Erst nach Annahme sieht er neue Beiträge.
2. Schließt die Geräte mit **Esc**. Wählt **J → Z → Händedruck**. Achtet auf die Richtung oder den Kontaktnamen. Die zweite Person hat zwölf Sekunden zum Annehmen mit **Eingabe**. **Esc** oder Weggehen bricht die [gemeinsame Geste](emotes.md#zu-zweit) ab.
3. Unter **T → Firmen → Betrieb** gründet die erste Figur „Hafenpost“. Zahlt 25 € in die Firma ein. Bietet dem Kontakt über **Team** einen Vertrag für den Lieferdienst für 1,50 € pro Auftrag an. Die zweite Figur prüft und unterschreibt im Auftragsbuch. Die [Firmenanleitung](unternehmen.md) führt bis zur ersten bezahlten Lieferung.
4. Übergebt eine Wasserflasche über **I → B → Taschen → Hosentaschen → Übergeben**. Beide Figuren müssen stillstehen. Erst beim Handkontakt wechselt die Flasche die Tasche. Eine private Übergabe ist unabhängig von einem Firmenauftrag.

![Zwei Figuren beim Händedruck vor dem Café Linde](inselleben.png)

## Im selben Auto

Am Geländer steht der petrolfarbene **LH-01**. Stellt euch links und rechts an die vorderen Türen und drückt jeweils **E**. **C** zeigt den Blick vom eigenen Platz. **F** öffnet das Seitenfenster, **Q** wechselt im Stand auf einen freien Platz und **1** ans freie Steuer. Der [Inselbus](autos.md) hat Platz für 18 Fahrgäste und eine Person am Steuer.

Mit **V** sprecht ihr im aktiven Fenster. Eine dritte Person draußen hört, wie sich die Stimme beim Öffnen des Fensters verändert. Während eines [angenommenen Telefonats](geraete.md) geht die eigene Stimme nur an den anderen Anschluss.

![Vier unterschiedliche Figuren fahren im LH-01 am Atelier vorbei](mitfahrt.png)

## Im Möwenhof

Steigt im Stand aus. Wählt zum schnellen Anreisen in beiden Fenstern **T → Wohnen → Anreisen**. Vergleicht am Aushang die Grundrisse. **Backbord** kostet 465 € für 30 echte Tage oder einmalig 4.650 €. Die erste Figur schließt den Vertrag ab.

Geht zur Wohnung vorn links. Die zweite Figur klingelt mit **E** und wartet im Flur. Die erste lässt sie einmalig ein oder vergibt unter **Schlüssel** einen dauerhaften Zugang. Probiert in der Wohnung **Einrichten** aus. Die zusätzlichen Sitzmöbel lassen sich benutzen. [Alle vier Wohnungen und die Rückgabe](moewenhof.md)

![Tablet mit Grundriss und den beiden Vertragsarten im Möwenhof](wohnung.png)

Öffnet **P → Inselgram → Kamera**. Richtet den Ausschnitt mit den Pfeiltasten aus und drückt **Eingabe**. Die Aufnahme bleibt im privaten [Album](inselgram.md), bis ihr sie über **Beitrag erstellen** veröffentlicht. Die andere Figur kann sie im Feed ansehen, kommentieren und mit einem Herz markieren.

## Wiederkommen

Schließt das zweite Fenster und sendet dem abgemeldeten Kontakt eine SMS. Schließt auch das erste Fenster und startet die Runde erneut. Prüft den [Nachrichtenverlauf](smartphone.md), den Schlüssel, den zusätzlichen Stuhl, den Inhalt der Taschen und das Firmenkonto.

Der Server speichert die Welt und beide Figuren im Ordner aus `RPC_PROFILES`. Der normale lokale Aufruf ohne diese Variable verwendet einen anderen Ordner. Das private Album liegt separat unter `profile-album-*.txt` im lokalen SDL-Profilordner von RoleplayCity. Anrufe, laufende Einladungen zu Gesten und offene Firmenangebote enden beim Trennen. Die Regeln für einen [Charakterwechsel](charaktere.md#einmaliger-neuanfang) unterscheiden sich vom bloßen Abmelden.

## Automatischer Test ohne Mikrofon

```sh
./build/roleplaycity test life
./build/roleplaycity-server test life
```

Der [gemeinsame Test](../tests/life/init.lua) startet drei Netzwerkclients mit jeweils eigener Welt. Er versetzt sie zwischen den Schauplätzen, fährt ein kurzes Stück und sendet synthetische Opus-Pakete. Er prüft eine private Übergabe, Sprache bei geöffnetem und geschlossenem Fenster, ein Telefonat, Miete, Anstellung, ein Testbild, Offline-Nachrichten sowie den Neustart mit vertauschten Plätzen und den anschließenden Figurenwechsel. Er verwendet ein temporäres Verzeichnis. Die Grafiktests für Kamera und Geräte laufen separat mit `check3d viewfinder` und `check3d photos`.
