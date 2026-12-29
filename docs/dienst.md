# Dienstkleidung

Mit **K** wechselst du in der Umkleide deiner Fraktion zwischen Uniform und deinem letzten privaten Outfit. Der Spielserver prüft Position, Etage, Zugehörigkeit und Rang. Der Wechsel ist nur im Stehen und mit freien Händen möglich. Die Geschäfte führen keine Uniformen. Während des Diensts zeigt **I** das private Outfit als Liste, die Vorschau zeigt die Uniform.

- In der **Stadtwache** geht es am Haupteingang links über den Treppenabsatz in den ersten Stock zur Umkleide mit 15 Spinden und zwei Bänken.
- In **Ironhook Field** führt der Eingang **Staff Only** am Polizeischalter zum **Locker Room**. Eingereiste Figuren mit Polizeizuweisung können dort auch in Zivil hinein. Der Zugang zur Waffenkammer setzt den aktiven Dienst oder die Teamrolle voraus. Die Schränke sind Kulisse.
- Im **Krankenhaus** biegst du vor dem Empfang rechts in den Ostflügel ab. Links hinter dem Pflanzkübel liegt Raum **05 Umkleide** mit drei Spinden und Spiegel.

## Ränge auf Lindenholm

| Stufe | Polizei | Klinik |
| ---: | --- | --- |
| 1 | Anwärter | Pflegeausbildung |
| 2 | Polizeimeister | Pflegefachkraft |
| 3 | Kommissar | Stationsleitung |
| 4 | Hauptkommissar | Ärztlicher Dienst |
| 5 | Wachleitung | Klinikleitung |

Die fünf Stufen pro Haus sind eine Spielregel. Die Zuteilung gewährt Kleidung und Rangabzeichen. [Teamrechte](teamrechte.md) und die Discord-Rolle für die einmalige Charakterzurücksetzung sind davon unabhängig.

## Fraktionsliste verwalten

Der Server liest `RPC_ROSTER` oder ohne diese Variable `fraktionen.txt` im Verzeichnis `RPC_PROFILES`. Auf dem Spielserver ist das `/var/lib/roleplaycity-game/fraktionen.txt`. Die Datei liegt außerhalb des veröffentlichten Weltpakets. Die mitgelieferten Voreinstellungen vergeben keine Ränge.

Pro Zeile stehen eine stabile Spielkennung, der Schlüssel der Fraktion und eine Stufe. Die Kennung ist das vom Gateway zugewiesene Pseudonym, das auch im Fenstertitel erscheint. Die Zahl nach der Kennung bezeichnet die Figur auf diesem Konto. Vor der einmaligen Zurücksetzung gilt `:0`, danach `:1`.

```text
# Beispiel für zwei verschiedene Konten
BEISPIEL:0 polizei 2
MUSTER:1 klinik 3
```

Speichere die vollständige neue Liste mit einem atomaren Dateiaustausch und erhalte die Leserechte des Spielservers. Ein ungültiges Format oder ein doppelter Eintrag sperrt die gesamte Zuordnung. Der Server prüft sie alle fünf Sekunden und vor dem Umziehen. Ein höherer oder niedrigerer Rang ändert eine aktive Uniform. Bei Fraktionswechsel, fehlender Datei oder gestrichener Zuteilung kehrt die Figur zur Zivilkleidung zurück. Beim nächsten Login bleibt der Dienststatus erhalten, sofern die Berechtigung noch besteht.

Die [Prüfung der Zuteilung](../tests/duty.lua), die [Raumgrenzen](../tests/duty_rooms.lua) und die [zehn Modelle](../tests/duty_graphics.lua) lassen sich getrennt prüfen.
