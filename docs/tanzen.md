# Tanzen

Wer einen Tanz beginnt, ist im Tanzmodus. Die Figur tanzt im Takt der Weltuhr, kann dabei gehen und sich anderen zuwenden. Jeder Wechsel wartet auf den Schlag und bekommt den passenden Übergang von selbst.

Ein Tanz beginnt über **J → Tanzen**, eine fertige Folge über **J → Choreografie**. Zu Fuß steigst du mit **Umschalttaste + G** bei der nächsten tanzenden Person in deinem Blickfeld ein.

![Tanzleiste beim Tanz zu zweit](tanzen.png)

## Tasten beim Tanzen

Die Leiste am unteren Rand zeigt den laufenden Tanz, den nächsten und die Tänze des offenen Stils. Die Tasten gelten nur, solange die Figur tanzt.

| Taste | Gamepad | Wirkung |
| --- | --- | --- |
| **W A S D** | Linker Stick | Tanzend gehen, etwa einen halben Meter pro Schlag |
| **1** bis **7** | | Tanz der offenen Seite, auch mitten im laufenden. Stile mit mehr als sieben Tänzen haben mehrere Seiten. |
| **8**, **9** | Steuerkreuz links, rechts | Vorheriger oder nächster Tanz |
| **Q**, mit Umschalttaste zurück | Steuerkreuz hoch | Anderer Stil |
| **Leertaste**, mit Umschalttaste der zweite | **A** | Akzent: Drehung, Klatschen oder Sprung, je nach Stil |
| **F** | **B** | Die Person in Blickrichtung antanzen und ihr zugewandt bleiben, noch einmal löst die Verbindung |
| **G** | Linken Stick drücken | Dieselben Schritte wie eine andere Person tanzen, noch einmal tanzt du wieder selbst |
| **Eingabe** | Steuerkreuz runter | Choreografie beginnen oder fertigstellen |
| **Rücktaste** | | Letzten Schritt der Choreografie zurücknehmen |
| **X** | Rechten Stick drücken | Aufhören |

Joggen und Rennen beenden den Tanz ebenfalls, genauso jede Aktion, die Hände oder Platz braucht. Die Pfeiltasten und die Maus drehen weiterhin die Kamera.

Essen, Trinken und Rauchen laufen beim Tanzen weiter, wenn du vorher damit begonnen hast. Das erste **X** bricht dann die Mahlzeit ab, das zweite den Tanz. Wer beim Tanzen ins Inventar greift, hört auf zu tanzen. An der Stange sind beide Hände belegt. Hinter dem Pausenmenü und im Fotomodus tanzt die Figur weiter, die Tanztasten ruhen so lange.

## Zu zweit und in der Gruppe

Antanzen reicht neun Meter weit. Die Figur geht im Takt auf die andere Person zu und bleibt kurz vor ihr stehen. Danach führen die Gehtasten um sie herum, der Blick bleibt bei ihr. Die andere Person muss nicht tanzen und wird weder bewegt noch gedreht. Sie sieht, dass jemand auf sie zutanzt, und entscheidet selbst.

Beim Mittanzen übernimmt die Figur jeden Tanz, jeden Akzent und jede Choreografie der anderen Person auf demselben Schlag. Wer einer mittanzenden Person folgt, folgt damit der ersten in der Reihe. So tanzt eine ganze Gruppe dieselbe Choreografie. Ein eigener Tanz beendet das Mittanzen.

Verlässt die andere Person das Stockwerk, entfernt sich zu weit oder hört auf, tanzt die Figur allein weiter.

## Choreografien

**Eingabe** öffnet beim Tanzen eine leere Folge. Jeder gewählte Tanz wird ein Schritt und läuft sofort zur Probe. Derselbe Tanz noch einmal verlängert den Schritt um einen Durchlauf. **Eingabe** schließt die Folge ab, speichert sie und tanzt sie in Schleife. Läuft gerade eine eigene Choreografie, öffnet **Eingabe** sie zum Ändern. Ohne Schritte abgeschlossen wird sie gelöscht.

Eine Choreografie fasst 16 Schritte mit je bis zu acht Durchläufen. Sieben eigene liegen auf dem Gerät und stehen unter **J → Choreografie → Eigene**. Sechs Vorlagen sind dabei. Übergänge zählen nicht als Schritt, sie kommen von selbst dazu.

## Wie ein Wechsel abläuft

