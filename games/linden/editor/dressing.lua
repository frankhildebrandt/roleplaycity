local BodyHair = require("games.linden.character.body_hair")
local Armwear = require("games.linden.character.armwear")
local Beards = require("games.linden.character.beard_catalog")
local Collection = require("games.linden.character.collection")
local Clothing = require("games.linden.character.clothing")
local Coats = require("games.linden.character.coats")
local Cosmetics = require("games.linden.character.cosmetics")
local Costumes = require("games.linden.character.costumes")
local Harness = require("games.linden.character.harness")
local Materials = require("games.linden.character.materials")
local Outfit = require("games.linden.character.outfit")
local Sheer = require("games.linden.character.sheer")
local Pieces = require("games.linden.character.separates")
local Stockings = require("games.linden.character.stockings")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local ZoneFields = require("games.linden.editor.zone_fields")
local Torso = require("games.linden.character.torso")
local Dressing = {}

local complete = {dress = true, costume = true, swim = true}
local foundation = {bra = true, swimTop = true, lower = true, briefs = true, swimBottom = true}
local slots = {
    {"outfit", "top"}, {"coat", "jacket"}, {"bra", "swimTop"},
    {"trousers", "bottom", "skirt"}, {"lower", "briefs", "swimBottom"},
}
local same, empty = {}, {outfit = 8, trousers = 8, lower = 5}
for _, group in ipairs(slots) do
    for _, key in ipairs(group) do same[key] = group end
end

