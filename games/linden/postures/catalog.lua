-- Ways of sitting and lying one can change to without getting up. The number travels in the last symbol of the
-- posture, next to the three saved preferences 1 to 3. Seats own 4 to 31, beds 32 to 63.
--   support   what carries the pose, "seat" or "bed"
--   needs     what the furniture has to offer, see support.lua
--   instead   the pose to take where that is missing, or nil for the plain one
--   clash     the devices by number that the hands cannot hold in this pose, which shows the other one meanwhile. "goods"
--             stands for anything else in a hand
--   feet      way from the seat to the feet in metres, if they do not stand below the knees
--   height    top of the head in metres above the floor, if it differs from the plain pose
local Catalog = {
    [4] = {label = "Zurückgelehnt", note = "Beine ausgestreckt", support = "seat", needs = {"back", "far"}, instead = 7,
            feet = 0.66, height = 1.30},
    [5] = {label = "Vorgebeugt", note = "Unterarme auf den Knien", support = "seat", needs = {"front"}, instead = 13,
            height = 1.20},
    [6] = {label = "Breitbeinig", note = "Hände auf den Oberschenkeln", support = "seat", needs = {"trousers"}, instead = 7},
    [7] = {label = "Knöchel überkreuzt", note = "Füße unter den Knien", support = "seat", needs = {}},
    [8] = {label = "Fuß auf dem Knie", note = "Knöchel über dem anderen Knie", support = "seat", needs = {"front", "trousers"}, instead = 7},
    [9] = {label = "Beine zur Seite", note = "Knie schräg geneigt", support = "seat", needs = {"front"}, instead = 7},
    [10] = {label = "Arm über der Lehne", note = "Schultern geöffnet", support = "seat", needs = {"rail"}, instead = 4},
    [11] = {label = "Schneidersitz", note = "Beide Beine auf dem Polster", support = "seat", needs = {"deep", "wide", "trousers"}, instead = 7,
            feet = 0},
    [12] = {label = "Knie angezogen", note = "Arme um die Schienbeine", support = "seat", needs = {"long", "trousers"}, instead = 11,
            clash = {goods = true}, feet = 0},
    [13] = {label = "Zusammengesunken", note = "Müde und mit rundem Rücken", support = "seat", needs = {},
            height = 1.30},
    [14] = {label = "Auf der Kante", note = "Aufrecht auf dem Sprung", support = "seat", needs = {}},
    [33] = {label = "Hände hinter dem Kopf", note = "Auf dem Rücken", support = "bed", needs = {}},
    [34] = {label = "Auf der linken Seite", note = "Knie leicht gebeugt", support = "bed", needs = {"flat"}},
    [35] = {label = "Auf der rechten Seite", note = "Knie leicht gebeugt", support = "bed", needs = {"flat"}},
    [36] = {label = "Auf dem Bauch", note = "Arme um das Kissen", support = "bed", needs = {"flat", "trousers"}, instead = 34,
            clash = {true, true, true}},
    [37] = {label = "Eingerollt", note = "Knie vor der Brust", support = "bed", needs = {"flat", "broad", "trousers"}, instead = 34,
            clash = {true, true, true}},
    [38] = {label = "Auf den Ellbogen", note = "Auf der Seite, Kopf in der Hand", support = "bed", needs = {"flat"}, instead = 34,
            clash = {[2] = true}, height = 1.20},
    [39] = {label = "Am Kopfende", note = "Aufrecht angelehnt", support = "bed", needs = {"board"}, instead = 33,
            height = 1.35},
    [40] = {label = "Ein Bein angestellt", note = "Auf dem Rücken", support = "bed", needs = {"trousers"}, instead = 33},
}

return Catalog
