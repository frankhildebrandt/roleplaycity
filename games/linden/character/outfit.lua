local Bottoms = require("games.linden.character.bottoms")
local Coats = require("games.linden.character.coats")
local Costumes = require("games.linden.character.costumes")
local Dresses = require("games.linden.character.dresses")
local Swimwear = require("games.linden.character.swimwear")
local Tops = require("games.linden.character.tops")
local Underwear = require("games.linden.character.underwear")
local Outfit = {}

local garments = {swim = Swimwear, costume = Costumes, dress = Dresses, coat = Coats, top = Tops}
local mantles = {[4] = true, [5] = true, [7] = true, [9] = true, [12] = true, [16] = true}

-- Only known cuts may replace an opaque garment from the original wardrobe.
local function selected(cut, names)
    return cut ~= 1 and names[cut] ~= nil
end

local function upper(look)
    if look.studio or look.duty then return end
    if selected(look.swim, Swimwear.names) then return "swim" end
    if selected(look.costume, Costumes.names) then return "costume" end
    if selected(look.dress, Dresses.names) then return "dress" end
    if selected(look.coat, Coats.names) then return "coat" end
    if look.jacket ~= 1 then return end
    if selected(look.top, Tops.names) then return "top" end
    if look.outfit == 8 and selected(look.bra, Underwear.bras) then return "bra" end
end

-- Only the visible costume may hide the saved face covering and eyewear.
function Outfit.masked(look)
    return Costumes.masked(look) and upper(look) == "costume"
end

-- A mascot owns the complete figure, including the head, mittens and feet.
function Outfit.mascot(look)
    return Costumes.mascot(look) and upper(look) == "costume"
end

-- Give wide capes and the folded vest hood room below each rig's hair pivot.
local function mantleCollar(look)
    return look.body == 1 and 1.32 or 1.45
end

-- Return a familiar accessory fit and an optional adjustment for loose hair.
function Outfit.cut(look)
    if look.studio then return 4 end
    local slot = upper(look)
    if slot == "coat" then return 2, Coats.collar end
    if slot == "costume" and mantles[look.costume] then return 2, mantleCollar end
    if slot == "top" and look.top == 13 then return 2, mantleCollar end
    if slot then return 4 end
end

local function lower(look, slot)
    if slot == "swim" or slot == "costume" or slot == "dress" then return slot end
    if selected(look.bottom, Bottoms.names) then return "bottom" end
    if look.trousers == 8 and selected(look.briefs, Underwear.briefs) then return "briefs" end
end

-- A hidden top must not pull the waistband out from under a closed jacket.
local function visible(look, shirt, pants)
    local view = setmetatable({top = 1, coat = 1, bra = 1}, {__index = look})
    local function wear(slot)
        if not slot then return end
        local color, pattern = slot .. "Color", slot .. "Print"
        view[slot], view[color], view[pattern] = look[slot], look[color] or 1, look[pattern] or 1
    end
    wear(shirt)
    if pants ~= shirt then wear(pants) end
    return view
end

-- Return the replaced slots and the only leg surface that may receive stockings.
function Outfit.fit(look, add, parts, targets, animated, lowerSkin, studioMask)
    if look.studio or look.duty then return end
    local shirt = upper(look)
    local pants = lower(look, shirt)
    if not shirt and not pants then return end
    local view = visible(look, shirt, pants)
    local garment = garments[shirt]
    local legs = garment and garment.fit(view, add, parts, targets, animated, lowerSkin)
    local bra, briefs = shirt == "bra", pants == "briefs"
    if bra or briefs then
        legs = Underwear.fit(view, add, parts, targets, animated, lowerSkin, bra, briefs, studioMask)
    end
    if pants == "bottom" then legs = Bottoms.fit(view, add, parts, targets, animated, lowerSkin) end
    return shirt, pants, legs
end

return Outfit