-- One picker covers old and new shoes without moving existing inventory bits.
local classic = Clothing.labels.shoes
Dressing.pairs = {classic[#classic]}
for i = 1, #classic - 1 do Dressing.pairs[#Dressing.pairs + 1] = classic[i] end
for i = 2, #Clothing.labels.shoeCut do Dressing.pairs[#Dressing.pairs + 1] = Clothing.labels.shoeCut[i] end

local pickers = {}
local function picker(key, slot, order, first)
    local labels, positions = {}, {}
    for i, cut in ipairs(order) do
        labels[i], positions[cut] = Clothing.labels[slot][cut], i
    end
    labels[1] = first or labels[1]
    pickers[key] = {slot = slot, order = order, positions = positions}
    return labels
end

Dressing.lengths = picker("stockingLength", "stockings", Stockings.order)
Dressing.suits = picker("suit", "swim", Pieces.suits, "Ohne Einteiler")
Dressing.shirts = picker("shirt", "outfit", Pieces.shirts, "Ohne Shirt")
Dressing.bottoms = picker("trouserCut", "bottom", Pieces.individualBottoms(#Clothing.labels.bottom))
local bras = {17}
for i = 2, #Clothing.labels.bra do
    if i ~= 17 then bras[#bras + 1] = i end
end
Dressing.bras = picker("foundation", "bra", bras, "Ohne BH")

local sheer = {}
for _, slot in ipairs(Materials.slots) do sheer[slot .. "Sheer"] = slot end

function Dressing.locked(look, key)
    return sheer[key] ~= nil and Materials.opaque(Pieces.view(look), sheer[key])
end

function Dressing.value(look, key)
    look = Pieces.view(look)
    if sheer[key] then return Materials.stage(look, sheer[key]) end
    if ZoneFields.split(key) then return ZoneFields.value(look, key) end
    local list = pickers[key]
    if (key == "hat" or key == "headwear") and Costumes.head(look) then return 1 end
    if key == "shirt" and look.top > 1 then return 1 end
    if key == "trousers" and (look.bottom > 1 or look.shorts > 1 or look.skirt > 1) then return 8 end
    if key == "jacket" and look.coat > 1 then return 1 end
    if foundation[list and list.slot or key] and Pieces.suit(look.swim) then return empty[key] or 1 end
    if list then return list.positions[look[list.slot]] or 1 end
    if key == "beardStyle" then return Beards.chosen(look) end
    if key ~= "shoePair" then return look[key] end
    if look.shoeCut > 1 then return look.shoeCut + #classic - 1 end
    return look.shoes % #classic + 1
end

function Dressing.slot(key, value)
    local list = pickers[key]
    if list then return list.slot, list.order[value] end
    if key == "beardStyle" then return Beards.slot(value) end
    if key ~= "shoePair" then return key, value end
    if value > #classic then return "shoeCut", value - #classic + 1 end
    return "shoes", value == 1 and #classic or value - 1
end

-- A finish belongs to one piece. Another cut starts the way it was sewn.
local function assign(look, key, value)
    look[key] = value
    if Finish.field[key] then look[Finish.field[key]] = nil end
    local kind = Kinds.byField[key]
    if kind and kind.key == key and kind.fabric then
        for i = kind.fabric, #kind do look[kind[i]] = 1 end
    end
end

-- Only cuts sharing a physical layer replace each other. Removing a layer reveals the rest.
local function wear(look, key, value)
    Pieces.unpack(look)
    if key == "coat" or key == "jacket" then look.coatClosure = 1 end
    if value ~= (empty[key] or 1) and not (key == "bra" and value == 17) then
        look.costume = 1
        if key ~= "jacket" and (key ~= "coat" or Coats.closed[value]) then
            if not (foundation[key] and Materials.seeThrough(look, "dress")) then look.dress = 1 end
            if not Pieces.suit(look.swim) or foundation[key] or complete[key] then look.swim = 1 end
        end
        for _, other in ipairs(same[key] or {}) do look[other] = empty[other] or 1 end
        if key == "shorts" then
            look.trousers, look.skirt = 8, 1
            if not Pieces.fitted(look.bottom) then look.bottom = 1 end
        elseif key == "trousers" or key == "skirt" or key == "bottom" and not Pieces.fitted(value) then
            look.shorts = 1
        end
    end
    assign(look, key, value)
    if key == "costume" and Costumes.head(look) then look.hat, look.headwear = 1, 1 end
    if complete[key] and look.coatClosure == 2 and not Outfit.fastening(look) then
        look.coatClosure = 1
    end
    if look.outfit == 8 and look.top == 1 and look.bra == 1 and look.swimTop == 1 and look.vest == 1 then
        look.bra = 17
    end
end

-- Choosing the current natural shade again washes out the dye above it.
function Dressing.washes(look, key)
    return key == "color" and look.hairDye > 1 or key == "beardColor" and look.beardDye > 1
end

function Dressing.set(look, key, value)
    -- A style needs its pigment. Choosing one for bare skin puts it on.
    local base = Cosmetics.needs[key]
    if base and value > 1 and look[base[1]] == 1 then look[base[1]] = base[2] end
    local cloth = key:match("^(.*)Cloth$")
    if cloth and Materials.original(cloth, look[cloth]) == value then value = 1 end
    if key ~= "dye" and key ~= "pants" and Dressing.value(look, key) == value
        and not Dressing.washes(look, key) then return end
    if key == "coatClosure" then look.coatClosure = value return end
    if BodyHair.labels[key] then return BodyHair.choose(look, key, value) end
    if key == "harness" then
        for field, choice in pairs(Harness.design(value)) do look[field] = choice end
        return
    end
    if sheer[key] then
        if Dressing.locked(look, key) then return end
        -- Returning to the natural step removes the override and its surcharge.
        look[key] = 1
        if Dressing.value(look, key) ~= value then look[key] = value + 1 end
        return
    end
    local slot, zone, part = ZoneFields.split(key)
    if slot then
        Pieces.unpack(look)
        if zone == "main" and part == "cloth" and Kinds.byField[slot].fabric then
            local material, finish = ZoneFields.material(value)
            if finish > 1 then
                ZoneFields.set(look, key, finish)
                Dressing.set(look, slot .. "Cloth", material)
                return
            end
            Dressing.set(look, slot .. "Cloth", material)
            value = finish
        end
        return ZoneFields.set(look, key, value)
    end
    key, value = Dressing.slot(key, value)
    if complete[key] or same[key] or key == "shorts" or key == "vest" then return wear(look, key, value) end
    if key:match("^swim") or key:match("^jacket") or key:match("^top") or key:match("^coat")
        or key:match("^shorts") or key:match("^bottom") or key:match("^vest") then
        Pieces.unpack(look)
    end
    if key == "hat" or key == "headwear" then
        if value > 1 then
            if Costumes.head(look) then look.mascotHead = 2 end
            look.hat, look.headwear = 1, 1
        end
    elseif key == "mascotHead" then
        -- Older saves can have a hidden hat underneath an automatic or explicit animal head.
        if Costumes.head(look) or value > 2 or (value == 1 and Costumes.mascot(look)) then
            look.hat, look.headwear = 1, 1
        end
    end
    assign(look, key, value)
    if cloth and sheer[cloth .. "Sheer"] then
        look[cloth .. "Sheer"] = 1
        if Materials.stage(look, cloth) == 1 then
            for field, lining in pairs(Materials.lined) do
                if lining.slot == cloth then look[field] = 1 end
            end
        end
    elseif key == "armwear" and Armwear.gloves[value] then
        look.armEnd = 3
    elseif key == "glasses" and value > 1 then
        look.eyewear = 1
    elseif key == "eyewear" and value > 1 then
        look.glasses = 1
    elseif key == "dye" then
        look.shirtColor = 1
    elseif key == "pants" then
        look.trousersColor = 1
    elseif key == "shoeCut" and value ~= 1 then
        look.shoes = 4
    elseif key == "shoes" then
        look.shoeCut = 1
    elseif key == "color" then
        look.hairDye = 1
    elseif key == "beardColor" then
        look.beardDye = 1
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

-- Show linings only where the current layers reveal them.
function Dressing.available(look, key)
    if Materials.lined[key] then return Sheer.lined(Pieces.view(look), key) end
    if key == "shoePattern" then return look.shoeCut == 257 end
    if key == "boxerPattern" then return look.bottom == 176 end
    if key == "dressGraphic" then return look.dress == 120 end
    if key == "braLift" or key == "braGather" then return look.bra > 1 and look.bra ~= 17 end
    if key == "corsetFit" then return Torso.corsetTop(look.top) end
    return true
end

return Dressing
