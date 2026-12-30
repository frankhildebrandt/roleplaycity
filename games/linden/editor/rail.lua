local Dressing = require("games.linden.editor.dressing")
local Kinds = require("games.linden.closet.kinds")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")

-- Connect the places on the figure with the kinds of finished pieces that hang there.
local Rail = {kinds = {}}
local entries, places = {}, {}
local sides = {["Linke Hand"] = " L", ["Rechte Hand"] = " R"}
local short = {Daumen = "Daumen", Zeigefinger = "Zeige", Mittelfinger = "Mittel", Ringfinger = "Ring",
               ["Kleiner Finger"] = "Klein", Links = "Links", Rechts = "Rechts"}

local function connect(slot, rows, entry, field)
    local kind = Kinds.byField[Dressing.slot(field, 2)]
    if not kind then return end
    if not entries[kind] then
        entries[kind] = {field = entry[1], view = entry.view or rows.view, slot = slot}
        table.insert(Rail.kinds[slot], kind)
    end
    if #kind.places > 1 then
        table.insert(places[slot], {kind = kind, key = field, name = short[entry[2]] .. (sides[rows.title] or ""), view = entry.view or rows.view})
    end
end

for _, slot in ipairs(Slots) do
    Rail.kinds[slot], places[slot] = {}, {}
    for _, section in ipairs(slot) do
        local rows = Style[section]
        for i, entry in ipairs(rows) do
            if i == 1 or rows.pieces then
                for _, field in ipairs(entry[1] == "shoePair" and {"shoes", "shoeCut"} or {entry[1]}) do
                    connect(slot, rows, entry, field)
                end
            end
        end
    end
end

-- The style row that frames a kind in the mirror and on its picture.
function Rail.entry(kind)
    return entries[kind]
end

-- Both wrists, both ears and ten fingers. Every other slot has a single place per kind.
function Rail.places(slot)
    return places[slot]
end

return Rail
