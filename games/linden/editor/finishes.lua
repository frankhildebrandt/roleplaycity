local Collection = require("games.linden.character.collection")
local Corvane = require("games.linden.character.corvane")
local Dressing = require("games.linden.editor.dressing")
local Harness = require("games.linden.character.harness")
local Finishes = {}

-- Index each tailored piece by its saved cut. The other fields are its colour, pattern and closure.
local pieces = {}
for _, file in ipairs({"tops", "corsets", "outer", "bottoms", "dresses", "shoes", "extras", "underwear", "swim"}) do
    for _, item in ipairs(require("games.linden.character.klint." .. file)) do
        local name, occasion, fields = unpack(item)
        local slot
        for key in pairs(fields) do
            if Collection.cuts[key] then slot = key end
        end
        pieces[slot] = pieces[slot] or {}
        assert(not pieces[slot][fields[slot]], name)
        pieces[slot][fields[slot]] = {occasion = occasion, fields = fields, slot = slot}
    end
end

for slot, cuts in pairs(Corvane.cuts) do
    for cut, row in pairs(cuts) do
        local fields = {[slot] = cut, [slot .. "Color"] = row.color, [slot .. "Print"] = row.print}
        pieces[slot][cut] = {occasion = row.occasion, fields = fields, slot = slot}
    end
end

pieces.harness = {}
for cut, row in pairs(Harness.cuts) do
    local fields = {harnessFinish = row.finish, harnessColor = row.color, harnessMetal = row.metal}
    pieces.harness[cut] = {occasion = row[3], fields = fields, slot = "harness"}
end

local function piece(field, id)
    local slot, cut = Dressing.slot(field, id)
    return pieces[slot] and pieces[slot][cut]
end

function Finishes.occasion(field, id)
    local found = piece(field, id)
    return found and found.occasion
end

-- A design arrives in the colours its name promises.
function Finishes.apply(look, field, id)
    local found = piece(field, id)
    for key, value in pairs(found and found.fields or {}) do
        if key ~= found.slot then Dressing.set(look, key, value) end
    end
end

return Finishes