Jeder Tanz hat eine Form. Tänze derselben Form folgen direkt aufeinander. Zwischen zwei Formen sucht [Forms](../games/linden/dancing/forms.lua) die kürzeste Kette von Übergängen.

| Form | Haltung | Beispiele |
| --- | --- | --- |
| `open` | Aufrecht, Arme frei. Vorgabe. | Wechselschritt, Kopfnicken |
| `low` | Tief in den Knien | Two-Step, Hüftschwung |
| `high` | Beide Arme oben | Hände in der Luft |
| `hold` | Tanzhaltung | Walzer, Discofox |
| `pole` | An der Stange | Poledance |

| ID | Übergang | Von | Nach | Schläge |
| --- | --- | --- | --- | --- |
| 41 | Drehung | jeder | dieselbe | 4 |
| 42 | Klatschen | jeder | dieselbe | 4 |
| 43 | Sprung | jeder | dieselbe | 4 |
| 44 | Runter | `open` | `low` | 2 |
| 45 | Hoch | `low` | `open` | 2 |
| 46 | Arme hoch | `open` | `high` | 2 |
| 47 | Arme runter | `high` | `open` | 2 |
| 48 | Auffordern | `open` | `hold` | 4 |
| 49 | Lösen | `hold` | `open` | 2 |

Vom Two-Step in den Walzer tanzt die Figur also Two-Step, Hoch, Auffordern, Walzer. Der laufende Tanz endet an seinem nächsten Einsatz `cue`, meist nach einem Takt. Wird vorher etwas anderes gewählt, gilt die letzte Wahl. Akzente führen in die Form zurück, aus der sie kommen.

Jeder Stil nennt in `range`, wie schnell und wie langsam seine Tänze laufen dürfen. Beim Wechsel bleibt das bisherige Tempo, solange es in diesen Bereich passt.

