# Rollenmode 04 · Von der Werft zum Maskenball

Öffne beim [Schneider](kleidung.md#beim-schneider) mit **E** das Zeichenbrett und mit **G** die Rollenlooks.
Mit **Q/E** kommst du zur Gruppe **Herren**. Dort kannst du zwölf Outfits an
deiner Figur ausprobieren. **R** stellt deinen vorherigen Entwurf wieder her.
**Auswählen** bringt dich zum Kombinieren ans Zeichenbrett zurück. Erst mit
**Beauftragen** bezahlst du die Teile und legst sie in deinen Schrank.

![Zwölf Rollenlooks für die Herrenmode in Lindenholm](herrenmode.png)

Alle 200 Modelle gibt es für beide Körperformen. Frisur, Bart, Körpermaße,
Tätowierungen und die eigene Unterwäsche bleiben beim Wechsel eines Rollenlooks
erhalten. Die Arbeitskleidung verleiht keine Dienstrechte. Die Schnorchelmaske
ist ein Accessoire. Zum Tauchen brauchst du weiterhin die Ausrüstung im Spiel.

## Zwölf Einstiege ins Rollenspiel

| Look | Eine Szene zum Anspielen |
| --- | --- |
| Reederei | Zwei Kapitäne haben denselben Liegeplatz gebucht. Am Kai wartet schon die nächste Schicht. |
| Chauffeur | Vor der Ankunftshalle melden sich zwei Gäste mit demselben Namen. Nur einer erkennt das Auto. |
| Nachtbar | Nach Feierabend steht ein Koffer unter dem Tresen. Der Gast vom letzten Tisch will ihn ungeöffnet zurück. |
| Maskenball | Unter der Garderobenmarke deines Gasts hängen zwei identische Mäntel. In einem klingelt ein Telefon. |
| Werftschweißer | Ein alter Kutter soll zum letzten Mal auslaufen. Wer aus der früheren Mannschaft hilft mit? |
| Hafenlotse | Nebel zieht auf. Ausgerechnet heute hat jemand die Nachtfahrt einer Hochzeitsgesellschaft versprochen. |
| Kranwerkstatt | Der neue Haken aus der Werkstatt passt an einen Kran, der seit Jahren abgebaut ist. |
| Flugkurier | Die Adresse auf dem Päckchen gehört zu einem Zimmer im Küstenmotel. Die Rezeption kennt den Namen noch. |
| Kellerkonzert | Der Strom ist weg. Die Band will den letzten Song auf dem Bürgersteig spielen, die Nachbarn haben andere Pläne. |
| Plattenteller | Dein Gast hat eine weiße Platte ohne Etikett mitgebracht. Im Publikum erkennt jemand die Handschrift auf der Hülle. |
| Skatecoach | Ein Anfänger hat die Wette seines Lebens abgeschlossen. Bis zum Sonnenuntergang bleibt Zeit für einen einzigen Trick. |
| Schnorchelkurs | Am Strand taucht eine alte Garderobenmarke auf. Die Nummer stimmt mit der vom Maskenball überein. |

Die Szenen sind Spielideen. Ihr entscheidet selbst, wer einsteigt und wie es weitergeht.

## Die 200 Modelle

| Kollektion | Inhalt | Modelle |
| --- | --- | ---: |
| [Hansekontor](herrenkontor.md) | 30 Oberteile und 6 Unterhemden | 36 |
| [Nordsteg](herrennordsteg.md) | 26 Jacken und Mäntel, 24 davon mit Verschluss | 26 |
| [Sielkante](herrensielkante.md) | 26 Hosen, 6 Shorts und 8 Badehosen | 40 |
| [Docklauf](herrendocklauf.md) | 28 Paar Schuhe | 28 |
| [Backbord](herrenbackbord.md) | 10 Einteiler, 8 Unterhosen und 8 Strumpfmodelle | 26 |
| [Kaizeug](herrenkaizeug.md) | 12 Kopfbedeckungen, 6 Masken, 6 Handschuhmodelle und 2 Gürtel | 26 |
| [Salzgold](herrensalzgold.md) | 6 Brillen sowie je 4 Modelle für Hals, Handgelenk und Finger | 18 |
| **Gesamt** | Farbe, Muster, Körperform und Tragehand zählen jeweils zum selben Modell. | **200** |

In den verlinkten Katalogen stehen die Entwurfsvorbilder und die Marken für
Ladenfronten und Plakate. Die [zwölf Kombinationen](../games/linden/editor/roles/herren.lua)
lassen sich auch Teil für Teil zusammenstellen. **V** öffnet und schließt
eine passende Jacke. Rissprobe und Ehrenloge sind offen geschnitten.

## Beim Prüfen

- `roleplaycity test herren` geht auf beiden Körpermodellen über die Auswahl
  im Laden, den Besitzwechsel und das gespeicherte Profil zurück zur privaten
  Garderobe. Jedes der 200 Modelle muss dort wieder auswählbar sein.
- `roleplaycity check3d roles` fotografiert die vier Kollektionen und beide
  Fensterbreiten. Die Blätter `herrenmode`, `herrenlauf` und `herrensitz`
  unter `build` zeigen die neuen Kombinationen im Stand, im Lauf und im Sitzen.
- Ab [Protokoll 30](../engine/protocol.lua) verstehen beide Seiten auch die
  zweite Gruppe der Jackencodes ab 129. Die bisher gespeicherten Kennungen und
  Besitzstände behalten ihre Bedeutung. Die [Kodierung](../games/linden/character/details.lua)
  findet innerhalb der bisherigen Paketgröße Platz.
