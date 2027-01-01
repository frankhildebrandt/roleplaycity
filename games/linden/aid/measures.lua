-- What one person can do for another. "seconds" counts how long both stay in place, "item" has to be on the person and is
-- only used up with "spent". "medic" belongs to the clinic on duty and "ward" to its buildings.
local Measures = {
    {id = "look", name = "Untersuchen", seconds = 2, doing = "Du untersuchst die Person", felt = "Du wirst untersucht"},
    {id = "stanch", name = "Blutung stillen", seconds = 4, doing = "Du drückst die Wunde ab",
     felt = "Jemand stillt deine Blutung"},
    {id = "bandage", name = "Verband anlegen", seconds = 6, item = "bandage", spent = true, doing = "Du legst einen Verband an",
     felt = "Du wirst verbunden"},
    {id = "defi", name = "Wiederbeleben", seconds = 8, item = "defi", medic = true, doing = "Du setzt den Defibrillator ein",
     felt = "Du wirst wiederbelebt"},
    {id = "detox", name = "Überdosis behandeln", seconds = 8, medic = true, doing = "Du behandelst die Überdosis",
     felt = "Deine Überdosis wird behandelt"},
    {id = "treat", name = "Wunden versorgen", seconds = 15, medic = true, ward = true, doing = "Du versorgst die Wunden",
     felt = "Deine Wunden werden versorgt"},
    {id = "litter", name = "Auf die Trage legen", seconds = 4, medic = true, doing = "Du hebst die Person auf die Trage",
     felt = "Du wirst auf eine Trage gehoben"},
}

for index, measure in ipairs(Measures) do
    measure.index = index
    Measures[measure.id] = measure
end

return Measures
