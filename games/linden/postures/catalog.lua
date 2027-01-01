-- Ways of sitting and lying one can change to without getting up. The number travels in the last symbol of the
-- posture, next to the three saved preferences 1 to 3. Seats own 4 to 31, beds 32 to 63.
--   support   what carries the pose, "seat" or "bed"
--   needs     what the furniture has to offer, see support.lua
--   instead   the pose to take where that is missing, or nil for the plain one
--   clash     the devices by number that the hands cannot hold in this pose, which shows the other one meanwhile
local Catalog = {
    [4] = {label = "Zurückgelehnt", note = "Beine ausgestreckt", support = "seat", needs = {"back", "far"}, instead = 7},
    [5] = {label = "Vorgebeugt", note = "Unterarme auf den Knien", support = "seat", needs = {"front"}, instead = 13},
    [6] = {label = "Breitbeinig", note = "Hände auf den Oberschenkeln", support = "seat", needs = {"trousers"}, instead = 7},
    [7] = {label = "Knöchel überkreuzt", note = "Füße unter den Knien", support = "seat", needs = {}},
    [8] = {label = "Fuß auf dem Knie", note = "Braucht Platz vor dem Sitz", support = "seat", needs = {"front", "trousers"}, instead = 7},
    [9] = {label = "Beine zur Seite", note = "Knie schräg geneigt", support = "seat", needs = {"front"}, instead = 7},
    [10] = {label = "Arm über der Lehne", note = "Braucht eine breite Lehne", support = "seat", needs = {"rail"}, instead = 4},
    [11] = {label = "Schneidersitz", note = "Braucht eine breite Sitzfläche", support = "seat", needs = {"deep", "wide", "trousers"}, instead = 7},
    [12] = {label = "Knie angezogen", note = "Braucht eine tiefe Sitzfläche", support = "seat", needs = {"long", "trousers"}, instead = 11},
    [13] = {label = "Zusammengesunken", note = "Müde und mit rundem Rücken", support = "seat", needs = {}},
    [14] = {label = "Auf der Kante", note = "Aufrecht auf dem Sprung", support = "seat", needs = {}},
    [33] = {label = "Hände hinter dem Kopf", note = "Auf dem Rücken", support = "bed", needs = {}},
    [34] = {label = "Auf der linken Seite", note = "Braucht eine flache Matratze", support = "bed", needs = {"flat"}},
    [35] = {label = "Auf der rechten Seite", note = "Braucht eine flache Matratze", support = "bed", needs = {"flat"}},
    [36] = {label = "Auf dem Bauch", note = "Arme um das Kissen", support = "bed", needs = {"flat", "trousers"}, instead = 34,
            clash = {true, true, true}},
    [37] = {label = "Eingerollt", note = "Braucht ein breites Bett", support = "bed", needs = {"flat", "broad", "trousers"}, instead = 34,
            clash = {true, true, true}},
    [38] = {label = "Auf den Ellbogen", note = "Auf der Seite, Kopf oben", support = "bed", needs = {"flat"}, instead = 34,
            clash = {[2] = true}},
    [39] = {label = "Am Kopfende", note = "Aufrecht angelehnt", support = "bed", needs = {"board"}, instead = 33},
    [40] = {label = "Ein Bein angestellt", note = "Auf dem Rücken", support = "bed", needs = {"trousers"}, instead = 33},
}

return Catalog