An der Stange gelten eigene Regeln. Poledance beginnt auf dem nächsten Schlag, ohne Übergang, und die Figur bleibt an ihrem [Platz](emotes.md#an-der-stange). Gehen, Akzente, Partner und Choreografien gibt es dort nicht.

## Einen Tanz hinzufügen

Ein Tanz ist ein Eintrag in der Datei seines Stils unter [dances/](../games/linden/character/animation/dances/). Menü, Tanzleiste, Gehen, Mittanzen, Übergänge und Choreografien kommen ohne weiteren Code dazu.

```lua
local sway = Routine.new{
    id = 134, form = "low", label = "Wiegen", note = "Was man im Menü dazu liest.",
    beats = 8, cue = 4,
    steps = {{0, 0.16, 0, turn = 0.2}},
    arms = {{0, Arms.low}, {4, Arms.side}},
    move = function(p, beat)
        p.transfer, p.dip = 0.8 * Rhythm.rock(beat, 8, 0.3), 0.05
    end,
}
```

| Feld | Bedeutung |
| --- | --- |
| `id` | Die nächste freie Zahl, zurzeit 134, ohne Lücke, höchstens 4095. Eine vergebene ID ändert sich nie. |
| `beats` | Länge der Schleife |
| `form` | Form aus der Tabelle oben. Sie muss zur Haltung passen, sonst reißt der Übergang. |
| `cue` | Nach so vielen Schlägen darf ein anderer Tanz übernehmen. Vorgabe: 4, im Dreiertakt 3, sonst 2. |
| `steps`, `arms`, `move` | Füße, Hände und Körper, siehe [Routine](../games/linden/character/animation/dances/routine.lua) |

Die Stildatei endet mit `return {label = …, tempo = 104, range = {84, 140}, accents = {42, 41}, …}`. `accents` nennt die beiden Akzente der Leertaste. Die Seite **Tanzen** blättert, sobald ein Stil mehr als sieben Tänze hat oder mehr als neun Stile da sind. Ein Stil hat drei bis neun Tänze.

## Einen Übergang hinzufügen

Übergänge stehen in [links.lua](../games/linden/character/animation/dances/links.lua). Mit `from` und `to` spielt eine Bewegung einmal statt in Schleife.

```lua
Routine.new{id = 135, from = "low", to = "high", label = "Aufspringen", beats = 2, …}
```

`from = "any", to = "any"` ergibt einen Akzent. Eine neue Form entsteht, sobald ein Übergang hinein- und einer hinausführt. Die Suche nimmt sie sofort auf. Eine direkte Verbindung ersetzt den Umweg über `open`.

`carry = {out = 0.15, turn = 0.25}` ersetzt `steps` bei einem Tanz auf der Stelle. [Carry](../games/linden/character/animation/dances/carry.lua) leitet die Füße aus `p.transfer` ab: Die Hüfte kommt ganz über dem Standbein an, erst dann löst sich der freie Fuß. Rumpf und Kopf folgen der Hüfte etwas später.

`p.chest` dreht die Schultern, `p.arch` hebt das Brustbein. `p.lean` mit umgekehrtem Vorzeichen zu `p.transfer` hält die Schultern gegen die Hüfte.

`axis = 1` in einem Schritt stellt den Ballen unter die Körperachse. Dann darf `p.spin` die ganze Figur darauf drehen.

## Aus anderem Code tanzen lassen

[Dancing](../games/linden/dancing/init.lua) steuert auf dem Server jede Figur, auch ohne Eingaben eines Clients. `player.dance` ist gesetzt, solange sie tanzt.

| Aufruf | Wirkung |
| --- | --- |
| `Dancing.start(player, id, clock, players)` | Tanz beginnen oder auf den Schlag wechseln |
| `Dancing.accent(player, id)` | Ein Akzent, ohne ID der erste des Stils |
| `Dancing.perform(player, Choreo.read("20x2.22x1"), clock, players)` | Choreografie tanzen |
| `Dancing.approach(player, other)` | Antanzen, ohne `other` lösen |
| `Dancing.join(player, other, clock)`, `Dancing.leave(player)` | Mittanzen und wieder selbst tanzen |
| `Dancing.stop(player)` | Aufhören |

Die Aufrufe liefern `false`, wenn es gerade nicht geht. Eine Choreografie ist Text aus ID und Durchläufen, `20x2.22x1` heißt zweimal Two-Step und einmal Rocking. Neue Vorlagen stehen als solche Zeile in [Choreo](../games/linden/dancing/choreo.lua).

Ein Client schickt `emote:20` für einen Tanz und für alles andere `dance:stop`, `dance:accent[:41]`, `dance:perform:20x2.22x1`, `dance:with[:7]`, `dance:apart`, `dance:join[:7]` oder `dance:own`. Der Server prüft Form, Länge, Abstand und Stockwerk.

## Aufbau

| Datei | Aufgabe |
| --- | --- |
| [score.lua](../games/linden/dancing/score.lua) | Zeitleiste eines Tanzes: laufender Schritt, Wunsch, Übergänge, Choreografie |
| [forms.lua](../games/linden/dancing/forms.lua) | Kürzester Weg zwischen zwei Formen |
| [travel.lua](../games/linden/dancing/travel.lua) | Gehen im Takt, Drehen und Antanzen |
| [nearby.lua](../games/linden/dancing/nearby.lua) | Wer gemeint ist, auf Server und Client gleich |
| [stage.lua](../games/linden/dancing/stage.lua), [control.lua](../games/linden/dancing/control.lua), [bar.lua](../games/linden/dancing/bar.lua) | Zustand, Tasten und Leiste im Client |
| [store.lua](../games/linden/dancing/store.lua) | Eigene Choreografien auf dem Gerät |
| [choreos.lua](../games/linden/gestures/choreos.lua) | Menüseite **Choreografie** |

Seit Protokoll 50 reisen ID und Tempo des Tanzes am [Ende des Zustands](../games/linden/dancing/codec.lua). Andere Clients zeigen Tanz, Übergang und Tempo aus diesem Zustand. Partner, nächster Schritt und Choreografie erfährt nur, wer selbst tanzt.

## Prüfen

- `test dancing` prüft Wechsel, Übergänge, Choreografien, Gehen, Antanzen, Mittanzen, Anfragen und die Tasten, auch neben Essen, Pausenmenü und Fotomodus.
- `test dancing_network` lässt zwei Clients über eine echte Verbindung antanzen, mittanzen und auf den Schlag wechseln.
- `test dances` misst jeden Tanz und jeden Übergang auf beiden Skeletten: Füße, Gleichgewicht, Hände, Sprünge, das Tempo an beiden Enden von `range` und das Gehen.
- `check3d dances 41` zeichnet einen Übergang zwischen zwei Tänzen nach `build/dances/`.
- `check3d dancing` zeichnet Tanzleiste, Paar, Choreografie und Menü nach `build/dancing/`, `check3d dancing ruby` die Plätze in den Ruby Rooms.
- `check3d tanz-kosten` misst 30 Tanzende am Client gegen 30 Stehende.
