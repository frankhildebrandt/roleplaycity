local Beards = require("games.linden.character.beard_catalog")
local Collection = require("games.linden.character.collection")
local Clothing = require("games.linden.character.clothing")
local Stockings = require("games.linden.character.stockings")
local Dressing = {}

local complete = {dress = true, costume = true, swim = true}
local upper = {top = true, bra = true, outfit = true, jacket = true, coat = true}
local lower = {bottom = true, trousers = true, lower = true, briefs = true}

-- One picker covers old and new shoes without moving existing inventory bits.
local classic = Clothing.labels.shoes
Dressing.pairs = {classic[#classic]}
for i = 1, #classic - 1 do Dressing.pairs[#Dressing.pairs + 1] = classic[i] end
for i = 2, #Clothing.labels.shoeCut do Dressing.pairs[#Dressing.pairs + 1] = Clothing.labels.shoeCut[i] end

local positions = {}
Dressing.lengths = {}
for i, cut in ipairs(Stockings.order) do
    Dressing.lengths[i], positions[cut] = Stockings.names[cut], i
end

function Dressing.value(look, key)
    if key == "stockingLength" then return positions[look.stockings] end
    if key == "beardStyle" then return Beards.chosen(look) end
    if key ~= "shoePair" then return look[key] end
    if look.shoeCut > 1 then return look.shoeCut + #classic - 1 end
    return look.shoes % #classic + 1
end

function Dressing.slot(key, value)
    if key == "stockingLength" then return "stockings", Stockings.order[value] end
    if key == "beardStyle" then return Beards.slot(value) end
    if key ~= "shoePair" then return key, value end
    if value > #classic then return "shoeCut", value - #classic + 1 end
    return "shoes", value == 1 and #classic or value - 1
end

-- Uncover a new selection while preserving layers that will reappear when it is removed.
function Dressing.set(look, key, value)
    if Dressing.value(look, key) == value then return end
    key, value = Dressing.slot(key, value)
    look[key] = value
    if Collection.labels[key] and value == 1 then return end
    if complete[key] or upper[key] or lower[key] then
        for other in pairs(complete) do
            if other ~= key then look[other] = 1 end
        end
    end
    if key == "outfit" or key == "top" or key == "bra" then
        look.jacket, look.coat = 1, 1
        if key ~= "top" then look.top = 1 end
        if key == "bra" then look.outfit = 8 end
    elseif key == "jacket" then
        look.coat = 1
    elseif key == "trousers" or key == "lower" or key == "briefs" then
        look.bottom = 1
        if key == "lower" then look.briefs = 1 end
        if key == "briefs" then look.trousers = 8 end
    elseif key == "stockings" then
        look.socks = 4
    elseif key == "socks" then
        look.stockings = 1
    elseif key == "shoeCut" then
        look.shoes = 4
    elseif key == "shoes" then
        look.shoeCut = 1
    elseif key == "beardCut" then
        look.beard = 1
    elseif key == "beard" then
        look.beardCut = 1
    end
end

function Dressing.toggleable(key)
    if Collection.labels[key] then return Collection.cuts[key] == true end
    return key ~= "dye" and key ~= "pants"
end

return Dressing
